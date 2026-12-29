"""Write the __CMP_* records of the IndustrialControlSystems CMP pilot (workstream P, 2026-12-19).

A one-off generator, kept beside the records it wrote so that a reviewer can see how each claim was
mapped to the existing self-checking Tests models: the annotations in the .mo files are the source of
truth from now on, and this script is not part of the toolchain (PilotFindings: a library onboarding
needs such a generator; RotorDynamics wrote its records by hand). It also writes
Resources/Notebooks/ics_claims.json, the claim -> (test model, check variables) map the credibility
report evaluates, so that the report and the annotations cannot drift apart (the report cross-checks
the map against the __CMP_Establishes records before it runs anything).

The MC/DC tests (Tests.<Pkg>.MCDC.<Class>.{Base, variants}) enable each check by a Boolean expression
of the Base's parameters. A test establishes a claim only through checks that are ENABLED in it: the
enablement is evaluated here from the Base's enable= expressions and the variant's modifiers, and the
report reads it back from the result (<check>.enable) and fails the claim if they differ.

Usage:  python write_annotations.py [--dry-run]
"""
import json
import pathlib
import re
import sys

from credible_process.modelica import annotation as core
from credible_process.modelica.stamp import class_annotation_span, q, replace_or_insert, strlist

ROOT = pathlib.Path(__file__).resolve().parents[3]
LIB, TESTS = ROOT / "IndustrialControlSystems", ROOT / "Tests"
UNSET_TIME = "1970-01-01T00:00:00Z"
UNSET_HASH = "unset-until-the-generator-exists"
MSL = "MSL 4.1.0"

CLASSES = {}        # qualified class -> {"effects": {eid: effect}, "limitations": [..]}
CLAIM_TESTS = {}    # claim id -> {test: [check variables]}
CLAIM_SECTION = {}  # claim id -> report section


def lib(name):
    return "IndustrialControlSystems." + name


def effect(cls, eid, provides, domain, covers=None):
    c = CLASSES.setdefault(lib(cls), {"effects": {}, "limitations": []})
    c["effects"].setdefault(eid, {"id": eid, "provides": provides, "domain": domain, "claims": {}, "covers": covers})
    return c["effects"][eid]


def claim(cls, eid, slug, referent, statement, tolerance, section, domain=None):
    e = CLASSES[lib(cls)]["effects"][eid]
    cid = f"{eid}/{slug}"
    e["claims"].setdefault(cid, {"id": cid, "referent": referent, "statement": statement,
                                 "tolerance": tolerance, "domain": domain})
    CLAIM_SECTION[cid] = section
    CLAIM_TESTS.setdefault(cid, {})
    return cid


def establish(cid, test, checks):
    lst = CLAIM_TESTS[cid].setdefault(test, [])
    for c in checks:
        if c not in lst:
            lst.append(c)


def explain(pkg, name, reason):
    """A public function of a function package that no effect covers, with the reason."""
    CLASSES[lib(pkg)].setdefault("explained", {})[name] = reason


def limitations(cls, *items):
    CLASSES.setdefault(lib(cls), {"effects": {}, "limitations": []})["limitations"].extend(items)


# ------------------------------------------------------------------ MC/DC enablement
def _strip_ann(t):
    return re.sub(r"annotation\s*\((?:[^()]|\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\))*\)", "", t, flags=re.S)


def _pyexpr(e):
    e = e.replace("true", "True").replace("false", "False")
    return e


def mcdc(pkg):
    """{test: (params, {check: enabled})} for Tests.<pkg>.{Base, variants}."""
    d = TESTS / pkg.replace(".", "/")
    base = _strip_ann((d / "Base.mo").read_text(encoding="utf-8"))
    params = {}
    for m in re.finditer(r"parameter\s+(Boolean|Real|Integer)\s+(\w+)\s*=\s*([^\";]+?)\s*(?:\"|;)", base):
        v = m.group(3).strip()
        try:
            params[m.group(2)] = eval(_pyexpr(v))
        except Exception:
            pass
    m = re.search(r"method\s*=\s*IndustrialControlSystems\.LinearSystems\.Discrete\.Types\.discrMethod\.(\w+)", base)
    params.setdefault("method", m.group(1) if m else None)
    checks = {}
    for m in re.finditer(r"Tests\.Utilities\.(\w+)\s+(\w+)\s*\((.*?)\)\s*\"", base, re.S):
        en = re.search(r"\benable\s*=\s*([^,]+?)\s*(?:,|$)", m.group(3).strip(), re.S)
        checks[m.group(2)] = en.group(1).strip() if en else "true"
    out = {}
    for f in sorted(d.glob("*.mo")):
        if f.name == "package.mo":
            continue
        name = f"Tests.{pkg}.{f.stem}"
        p = dict(params)
        if f.stem != "Base":
            t = f.read_text(encoding="utf-8")
            em = re.search(r"extends\s+Base\s*\((.*?)\)\s*;", t, re.S)
            if not em:
                continue
            for kv in re.split(r",(?![^()]*\))", em.group(1)):
                if "=" not in kv:
                    continue
                k, v = [s.strip() for s in kv.split("=", 1)]
                if k == "method":
                    p["method"] = v.rsplit(".", 1)[-1]
                else:
                    try:
                        p[k] = eval(_pyexpr(v))
                    except Exception:
                        p[k] = v
        env = {k: v for k, v in p.items()}
        enabled = {c: bool(eval(_pyexpr(e), {}, env)) for c, e in checks.items()}
        out[name] = (p, enabled)
    return out


# ================================================================== 3.1 pid-controllers
ANALOG = {
    "P": ("p-controller", "Kp*(SP - PV) + bias", "Kp = 2"),
    "I": ("i-controller", "(1/(s*T))*(SP - PV) + bias", "T = 5 s"),
    "D": ("d-controller", "s*Td/(1 + s*Td/N)*(SP - PV) + bias", "Td = 1 s, N = 5"),
    "PI": ("pi-controller", "Kp*(1 + 1/(s*Ti))*(SP - PV) + bias", "Kp = 2, Ti = 5 s"),
    "PD": ("pd-controller", "Kp*(1 + s*Td/(1 + s*Td/N))*(SP - PV) + bias", "Kp = 2, Td = 1 s, N = 5"),
    "PID": ("pid-controller", "Kp*(b*SP - PV + (SP - PV)/(s*Ti) + s*Td/(1 + s*Td/N)*(c*SP - PV)) + bias",
            "Kp = 2, Ti = 5 s, Td = 1 s (and Td = 0), N = 5, b = c = 1"),
}
SEQ = "open loop, PV = 0, set point 0 -> 1 -> -1.5 -> 0 (steps at 1.02, 15.02, 30.02 s)"


