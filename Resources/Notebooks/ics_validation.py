"""Analysis code for the IndustrialControlSystems credibility report.

All computation for the IndustrialControlSystems_Credibility_Part*.ipynb notebooks lives here, so that each notebook
reads as a report: one call per code cell, no logic inline. The general machinery (styling,
verdicts, the scoreboard, report parts, Modelon Impact runs, figures) is credible_process.report;
this module holds only what is specific to this library: one verify_* function per report section,
each registered in SECTION_OF.

ICS's evidence is its own self-checking test library, Tests (a sibling of IndustrialControlSystems,
read by the toolchain through library.test_roots). Every check block there (Tests.Utilities.CheckReal,
CheckRealWhile, CheckBoolean, CheckInteger, Never, Witness) states its expected value independently of
the block under test and carries its accepted bound as a parameter. A section therefore does not
recompute anything: it runs each establishing test of its claims on Impact and reads back, per check,
whether the check was enabled in that configuration, how many instants it evaluated and whether it
held. The claim -> (test, checks) map is ics_claims.json, written together with the __CMP_* records
by Resources/Traceability/pilot/write_annotations.py; each section first confirms that the map agrees
with the __CMP_Establishes records in the test models, so the report and the records cannot drift.
"""
import hashlib
import json
import os
import pathlib
import re

from credible_process import report as _kit
_kit.configure(globals())        # credible-process.yaml above this file; binds this module
from credible_process.report import *   # noqa: E402,F401,F403

import pandas as pd              # noqa: E402

_HERE = pathlib.Path(__file__).resolve().parent
_ROOT = _HERE.parents[1]
_CLAIMS = json.loads((_HERE / "ics_claims.json").read_text(encoding="utf-8"))["claims"]
_RESULTS_FILE = _HERE / "ics_claim_results.json"
# The Impact server is shared with other report runs: the kit holds CREDIBLE_IMPACT_LOCK around each
# Impact call and pauses after releasing it, so the users take turns run by run.
if pathlib.Path("~/.impact").expanduser().is_dir():
    os.environ.setdefault("CREDIBLE_IMPACT_LOCK", str(pathlib.Path("~/.impact/overnight.lock").expanduser()))
# Final values of every test run, keyed by the source of both libraries: a kernel restarted on an
# unchanged tree reads them back instead of re-running (any .mo change invalidates all of them).
_RUN_CACHE = _HERE / ".ics_run_cache.json"
_FILTER = ["time", "passed", "*.passed", "*.enable", "*.nChecked", "*.maxRatio"]
_RUNS = {}

SECTION_OF = {
    "verify_pid_controllers": ("3.1", "PID-family controllers"),
    "verify_digital_pid": ("3.2", "Digital two-degree-of-freedom PIDs"),
    "verify_autotuning": ("3.3", "Relay autotuners"),
    "verify_blocks_relays": ("3.4", "Process-like blocks and relays"),
    "verify_linear_continuous": ("3.5", "Continuous-time linear systems"),
    "verify_linear_discrete": ("3.6", "Sampled linear systems"),
    "verify_timers_counters": ("3.7", "Timers and counters"),
    "verify_logic_comparisons": ("3.8", "Logic gates, flip-flop and comparisons"),
    "verify_math_operations": ("3.9", "Arithmetic and fixed point"),
    "verify_signals": ("3.10", "Set-point and test signals"),
}


def _source_stamp():
    h = hashlib.sha256()
    for lib in ("IndustrialControlSystems", "Tests"):
        for f in sorted((_ROOT / lib).rglob("*.mo")):
            h.update(f.relative_to(_ROOT).as_posix().encode())
            h.update(f.read_bytes())
    return h.hexdigest()


_STAMP = _source_stamp()


def _cache_load():
    try:
        c = json.loads(_RUN_CACHE.read_text(encoding="utf-8"))
        return c["runs"] if c.get("stamp") == _STAMP else {}
    except Exception:
        return {}


def _cache_store(test, res):
    runs = _cache_load()
    runs[test] = res
    _RUN_CACHE.write_text(json.dumps({"stamp": _STAMP, "runs": runs}) + "\n", encoding="utf-8")


def _test_file(test):
    return _ROOT / ("/".join(test.split(".")) + ".mo")


def _establishes(test):
    """The claim ids in the test model's own __CMP_Establishes record."""
    t = _test_file(test).read_text(encoding="utf-8")
    m = re.search(r"__CMP_Establishes\s*\(.*?claims\s*=\s*\{(.*?)\}", t, re.S)
    return set(re.findall(r'"([^"]+)"', m.group(1))) if m else set()


def _run_test(test):
    """Run one establishing test (cached for the session); {variable: final value} or {'error': text}."""
    if test in _RUNS:
        return _RUNS[test]
    cached = _cache_load().get(test)
    if cached is not None and "error" not in cached:
        _RUNS[test] = cached
        return cached
    tol = mo_experiment(test).get("Tolerance", 1e-6)
    try:
        r = run(test, ncp=200, rtol=tol/100, filt=_FILTER, name=test)
        res = {k: float(v[-1]) for k, v in r.items() if k != "time" and len(v)}
    except Exception as e:                  # a run that fails is a failed check, recorded with its cause
        res = {"error": f"{type(e).__name__}: {e}"[:400]}
    _RUNS[test] = res
    _cache_store(test, res)
    return res


