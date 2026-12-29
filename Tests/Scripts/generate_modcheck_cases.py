#!/usr/bin/env python3
"""Generate the ModCheck regression case lists for IndustrialControlSystems and Tests.

Writes two case lists, one per library, each next to the ReferenceResults/ folder
ModCheck stores that library's baselines in:

    IndustrialControlSystems/Resources/regression_cases.yaml   (Applications examples)
    Tests/Resources/regression_cases.yaml                      (every simulatable test)

ModCheck finds ReferenceResults/ beside --config, so the baselines land in
<Library>/Resources/ReferenceResults/.

Signal selection (parsimonious, scaled to what the model tests):
  * one signal per IndustrialControlSystems component instance in the model, its
    primary output (CS for controllers, Q for timers, CV for the counter, y else),
    controllers first;
  * plus `passed` when the model is self-checking (declares or inherits it);
  * capped at MAX_COMPONENT_SIGNALS component signals; a model with more component
    instances keeps the first ones in declaration order.
An MC/DC variant therefore records dut.<output> + passed (2 signals); a multi-controller
example records one output per controller. Models with no library instance (function
checks) record `passed` only.

Time grid from the model's own experiment() annotation: ncp = (Stop - Start) / Interval
when an Interval is given, else 500 (capped at MAX_NCP); rtol two decades below the
annotation Tolerance (default 1e-6), because ModCheck's checking run loosens it 100x.

Pure text, no Modelica tool. Re-run after adding tests:
    python3 Tests/Scripts/generate_modcheck_cases.py
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]          # repository root
WORKSPACE = "industrialcontrol"
MAX_COMPONENT_SIGNALS = 6
MAX_NCP = 5000
DEFAULT_NCP = 500

# Primary output per library class, by class-path prefix (first match wins).
OUTPUT_BY_PREFIX = [
    ("IndustrialControlSystems.Controllers.Blocks.", "y"),
    ("IndustrialControlSystems.Controllers.Logic.", "y"),
    ("IndustrialControlSystems.Controllers.", "CS"),
    ("IndustrialControlSystems.Logical.Timers.", "Q"),
    # gates are BooleanOutput y[nOutput] (y1, y2 for the 2x2 ones): a glob, since a result
    # filter "x.y" does not match "x.y[1]" and "[1]" in a glob is a character class
    ("IndustrialControlSystems.Logical.LogicalOperations.", "y*"),
    ("IndustrialControlSystems.Logical.Counter.", "CV"),
    ("IndustrialControlSystems.", "y"),
]
SKIP_CLASS_PREFIXES = (
    "IndustrialControlSystems.Icons.",
    "IndustrialControlSystems.LinearSystems.Discrete.Types.",
    "IndustrialControlSystems.Controllers.Interfaces.",
)

# Hand-measured per-case settings, keyed by case name. Each was triaged with the skill's
# procedure: passes bit-identically at --rtol-factor 1, fails under the checking spread,
# and a tighter reference rtol (1e-10) did NOT converge it -- so the comparison is changed,
# not the solver tolerance. Keys: "extra" = YAML lines added to the case, "reason" = comment.
OVERRIDES = {
    "Applications_ProcessControl_LevelControl": {
        "reason": "sampled PI (Ts = 5) in a limit cycle at CSmin: a tiny solver difference shifts the "
                  "0.1-high pulse train by exactly one sample (same pulses, different phase), so CS is "
                  "checked by its signed integral (total valve opening), which the shift leaves unchanged",
        "extra": ["integral_signed_variables: [PI_Level.CS]",
                  "integral_tolerance: 3.0e-3   # band 4.9 on int|CS|dt = 1637; measured 1.01 (~2 pulses)"]},
    "Applications_ControlProblems_ATProcessControl": {
        "reason": "relay-autotuned R_iD settles at CS ~ -1.2e-3 while its range is 3.3: the default "
                  "endpoint band (1e-3 x |endpoint|) is ~1e-6 wide; 5e-2 is 6e-5 absolute",
        "extra": ['variable_tolerances: {"R_iD.CS": 5.0e-2}']},
}

# Steady-state endpoint near zero on a range of ~1: the default band 1e-3 x |endpoint| is
# 1e-7..6e-6 wide, below the checking run's solver noise (errors measured at 100x:
# 1.3e-6..2.8e-5, all exactly 0 at --rtol-factor 1). 5e-2 x |endpoint| is <= 3e-4 absolute.
for _case, _var, _end in [
    ("Controllers_MCDC_Blocks_ComplexPoles_TrackingAntiWindup", "dut.y", "6.1e-3"),
    ("Controllers_MCDC_Blocks_LeadLAG_AntiWindup", "dut.y", "1.4e-4"),
    ("Controllers_MCDC_Blocks_LeadLAG_TrackingAntiWindup", "dut.y", "1.4e-4"),
    ("Controllers_TestI_bias", "processNoCtrl.y", "-1.7e-3"),
]:
    OVERRIDES[_case] = {
        "reason": f"{_var} settles at {_end} on a range of ~1: endpoint band widened for this variable",
        "extra": [f'variable_tolerances: {{"{_var}": 5.0e-2}}']}

# Relay autotuners: the relay switching instants move with the solver tolerance, so dut.CS
# misses the funnel at the 100x spread (excess 1.5e-4..1.3e-3) but passes at 10x. The
# reference is taken at 1e-9 so that the checking run lands on 1e-7.
for _case in [
    "Controllers_MCDC_AutoTuning_ATPIrelayNCdigital_AntiWindup",
    "Controllers_MCDC_AutoTuning_ATPIrelayNCdigital_Base",
    "Controllers_MCDC_AutoTuning_ATPIrelayNCdigital_Bias",
    "Controllers_MCDC_AutoTuning_ATPIrelayNCdigital_Tracking",
    "Controllers_MCDC_AutoTuning_ATPIrelayNCdigital_TrackingAntiWindup",
    "Controllers_MCDC_AutoTuning_ATPIrelayNCdigital_TrackingBias",
    "Controllers_MCDC_AutoTuning_ATPIrelayNCmixedMode_AntiWindup",
    "Controllers_MCDC_AutoTuning_ATPIrelayNCmixedMode_TrackingAntiWindup",
]:
    OVERRIDES[_case] = {"rtol": 1e-9, "reason":
        "relay switching instants move with rtol; reference at 1e-9 so the 100x check runs at 1e-7"}

# Cases that must be refused: the model runs with one parameter outside its valid range, and the
# case passes when the simulation stops with a message matching the regex (ModCheck's
# `expect_failure`, in ModCheck since commit a9c60c2). No reference is stored for them.
# (case name suffix, modifiers, regex), keyed by model.
EXPECTED_FAILURES = {
    "Tests.MathOperations.SmoothAlfaLimits": [
        (f"Refuse_{param.split('.')[0]}_{label}", {param: value},
         rf"{cls}: alfa = {value}0* is outside its valid range 0 to 1".replace(".", r"\."))
        for value, label in [(1.2, "Above1"), (-0.1, "Below0")]
        for param, cls in [("alfa_fSmoothStep", "Functions.fSmoothStep"), ("alfa_f", "Functions.fSmoothStep"),
                           ("step0.alfa", "SmoothStep"), ("stepSig0.alfa", "SmoothStepSignal"),
                           ("tooth0.alfa", "SmoothTooth"), ("toothSig0.alfa", "SmoothToothSignal")]
    ],
    # the fall of a smooth tooth must start after the end of its rise (the rise here ends at 4 s); waits not negative
    "Tests.MathOperations.SmoothToothTiming": [
        ("Refuse_tDown_DuringRise", {"tDown": 3},
         r"(SmoothToothSignal|f): the fall starts at td = 3(\.0*)? s, before the end of the rise"),
        ("Refuse_tDown_BeforeENup", {"tDown": 0.5},
         r"SmoothToothSignal: the fall starts at td = 0\.50* s, before the end of the rise \(ENdown came before ENup\)"),
        ("Refuse_td_f_DuringRise", {"td_f": 3},
         r"\bf: the fall starts at td = 3(\.0*)? s, before the end of the rise"),
        ("Refuse_tooth_td_DuringRise", {"tooth.td": 3.5},
         r"SmoothTooth: the fall starts at td = 3\.50* s, before the end of the rise"),
        ("Refuse_tooth_m_Negative", {"tooth.m": -0.1},
         r"SmoothTooth: m = -0\.10* is the size of the slope of the ramps and must be >= 0"),
        ("Refuse_wait_s_Negative", {"toothSig.wait_s": -0.5},
         r"SmoothToothSignal: wait_s = -0\.50* s and wait_d = 0(\.0*)? s must not be negative"),
        ("Refuse_wait_d_Negative", {"toothSig.wait_d": -0.5},
         r"SmoothToothSignal: wait_s = 0(\.0*)? s and wait_d = -0\.50* s must not be negative"),
    ],
    # a delay time must be greater than 0
    "Tests.LinearSystems.ContinuousClosedForms": [
        ("Refuse_Delay_T_Zero", {"del.T": 0}, r"\bDelay: the delay time T = 0(\.0*)? s must be greater than 0"),
        ("Refuse_SmithDelay_T_Zero", {"smith.T": 0}, r"SmithDelay: the delay time T = 0(\.0*)? s must be greater than 0"),
    ],
    "Tests.LinearSystems.DiscreteDelay": [
        ("Refuse_Delay_Ts_Zero", {"delay_disc.Ts": 0},
         r"Discrete\.Delay: the sampling time Ts = 0(\.0*)? s, which is the delay time, must be greater than 0"),
        ("Refuse_MultiStepsDelay_Ts_Zero", {"delay_multi.Ts": 0},
         # since 2.0.6 the base class has a check too, and the tools report that one first
         r"(MultiStepsDelay|LinearSystems\.Discrete): the sampling time Ts = 0(\.0*)? s must be greater than 0"),
    ],
}

# The controllers' parameters: the sampling time of a digital controller, the order of the output limits, and the time
# constants. A negative time constant is used because the model then runs to its end without the assertion.
# Any value: a tool that refuses while it translates (OpenModelica) quotes the expression, not the number, and the
# counter-test looks for the assert with a value of its own.
_VAL = r".{1,40}?"
EXPECTED_FAILURES.update({
    "Tests.Controllers.MCDC.Digital.PID_2dof.Base": [
        ("Refuse_Ts_Zero", {"dut.Ts": 0},
         rf"Controllers\.Digital: the sampling time Ts = {_VAL} s must be greater than 0"),
    ],
    "Tests.Controllers.MCDC.Digital.PID_2dof.AntiWindup": [
        ("Refuse_Limits_Swapped", {"CSmin": 2},
         rf"Controllers\.Digital: CSmin = {_VAL} must not be greater than CSmax = {_VAL}"),
    ],
    # the time division output switches between the limits, so their order matters without AntiWindup too
    "Tests.Controllers.MCDC.Digital.PID_2dof_TDO.Base": [
        ("Refuse_Limits_Swapped", {"CSmin": 2},
         rf"PID_2dof_TDO: CSmin = {_VAL} must not be greater than CSmax = {_VAL}"),
    ],
    "Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased.Base": [
        ("Refuse_Limits_Swapped", {"CSmin": 2},
         rf"PID_2dof_TDO_FullyEventBased: CSmin = {_VAL} must not be greater than CSmax = {_VAL}"),
    ],
    "Tests.Controllers.MCDC.P.AntiWindup": [
        ("Refuse_Limits_Swapped", {"CSmin": 2},
         rf"Controllers: CSmin = {_VAL} must not be greater than CSmax = {_VAL}"),
    ],
    "Tests.Controllers.MCDC.Blocks.P.AntiWindup": [
        ("Refuse_Limits_Swapped", {"Ymin": 2},
         rf"Controllers\.Blocks: Ymin = {_VAL} must not be greater than Ymax = {_VAL}"),
    ],
    "Tests.Controllers.MCDC.PI.Base": [
        ("Refuse_Ti_Negative", {"dut.Ti": -5},
         rf"Controllers\.PI: the integral time Ti = {_VAL} s must be greater than 0"),
    ],
    # the scheduled Ti is checked, not the parameter Ti, which stays at 5 s here
    "Tests.Controllers.MCDC.PI.GainScheduling": [
        ("Refuse_Ti_GS_Negative", {"TiGS": -2.5},
         rf"Controllers\.PI: the integral time Ti = {_VAL} s must be greater than 0"),
    ],
    "Tests.Controllers.MCDC.PD.Base": [
        ("Refuse_Td_Negative", {"dut.Td": -1},
         rf"Controllers\.PD: the derivative time Td = {_VAL} s must not be negative"),
    ],
    "Tests.Controllers.MCDC.D.Base": [
        ("Refuse_Td_Negative", {"dut.Td": -1},
         rf"Controllers\.D: the derivative time Td = {_VAL} s must not be negative"),
    ],
})

# Time constants, filter ratios, natural frequencies, thresholds, scale factors and sampling times (2.0.6). One case per
# assert, on the class that declares it; a class that inherits an assert has no case of its own. A negative value is
# used where the model then runs to its end without the assertion, 0 where the value is a sampling time, a step count
# or a scale factor.
def _positive(label, unit=" s"):
    return rf"{label} = {_VAL}{unit} must be greater than 0"


for _cls in ("PID_2dof", "PID_2dof_TDO", "PID_2dof_TDO_FullyEventBased"):
    EXPECTED_FAILURES[f"Tests.Controllers.MCDC.Digital.{_cls}.Base"] += [
        ("Refuse_Ti_Negative", {"dut.Ti": -5}, rf"\b{_cls}: " + _positive("the integral time Ti")),
        ("Refuse_Td_Negative", {"Td": -1}, rf"\b{_cls}: the derivative time Td = {_VAL} s must not be negative"),
        ("Refuse_N_Negative", {"dut.N": -5}, rf"\b{_cls}: " + _positive("the derivative filter ratio N", "")),
    ]
EXPECTED_FAILURES["Tests.Controllers.MCDC.Digital.PID_2dof_TDO.Base"] += [
    ("Refuse_TDsteps_Zero", {"dut.TDsteps": 0},
     rf"PID_2dof_TDO: the number of steps TDsteps = {_VAL} must be at least 1"),
]
for _cls in ("PID", "PD", "D"):
    EXPECTED_FAILURES.setdefault(f"Tests.Controllers.MCDC.{_cls}.Base", []).append(
        ("Refuse_N_Negative", {"dut.N": -10}, rf"Controllers\.{_cls}: " + _positive("the derivative filter ratio N", "")))
EXPECTED_FAILURES.update({
    "Tests.Controllers.MCDC.I.Base": [
        ("Refuse_T_Negative", {"dut.T": -1}, r"Controllers\.I: " + _positive("the integral time T")),
    ],
    # the scheduled T is checked, not the parameter T, which stays at 5 s here
    "Tests.Controllers.MCDC.I.GainScheduling": [
        ("Refuse_T_GS_Negative", {"TGS": -2.5}, r"Controllers\.I: " + _positive("the integral time T")),
    ],
    # eps is the time constant of the tracking mode, declared in the two base classes
    "Tests.Controllers.MCDC.PI.Tracking": [
        ("Refuse_eps_Negative", {"dut.eps": -0.1}, r"Controllers: " + _positive("the tracking time constant eps")),
    ],
    "Tests.Controllers.MCDC.Blocks.FO.Tracking": [
        ("Refuse_eps_Negative", {"dut.eps": -0.1}, r"Controllers\.Blocks: " + _positive("the tracking time constant eps")),
    ],
    "Tests.Controllers.MCDC.Blocks.FO.Base": [
        ("Refuse_T_Negative", {"dut.T": -2}, r"Controllers\.Blocks\.FO: " + _positive("the time constant T")),
    ],
    "Tests.Controllers.MCDC.Blocks.I.Base": [
        ("Refuse_T_Negative", {"dut.T": -5}, r"Controllers\.Blocks\.I: " + _positive("the integral time T")),
    ],
    "Tests.Controllers.MCDC.Blocks.LeadLAG.Base": [
        ("Refuse_Tp_Negative", {"dut.Tp": -1}, r"Controllers\.Blocks\.LeadLAG: " + _positive("the pole time constant Tp")),
    ],
    # one assert for both limits of xi, but two ways to break it: a case each
    "Tests.Controllers.MCDC.Blocks.ComplexPoles.Base": [
        ("Refuse_omega_Negative", {"dut.omega": -1},
         r"Controllers\.Blocks\.ComplexPoles: " + _positive("the natural frequency omega", " rad/s")),
        ("Refuse_xi_Negative", {"dut.xi": -0.5},
         rf"Controllers\.Blocks\.ComplexPoles: the damping ratio xi = {_VAL} must be between 0 and 1"),
        ("Refuse_xi_Above1", {"dut.xi": 2},
         rf"Controllers\.Blocks\.ComplexPoles: the damping ratio xi = {_VAL} must be between 0 and 1"),
    ],
    "Tests.LinearSystems.ComplexPolesContinuous": [
        ("Refuse_omegan_Negative", {"cpStep.omegan": -2},
         r"Continuous\.ComplexPoles: " + _positive("the natural frequency omegan", " rad/s")),
    ],
    "Tests.LinearSystems.ComplexPolesDiscrete": [
        ("Refuse_omegan_Negative", {"cp1_BE.omegan": -2},
         r"Discrete\.ComplexPoles: " + _positive("the natural frequency omegan", " rad/s")),
    ],
    "Tests.LinearSystems.TwoPolesTwoZeroesContinuous": [
        ("Refuse_T3_Negative", {"tptz_T1.T3": -10},
         r"Continuous\.TwoPolesTwoZeroes: " + _positive("the pole time constant T3")),
    ],
    "Tests.LinearSystems.TwoPolesTwoZeroesDiscrete": [
        ("Refuse_T3_Negative", {"step_BE.T3": -0.5},
         r"Discrete\.TwoPolesTwoZeroes: " + _positive("the pole time constant T3")),
    ],
    "Tests.LinearSystems.DiscreteClosedForms": [
        ("Refuse_FirstOrder_tau_Negative", {"fo_BE.tau": -0.5},
         r"Discrete\.FirstOrder: " + _positive("the time constant tau")),
        ("Refuse_LeadLag_T2_Negative", {"ll_BE.T2": -0.5},
         r"Discrete\.LeadLag: " + _positive("the pole time constant T2")),
        ("Refuse_Ts_Zero", {"fo_BE.Ts": 0}, r"LinearSystems\.Discrete: " + _positive("the sampling time Ts")),
    ],
    "Tests.Logical.MCDC.Timer_On": [
        ("Refuse_Ts_Zero", {"dut.Ts": 0}, r"Logical\.Timers: " + _positive("the sampling time Ts")),
    ],
    "Tests.Logical.MCDC.Counter": [
        ("Refuse_Ts_Zero", {"dut.Ts": 0}, r"Logical\.Counter: " + _positive("the sampling time Ts")),
    ],
    "Tests.Logical.MCDC.FlipFlopSR.Base": [
        ("Refuse_Ts_Zero", {"dut.Ts": 0}, r"Logical\.LogicalOperations: " + _positive("the sampling time Ts")),
    ],
    "Tests.BugFixes.NoiseGenZeroMean": [
        ("Refuse_Ts_Zero", {"noise.Ts": 0}, r"Signals\.noiseGen: " + _positive("the sampling time Ts")),
    ],
    "Tests.MathOperations.MCDC.RealType.Add.FixedPoint": [
        ("Refuse_scaleFactor_Zero", {"dut.scaleFactor": 0},
         r"MathOperations\.RealType: " + _positive("the scale factor scaleFactor", "")),
    ],
    "Tests.MathOperations.MCDC.RealType.Expression.FixedPoint": [
        ("Refuse_scaleFactor_Zero", {"dut.scaleFactor": 0},
         # OpenModelica reports the min attribute, then divides by zero before it reaches the assertion
         r"MathOperations\.RealType\.Expression: " + _positive("the scale factor scaleFactor", "")
         + r"|violating min constraint: \S+ <= dut\.scaleFactor, has value: 0"),
    ],
    # equal thresholds are legal (a relay without hysteresis), swapped ones are not
    "Tests.Controllers.MCDC.Logic.RelayHysteresis.Base": [
        ("Refuse_Thresholds_Swapped", {"ThL": 0.5},
         rf"RelayHysteresis: the low threshold ThL = {_VAL} must not be greater than the high threshold ThH = {_VAL}"),
    ],
})
EXPECTED_FAILURES["Tests.LinearSystems.ContinuousClosedForms"] += [
    ("Refuse_FirstOrder_tau_Negative", {"fo.tau": -3}, r"Continuous\.FirstOrder: " + _positive("the time constant tau")),
    ("Refuse_LeadLag_T2_Negative", {"ll.T2": -5}, r"Continuous\.LeadLag: " + _positive("the pole time constant T2")),
]

LIBRARY_SUBPACKAGES = {"Controllers", "LinearSystems", "Logical", "MathOperations"}

EXPERIMENT_RE = re.compile(r"experiment\s*\(([^()]*)\)", re.S)
CLASS_RE = re.compile(r"^\s*(?:partial\s+)?(?:model|block)\s+(\w+)", re.M)
WITHIN_RE = re.compile(r"^\s*within\s+([\w.]+)\s*;", re.M)
EXTENDS_RE = re.compile(r"^\s*extends\s+([\w.]+)", re.M)
IMPORT_RE = re.compile(r"^\s*import\s+(\w+)\s*=\s*([\w.]+)\s*;", re.M)
# component declaration: <Type> <name> [ ( | "comment" | ; | annotation ]
DECL_RE = re.compile(r"^\s*(?:(?:inner|outer|final|replaceable)\s+)*([A-Za-z_][\w.]*)\s+([A-Za-z_]\w*)\s*(?:\[[^\]]*\])?\s*[(\";]|"
                     r"^\s*(?:(?:inner|outer|final|replaceable)\s+)*([A-Za-z_][\w.]*)\s+([A-Za-z_]\w*)\s*$", re.M)
PASSED_RE = re.compile(r"^\s*Boolean\s+passed\b", re.M)


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return re.sub(r"//[^\n]*", "", text)


def strip_strings(text):
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', text, flags=re.S)


def parse_file(path):
    raw = path.read_text(encoding="utf-8", errors="replace")
    code = strip_strings(strip_comments(raw))
    within = WITHIN_RE.search(code)
    cls = CLASS_RE.search(code)
    if not cls:
        return None
    pkg = within.group(1) if within else ""
    exp = EXPERIMENT_RE.search(strip_comments(raw))
    exp_args = {}
    if exp:
        for k, v in re.findall(r"(\w+)\s*=\s*([-+0-9.eE]+)", exp.group(1)):
            exp_args[k] = float(v)
    imports = dict(IMPORT_RE.findall(code))
    # body before 'equation'/'algorithm'/'annotation(' of the class: declarations
    body = re.split(r"^\s*(?:equation|algorithm|initial\s+equation)\b", code, maxsplit=1, flags=re.M)[0]
    comps = []
    for m in DECL_RE.finditer(body):
        typ, name = (m.group(1), m.group(2)) if m.group(1) else (m.group(3), m.group(4))
        head = typ.split(".")[0]
        if head in imports:
            typ = imports[head] + typ[len(head):]
        elif head in LIBRARY_SUBPACKAGES and pkg.split(".")[0] == "IndustrialControlSystems":
            typ = "IndustrialControlSystems." + typ     # relative name inside the library
        comps.append((typ, name))
    return {
        "class": f"{pkg}.{cls.group(1)}" if pkg else cls.group(1),
        "pkg": pkg,
        "partial": bool(re.search(r"^\s*partial\s+(model|block)", code, re.M)),
        "is_block": bool(re.search(r"^\s*(partial\s+)?block\s", code, re.M)),
        "experiment": exp_args if exp else None,
        "extends": EXTENDS_RE.findall(body),
        "components": comps,
        "passed": bool(PASSED_RE.search(code)),
    }


def output_for(typ):
    if not typ.startswith("IndustrialControlSystems.") or typ.startswith(SKIP_CLASS_PREFIXES):
        return None
    if ".Functions." in typ or ".Types." in typ:
        return None
    for prefix, out in OUTPUT_BY_PREFIX:
        if typ.startswith(prefix):
            return out
    return None


def resolve(info, index, seen=None):
    """Components and `passed` including those inherited from local (non-MSL) bases."""
    seen = seen or set()
    comps, passed = list(info["components"]), info["passed"]
    for base in info["extends"]:
        if base.startswith("Modelica."):
            continue
        cands = [base] if "." in base and base in index else []
        if not cands:   # relative name: look upward from the package
            parts = info["pkg"].split(".")
            for i in range(len(parts), 0, -1):
                c = ".".join(parts[:i] + [base])
                if c in index:
                    cands = [c]
                    break
        for c in cands:
            if c in seen:
                continue
            seen.add(c)
            bc, bp = resolve(index[c], index, seen)
            comps = bc + comps
            passed = passed or bp
    return comps, passed


def ncp_of(exp):
    start, stop = exp.get("StartTime", 0.0), exp.get("StopTime", 1.0)
    if "Interval" in exp and exp["Interval"] > 0:
        n = int(round((stop - start) / exp["Interval"]))
    elif "NumberOfIntervals" in exp:
        n = int(exp["NumberOfIntervals"])
    else:
        n = DEFAULT_NCP
    return max(2, min(n, MAX_NCP))


def fmt(x):
    s = repr(float(x))
    return s if ("e" in s or "." in s) else s + ".0"


def case_name(cls, lib):
    return cls[len(lib) + 1:].replace(".", "_") if cls.startswith(lib + ".") else cls.replace(".", "_")


def build(lib, scan_dirs, header):
    index = {}
    for d in scan_dirs:
        for f in sorted(d.rglob("*.mo")):
            if f.name == "package.mo":
                continue
            info = parse_file(f)
            if info:
                index[info["class"]] = info
    cases = []
    for cls, info in sorted(index.items()):
        if info["experiment"] is None or info["partial"] or info["is_block"]:
            continue
        comps, passed = resolve(info, index)
        sig, seen = [], set()
        for typ, name in comps:
            out = output_for(typ)
            if out and name not in seen:
                seen.add(name)
                sig.append(f"{name}.{out}")
        # controllers first: in a closed loop they are what is under test, the
        # library's linear systems there mostly play the process
        sig.sort(key=lambda v: 0 if v.endswith(".CS") else 1)
        n_comp = len(sig)
        sig = sig[:MAX_COMPONENT_SIGNALS]
        variables = ["time"] + sig + (["passed"] if passed else [])
        exp = info["experiment"]
        tol = exp.get("Tolerance", 1e-6)
        cases.append({
            "name": case_name(cls, lib), "model": cls,
            "start": exp.get("StartTime", 0.0), "stop": exp.get("StopTime", 1.0),
            "ncp": ncp_of(exp), "rtol": tol / 100.0, "variables": variables,
            "n_comp": n_comp, "passed": passed, "reason": None,
        })
        ov = OVERRIDES.get(cases[-1]["name"])
        if ov:
            cases[-1]["rtol"] = ov.get("rtol", cases[-1]["rtol"])
            cases[-1]["reason"] = ov["reason"]
            cases[-1]["extra"] = ov.get("extra", [])
        for suffix, modifiers, regex in EXPECTED_FAILURES.get(cls, []):
            cases.append({**cases[-1], "name": f"{case_name(cls, lib)}_{suffix}", "variables": ["time"],
                          "modifiers": modifiers, "extra": [f"expect_failure: '{regex}'"],
                          "note": "must be refused with this message; no reference"})
    lines = [header.rstrip(), f"library: {lib}", f"workspace: {WORKSPACE}",
             "custom_function: dynamic", "tolerance: 1.0e-3", "timeout_seconds: 600", "", "cases:"]
    for c in cases:
        note = c.get("note") or f"{c['n_comp']} library component(s)"
        if c["n_comp"] > MAX_COMPONENT_SIGNALS and "note" not in c:
            note += f", first {MAX_COMPONENT_SIGNALS} recorded"
        if c["passed"] and "note" not in c:
            note += "; self-checking (passed)"
        lines += [
            f"  - name: {c['name']}",
            f"    # {note}",
            *([f"    # hand-set: {c['reason']}"] if c["reason"] else []),
            "    enabled: true",
            f"    model: {c['model']}",
            f"    start_time: {fmt(c['start'])}",
            f"    final_time: {fmt(c['stop'])}",
            f"    ncp: {c['ncp']}",
            f"    rtol: {c['rtol']:.1e}".replace("e-0", "e-"),
            "    modifiers: {" + ", ".join(f"{k}: {v}" for k, v in c.get("modifiers", {}).items()) + "}",
            "    variables: [" + ", ".join(c["variables"]) + "]",
            *[f"    {e}" for e in c.get("extra", [])],
            "",
        ]
    return "\n".join(lines), cases


HEADER = """# ModCheck regression cases for {lib}.
# Generated by Tests/Scripts/generate_modcheck_cases.py -- edit the script, not this file,
# unless a case needs a hand-tuned override (then note it in the case comment).
# References: ReferenceResults/ beside this file (ModCheck's --ref-dir default).
#   store:  run_regression.sh --config <this file> --store
#   check:  run_regression.sh --config <this file>
# rtol is the model's experiment Tolerance / 100 (the checking run loosens it 100x)."""


def main():
    out = {}
    for lib, dirs, target in [
        ("IndustrialControlSystems", [ROOT / "IndustrialControlSystems" / "Applications"],
         ROOT / "IndustrialControlSystems" / "Resources" / "regression_cases.yaml"),
        ("Tests", [ROOT / "Tests"], ROOT / "Tests" / "Resources" / "regression_cases.yaml"),
    ]:
        text, cases = build(lib, dirs, HEADER.format(lib=lib))
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding="utf-8")
        nsig = sum(len(c["variables"]) - 1 for c in cases)
        print(f"{lib}: {len(cases)} cases, {nsig} signals -> {target.relative_to(ROOT)}")
        out[lib] = cases
    empty = [c["model"] for cs in out.values() for c in cs if len(c["variables"]) == 1 and "note" not in c]
    if empty:
        print("WARNING: no signal found for:", *empty, sep="\n  ")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