def pid_controllers():
    S = "3.1"
    for cls, (pre, law, tune) in ANALOG.items():
        gs = cls in ("P", "PI", "I")
        e_init = f"{pre}.initialisation"
        e_cont, e_samp = f"{pre}.continuous-law", f"{pre}.sampled-law"
        e_lim, e_trk, e_sat = f"{pre}.output-limits", f"{pre}.tracking", f"{pre}.saturation-flags"
        outs = ["CS"]
        if cls != "P":
            effect(f"Controllers.{cls}", e_init, outs,
                   "CS_start inside [CSmin, CSmax] when AntiWindup = true; Ts = 0 or Ts > 0")
            c_init = claim(f"Controllers.{cls}", e_init, "cs-start", "closed-form",
                           "before the first set-point step CS equals CS_start (0 in the MC/DC tests"
                           + ("; FBstart = 0.4 with initFromFBstart" if cls == "PI" else "")
                           + "), continuous and sampled, with and without the options",
                           "1e-3 absolute (check chkStart), report sec 3.1", S,
                           domain="CS_start = 0" + (" or FBstart = 0.4" if cls == "PI" else "") + "; " + tune)
        effect(f"Controllers.{cls}", e_cont, outs,
               f"Ts = 0; AntiWindup = false; useTS = false; linear in SP - PV and in the gains; {tune}")
        c_cont = claim(f"Controllers.{cls}", e_cont, "ideal-transfer-function", "closed-form",
                       f"with Ts = 0, no limits and no tracking CS equals {law}, realised in the test by a "
                       f"{MSL} Modelica.Blocks.Continuous.TransferFunction, at 1 s check instants over the sequence {SEQ}",
                       "1e-3 absolute + 1e-3 relative (check chkRef), report sec 3.1", S)
        effect(f"Controllers.{cls}", e_samp, outs,
               f"Ts = 0.05 s with method BE (default), FE and TU; AntiWindup = false; useTS = false; {tune}")
        c_samp = claim(f"Controllers.{cls}", e_samp, "within-band-of-continuous-ideal", "closed-form",
                       "with Ts = 0.05 s (Backward Euler, Forward Euler, Tustin) CS stays within 0.05 + 5 % of the "
                       "continuous ideal law outside the 2 s after each set-point step: an approximation band, "
                       "not exactness at the samples",
                       "0.05 absolute + 5 % relative outside 2 s after each step (check chkRef), report sec 3.1", S)
        effect(f"Controllers.{cls}", e_lim, outs,
               "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, AntiWindup = false does not"
               + ("; Tt = sqrt(Ti*Td) set explicitly in the test" if cls == "PID" else ""))
        c_clamp = claim(f"Controllers.{cls}", e_lim, "clamped-and-recovers", "closed-form",
                        "with AntiWindup = true CS stays within [CSmin, CSmax] and leaves CSmax within 3 s of the "
                        "set-point reversal (no wind-up), continuous and sampled",
                        "0.1 on the limits (checks limits, recovers), report sec 3.1", S,
                        domain="AntiWindup = true; CSmin = 0, CSmax = 1; Ts = 0 and Ts = 0.05 s"
                        + ("; Tt = sqrt(Ti*Td)" if cls == "PID" else ""))
        c_noclamp = claim(f"Controllers.{cls}", e_lim, "not-applied-without-antiwindup", "closed-form",
                          "with AntiWindup = false the limits are not applied: CS goes above CSmax and below CSmin",
                          "0.1 beyond the limits (checks exceedsMax, exceedsMin), report sec 3.1", S,
                          domain="AntiWindup = false")
        effect(f"Controllers.{cls}", e_trk, outs, "useTS = true; TS true; Ts = 0 or Ts = 0.05 s")
        c_trk = claim(f"Controllers.{cls}", e_trk, "cs-equals-tr", "closed-form",
                      "while TS is true CS equals TR (limited to [CSmin, CSmax] with AntiWindup), from 1 s after TS "
                      "rises, with TR inside and above the limits, also with a bias",
                      "0.01 absolute (check chkTrack), report sec 3.1", S)
        effect(f"Controllers.{cls}", e_sat, ["satHI", "satLOW"], "useSAT = true")
        c_sat = claim(f"Controllers.{cls}", e_sat, "only-with-antiwindup", "closed-form",
                      "with AntiWindup = true satHI and satLOW are raised when CS reaches CSmax and CSmin and never "
                      "together; with AntiWindup = false they stay false",
                      "Boolean (checks satHigh, satLow, satNone, satBoth), report sec 3.1", S)
        c_gs = None
        if gs:
            e_gs = f"{pre}.gain-scheduling"
            effect(f"Controllers.{cls}", e_gs, outs,
                   "useGS = true; scheduled " + {"P": "Kp_GS = 4", "PI": "Kp_GS = 4, Ti_GS = 2.5 s",
                                                  "I": "T_GS = 2.5 s"}[cls] + "; Ts = 0 or Ts = 0.05 s")
            c_gs = claim(f"Controllers.{cls}", e_gs, "scheduled-gains-used", "closed-form",
                         "with useGS = true the scheduled gains replace the parameters in both branches: CS equals "
                         "the ideal law with the scheduled values (continuous within 1e-3, sampled within the "
                         "0.05 + 5 % band), and the closed-form start-up values of TestGainScheduling hold",
                         "1e-3 (continuous) and 0.05 + 5 % (sampled) (check chkRef); TestGainScheduling checks, "
                         "report sec 3.1", S)
        for test, (p, en) in mcdc(f"Controllers.MCDC.{cls}").items():
            sampled = (p.get("Ts") or 0) > 0
            if cls != "P":
                establish(c_init, test, ["chkStart"])
            if en.get("chkRef"):
                if p.get("useGS"):
                    establish(c_gs, test, ["chkRef", "chkStart"] if cls == "P" else ["chkRef"])
                else:
                    establish(c_samp if sampled else c_cont, test,
                              ["chkRef", "chkStart"] if cls == "P" else ["chkRef"])
            if en.get("limits"):
                establish(c_clamp, test, ["limits", "recovers"])
            if en.get("exceedsMax"):
                establish(c_noclamp, test, ["exceedsMax", "exceedsMin"])
            if en.get("chkTrack"):
                establish(c_trk, test, ["chkTrack"])
            if p.get("useSAT"):
                establish(c_sat, test, [c for c in ("satHigh", "satLow", "satNone", "satBoth") if en.get(c)])
    # Non-MC/DC self-checking tests of the same classes
    T = "Tests.Controllers."
    c = claim("Controllers.I", "i-controller.initialisation", "nonzero-cs-start", "closed-form",
              "with CS_start = 0.3 and a bias of 0.2 the integral controller starts at CS_start and ramps as "
              "0.3 + 0.1 t (continuous with AntiWindup) and by 0.01 per sample (sampled)",
              "1e-4 absolute (checks chkIcAW, chkId), report sec 3.1", S, domain="CS_start = 0.3; bias 0.2")
    establish(c, T + "TestInit_CSstart", ["chkIcAW", "chkId"])
    c = claim("Controllers.PI", "pi-controller.initialisation", "nonzero-cs-start", "closed-form",
              "with CS_start = 0.3 the PI controller starts at CS_start and ramps as 0.3 + 0.5 t (continuous, "
              "AntiWindup) and reaches 0.7545 after the first sample (sampled, Backward Euler)",
              "1e-4 absolute (checks chkPIcAW, chkPIdAW), report sec 3.1", S, domain="CS_start = 0.3")
    establish(c, T + "TestInit_CSstart", ["chkPIcAW", "chkPIdAW"])
    c = claim("Controllers.D", "d-controller.initialisation", "nonzero-cs-start", "closed-form",
              "with CS_start = 0.3 and a bias of 0.2 the D controller starts at CS_start and decays to the bias "
              "with the filter time constant Td/N = 0.1 s (continuous); sampled with AntiWindup it starts at 0.25 "
              "and reaches 0.2 by t = 1 s",
              "1e-4 absolute (checks chkDc, chkDdAW), report sec 3.1", S, domain="CS_start = 0.3; bias 0.2")
    establish(c, T + "TestInit_CSstart", ["chkDc", "chkDdAW"])
    for cls, chks in (("P", ["chkPc", "chkPd"]), ("PI", ["chkPIc", "chkPId"]), ("I", ["chkIc", "chkId"])):
        establish(f"{ANALOG[cls][0]}.gain-scheduling/scheduled-gains-used", T + "TestGainScheduling", chks)
    for cls, chks in (("PI", ["chkPIc", "chkPId"]), ("I", ["chkIc", "chkId"]), ("PID", ["chkPIDc", "chkPIDd"])):
        pre = ANALOG[cls][0]
        c = claim(f"Controllers.{cls}", f"{pre}.tracking", "bias-not-added", "closed-form",
                  "in tracking mode CS equals TR = 0.3 and the bias input is not added, continuous and sampled",
                  "1e-4 absolute (checks " + ", ".join(chks) + "), report sec 3.1", S, domain="useTS = true; useBIAS = true")
        establish(c, T + "TestTracking_bias", chks)
    effect("Controllers.I", "i-controller.bias", ["CS"], "useBIAS = true; Ts = 0 or Ts > 0")
    c = claim("Controllers.I", "i-controller.bias", "no-drift-at-zero-error", "closed-form",
              "with a bias and zero control error the integral controller output stays at 0: the bias does not "
              "make the integrator drift (continuous, continuous with AntiWindup, sampled)",
              "1e-6 absolute (checks chkIc, chkIcAW, chkId), report sec 3.1", S)
    establish(c, T + "TestI_biasNoDrift", ["chkIc", "chkIcAW", "chkId"])
    c = claim("Controllers.I", "i-controller.bias", "disturbance-feedforward", "closed-form",
              "in closed loop on a first-order process, a measured disturbance fed to the bias input keeps PV at the "
              "set point, while without the bias the integral action restores it after the disturbance",
              "0.01 absolute on PV (checks chkBias, chkCtrl, chkNoCtrl, disturbed), report sec 3.1", S,
              domain="closed loop with the plant of TestI_bias; one disturbance step")
    establish(c, T + "TestI_bias", ["chkBias", "chkCtrl", "chkNoCtrl", "disturbed"])
    c = claim("Controllers.I", "i-controller.tracking", "bumpless-release", "closed-form",
              "while TS is true CS equals TR, and on release CS continues from TR = 0.6 with the integral action "
              "e/T = 0.2 per second (bumpless), in closed loop on a process",
              "checks chkTrack, chkRelease, chkPV, chkPVtrack of TestI_tracking, report sec 3.1", S,
              domain="closed loop; one release at 85 s")
    establish(c, T + "TestI_tracking", ["chkTrack", "chkRelease", "chkPV", "chkPVtrack"])
    for cls in ANALOG:
        lim = ["CSmin and CSmax are not applied unless AntiWindup = true (default false)",
               "the sampled branch (Ts > 0) reads SP and PV by sample-and-hold, without an anti-alias filter",
               "the sampled branch is verified only as an approximation band around the continuous law at "
               "Ts = 0.05 s, not as a device-exact algorithm"]
        if cls == "P":
            lim.append("no CS_start: the initial output is Kp*(SP - PV) + bias; use the bias to start at an operating point")
        if cls in ("PID", "PD", "D"):
            lim.append("useGS has no effect: this class has no gain-scheduling inputs")
        if cls in ("P", "PD", "D"):
            lim.append("no integral state: on release from tracking CS steps from TR to the control law")
        if cls == "PD":
            lim.append("continuous with Td = 0: a proportional controller without state, CS_start has no effect; shown by the "
                       "regression test Tests.BugFixes.PDNoDerivative, not by a claim")
        if cls == "PID":
            lim.append("default back-calculation time Tt = max(1e3*eps, sqrt(Ti*Td)) is at least 100 s with eps = 0.1, "
                       "so the default PID still winds up: set Tt explicitly (only Tt = sqrt(Ti*Td) is verified)")
            lim.append("c = 1 (default) puts the derivative on the error: a set-point step gives a kick of Kp*N*c*dSP; "
                       "use c = 0 for derivative on measurement")
        limitations(f"Controllers.{cls}", *lim)


def mcdc_establish(pkg, cid, checks, when=lambda p: True, require=None):
    """Every variant of Tests.<pkg> where when(params) holds establishes cid through the checks in
    'checks' that are enabled in it, provided the 'require' checks (default: the first) are among them."""
    req = require or checks[:1]
    n = 0
    for test, (p, en) in mcdc(pkg).items():
        on = [c for c in checks if en.get(c)]
        if when(p) and all(c in on for c in req):
            establish(cid, test, on)
            n += 1
    if not n:
        raise SystemExit(f"no variant of {pkg} establishes {cid}")


