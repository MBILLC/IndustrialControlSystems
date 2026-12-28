"""Analysis code for the IndustrialControlSystems credibility report.

All computation for the IndustrialControlSystems_Credibility_Part*.ipynb notebooks lives here, so that each notebook
reads as a report: one call per code cell, no logic inline. The general machinery (styling,
verdicts, the scoreboard, report parts, Modelon Impact runs, figures) is credible_process.report;
this module holds only what is specific to this library: one verify_* function per report section,
each registered in SECTION_OF.

ICS's evidence is its own self-checking test library, Tests (a sibling of IndustrialControlSystems,
read by the toolchain through library.test_roots). Every check block there (Tests.Utilities.CheckReal,
CheckRealWhile, CheckBoolean, CheckInteger, Never, Witness) states its expected value independently of
the block under test and carries its accepted bound as a parameter; Tests.FunctionChecks does the same for
the library's functions with one Boolean flag per function (ok_<function>). A section therefore does not
recompute anything: it runs each establishing test of its claims on Impact and reads back, per check,
whether the check was enabled in that configuration, how many instants it evaluated and whether it
held. The claim -> (test, checks) map is ics_claims.json, written together with the __CMP_* records
by Resources/Traceability/pilot/write_annotations.py; each section first confirms that the map agrees
with the __CMP_Establishes records in the test models, so the report and the records cannot drift.
"""
import hashlib
import html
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
_FILTER = ["time", "passed", "ok_*", "*.passed", "*.enable", "*.nChecked", "*.maxRatio"]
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
    if chk.startswith("ok_"):               # a function's flag in Tests.FunctionChecks
        v = res.get(chk)
        return (v == 1.0), ("function flag %s = %s" % (chk, v))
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
    """3.1 -- P, I, D, PI, PD, PID: MC/DC variants against the ideal law, plus the start-up, tracking, gain-scheduling and bias tests."""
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
    """3.5 -- continuous linear systems: closed forms, and MSL blocks with the same parameters."""
    return _verify_section("3.5")


def verify_linear_discrete():
    """3.6 -- sampled linear systems: closed forms of the recurrences, z-transform delays, bands around the continuous systems; the recurrence functions."""
    return _verify_section("3.6")


def verify_timers_counters():
    """3.7 -- PLC timers and the counter, and their functions."""
    return _verify_section("3.7")


def verify_logic_comparisons():
    """3.8 -- gates and their functions, flip-flop, Real and Integer comparisons."""
    return _verify_section("3.8")


def verify_math_operations():
    """3.9 -- Real (floating and fixed point) and Integer arithmetic; the Real functions."""
    return _verify_section("3.9")


def verify_signals():
    """3.10 -- the smooth-step set-point generators and the noise generator."""
    return _verify_section("3.10")


# ------------------------------------------------------------------ chapter 4: parameters and defaults
_PARAM = re.compile(r"\s*(?P<type>[\w.]+)\s+(?P<name>\w+)\s*(?P<dim>\[[^\]]*\])?\s*(?P<rest>.*)", re.S)


def _statements(code):
    """The statements of a class body: split at semicolons outside strings, brackets and comments."""
    out, cur, depth, i = [], "", 0, 0
    while i < len(code):
        ch = code[i]
        if ch == '"':
            j = i + 1
            while code[j] != '"':
                j += 2 if code[j] == "\\" else 1
            cur += code[i:j + 1]
            i = j + 1
            continue
        if code.startswith("//", i):
            i = code.find("\n", i)
            continue
        if code.startswith("/*", i):
            i = code.find("*/", i) + 2
            continue
        depth += (ch in "([{") - (ch in ")]}")
        if ch == ";" and depth == 0:
            out.append(cur)
            cur = ""
        else:
            cur += ch
        i += 1
    return out