def _check(res, chk):
    """(ok, detail) for one check of one run."""
    if "error" in res:
        return False, "run failed: " + res["error"]
    if chk == "passed":
        v = res.get("passed")
        return (v == 1.0), ("test verdict passed = %s" % v)
    p = res.get(chk + ".passed")
    if p is None:
        return False, "no result variable %s.passed" % chk
    en = res.get(chk + ".enable")
    if en is not None and en != 1.0:
        return False, "%s is disabled in this configuration" % chk
    n = res.get(chk + ".nChecked")
    if n is not None and n < 1:
        return False, "%s evaluated no instant (vacuous)" % chk
    if p != 1.0:
        mr = res.get(chk + ".maxRatio")
        return False, "%s failed" % chk + ("" if mr is None else ", max error/tolerance %.3g" % mr)
    return True, ""


def _save(results):
    old = json.loads(_RESULTS_FILE.read_text(encoding="utf-8")) if _RESULTS_FILE.exists() else {}
    old.update(results)
    _RESULTS_FILE.write_text(json.dumps(old, indent=1, sort_keys=True) + "\n", encoding="utf-8")


def _verify_section(sec):
    """Run every establishing test of the section's claims; one row per claim on the scoreboard."""
    claims = {c: v for c, v in _CLAIMS.items() if v["section"] == sec}
    tests = list(dict.fromkeys(t for v in claims.values() for t in v["tests"]))
    drift = []
    for t in tests:
        want = {c for c in claims if t in claims[c]["tests"]}
        have = {c for c in _establishes(t) if _CLAIMS.get(c, {}).get("section") == sec}
        if want != have:
            drift.append(t)
    rows, notes, results = [], [], {}
    n_runs_failed = 0
    for t in tests:
        if "error" in _run_test(t):
            n_runs_failed += 1
    for cid, v in sorted(claims.items()):
        bad, n = [], 0
        for t, chks in v["tests"].items():
            res = _run_test(t)
            for chk in chks:
                n += 1
                ok, why = _check(res, chk)
                if not ok:
                    bad.append("%s: %s" % (t.replace("Tests.", ""), why))
        results[cid] = {"ok": not bad, "checks": n, "failures": bad, "tests": sorted(v["tests"])}
        rows.append((f"{cid} ({len(v['tests'])} test(s), {n} check(s))", len(bad), 0))
        notes.extend(f"{cid}: {b}" for b in bad)
    _save(results)
    kpis([("claims", len(claims), ""), ("establishing tests run", len(tests), ""),
          ("checks read", sum(r["checks"] for r in results.values()), ""),
          ("runs failed", n_runs_failed, "")])
    ok_map = check_table([("__CMP_Establishes records that disagree with ics_claims.json", len(drift), 0)],
                         f"{sec} - claim map against the test models' records", 0, absolute=True,
                         cols=("count", "allowed"), note=", ".join(drift))
    note = ("Every check is read at the end of its run: enabled in that configuration, at least one "
            "instant evaluated (CheckRealWhile), and passed. ")
    if notes:
        note += "Failures: " + " | ".join(notes[:40]) + (" ..." if len(notes) > 40 else "")
    ok = check_table(rows, f"{sec} - claims and their establishing tests (failed checks per claim)", 0,
                     absolute=True, cols=("failed checks", "allowed"), note=note)
    return ok and ok_map


def verify_pid_controllers():
    """3.1 -- P, I, D, PI, PD, PID: MC/DC variants against the MSL transfer-function ideal, plus the start-up, tracking, gain-scheduling and bias tests."""
    return _verify_section("3.1")


def verify_digital_pid():
    """3.2 -- PID_2dof and its time-division-output variants: MC/DC variants."""
    return _verify_section("3.2")


def verify_autotuning():
    """3.3 -- the relay autotuners: tuning against the exact -90 deg point, PI mode, bumpless return."""
    return _verify_section("3.3")


def verify_blocks_relays():
    """3.4 -- Controllers.Blocks against MSL references, and the relays."""
    return _verify_section("3.4")


def verify_linear_continuous():
    """3.5 -- continuous linear systems: MSL cross-model and closed forms."""
    return _verify_section("3.5")


def verify_linear_discrete():
    """3.6 -- sampled linear systems: closed forms of the recurrences, z-transform delays, bands around the continuous systems."""
    return _verify_section("3.6")


def verify_timers_counters():
    """3.7 -- PLC timers and the counter."""
    return _verify_section("3.7")


def verify_logic_comparisons():
    """3.8 -- gates, flip-flop, Real and Integer comparisons."""
    return _verify_section("3.8")


def verify_math_operations():
    """3.9 -- Real (floating and fixed point) and Integer arithmetic."""
    return _verify_section("3.9")


def verify_signals():
    """3.10 -- the noise generator."""
    return _verify_section("3.10")


def show_claim_summary():
    """Chapter 6: per family, claims established, claims failing, and the level the evidence supports."""
    res = json.loads(_RESULTS_FILE.read_text(encoding="utf-8")) if _RESULTS_FILE.exists() else {}
    fam_of = {v[0]: k for k, v in SECTION_OF.items()}
    rows = []
    for fn, (sec, title) in SECTION_OF.items():
        cl = [c for c, v in _CLAIMS.items() if v["section"] == sec]
        ran = [c for c in cl if c in res]
        ok = [c for c in ran if res[c]["ok"]]
        rows.append({"section": sec, "family": title, "claims": len(cl), "ran": len(ran), "established": len(ok),
                     "failing": len(ran) - len(ok),
                     "level supported": "CL1" if ran and len(ok) > 0 else "CL0"})
    table(pd.DataFrame(rows), "Claims per family (from the runs of this report)",
          note="CL1: verification evidence that ran and passed; no family has validation evidence. "
               "A failing claim is not written into the records (see its section).")