# ================================================================== 3.2 digital-pid
def digital_pid():
    S = "3.2"
    law = "Kp*(b*SP - PV + (SP - PV)/(s*Ti) + s*Td/(1 + s*Td/N)*(c*SP - PV)) + bias"
    for cls, pre in (("PID_2dof", "pid-2dof"), ("PID_2dof_TDO", "pid-2dof-tdo"),
                     ("PID_2dof_TDO_FullyEventBased", "pid-2dof-tdo-feb")):
        C = f"Controllers.Digital.{cls}"
        pkg = f"Controllers.MCDC.Digital.{cls}"
        sig = "the control signal" + (" (before the time-division output)" if "TDO" in cls else " CS")
        outs = ["CS", "satHI", "satLOW"]
        dom = "Ts = 0.1 s (sampled only); Kp = 2, Ti = 5 s, Td = 1 s (and Td = 0), N = 5; " + SEQ
        effect(C, f"{pre}.incremental-law", outs, dom)
        c = claim(C, f"{pre}.incremental-law", "within-band-of-continuous-ideal", "closed-form",
                  f"in automatic mode without limits {sig} stays within 0.05 + 5 % of the continuous ideal law {law} "
                  "(realised by an MSL 4.1.0 TransferFunction) outside the 2 s after each set-point step, with and "
                  "without the derivative path and with a bias", "0.05 absolute + 5 % relative (check chkRef), report sec 3.2", S)
        mcdc_establish(pkg, c, ["chkRef"])
        c = claim(C, f"{pre}.incremental-law", "starts-at-zero", "closed-form",
                  f"before the first set-point step {sig} is 0 whatever CS_start: the velocity form starts from cs = 0",
                  "1e-3 absolute (check chkStart), report sec 3.2", S)
        mcdc_establish(pkg, c, ["chkStart"])
        effect(C, f"{pre}.tracking", outs, "useTS = true; TS true; Ts = 0.1 s")
        c = claim(C, f"{pre}.tracking", "cs-equals-tr", "closed-form",
                  f"while TS is true and manual is off {sig} equals TR (limited with AntiWindup) from the second sample, "
                  "also with a bias", "0.01 absolute (check chkTrack), report sec 3.2", S)
        mcdc_establish(pkg, c, ["chkTrack"])
        effect(C, f"{pre}.manual", outs, "useMAN = true; MAN true; CSinc = 0.01; Ts = 0.1 s")
        c = claim(C, f"{pre}.manual", "increments-by-csinc", "closed-form",
                  f"while MAN is true {sig} rises by CSinc per sample, with priority over tracking and over the forbid inputs",
                  "check chkMan (bound in Tests.Controllers.MCDC.Digital Base), report sec 3.2", S)
        mcdc_establish(pkg, c, ["chkMan"])
        effect(C, f"{pre}.forbid", outs, "useForbid = true; manual off; Ts = 0.1 s")
        c = claim(C, f"{pre}.forbid", "blocks-only-the-forbidden-direction", "closed-form",
                  f"Finc holds {sig} while it would rise and Fdec while it would fall; the opposite direction passes",
                  "checks chkFrozen, incPasses, decPasses, report sec 3.2", S)
        mcdc_establish(pkg, c, ["chkFrozen", "incPasses", "decPasses"])
        effect(C, f"{pre}.output-limits", outs, "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, false does not; Ts = 0.1 s")
        c = claim(C, f"{pre}.output-limits", "clamped-and-recovers", "closed-form",
                  f"with AntiWindup = true {sig} stays within [CSmin, CSmax], leaves CSmax within 3 s of the set-point "
                  "reversal, and satHI is raised", "0.1 on the limits (checks limits, recovers, satHigh), report sec 3.2", S,
                  domain="AntiWindup = true")
        mcdc_establish(pkg, c, ["limits", "recovers", "satHigh"])
        c = claim(C, f"{pre}.output-limits", "not-applied-without-antiwindup", "closed-form",
                  f"with AntiWindup = false the limits are not applied ({sig} goes above CSmax and below CSmin) and "
                  "satHI and satLOW stay false", "0.1 beyond the limits (checks exceedsMax, exceedsMin, satNone), report sec 3.2", S,
                  domain="AntiWindup = false")
        mcdc_establish(pkg, c, ["exceedsMax", "exceedsMin", "satNone"])
        if "TDO" in cls:
            effect(C, f"{pre}.time-division-output", ["CS"], "Ts = 0.1 s; " + ("TDsteps = 100" if cls == "PID_2dof_TDO" else "fully event based"))
            c = claim(C, f"{pre}.time-division-output", "pwm-of-the-control-signal", "closed-form",
                      "CS takes only the values CSmin and CSmax, and its mean over each "
                      + ("1 s window" if cls == "PID_2dof_TDO" else "period") + " equals the limited control signal",
                      "checks pwmLevels, pwmMean (bounds in the Base), report sec 3.2", S)
            mcdc_establish(pkg, c, ["pwmLevels", "pwmMean"])
        limitations(C, "sampled only: Ts has to be set, the default Ts = 0 is refused (assert)",
                    "ignores CS_start: the output starts from 0 and moves by increments",
                    "verified only as an approximation band around the continuous law at Ts = 0.1 s",
                    "CSmin and CSmax are not applied unless AntiWindup = true")
        if cls == "PID_2dof_TDO":
            limitations(C, "samples at Ts/TDsteps: slow to simulate; PID_2dof_TDO_FullyEventBased gives the same PWM with fewer events")


# ================================================================== 3.3 autotuning
def autotuning():
    S = "3.3"
    for cls, pre in (("ATPIrelayNCdigital", "at-digital"), ("ATPIrelayNCmixedMode", "at-mixed")):
        C = f"Controllers.AutoTuning.{cls}"
        pkg = f"Controllers.MCDC.AutoTuning.{cls}"
        dom = "plant 1/(s+1)^3; Ts = 0.1 s; pm = 45 deg; relay slope 0.02; ATreq at 60 s; one operating point"
        effect(C, f"{pre}.relay-tuning", ["CS", "K", "TI"], dom)
        c = claim(C, f"{pre}.relay-tuning", "within-20pct-of-exact-crossover-design", "closed-form",
                  "the relay-plus-integrator test ends and the tuned K and TI are within 20 % of the values the tuning "
                  "formulas give at the exact -90 deg point of the plant (w = tan 30 deg, |P| = 0.65): the band covers "
                  "the describing-function estimate of that point", "20 % relative (checks tuned, chkK, chkTI), report sec 3.3", S)
        mcdc_establish(pkg, c, ["tuned", "chkK", "chkTI"], require=["tuned", "chkK", "chkTI"])
        c = claim(C, f"{pre}.relay-tuning", "bumpless-return-to-pi", "closed-form",
                  "with a set point of 0.5 and a constant bias of 0.3 the tuning ends and CS never jumps by 0.05 or more "
                  "between two controller samples, also at the start and at the end of the test",
                  "0.05 per sample (test passed: tuned and maxJump <= maxStep), report sec 3.3", S,
                  domain="plant 1/(s+1)^3; bias 0.3; set point 0.5; one tuning")
        establish(c, f"Tests.BugFixes.{cls}Bumpless", ["passed"])
        effect(C, f"{pre}.pi-mode", ["CS"], "PI mode after the tuning; CSmin = 0, CSmax = 1; Ts = 0.1 s")
        c = claim(C, f"{pre}.pi-mode", "tracking-cs-equals-tr", "closed-form",
                  "in PI mode with TS true CS equals TR (limited with AntiWindup)",
                  "check chkTrack (bound in the Base), report sec 3.3", S, domain="useTS = true")
        mcdc_establish(pkg, c, ["chkTrack"])
        c = claim(C, f"{pre}.pi-mode", "bias-added", "closed-form",
                  "a bias step of 0.2 appears in CS", "check biasStep, report sec 3.3", S, domain="useBIAS = true")
        mcdc_establish(pkg, c, ["biasStep"])
        c = claim(C, f"{pre}.pi-mode", "clamped-and-recovers", "closed-form",
                  "with AntiWindup = true CS stays within [CSmin, CSmax] in PI mode under a load that needs CS = 1.6, "
                  "and leaves CSmax soon after the load returns", "0.1 (checks limits, recovers), report sec 3.3", S,
                  domain="AntiWindup = true")
        mcdc_establish(pkg, c, ["limits", "recovers"])
        c = claim(C, f"{pre}.pi-mode", "not-applied-without-antiwindup", "closed-form",
                  "with AntiWindup = false the same load drives CS above CSmax", "0.1 (check exceedsMax), report sec 3.3", S,
                  domain="AntiWindup = false")
        mcdc_establish(pkg, c, ["exceedsMax"])
        limitations(C, "Ts must be > 0 (asserted) and ATreq must be driven: the test starts on its rising edge",
                    "during the relay test CS ramps at +-slope without limits",
                    "no abort: if PV never crosses SP or the period never settles the tuner stays in relay mode",
                    "ignores CS_start; Kp and Ti are only the initial tuning",
                    "verified on one plant, 1/(s+1)^3, at pm = 45 deg; the 20 % band is the method's describing-function approximation, not a device-exact tuning")


# ================================================================== 3.4 blocks-relays
BLOCKS = {"P": ("blk-p", "2 (gain)"), "I": ("blk-i", "1/(5 s)"), "FO": ("blk-fo", "2/(1 + 2 s)"),
          "LeadLAG": ("blk-leadlag", "2(1 + 2 s)/(1 + s)"), "ComplexPoles": ("blk-complexpoles", "2/(1 + s + s^2)")}