def _parameters(path):
    """[(name, default, range, meaning)] of the public parameters declared in one class file."""
    text = path.read_text(encoding="utf-8")
    text = re.sub(r"\bannotation\s*\((?:[^()\"]|\"(?:[^\"\\]|\\.)*\"|\((?:[^()\"]|\"(?:[^\"\\]|\\.)*\"|\([^()]*\))*\))*\)", "", text)
    asserts = re.findall(r"\bassert\s*\(([^\"]*),", text)
    out = []
    for st in _statements(text):
        m = re.search(r"^\s*parameter\b(.*)", st, re.S | re.M)
        if not m or re.search(r"\b(final|protected)\b", st[:m.start(1)]):
            continue
        p = _PARAM.match(m.group(1))
        if not p:
            continue
        rest, mods = p.group("rest").strip(), ""
        if rest.startswith("("):
            depth = 0
            for k, ch in enumerate(rest):
                depth += (ch == "(") - (ch == ")")
                if depth == 0:
                    break
            mods, rest = rest[1:k], rest[k + 1:].strip()
        desc = re.search(r"\"((?:[^\"\\]|\\.)*)\"", rest)
        default = (rest[:desc.start()] if desc else rest).lstrip("= ").strip()
        default = re.sub(r"\bIndustrialControlSystems\.(?:\w+\.)*discrMethod\.", "", re.sub(r"\s+", " ", default))
        name = p.group("name")
        rng = [f"{k} {v}" for k, v in re.findall(r"\b(min|max)\s*=\s*([^,)]+)", mods)]
        rng += ["asserted: " + re.sub(r"\s+", " ", a.strip()) for a in asserts if re.search(r"\b%s(_act)?\b" % name, a)]   # X_act: the active value of X
        typ = p.group("type").rsplit(".", 1)[-1]
        if typ == "Boolean":
            rng = ["true or false"]
        elif typ == "discrMethod":
            rng = ["FE, BE or TU"]
        out.append((name + (p.group("dim") or ""), default or "none", "; ".join(rng) or "not checked",
                    re.sub(r"\s+", " ", desc.group(1)).strip() if desc else ""))
    return out


def show_parameters():
    """Chapter 4: every public parameter of the library, read from the class files: default, range, meaning."""
    counts = [0, 0]
    for pkg in ("Controllers", "LinearSystems", "Logical", "MathOperations"):
        rows = []
        for f in sorted((_ROOT / "IndustrialControlSystems" / pkg).rglob("*.mo")):
            if f.name == "package.mo" or "Functions" in f.parts:
                continue
            cls = ".".join(f.relative_to(_ROOT / "IndustrialControlSystems" / pkg).with_suffix("").parts)
            for name, default, rng, desc in _parameters(f):
                rows.append({"class": cls, "parameter": name, "default": html.escape(default),
                             "valid range": html.escape(rng), "meaning": html.escape(desc)})
                counts[0] += 1
                counts[1] += rng != "not checked"
        table(pd.DataFrame(rows), f"{pkg}: parameters declared in each class",
              note="A class also has the parameters of the class it extends (the Interfaces classes). "
                   "'not checked': neither min/max nor an assertion limits the value. A default that is a "
                   "formula of other parameters is computed and normally left as it is.")
    print(f"{counts[0]} parameters; {counts[1]} with a range in the declaration, an assertion or a closed set of values")