def blocks_relays():
    S = "3.4"
    for cls, (pre, tf) in BLOCKS.items():
        C = f"Controllers.Blocks.{cls}"
        pkg = f"Controllers.MCDC.Blocks.{cls}"
        effect(C, f"{pre}.law", ["y"], "continuous only; AntiWindup = false; useTS = false; one parameter set (" + tf + ")")
        # referent-rules 1: FirstOrder and SecondOrder of the MSL take the same parameters (cross-model); a Gain,
        # an Integrator with k = 1/T and a TransferFunction only evaluate the law written down in the test
        c = claim(C, f"{pre}.law", "matches-msl-reference", "cross-model" if cls in ("FO", "ComplexPoles") else "closed-form",
                  f"without limits and tracking y equals {tf} of u as realised by MSL 4.1.0 Modelica.Blocks, from 0 before the first input step",
                  "checks chkRef, chkStart (bounds in the Base), report sec 3.4", S)
        mcdc_establish(pkg, c, ["chkRef", "chkStart"])
        effect(C, f"{pre}.tracking", ["y"], "useTS = true")
        c = claim(C, f"{pre}.tracking", "y-equals-tr", "closed-form",
                  "with TS true y equals TR (limited with AntiWindup) from 1 s after TS rises",
                  "check chkTrack (bound in the Base), report sec 3.4", S)
        mcdc_establish(pkg, c, ["chkTrack"])
        effect(C, f"{pre}.output-limits", ["y"], "Ymin = 0 < Ymax = 1")
        c = claim(C, f"{pre}.output-limits", "clamped-and-recovers", "closed-form",
                  "with AntiWindup = true y stays within [Ymin, Ymax] and leaves Ymax within 3 s of the input reversal",
                  "0.1 (checks limits, recovers), report sec 3.4", S, domain="AntiWindup = true")
        mcdc_establish(pkg, c, ["limits", "recovers"])
        c = claim(C, f"{pre}.output-limits", "not-applied-without-antiwindup", "closed-form",
                  "with AntiWindup = false the limits are not applied: y goes above Ymax and below Ymin",
                  "0.1 (checks exceedsMax, exceedsMin), report sec 3.4", S, domain="AntiWindup = false")
        mcdc_establish(pkg, c, ["exceedsMax", "exceedsMin"])
        limitations(C, "continuous only (no Ts)", "Ymin and Ymax act only with AntiWindup = true")
        if cls == "ComplexPoles":
            limitations(C, "xi outside 0 to 1 is refused (assert): no overdamped pair")
    for cls, pre, stmt in (("Relay", "relay", "y = Ymax where u >= Th and Ymin elsewhere (no hysteresis)"),
                           ("RelayHysteresis", "relay-hysteresis",
                            "y = Ymax after u reached ThH, Ymin after u reached ThL, and initState before either")):
        C = f"Controllers.Logic.{cls}"
        pkg = f"Controllers.MCDC.Logic.{cls}"
        for mode, when, dom in (("continuous", lambda p: not p.get("Ts"), "Ts = 0"),
                                ("sampled", lambda p: bool(p.get("Ts")), "Ts = 0.1 s")):
            eid = f"{pre}.switching-{mode}"
            effect(C, eid, ["y"], dom + ("; ThL = -0.3, ThH = 0.3" if cls == "RelayHysteresis" else "; Th = 0.3"))
            c = claim(C, eid, "switching-law", "closed-form",
                      stmt + (", with initState false and true" if cls == "RelayHysteresis" else "")
                      + ", away from the thresholds by more than the input moves in one sample",
                      "check chkRelay (bound in the Base), report sec 3.4", S)
            mcdc_establish(pkg, c, ["chkRelay"], when=when)
        limitations(C, "no hysteresis by default (Relay: none; RelayHysteresis: ThL = ThH = 0): chatters on a noisy or slowly crossing input")


# ================================================================== 3.5 linear-continuous
def linear_continuous():
    S = "3.5"
    C = "LinearSystems.Continuous.TransferFunction"
    pkg = "LinearSystems.MCDC.ContinuousTransferFunction"
    effect(C, "tf-continuous.response", ["y"], "proper and biproper num/den (den {2, 1}, {4, 2}; num {1}, {2}, {3, 1}); unit step input")
    c = claim(C, "tf-continuous.response", "matches-msl-transfer-function", "cross-model",
              "y equals the MSL 4.1.0 Modelica.Blocks.Continuous.TransferFunction with the same coefficients and the "
              "corresponding initialisation, for proper, biproper and scaled-denominator coefficients", None, S)
    mcdc_establish(pkg, c, ["chkY"])
    effect(C, "tf-continuous.initialisation", ["y"], "initOutput, initSteadyState, initSteadyOutput (one at a time) or none")
    c = claim(C, "tf-continuous.initialisation", "start-values", "closed-form",
              "y(0) is 0 without an init flag (states 0; 1.5 biproper), y_start with initOutput, and the steady state "
              "for u = 1 with initSteadyState or initSteadyOutput", None, S)
    mcdc_establish(pkg, c, ["chkStart"])
    limitations(C, "with no init flag set the states start from 0 (tool default): set one of initOutput, initSteadyState, initSteadyOutput")
    C = "LinearSystems.Continuous.TwoPolesTwoZeroes"
    effect(C, "tpz-continuous.response", ["y"], "the parameter set of Tests.LinearSystems.TwoPolesTwoZeroesContinuous")
    c = claim(C, "tpz-continuous.response", "matches-msl-transfer-function", "closed-form",
              "y equals mu(1+sT1)(1+sT2)/(s(1+sT3)) of u, evaluated by an MSL 4.1.0 TransferFunction whose coefficients the "
              "test computes from mu, T1, T2 and T3", None, S)
    establish(c, "Tests.LinearSystems.TwoPolesTwoZeroesContinuous", ["chk_T1"])
    T = "Tests.LinearSystems.ContinuousClosedForms"
    for cls, pre, chk, stmt, dom in (
        ("FirstOrder", "fo-continuous", "chk_fo",
         "y = mu/(1 + s*tau) of u from y(0) = y_start: the free decay and the step response equal their closed forms",
         "mu = 2, tau = 3 s, y_start = 0.5; step of 2 (linear in mu and the step height: stated, not swept)"),
        ("Integrator", "int-continuous", "chk_int",
         "y = y_start + mu times the integral of u: constant, then a ramp of slope mu*h after a step of h",
         "mu = 0.5, y_start = 1; step of 2"),
        ("LeadLag", "leadlag-continuous", "chk_ll",
         "y = mu*T1/T2*u + dy with T2*der(dy) + dy = mu*(1 - T1/T2)*u and dy(0) = y_start (initOutput = false): the free decay and the step response equal their closed forms",
         "mu = 2, T1 = 3 s, T2 = 5 s, initOutput = false, y_start = 0.2; step of 2"),
        ("Delay", "delay-continuous", "chk_del",
         "y(t) = u(t - T), and the input at the start for t < T",
         "T = 1.5 s; 0.2 Hz unit sine"),
        ("SmithDelay", "smithdelay-continuous", "chk_smith",
         "y(t) = u(t) - u(t - T) (the Smith predictor's mismatch term), with u at the start for the delayed term while t < T",
         "T = 1.5 s; 0.2 Hz unit sine")):
        C = f"LinearSystems.Continuous.{cls}"
        effect(C, f"{pre}.response", ["y"], dom)
        c = claim(C, f"{pre}.response", "closed-form", "closed-form", stmt, None, S)
        establish(c, T, [chk])
    c = claim("LinearSystems.Continuous.LeadLag", "leadlag-continuous.response", "init-output", "closed-form",
              "with initOutput = true y(0) = y_start and y relaxes to mu*u with time constant T2; with initOutput = false "
              "y(0) = mu*T1/T2*u + y_start", None, S, domain="constant input; one parameter set (Tests.BugFixes.LeadLagInitOutput)")
    establish(c, "Tests.BugFixes.LeadLagInitOutput", ["chkOut", "chkState"])
    C, T = "LinearSystems.Continuous.ComplexPoles", "Tests.LinearSystems.ComplexPolesContinuous"
    effect(C, "complexpoles-continuous.response", ["y", "dy"],
           "0 <= xi <= 1 (asserted), omegan > 0; checked at xi = 0, 0.25, 0.3, 0.6, 0.8, 1 and omegan = 0.1 to 2 rad/s, "
           "with initial value and slope")
    c = claim(C, "complexpoles-continuous.response", "closed-form", "closed-form",
              "y is mu*omegan^2/(s^2 + 2*xi*omegan*s + omegan^2) of u from y(0) = y_start with slope dy_start: the free response "
              "and the step response equal their closed forms, undamped, underdamped and critically damped", None, S,
              domain="step of 2 at 1 s; xi = 0, 0.3, 0.6, 0.8 (defaults) and 1")
    establish(c, T, ["chk_cpStep", "chk_cpFree", "chk_cpUndamped", "chk_cpDefault", "chk_cpCritical"])
    c = claim(C, "complexpoles-continuous.response", "matches-msl-second-order", "cross-model",
              "y and its slope equal those of the MSL 4.1.0 Modelica.Blocks.Continuous.SecondOrder with w = omegan, D = xi, "
              "k = mu and the same initial value and slope", None, S,
              domain="xi = 0.25, omegan = 1.8 rad/s, mu = 1.7; 0.2 Hz sine with offset")
    establish(c, T, ["chk_msl", "chk_mslSlope"])
    limitations(C, "xi outside 0 to 1 is refused (assert): no overdamped pair")
    limitations("LinearSystems.Continuous.LeadLag", "T1 = T2 is refused (assert)",
                "y_start is the lag state, not the output, unless initOutput = true")
    limitations("LinearSystems.Continuous.Delay", "fixed delay only; the tool interpolates the delay buffer",
                "T = 0 is refused (assert): the delay time must be greater than 0; shown by the regression case "
                "LinearSystems_ContinuousClosedForms_Refuse_Delay_T_Zero, not by this report")
    limitations("LinearSystems.Continuous.SmithDelay", "T = 0 is refused (assert): the delay time must be greater than 0; shown by the "
                "regression case LinearSystems_ContinuousClosedForms_Refuse_SmithDelay_T_Zero, not by this report")


# ================================================================== 3.6 linear-discrete
def linear_discrete():
    S = "3.6"
    C = "LinearSystems.Discrete.TransferFunction"
    pkg = "LinearSystems.MCDC.DiscreteTransferFunction"
    effect(C, "tf-discrete.response", ["y"], "Ts = 0.01 s; BE (default), FE, TU; den {2, 1}, {4, 2}; num {1}, {2}, {3, 1}; unit step")
    c = claim(C, "tf-discrete.response", "within-band-of-continuous", "cross-model",
              "the sampled y stays within 0.02 + 2 % of the MSL 4.1.0 continuous TransferFunction with the same coefficients "
              "away from t = 0 and the input step, for BE, FE and Tustin: an approximation band", None, S)
    mcdc_establish(pkg, c, ["chkY"])
    effect(C, "tf-discrete.initialisation", ["y"], "initOutput, initSteadyState, initSteadyOutput (one at a time) or none; Ts = 0.01 s")
    c = claim(C, "tf-discrete.initialisation", "start-values", "closed-form",
              "the start value is 0 without an init flag (1.5 biproper), y_start with initOutput, and the steady state for u = 1 "
              "with initSteadyState or initSteadyOutput", None, S)
    mcdc_establish(pkg, c, ["chkStart"])
    C = "LinearSystems.Discrete.TwoPolesTwoZeroes"
    effect(C, "tpz-discrete.response", ["y"], "Ts = 0.01 s; BE, FE, TU; mu = 1, T1 = 2, T2 = 0.03, T3 = 0.5; unit step and 0.5 Hz sine (TU)")
    c = claim(C, "tpz-discrete.response", "within-band-of-continuous", "closed-form",
              "the sampled y stays within 0.02 + 2 % of mu(1+sT1)(1+sT2)/(s(1+sT3)) realised by an MSL 4.1.0 TransferFunction, from t = 1 s", None, S)
    establish(c, "Tests.LinearSystems.TwoPolesTwoZeroesDiscrete", ["chk_step_BE", "chk_step_FE", "chk_step_TU", "chk_sine_TU"])
    T = "Tests.LinearSystems.DiscreteDelay"
    effect("LinearSystems.Discrete.Delay", "delay-discrete.one-sample", ["y"], "Ts as in the test; ramp input, continuous or held")
    c = claim("LinearSystems.Discrete.Delay", "delay-discrete.one-sample", "z-inverse", "closed-form",
              "Y(z) = z^-1 U(z): on [k Ts, (k+1) Ts) y is the input sampled at (k-1) Ts, for a continuous input and for one held by a ZeroOrderHold offset by half a period", None, S)
    establish(c, T, ["chk_disc", "chk_cont"])
    effect("LinearSystems.Discrete.MultiStepsDelay", "multidelay-discrete.n-samples", ["y"], "N = 3; continuous ramp input")
    c = claim("LinearSystems.Discrete.MultiStepsDelay", "multidelay-discrete.n-samples", "z-inverse-n", "closed-form",
              "Y(z) = z^-N U(z): on [k Ts, (k+1) Ts) y is the input sampled at (k-N) Ts", None, S)
    establish(c, T, ["chk_multi"])
    limitations("LinearSystems.Discrete.Delay", "Ts = 0 is refused (assert): Ts is the delay time and must be greater than 0; shown by "
                "the regression case LinearSystems_DiscreteDelay_Refuse_Delay_Ts_Zero, not by this report")
    limitations("LinearSystems.Discrete.MultiStepsDelay", "Ts = 0 and N < 1 are refused (assert): the delay time N*Ts must be greater than 0; "
                "Ts = 0 is shown by the regression case LinearSystems_DiscreteDelay_Refuse_MultiStepsDelay_Ts_Zero, not by this report")
    T = "Tests.LinearSystems.DiscreteClosedForms"
    for cls, pre, what in (("FirstOrder", "fo-discrete", "mu/(1 + s*tau)"), ("Integrator", "int-discrete", "mu/s"),
                           ("LeadLag", "leadlag-discrete", "mu*(1 + s*T1)/(1 + s*T2)")):
        C = f"LinearSystems.Discrete.{cls}"
        effect(C, f"{pre}.recurrence", ["y"], "Ts = 0.1 s; BE, FE, TU; one parameter set (Tests.LinearSystems.DiscreteClosedForms); step between two samples")
        c = claim(C, f"{pre}.recurrence", "closed-form-step-response", "closed-form",
                  f"at every sample y follows the generalised-Euler discretisation of {what} (s = (z - 1)/(Ts*(a*z + 1 - a)), "
                  "a = 1 BE, 0 FE, 0.5 TU): the step response equals the closed form of the recurrence", None, S)
        sfx = {"FirstOrder": "fo", "Integrator": "int", "LeadLag": "ll"}[cls]
        establish(c, T, [f"chk_{sfx}_BE", f"chk_{sfx}_FE", f"chk_{sfx}_TU"])
        limitations(C, "sampled only (default Ts = 0.01 s); the input is read at the samples without an anti-alias filter",
                    "Forward Euler can be unstable for Ts comparable to the fastest time constant")
    C = "LinearSystems.Discrete.ComplexPoles"
    effect(C, "complexpoles-discrete.equilibrium", ["y"], "started at equilibrium with zero slope")
    c = claim(C, "complexpoles-discrete.equilibrium", "stays-at-y-start", "closed-form",
              "started at equilibrium with zero initial slope y stays at y_start", None, S)
    establish(c, "Tests.BugFixes.ComplexPolesDiscreteSlope", ["chkRest"])
    effect(C, "complexpoles-discrete.response", ["y"],
           "BE, FE, TU; Ts = 0.1 s, mu = 2, xi = 0.3, omegan = 2 rad/s (omegan*Ts = 0.2) and Ts = 0.4 s, mu = 1.5, xi = 0.7, "
           "omegan = 1.2 rad/s (omegan*Ts = 0.48); from rest; unit step between two samples; complex discrete poles")
    c = claim(C, "complexpoles-discrete.response", "closed-form-step-response", "closed-form",
              "at every sample y follows the generalised-Euler discretisation of mu/(1 + 2*xi*s/omegan + (s/omegan)^2) "
              "(s = (z - 1)/(Ts*(a*z + 1 - a)), a = 1 BE, 0 FE, 0.5 TU): the step response from rest equals the sum of the "
              "residues of H(z)*z^k/(z - 1), written in the test from the definition, not from fCmplx", None, S)
    establish(c, "Tests.LinearSystems.ComplexPolesDiscrete", ["chk1_BE", "chk1_FE", "chk1_TU", "chk2_BE", "chk2_FE", "chk2_TU"])
    limitations(C, "the response is checked with two parameter sets and complex discrete poles; real discrete poles (large omegan*Ts) are not checked",
                "Forward Euler is unstable for omegan*Ts > 2*xi (|p|^2 = 1 - 2*xi*omegan*Ts + (omegan*Ts)^2)",
                "xi outside 0 to 1 is refused (assert)")
    # the recurrence functions, called directly with one set of arguments
    P, T = "LinearSystems.Discrete.Functions", "Tests.FunctionChecks"
    args = "alfa = 1 (BE), 0 (FE), 0.5 (TU); one set of arguments with Ts = 0.1 s"
    for fn, eid, law, flags, dom in (
        ("fIntegrator", "recurrence.integrator", "k/s", ["ok_fIntegrator"], args),
        ("f1Pole", "recurrence.first-order", "k/(1 + s*tau)", ["ok_f1Pole"], args),
        ("f1p1z", "recurrence.lead-lag", "k*(1 + s*T1)/(1 + s*T2)", ["ok_f1p1z"], args),
        ("fDerivator", "recurrence.derivative", "k*s", ["ok_fDerivator_unitGain", "ok_fDerivator_gain"],
         "alfa = 1 (BE), 0.5 (TU); one set of arguments with Ts = 0.1 s, k = 1 and 3; alfa = 0 is refused (assert)")):
        effect(P, eid, ["y"], dom, covers=[fn])
        c = claim(P, eid, "textbook-recurrence", "closed-form",
                  f"one step equals the textbook recurrence of {law}, written without the alfa-form of the library", None, S)
        establish(c, T, flags)
    effect(P, "recurrence.complex-poles", ["y"], "alfa = 1 (BE), 0.5 (TU): one set of arguments; alfa = 0 (FE): steady state only",
           covers=["fCmplx"])
    c = claim(P, "recurrence.complex-poles", "textbook-recurrence", "closed-form",
              "one step equals the textbook recurrence of mu*omegan^2/(s^2 + 2*xi*omegan*s + omegan^2) for BE and Tustin, and "
              "Forward Euler keeps the steady state mu*u", None, S)
    establish(c, T, ["ok_fCmplx"])
    effect(P, "recurrence.two-poles-two-zeroes", ["y"],
           "alfa = 1, 0, 0.5; Ts = 0.01 s; mu = 1, T1 = 2, T2 = 0.03, T3 = 0.5; called through the block LinearSystems.Discrete.TwoPolesTwoZeroes",
           covers=["f2p2z"])
    c = claim(P, "recurrence.two-poles-two-zeroes", "within-band-of-continuous", "closed-form",
              "through its block, the recurrence stays within 0.02 + 2 % of k*(1 + s*T1)*(1 + s*T2)/(s*(1 + s*T3)): an "
              "approximation band, not the recurrence itself; the function is not called directly by a test", None, S)
    establish(c, "Tests.LinearSystems.TwoPolesTwoZeroesDiscrete", ["chk_step_BE", "chk_step_FE", "chk_step_TU", "chk_sine_TU"])
    limitations(P, "fDerivator refuses alfa = 0 (assert): a pure derivative has no Forward Euler recurrence",
                "fCmplx with alfa = 0 is checked at the steady state only", "f2p2z is checked through its block, within a band")