# ------------------------------------------------------------------ chapter 6: what the evidence supports
# The level each family's evidence supports, assessed against the table for the role mathematical-algorithmic
# (schemas extensions/modelica/docs/01), and what is missing for the next one. An assessment, not a decision:
# the recorded level is CL1 until the owner signs. "classes" is counted from the records at run time.
_NEXT = {
    "3.1": ("CL2", "options: yes, one MC/DC variant per option, but the set-point weights b and c stay 1. Sweep: no, one tuning per "
                   "class (two for scheduled gains) and one sampling time (0.05 s). Numerical error: no, the sampled laws are "
                   "checked within a band of 0.05 + 5 % of the continuous law, not against their recurrences, and the error is "
                   "not given as a function of Ts"),
    "3.2": ("CL2", "options: manual, forbid, tracking, bias and limits yes; b and c not varied. Sweep: no, one tuning, Ts = 0.1 s, "
                   "one TDsteps. Numerical error: no, a band around the continuous law, not the incremental recurrence"),
    "3.3": ("CL2", "options: tracking, bias and limits yes. Sweep: no, one plant 1/(s + 1)^3, one phase margin (45 deg), one relay "
                   "slope, Ts = 0.1 s. Numerical error: no, the 20 % band holds the error of the describing function, the relay "
                   "step and the sampling together"),
    "3.4": ("CL2", "options: tracking and limits yes; start values other than 0 no. Sweep: no, one parameter set per block. "
                   "Numerical error: no, the effect of the small time constant eps on limits and tracking is not quantified"),
    "3.5": ("CL2", "options: the initialisation flags yes. Sweep: partly, damping 0 to 1 for ComplexPoles, one or two sets for the "
                   "others, TransferFunction of first order only. Numerical error: partly, bounded by the check tolerances at one "
                   "solver tolerance, not as a function of it"),
    "3.6": ("CL2", "options: Backward Euler, Forward Euler and Tustin yes for every block; the initialisation flags of "
                   "TransferFunction yes. Sweep: no, one or two parameter sets per block, Ts from 0.01 s to 0.4 s; ComplexPoles with "
                   "complex discrete poles only. Numerical error: partly, the recurrences are checked against closed forms to 1e-9, "
                   "but the error of the discretisation against the continuous system is bounded only for TransferFunction and "
                   "TwoPolesTwoZeroes, within a band, and not as a function of Ts"),
    "3.7": ("CL2", "options: every input and the reset yes. Sweep: no, Ts = 0.01 s, one PV and one Max; the functions with three to "
                   "nine input combinations each. Numerical error: no, the timing error of up to one Ts is stated, not swept"),
    "3.8": ("CL2", "options: continuous and sampled, both flip-flop priorities, two and three inputs yes; the gates are checked for "
                   "every combination. Sweep: no, more than three inputs and other Ts are not run; the functions with a part of "
                   "the combinations. Numerical error: none in the logic; for the Real comparisons one tolerance eps"),
    "3.9": ("CL2", "options: continuous, sampled and fixed point yes. Sweep: no, one word length (16 bit) and one scale factor "
                   "(100) for the blocks. Numerical error: partly, the quantisation is bounded for that word length only"),
    "3.10": ("CL2", "options: rise, fall, triggered and timed, delays yes; the low-pass filter of noiseGen no. Sweep: partly, alfa at "
                    "0, 1 and between, one or two sets of the others. Numerical error: no, rounding only; the spectrum and "
                    "amplitude of the filtered noise are not checked"),
}


def _families():
    import yaml
    fams = yaml.safe_load((_ROOT / "Resources/Traceability/families.yaml").read_text(encoding="utf-8"))["families"]
    return {k: v for k, v in fams.items() if v["role"] != "structural"}


def _has_claim(qname):
    p = _ROOT / "/".join(qname.split("."))
    p = p / "package.mo" if p.is_dir() else p.with_suffix(".mo")
    return "__CMP_Claim" in p.read_text(encoding="utf-8")


def show_claim_summary():
    """Chapter 6: per family, claims established and failing, the recorded level and the level the evidence supports."""
    res = json.loads(_RESULTS_FILE.read_text(encoding="utf-8")) if _RESULTS_FILE.exists() else {}
    fams = _families()
    by_section = dict(zip(SECTION_OF.values(), fams))          # both are in report order
    rows, detail = [], []
    for (sec, title), fam in by_section.items():
        cl = [c for c, v in _CLAIMS.items() if v["section"] == sec]
        ok = [c for c in cl if c in res and res[c]["ok"]]
        classes = fams[fam]["classes"]
        without = [c.replace("IndustrialControlSystems.", "") for c in classes if not _has_claim(c)]
        level, nxt = _NEXT[sec]
        if len(ok) < len(cl):               # a claim that did not run or failed: no level is assessed
            level, nxt = "none", f"{len(cl) - len(ok)} claim(s) not established in this run"
        rows.append({"section": sec, "family": fam, "claims": len(cl), "established": len(ok),
                     "members with a claim": f"{len(classes) - len(without)} of {len(classes)}",
                     "recorded level": fams[fam]["level"], "evidence supports": level})
        detail.append({"family": fam, "supports": level,
                       "without a claim, with the reason": "; ".join(f"{c} (partial base class or type: cannot be used by itself)" for c in without) or "none",
                       "missing for the next level": nxt})
    table(pd.DataFrame(rows), "Claims and levels per family (from the runs of this report)",
          note="Recorded level: CL1 for every family, because CL2 and higher need the owner's signature and signing is on "
               "hold. 'Evidence supports' is an assessment without that signature. A function package is one member and "
               "stands for its functions.")
    table(pd.DataFrame(detail), "Assessment per family, criterion by criterion",
          note="CL2: every member has a claim against an independent referent with a bound and a domain, or a reason why not. "
               "CL3 in addition: every documented option (options), parameters and sampling times across their practical range "
               "(sweep), and the numerical error quantified. CL4 in addition: comparison with a real product; none was made.")