# ================================================================== 3.7 timers-counters
def timers_counters():
    S = "3.7"
    C = "Logical.Counter.Counter"
    effect(C, "counter.count", ["CV", "Q"], "Ts = 0.01 s; Max = 9, PV = 5; inputs switching between samples")
    c = claim(C, "counter.count", "up-down-preset-reset-wrap", "closed-form",
              "CV is preset to PV on the rising edge of S, +1 per rising CU and -1 per rising CD with wrap-around at Max, 0 on R, "
              "unchanged for CU and CD together or without S; Q is true while CV is not 0 and R is false", None, S)
    establish(c, "Tests.Logical.MCDC.Counter", ["chkCV", "chkQ"])
    limitations(C, "sampled only: an input pulse shorter than Ts can be missed")
    timers = {
        "Timer_On": ("timer-on", "pulse timer: Q is true while S is true, for at most PV after the last rising edge of S; R forces false",
                     "Tests.BugFixes.TimerOnEdgeBetweenSamples", ["chkOnQ", "chkOnTr"]),
        "Timer_On_Redge": ("timer-on-redge", "pulse timer on the rising edge: Q is true for PV after a rising edge of S, also if S falls; R ends it",
                           "Tests.BugFixes.TimerOnEdgeBetweenSamples", ["chkOnRQ", "chkOnRTr"]),
        "Timer_OffDelay": ("timer-offdelay", "on-delay (IEC TON) despite the name: Q is true while S is true and PV has passed since its last rising edge; R forces false",
                           "Tests.BugFixes.TimerOffDelayResidualTime", ["chkTr", "chkBounds"]),
        "Timer_OffDelay_Fedge": ("timer-offdelay-fedge", "Q rises PV after a falling edge of S and stays true until R",
                                 "Tests.BugFixes.TimerOffDelayEdgeResidualTime", ["chkFeQ", "chkFeTr"]),
        "Timer_OffDelay_Redge": ("timer-offdelay-redge", "Q rises PV after a rising edge of S and stays true until R",
                                 "Tests.BugFixes.TimerOffDelayEdgeResidualTime", ["chkReQ", "chkReTr"]),
    }
    for cls, (pre, stmt, bt, bchk) in timers.items():
        C = f"Logical.Timers.{cls}"
        effect(C, f"{pre}.output", ["Q", "tr"], "Ts = 0.01 s; PV = 2 s; inputs switching between samples")
        c = claim(C, f"{pre}.output", "q-law", "closed-form", stmt, None, S)
        establish(c, f"Tests.Logical.MCDC.{cls}", ["chkQ"])
        qc = [x for x in bchk if "Q" in x]
        if qc:
            establish(c, bt, qc)
        c = claim(C, f"{pre}.output", "residual-time", "closed-form",
                  "the residual time tr is PV minus the elapsed time while timing, " +
                  ("0 otherwise" if cls.startswith("Timer_On") else "0 once Q is true and PV while idle"),
                  None, S, domain="Ts = 0.01 s; one PV; the scenario of " + bt)
        establish(c, bt, [x for x in bchk if x not in qc])
        limitations(C, "sampled only: S is read every Ts, so a pulse that starts and ends between two samples is not seen",
                    "the names differ from IEC 61131-3 (Timer_On is a pulse timer, Timer_OffDelay an on-delay)")


    T = "Tests.FunctionChecks"
    P = "Logical.Counter.Functions"
    effect(P, "count-function.step", ["NVal", "Q"], "nine input combinations with Max = 9 and preset 5", covers=["count"])
    c = claim(P, "count-function.step", "transition-table", "closed-form",
              "one step gives the value and output of the counter's transition table: reset over preset over counting, +1 and -1 on "
              "the rising edge of CU and CD, wrap-around at 0 and Max, no change for both together, without S and without an edge",
              None, S)
    establish(c, T, ["ok_count"])
    P = "Logical.Timers.Functions"
    comb = "the input combinations of Tests.FunctionChecks (3 to 6 per function)"
    for eid, slug, prov, covers, stmt, flags in (
        ("timer-function.hold", "truth-table", ["Y"], ["hold"],
         "Y is true from S until R, and false without either", ["ok_hold"]),
        ("timer-function.edge", "transition-table", ["st_time", "Run"], ["positiveEdge", "risingEdge", "fallingEdge"],
         "the start time becomes t at the function's edge of S without R and is kept otherwise; Run (risingEdge, fallingEdge) is "
         "true from that edge until R", ["ok_positiveEdge", "ok_risingEdge", "ok_fallingEdge"]),
        ("timer-function.decision", "transition-table", ["Q", "run"], ["tim", "odt", "odts"],
         "tim: Q while S, not R and t - start <= duration; odt: Q while S, not R and t >= start + duration; odts: the same with the "
         "run flag instead of S", ["ok_tim", "ok_odt", "ok_odts"])):
        effect(P, eid, prov, comb, covers=covers)
        c = claim(P, eid, slug, "closed-form", stmt, None, S)
        establish(c, T, flags)
    limitations(P, "not every input combination is called: risingEdge and fallingEdge with 3 each, tim and odt with 3 each")


# ================================================================== 3.8 logic-comparisons
def logic_comparisons():
    S = "3.8"
    P, T = "Logical.LogicalOperations.Functions", "Tests.FunctionChecks"
    for fn, stmt, dom in (("Not", "y is the negation of each input", "3 inputs, both values"),
                          ("And", "y is the AND of all inputs", "2 and 3 inputs, one to two combinations each"),
                          ("Or", "y is the OR of all inputs", "2 and 3 inputs, one to two combinations each"),
                          ("Xor", "y is true for an odd number of true inputs", "2 and 3 inputs, two to three combinations each"),
                          ("SR", "q is set by s, reset by r with priority over s, and keeps its value otherwise",
                           "five of the eight combinations; setDominant = false")):
        eid = f"gate-function.{fn.lower()}"
        effect(P, eid, ["q"] if fn == "SR" else ["y"], dom, covers=[fn])
        c = claim(P, eid, "truth-table", "closed-form", stmt, None, S)
        establish(c, T, [f"ok_{fn}"])
    limitations(P, "SR with setDominant = true is checked through its block FlipFlopSR")
    for cls, pre, what in (("And", "and-gate", "the AND of all inputs"), ("Or", "or-gate", "the OR of all inputs"),
                           ("Xor", "xor-gate", "true for an odd number of true inputs"), ("Not", "not-gate", "the negation of each input")):
        C = f"Logical.LogicalOperations.{cls}"
        for mode, when, dom in (("continuous", lambda p: not p.get("Ts"), "Ts = 0"), ("sampled", lambda p: bool(p.get("Ts")), "Ts = 0.1 s")):
            eid = f"{pre}.{mode}"
            effect(C, eid, ["y"], dom + ("" if cls == "Not" else "; n = 3 and n = 2 inputs"))
            c = claim(C, eid, "truth-table", "closed-form",
                      f"y is {what} for every input combination" + (", away from the input edges" if mode == "sampled" else ""), None, S)
            mcdc_establish(f"Logical.MCDC.{cls}", c, ["chkY"], when=when)
    T = "Tests.Logical.LogicalOperations.NegatedGates"
    for cls, pre, g, what in (("Nand", "nand-gate", "nand", "the negated AND"), ("Nor", "nor-gate", "nor", "the negated OR"),
                              ("Xnor", "xnor-gate", "xnor", "true for an even number of true inputs")):
        C = f"Logical.LogicalOperations.{cls}"
        effect(C, f"{pre}.continuous", ["y"], "Ts = 0; 3 and 2 inputs")
        c = claim(C, f"{pre}.continuous", "truth-table", "closed-form", f"y is {what} of the inputs for every combination", None, S)
        establish(c, T, [f"chk_{g}3c", f"chk_{g}2c"])
        effect(C, f"{pre}.sampled", ["y"], "Ts = 0.1 s; 3 inputs")
        c = claim(C, f"{pre}.sampled", "truth-table", "closed-form", f"y is {what} of the inputs for every combination, at the samples", None, S)
        establish(c, T, [f"chk_{g}3s"])
    C = "Logical.LogicalOperations.FlipFlopSR"
    effect(C, "flipflop-sr.logic", ["y1", "y2"], "Ts = 0.1 s (sampled only); q_start false and true")
    c = claim(C, "flipflop-sr.logic", "reset-dominant", "closed-form",
              "y1 follows the set-reset logic, reset-dominant by default, from q_start until the first edge, and y2 = not y1", None, S)
    mcdc_establish("Logical.MCDC.FlipFlopSR", c, ["chkQ", "complement"])
    establish(c, "Tests.BugFixes.FlipFlopSRDominance", ["chkReset", "chkNot"])
    c = claim(C, "flipflop-sr.logic", "set-dominant", "closed-form",
              "with setDominant = true S = R = true keeps y1 set (IEC SR)", None, S, domain="setDominant = true")
    establish(c, "Tests.BugFixes.FlipFlopSRDominance", ["chkSet"])
    limitations(C, "sampled only: Ts = 0 is refused (assert)", "reset-dominant by default (IEC RS); setDominant = true gives the IEC SR")
    ops = {"Equal": "equal", "NotEqual": "notequal", "Great": "great", "GreatEq": "greateq", "Less": "less", "LessEq": "lesseq"}
    for typ, tpre, T in (("RealType", "real", "Tests.Logical.Comparisons.RealComparisons"),
                         ("IntegerType", "integer", "Tests.Logical.Comparisons.IntegerComparisons")):
        for cls, op in ops.items():
            C = f"Logical.Comparisons.{typ}.{cls}"
            extra = ""
            if typ == "RealType":
                extra = (" within the tolerance eps (inputs differing by eps/10 compare equal)" if cls in ("Equal", "NotEqual")
                         else " exactly (inputs differing by eps/10 are ordered)")
            for mode, sfx, dom in (("continuous", "c", "Ts = 0"), ("sampled", "s", "Ts = 0.1 s")):
                eid = f"{tpre}-{op}.{mode}"
                effect(C, eid, ["y"], dom + ("; eps = 1e-6" if typ == "RealType" else ""))
                c = claim(C, eid, "comparison", "closed-form",
                          f"y is the {cls} comparison of u1 and u2{extra}, for inputs below, equal to and above each other", None, S)
                establish(c, T, [f"chk_{op}_{sfx}"])
            limitations(C, "default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop")
    for cls in ("And", "Or", "Xor", "Not", "Nand", "Nor", "Xnor"):
        limitations(f"Logical.LogicalOperations.{cls}", "default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop")


# ================================================================== 3.9 math-operations
def math_operations():
    S = "3.9"
    for cls, op in (("Add", "u1 + u2"), ("Sub", "u1 - u2"), ("Mult", "u1*u2"), ("Div", "u1/u2"), ("Pow", "u1^u2"),
                    ("Expression", "the user function (here the sum of the inputs, 0 without inputs)")):
        C = f"MathOperations.RealType.{cls}"
        pkg = f"MathOperations.MCDC.RealType.{cls}"
        pre = f"real-{cls.lower()}"
        for mode, when, dom in (("continuous", lambda p: not p.get("Ts") and not p.get("FixedPoint"), "Ts = 0; floating point"),
                                ("sampled", lambda p: bool(p.get("Ts")) and not p.get("FixedPoint"), "Ts = 0.1 s; floating point"),
                                ("fixed-point", lambda p: bool(p.get("FixedPoint")), "FixedPoint = true, Nbit = 16, scaleFactor = 100; Ts = 0 and 0.1 s")):
            eid = f"{pre}.{mode}"
            effect(C, eid, ["y"], dom)
            if mode == "fixed-point":
                c = claim(C, eid, "quantised-and-saturated", "closed-form",
                          f"y is {op} limited to the representable range and within the quantisation, and reaches a limit in the saturating phases",
                          None, S)
                mcdc_establish(pkg, c, ["chkY", "saturates"], when=when, require=["chkY", "saturates"])
            else:
                c = claim(C, eid, "operation", "closed-form", f"y is {op}", None, S)
                mcdc_establish(pkg, c, ["chkY"], when=when)
        limitations(C, "default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop")
    c = claim("MathOperations.RealType.Pow", "real-pow.continuous", "non-positive-exponent", "closed-form",
              "a base away from 0 with a non-positive exponent is computed, continuous and sampled (2^(t - 1), 0.5^(-2) = 4)", None, S,
              domain="base >= eps; Ts = 0 and Ts > 0")
    establish(c, "Tests.BugFixes.PowNonPositiveExponent", ["chk", "chkSampled"])
    limitations("MathOperations.RealType.Pow", "a base below Modelica.Constants.eps with an exponent <= 0 stops the run (assert)")
    T = "Tests.MathOperations.IntegerOperations"
    for cls, op, stmt in (("Add", "add", "a + b"), ("Sub", "sub", "a - b"), ("Mult", "mult", "a*b"),
                          ("Div", "div", "div(a, b), truncated toward zero"), ("Mod", "mod", "mod(a, b) = a - floor(a/b)*b"),
                          ("Pow", "pow", "a^b")):
        C = f"MathOperations.IntegerType.{cls}"
        for mode, sfx, dom in (("continuous", "c", "Ts = 0"), ("sampled", "s", "Ts = 0.1 s")):
            eid = f"int-{op}.{mode}"
            effect(C, eid, ["y"], dom + "; operands of both signs and zero (six segments)")
            c = claim(C, eid, "operation", "closed-form", f"y is {stmt}, with the expected values computed outside Modelica", None, S)
            establish(c, T, [f"chk_{op}_{sfx}"])
        limitations(C, "default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop")
    C = "MathOperations.IntegerType.Expression"
    for mode, when, dom in (("continuous", lambda p: not p.get("Ts"), "Ts = 0"), ("sampled", lambda p: bool(p.get("Ts")), "Ts = 0.1 s")):
        eid = f"int-expression.{mode}"
        effect(C, eid, ["y"], dom)
        c = claim(C, eid, "operation", "closed-form", "y is the user function (here the sum of the squares of the inputs)", None, S)
        mcdc_establish("MathOperations.MCDC.IntegerType.Expression", c, ["chkY"], when=when)


    P, T = "MathOperations.RealType.Functions", "Tests.FunctionChecks"
    effect(P, "smoothstep-function.profile", ["y"],
           "0 <= alfa <= 1 (asserted); any t, negative included; M of either sign and 0; yfin above, below and equal to yin",
           covers=["fSmoothStep"])
    c = claim(P, "smoothstep-function.profile", "closed-form", "closed-form",
              "y is yin before tin, then a parabola, a line of slope M and a parabola to yfin, each junction lasting "
              "alfa*|yfin - yin|/|M|; it is continuous at the four segment boundaries, also for alfa = 0 (pure ramp) and 1 (no "
              "line); it is the constant yin for yfin = yin and for M = 0", None, S,
              domain="alfa = 0, 0.25 and 1")
    establish(c, T, ["ok_fSmoothStep"])
    effect(P, "smoothtooth-function.profile", ["y"], "0 <= alfa <= 1 (asserted by fSmoothStep); td at or after the end of the rise (asserted)",
           covers=["f"])
    c = claim(P, "smoothtooth-function.profile", "closed-form", "closed-form",
              "y is yin before up, the smooth step from yin to yfin at ts after up, and the smooth step back to yin at td after down",
              None, S, domain="alfa = 0.25; and alfa = 0.5 with the fall starting exactly at the end of the rise")
    establish(c, T, ["ok_f"])
    establish(c, "Tests.MathOperations.SmoothToothTiming", ["chk_f"])
    effect(P, "fixed-point-function.conversion", ["y"], "scaleFactor = 100, limits +-1000; both signs", covers=["toFixedPoint"])
    c = claim(P, "fixed-point-function.conversion", "rounded-and-saturated", "closed-form",
              "y is u*scaleFactor rounded to the nearest integer and limited to [MIN, MAX]", None, S)
    establish(c, T, ["ok_toFixedPoint"])
    limitations(P, "alfa outside 0 to 1 stops the simulation (assert in fSmoothStep)",
                "f refuses (assert) a fall that starts before the end of the rise, td < ts + (1 + alfa)*|yfin - yin|/|m|; shown by the "
                "regression case MathOperations_SmoothToothTiming_Refuse_td_f_DuringRise, not by this report; f checks with the "
                "levels it is given at each call",
                "a value exactly halfway between two integers rounds away from zero (toFixedPoint); not checked")


# ================================================================== 3.10 signals
def signals():
    S = "3.10"
    B, X, A = ("Tests.MathOperations.SmoothSignalBlocks", "Tests.MathOperations.SmoothSignalEdgeCases", "Tests.MathOperations.SmoothAlfaLimits")
    refused = "alfa outside 0 to 1 stops the simulation (assert); shown by the regression cases MathOperations_SmoothAlfaLimits_Refuse*, not by this report"
    early = "a start before time 0 is shown by the regression case MathOperations_SmoothSignalNegativeStart, not by this report"
    for cls, pre, what, base, edge, alf in (
        ("SmoothStep", "smoothstep", "rises or falls from yin to yfin from tin", "chk_step",
         ["chk_stepEqual", "chk_stepFlat", "chk_stepFlatRamp"], ["chk_step0", "chk_step1"]),
        ("SmoothStepSignal", "smoothstep-signal", "changes from yin to yfin from delay after the rising edge of ENup", "chk_stepSig",
         ["chk_stepSigEqual", "chk_stepSigFlat"], ["chk_stepSig0", "chk_stepSig1"]),
        ("SmoothTooth", "smoothtooth", "changes from yin to yfin from ts and back from td", "chk_tooth",
         ["chk_toothEqual", "chk_toothEqualFlat"], ["chk_tooth0", "chk_tooth1"]),
        ("SmoothToothSignal", "smoothtooth-signal",
         "changes from u[1] to u[2] from wait_s after the rising edge of ENup and back from wait_d after the rising edge of ENdown", "chk_toothSig",
         ["chk_toothSigEqual", "chk_toothSigFlat"], ["chk_toothSig0", "chk_toothSig1"])):
        C = f"MathOperations.RealType.Signals.{cls}"
        effect(C, f"{pre}.output", ["y"], "0 <= alfa <= 1 (asserted); one parameter set per check; run from t = 0")
        c = claim(C, f"{pre}.output", "passes-inputs-on", "closed-form",
                  f"y {what} with the slope m and the junctions of alfa: the parameters and inputs reach the smooth-step function "
                  "correctly (expected value: a superposition of four parabolas, not the function)", None, S,
                  domain="distinct values of every parameter; alfa = 0, 1 and one value between")
        establish(c, B, [base])
        establish(c, A, alf)
        c = claim(C, f"{pre}.output", "limit-cases", "closed-form",
                  "with equal levels y is that constant, " + ("also with m = 0" if cls == "SmoothTooth" else "and with m = 0 y holds the initial value"),
                  None, S)
        establish(c, X, edge)
        limitations(C, refused, early)
    timing = "Tests.MathOperations.SmoothToothTiming"
    establish("smoothtooth.output/passes-inputs-on", timing, ["chk_tooth"])
    establish("smoothtooth-signal.output/passes-inputs-on", timing, ["chk_toothSig"])
    limitations("MathOperations.RealType.Signals.SmoothTooth",
                "td before the end of the rise, and m = 0 with different levels, are refused (assert); shown by the regression case "
                "MathOperations_SmoothToothTiming_Refuse_tooth_td_DuringRise, not by this report",
                "a negative m is refused (assert): m is the size of the slope; shown by the regression case "
                "MathOperations_SmoothToothTiming_Refuse_tooth_m_Negative, not by this report")
    limitations("MathOperations.RealType.Signals.SmoothToothSignal",
                "ENdown before ENup, a fall that starts before the end of the rise, and a negative wait_s or wait_d are refused (assert); "
                "shown by the regression cases MathOperations_SmoothToothTiming_Refuse*, not by this report")
    limitations("MathOperations.RealType.Signals.SmoothStepSignal", "the parameter tin is not used")
    for cls, new, chk in (("SmoothThooth", "SmoothTooth", "chk_toothOld"), ("SmoothThoothSignal", "SmoothToothSignal", "chk_toothSigOld")):
        C = f"MathOperations.RealType.Signals.{cls}"
        pre = "obsolete-" + new.lower()
        effect(C, f"{pre}.output", ["y"], f"as {new}, which it extends; one parameter set")
        c = claim(C, f"{pre}.output", "same-as-renamed-block", "closed-form",
                  f"the obsolete name gives the output of {new} for the same parameters: the same expected value holds", None, S)
        establish(c, B, [chk])
        limitations(C, f"obsolete: use {new}")
    C = "MathOperations.RealType.Signals.noiseGen"
    effect(C, "noisegen.statistics", ["y"], "amp = 1, Ts = 0.01 s, negligible filter time constant; 20000 samples")
    c = claim(C, "noisegen.statistics", "zero-mean-bounded", "closed-form",
              "the raw sample is uniform in [-amp/2, amp/2): the mean of 20000 samples is 0 within 0.01*amp and every sample is in [-amp/2, amp/2]",
              None, S)
    establish(c, "Tests.BugFixes.NoiseGenZeroMean", ["passed"])
    limitations(C, "pseudo-random, deterministic for a given seed; only the mean and the range are verified, not the spectrum")


FAMILIES = [pid_controllers, digital_pid, autotuning, blocks_relays, linear_continuous, linear_discrete,
            timers_counters, logic_comparisons, math_operations, signals]


# ------------------------------------------------------------------ tolerance from the test source
def _match_paren(t, i):
    depth, j, instr = 0, i, False
    while j < len(t):
        ch = t[j]
        if instr:
            if ch == "\\":
                j += 2
                continue
            if ch == '"':
                instr = False
        elif ch == '"':
            instr = True
        elif ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0:
                return j
        j += 1
    raise ValueError("unbalanced")


def _split_top(s):
    out, depth, cur, instr = [], 0, "", False
    for ch in s:
        if instr:
            cur += ch
            if ch == '"':
                instr = False
            continue
        if ch == '"':
            instr = True
        elif ch in "({[":
            depth += 1
        elif ch in ")}]":
            depth -= 1
        if ch == "," and depth == 0:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    out.append(cur)
    return [o.strip() for o in out if o.strip()]


def test_file(test):
    return TESTS / ("/".join(test.split(".")[1:]) + ".mo")


def check_decl(test, chk):
    """(kind, {modifier: expression}) of check chk in test (or the Base it extends)."""
    f = test_file(test)
    for cand in (f, f.parent / "Base.mo"):
        if not cand.exists():
            continue
        t = cand.read_text(encoding="utf-8")
        m = re.search(r"Utilities\.(\w+)\s+" + re.escape(chk) + r"\b\s*(\()?", t)
        if not m:
            continue
        mods = {}
        if m.group(2):
            a = m.end(2) - 1
            for kv in _split_top(t[a + 1:_match_paren(t, a)]):
                if "=" in kv:
                    k, v = kv.split("=", 1)
                    mods[k.strip()] = re.sub(r"\s+", " ", v.strip())
        return m.group(1), mods
    raise SystemExit(f"{test}: no check {chk}")


_MCDC_PARAMS = {}


def _params(test):
    """Base parameters with the variant's modifiers, for an MC/DC test; {} otherwise."""
    pkg = test.rsplit(".", 1)[0]
    if not (TESTS / "/".join(pkg.split(".")[1:]) / "Base.mo").exists():
        return {}
    if pkg not in _MCDC_PARAMS:
        _MCDC_PARAMS[pkg] = {t: p for t, (p, _) in mcdc(pkg[len("Tests."):]).items()}
    return _MCDC_PARAMS[pkg].get(test, {})


def _value(expr, params):
    """The tolerance expression evaluated with the test's parameters where it depends on them."""
    m = re.fullmatch(r"if (.+?) then (\S+) else (\S+)", expr)
    if m and params:
        try:
            return m.group(2) if eval(_pyexpr(m.group(1)), {}, dict(params)) else m.group(3)
        except Exception:
            pass
    return expr


def tol_text(cid):
    parts, seen = [], {}
    for test, chks in CLAIM_TESTS[cid].items():
        for chk in chks:
            if chk.startswith("ok_"):       # a function check: a Boolean expression of near() and comparisons
                t = test_file(test).read_text(encoding="utf-8")
                m = re.search(r"Boolean " + re.escape(chk) + r"\s*=(.*?);", t, re.S)
                if not m:
                    raise SystemExit(f"{test}: no flag {chk}")
                key = f"{chk} " + ("1e-10*(1 + |expected|)" if "near(" in m.group(1) else "(exact)")
                if "1e-8" in m.group(1):
                    key += ", 1e-8 across a segment boundary"
                seen.setdefault(key, None)
                continue
            if chk == "passed":
                key = "passed of " + test.rsplit(".", 1)[-1]
                seen.setdefault(key, None)
                continue
            kind, mods = check_decl(test, chk)
            if kind in ("CheckReal", "CheckRealWhile"):
                p = _params(test)
                tol = ", ".join(f"{k} {_value(mods[k], p)}" for k in ("absTol", "relTol") if k in mods) or "absTol 1e-6 (default)"
                key = f"{chk} {tol}"
            elif kind in ("Never", "Witness"):
                key = f"{chk} ({kind})"
            else:
                key = f"{chk} (exact)"
            seen.setdefault(key, None)
    parts = list(seen)
    return "; ".join(parts) + f"; report sec {CLAIM_SECTION[cid]}"


def evidence_text(cid):
    tests = list(CLAIM_TESTS[cid])
    named = [t for t in tests if not re.search(r"\.MCDC\.", t) or t.endswith(".Base") or t.count(".") == 3]
    mc = [t for t in tests if t not in named]
    items = list(named)
    if mc:
        items.append(f"{len(mc)} MC/DC variant(s) of " + ", ".join(sorted({t.rsplit('.', 1)[0] for t in mc})))
    return f"report sec {CLAIM_SECTION[cid]}; " + "; ".join(items)


# ------------------------------------------------------------------ writing
def _class_file(qname):
    p = ROOT / "/".join(qname.split("."))
    return p / "package.mo" if p.is_dir() else p.with_suffix(".mo")      # a function package: its package.mo


def _existing(text, field):
    m = re.search(r"__CMP_Evidence\s*\([^)]*?\b" + field + r"\s*=\s*\"([^\"]*)\"", text, re.S)
    return m.group(1) if m else None


def evidence_block(qname, c, text):
    upd = _existing(text, "updated") or UNSET_TIME
    if STAMP_TIME and c.get("passed_all"):
        upd = STAMP_TIME
    h = _existing(text, "semanticHash") or UNSET_HASH
    effs = []
    for e in c["effects"].values():
        if not e["claims"]:
            continue
        cls = []
        for cl in e["claims"].values():
            lines = [f'id = {q(cl["id"])}', f'referent = {q(cl["referent"])}', f'statement = {q(cl["statement"])}',
                     f'tolerance = {q(tol_text(cl["id"]))}']
            if cl.get("domain"):
                lines.append(f'domain = {q(cl["domain"])}')
            lines.append(f'evidence = {q(evidence_text(cl["id"]))}')
            cls.append("            __CMP_Claim(\n              " + ",\n              ".join(lines) + ")")
        effs.append("        __CMP_Effect(\n"
                    f'          id = {q(e["id"])},\n'
                    f'          provides = {strlist(e["provides"], 22)},\n'
                    + (f'          covers = {strlist(e["covers"], 20)},\n' if e.get("covers") else "") +
                    f'          domain = {q(e["domain"])},\n'
                    "          claims = {\n" + ",\n".join(cls) + "\n          })")
    pkg = any(e.get("covers") for e in c["effects"].values())
    b = ("    __CMP_Evidence(\n"
         f'      schema = "{"0.3" if pkg else "0.1"}",\n'
         f"      updated = {q(upd)},\n"
         f"      semanticHash = {q(h)},\n"
         "      effects = {\n" + ",\n".join(effs) + "\n      }")
    if c.get("explained"):
        b += ",\n      explained = {" + ", ".join(
            f"__CMP_Explained(name = {q(n)}, reason = {q(r)})" for n, r in c["explained"].items()) + "}"
    if c["limitations"]:
        b += ",\n      limitations = " + strlist(c["limitations"], 22)
    return b + ")"


def establishes_block(claims):
    return ('    __CMP_Establishes(\n      schema = "0.1",\n      claims = ' + strlist(claims, 16) + ")")


def put(path, block, dry):
    text = path.read_text(encoding="utf-8")
    if core.locate_annotation(text, block.strip().split("(")[0].strip()) is None and class_annotation_span(text) is None:
        name = re.search(r"\bend\s+(\w+)\s*;\s*$", text).group(1)
        i = text.rstrip().rfind("end " + name)
        new = text[:i] + "  annotation (\n" + block + ");\n" + text[i:]
    else:
        new = replace_or_insert(text, block)
    if new != text and not dry:
        path.write_text(new, encoding="utf-8")
    return new != text


def _arg(name):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else None


def apply_results(path, when):
    """Keep only the claims whose checks ran and passed (the report's ics_claim_results.json); a class
    whose every claim passed gets updated = when. Returns the failing claims."""
    res = json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    failing = sorted(c for c in CLAIM_TESTS if not res.get(c, {}).get("ok"))
    for qname, c in CLASSES.items():
        for e in c["effects"].values():
            for cid in [x for x in e["claims"] if x in failing]:
                del e["claims"][cid]
        c["passed_all"] = all(res.get(cid, {}).get("ok") for e in c["effects"].values() for cid in e["claims"])
    for cid in failing:
        del CLAIM_TESTS[cid]
    global STAMP_TIME
    STAMP_TIME = when
    return failing


STAMP_TIME = None


def main():
    dry = "--dry-run" in sys.argv
    for fam in FAMILIES:
        fam()
    failing = []
    if _arg("--results"):
        failing = apply_results(_arg("--results"), _arg("--updated"))
        print(f"{len(failing)} failing claim(s) left out of the records: {failing}")
    empty = [c for c, t in CLAIM_TESTS.items() if not t]
    if empty:
        raise SystemExit(f"claims without an establishing test: {empty}")
    # every class exists and every check resolves (tol_text raises otherwise)
    by_test = {}
    for cid, tests in CLAIM_TESTS.items():
        tol_text(cid)
        for t in tests:
            by_test.setdefault(t, []).append(cid)
    changed = 0
    for qname, c in sorted(CLASSES.items()):
        if not any(e["claims"] for e in c["effects"].values()):
            print(f"  {qname}: no claim left, record not written (remove it by hand if one exists)")
            continue
        f = _class_file(qname)
        if not f.exists():
            raise SystemExit(f"no file for {qname}: {f}")
        changed += put(f, evidence_block(qname, c, f.read_text(encoding="utf-8")), dry)
    for test, cids in sorted(by_test.items()):
        f = test_file(test)
        if not f.exists():
            raise SystemExit(f"no file for {test}: {f}")
        changed += put(f, establishes_block(sorted(cids)), dry)
    out = {"generated_by": "Resources/Traceability/pilot/write_annotations.py",
           "claims": {cid: {"section": CLAIM_SECTION[cid], "tests": CLAIM_TESTS[cid]} for cid in sorted(CLAIM_TESTS)}}
    if not dry:
        (ROOT / "Resources" / "Notebooks" / "ics_claims.json").write_text(json.dumps(out, indent=1) + "\n", encoding="utf-8")
    n_eff = sum(len(c["effects"]) for c in CLASSES.values())
    print(f"{len(CLASSES)} classes, {n_eff} effects, {len(CLAIM_TESTS)} claims, {len(by_test)} establishing tests, "
          f"{changed} file(s) {'would change' if dry else 'changed'}")
    for s in sorted(set(CLAIM_SECTION.values()), key=lambda x: [int(p) for p in x.split(".")]):
        cl = [c for c in CLAIM_SECTION if CLAIM_SECTION[c] == s]
        print(f"  sec {s}: {len(cl)} claims, {len({t for c in cl for t in CLAIM_TESTS[c]})} tests")


if __name__ == "__main__":
    main()
