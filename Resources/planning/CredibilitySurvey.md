# IndustrialControlSystems: credibility survey

Status: survey for the Credible Modeling Process (CMP) pilot, written 2026-12-18 by workstream I of
`credible-process-tools/docs/planning/LibraryOnboardingPlan.md` (read only: no `.mo` file was changed).
It is the input to workstream P (`csp modelica init`, `families --propose`, the `__CMP_*` annotations and
the report parts). Nothing here is a claim or a verdict. Levels are guesses, and the human CMP steps stay open.

## 0. What was read

| Item | Value |
|---|---|
| Worktree | `~/GitHub/wt/ICS-credibility`, branch `credibility-pilot`, from origin/master `43b7f6b` |
| Library | `IndustrialControlSystems` **2.0.4** (`version` in `IndustrialControlSystems/package.mo`; "unreleased" in the release notes) |
| Test library | `Tests` 2.0.4, `uses(IndustrialControlSystems(version="2.0.4"), Modelica(version="4.1.0"))` |
| MSL | The library declares `Modelica 4.1.0`. The MSL checkout read for the cross-model referents (`~/GitHub/ModelicaStandardLibrary`, `7ac7a113d`) is **4.2.0 dev**, not 4.1.0. The class names cited in section 5 (`Continuous.PID`, `LimPID`, `FirstOrder`, `SecondOrder`, `TransferFunction`, `Discrete.TransferFunction`, `UnitDelay`, `Logical.Hysteresis`, `RSFlipFlop`, `MathBoolean.OnDelay`, `Nonlinear.FixedDelay`) exist there. Workstream P must re-read each one in MSL 4.1.0 on Impact before it writes a test (rule of `sim:modelica-library-grounding`). |
| Skills applied | `sim:industrial-control-systems` (grounded on 2.0.4), `sim:modelica-library-grounding` |
| Pattern followed | RotorDynamics `Resources/Traceability/families.yaml`, `step-map.yaml`, `Resources/planning/ValidationPlan.md` (worktree `RotorDynamics-report-kit`) |

### Ownership

ICS is **not** owned by Model Based Innovation. `LICENSE.md` (BSD 3-Clause) names Marco Bonvini and Alberto Leva
(Politecnico di Milano), 2010-2026, and Hubertus Tummescheit (Model Based Innovation LLC) as a contributor since 2025.
Every class carries "Copyright © 2010-2026, Marco Bonvini and Alberto Leva (Politecnico di Milano)" in its `Documentation` annotation.
Consequences for P:

- Do not add MBI copyright notices to ICS `.mo` classes. The `__CMP_*` annotations are additions, not ownership claims.
- New Markdown files end with a License section that points to `LICENSE.md`, as `README.md` does (this file does).
- The files in `IndustrialControlSystems/Resources/Testing/` are the exception that already exists: they are copies from
  ModCheck and carry "Copyright © 2026 Model Based Innovation LLC" with SPDX BSD-3-Clause. New tool files that P copies
  from `credible-process-tools` (for example `gate.sh`, `setup-tooling.sh`) are in the same position: keep the
  tools' own notice on them, and state in the PR that they are tool files, not library classes.
- `Tests/Scripts/*.py` carry no header. Do not add one in this pilot.

## 1. Packages and classes

Parsed from the sources (every `.mo` file, nested classes included, strings and comments stripped).

| | IndustrialControlSystems | Tests |
|---|---|---|
| `.mo` files | 189 | 384 |
| classes | 196 | 389 |
| packages | 51 | — |
| models/blocks | 116 | 316 non-partial models |
| functions | 28 | — |
| types | 1 (`LinearSystems.Discrete.Types.discrMethod`) | — |
| connectors | **0**: every port is an MSL `Modelica.Blocks.Interfaces` connector | — |

Non-package classes of the library (145) by top-level package:

| Package | Classes | Of which partial/interface | Notes |
|---|---|---|---|
| `Controllers` | 22 | 4 | P, I, D, PI, PD, PID; `Blocks` (5); `Logic` (2); `Digital` (3 + 1 interface); `AutoTuning` (2); `Interfaces` (3) |
| `LinearSystems` | 25 | 2 | `Continuous` (8), `Discrete` (8), `Discrete.Functions` (6), `Discrete.Types` (1), `Interfaces` (2) |
| `Logical` | 46 | 7 | `Timers` (5 + 7 functions + 2 interfaces), `Counter` (1 + 1 function + 1 interface), `LogicalOperations` (8 + 5 functions + 2 interfaces), `Comparisons` (12 + 2 interfaces) |
| `MathOperations` | 33 | 7 | `RealType` (6 blocks + 2 nested functions, 5 functions of which 2 partial, 7 signals, 2 interfaces), `IntegerType` (7 blocks + 1 nested function, 1 partial function, 2 interfaces) |
| `Applications` | 17 | 0 | examples: 15 top-level classes and 2 nested `FlowModel` short classes |
| `UserGuide` | 2 | 0 | `Contacts`, `ReleaseNotes` (`License` is a package) |
| `Icons` | 0 | — | 4 packages only (`Icons`, `FunctionsPackage`, `InterfacesPackage`, `ExamplesPackage`) |

### Pure structure

These classes have no behaviour of their own: they hold no claim, and no test is needed for them.

- **Icons**: the 4 `Icons` packages.
- **Connector-only partial models** (no `equation` or `algorithm` section, or only `connect` statements):
  `LinearSystems.Interfaces.BaseBlock`, `Controllers.Interfaces.BaseBlock`, `Logical.Timers.Interfaces.BaseTimer`,
  `Logical.Timers.Interfaces.BaseResidualTimer`, `Logical.Counter.Interfaces.BaseCounter`,
  `Logical.LogicalOperations.Interfaces.LogicalBlock`, `LogicalBlock2x2`,
  `Logical.Comparisons.RealType.Interfaces.RealComparison`, `Logical.Comparisons.IntegerType.Interfaces.IntComparison`,
  `MathOperations.RealType.Interfaces.RealNinOperation` (only connects), `RealSimpleOperation`,
  `MathOperations.IntegerType.Interfaces.IntNinOperation`, `IntSimpleOperation`.
- **Partial function signatures**: `MathOperations.RealType.Functions.GeneralFunction`, `GeneralReScalingFunction`,
  `MathOperations.IntegerType.Functions.GeneralFunction`.
- **Documentation**: `UserGuide` (`Contacts`, `ReleaseNotes`, package `License`).

Four interface partials are **not** pure structure, because they carry equations that the claims depend on. They go
into the family of the blocks that extend them:

| Partial | Behaviour it carries | Family |
|---|---|---|
| `Controllers.Interfaces.Controller` | `method` → `alfa` (BE 1, FE 0, TU 0.5); the defaults of the disabled conditional inputs (`TR=0`, `TS=false`, …); the `Ts`, `AntiWindup`, `CSmin`/`CSmax`, `CS_start`, `eps` defaults | `pid-controllers` |
| `Controllers.Interfaces.Block` | the tracking defaults of `Controllers.Blocks` | `blocks-relays` |
| `Controllers.Digital.Interfaces.Controller` | the defaults of the manual, forbid, tracking and bias inputs | `digital-pid` |
| `LinearSystems.Interfaces.DiscreteBaseBlock` | `method` → `alfa`; `Ts = 0.01` default | `linear-discrete` |

The structural partials still declare **defaults that are claims or limitations** of the blocks that extend them: `Ts = 0.1`
in `RealSimpleOperation` and the comparison and logic bases, `Ts = 0.01` in `BaseTimer` and `BaseCounter`. Write those as
`__CMP_Effect` domains or limitations on the concrete blocks, not on the partials.

## 2. Proposed family partition

`csp modelica families --propose` (plan §4 T4) drafts one family per top-level package of components: `Controllers`,
`LinearSystems`, `Logical`, `MathOperations`, plus a structural family. That is too coarse for ICS. `Controllers` alone
mixes four different referent types (analog PID closed forms, the incremental digital algorithm, the relay-autotuning
paper, and process-like blocks). The proposal below splits by **referent**: each family's classes are verified
against the same kind of reference, so one report section per family can carry one set of `verify_*` functions.

Counts: **123 classes in 11 families** (10 behaviour families, 1 structural). Outside the families: `Applications`
(15 top-level classes, the examples, like RotorDynamics `Examples`) and `UserGuide` (2), which together make the 140
top-level classes that `families.lint` sees. The 5 nested short classes (`RealType.Expression.f`, `.g`,
`IntegerType.Expression.f`, the two `FlowModel`) belong to their enclosing class and are not listed.

The level column is a guess. Today every family is **CL0**: there is no `__CMP_*` annotation anywhere in the
library (grep finds none). After the pilot the honest target is **CL1** for every behaviour family (superseded on 2026-12-21, see section 6). All the evidence
is verification (closed form, an MSL cross-model, or the library's own continuous/sampled twin). There is no measured
or published-experiment referent (section 6).

"Cases" counts the ModCheck regression cases (`Tests` and `Applications`, 323 in total) that instantiate at least one
class of the family (as the device under test or as a plant). "Self-checking" counts those that record a `passed` verdict.

| Family | Role | Classes | Cases | Self-checking | Level today → target |
|---|---|---|---|---|---|
| `pid-controllers` | physics | 7 | 138 | 122 | CL0 → CL1 |
| `digital-pid` | physics | 4 | 37 | 33 | CL0 → CL1 |
| `autotuning` | physics | 2 | 17 | 14 | CL0 → CL1 |
| `blocks-relays` | physics | 8 | 32 | 26 | CL0 → CL1 |
| `linear-continuous` | physics | 8 | 45 | 24 | CL0 → CL1 |
| `linear-discrete` | physics | 16 | 18 | 12 | CL0 → CL1 |
| `timers-counters` | physics | 14 | 17 | 10 | CL0 → CL1 |
| `logic-comparisons` | physics | 25 | 21 | 18 | CL0 → CL1 |
| `math-operations` | physics | 14 | 30 | 30 | CL0 → CL1 |
| `signals` | physics | 9 | 3 | 2 | CL0 → CL1 |
| `interfaces` | structural | 16 | 0 | 0 | CL0 → CL1 (structural, own level) |

Notes on the cuts:

- `role: physics` is the toolchain's name for "has claims". For ICS it means behaviour (control law, discretisation,
  logic), not physics. If T can rename the role (for example `behaviour`), say so in P5. Otherwise keep `physics`.
  (Done on 2026-12-21: the role is `mathematical-algorithmic`.)
- `pid-controllers` and `linear-discrete` share the BE/FE/TU recurrences (`Discrete.Functions.fIntegrator`, `f1Pole`).
  The recurrence claims belong to `linear-discrete`. The controllers' sampled-branch claims cite them as a dependency.
- `discrMethod` sits in `linear-discrete`. It is referenced by 26 test models (mostly the controller MC/DC tests), which is
  why the raw class-reference count of that family would be inflated. The table above leaves it out of the count.
- `signals` contains the two **obsolete** aliases `SmoothThooth` and `SmoothThoothSignal` (`extends SmoothTooth` /
  `SmoothToothSignal` and `Modelica.Icons.ObsoleteModel`). They carry no claim of their own. Their annotation is an
  excluded use ("new models: use SmoothTooth"), and evidence is by inheritance.
- `Applications.ControlProblems.DecoupledControl.Decoupler` and `.Process` are reusable sub-models, but they live in the
  examples package. They stay outside the families, like RotorDynamics `Examples`.

### Tooling finding: short class names collide

`credible_process.modelica.families.lint` matches **short** top-level class names (`library_classes` takes the class name
from each file, and `lint` tests `name in spec["classes"]`). RotorDynamics has unique short names. ICS has **30
colliding short names covering 62 classes**: `P` (`Controllers.P`, `Controllers.Blocks.P`), `I`, `ComplexPoles` (three),
`FirstOrder`, `Delay`, `Integrator`, `LeadLag`, `TransferFunction`, `TwoPolesTwoZeroes`, `Controller`, `BaseBlock`,
`GeneralFunction`, `Add`, `Sub`, `Mult`, `Div`, `Pow`, `Expression`, `f` (three), `And`, `Or`, `Not`, `Xor` (block and
function), and `Equal`, `Great`, `GreatEq`, `Less`, `LessEq`, `NotEqual` (Real and Integer), plus the two `FlowModel`.
With short names, `Controllers.P` (`pid-controllers`) and `Controllers.Blocks.P` (`blocks-relays`) would raise
`TWO_FAMILIES` or hide each other. **`families.yaml` for ICS must use qualified names**, and T must resolve classes
by their qualified path (`within` + name). The draft below uses qualified names. This item goes into P5.

### Draft `families.yaml`

For P1 to start from (after `csp modelica init` and `families --propose`). Every class appears exactly once.

```yaml
schema: 1
families:
  pid-controllers:
    role: physics
    level: CL0
    title: 'PID-family controllers (P, I, D, PI, PD, PID)'
    summary: 'The industrial P, I, D, PI, PD and PID controllers, each continuous (Ts = 0) or sampled (Ts > 0, BE/FE/TU), with tracking, bias, output limits and anti-windup, gain scheduling (P, PI, I) and CS_start initialisation; and the base class that maps the discretisation method to alfa and defaults the conditional inputs.'
    classes:
    - IndustrialControlSystems.Controllers.D
    - IndustrialControlSystems.Controllers.I
    - IndustrialControlSystems.Controllers.P
    - IndustrialControlSystems.Controllers.PD
    - IndustrialControlSystems.Controllers.PI
    - IndustrialControlSystems.Controllers.PID
    - IndustrialControlSystems.Controllers.Interfaces.Controller
  digital-pid:
    role: physics
    level: CL0
    title: 'Digital two-degree-of-freedom PIDs'
    summary: 'The incremental (velocity-form) digital PID_2dof and its time-division-output (PWM) variants, with manual, forbid-increment/decrement, tracking and bias modes; and the base class that defaults those mode inputs.'
    classes:
    - IndustrialControlSystems.Controllers.Digital.PID_2dof
    - IndustrialControlSystems.Controllers.Digital.PID_2dof_TDO
    - IndustrialControlSystems.Controllers.Digital.PID_2dof_TDO_FullyEventBased
    - IndustrialControlSystems.Controllers.Digital.Interfaces.Controller
  autotuning:
    role: physics
    level: CL0
    title: 'Relay autotuners for PI controllers'
    summary: 'The relay-plus-integrator PI autotuners of Leva and Bonvini (2011): fully digital and mixed-mode, the oscillation test, the tuning formulas and the bumpless return to PI.'
    classes:
    - IndustrialControlSystems.Controllers.AutoTuning.ATPIrelayNCdigital
    - IndustrialControlSystems.Controllers.AutoTuning.ATPIrelayNCmixedMode
  blocks-relays:
    role: physics
    level: CL0
    title: 'Process-like blocks with tracking, and relays'
    summary: 'Controllers.Blocks (P, I, FO, LeadLAG, ComplexPoles) with tracking and limiter, their tracking base class, and the Relay and RelayHysteresis on/off controllers.'
    classes:
    - IndustrialControlSystems.Controllers.Interfaces.Block
    - IndustrialControlSystems.Controllers.Blocks.ComplexPoles
    - IndustrialControlSystems.Controllers.Blocks.FO
    - IndustrialControlSystems.Controllers.Blocks.I
    - IndustrialControlSystems.Controllers.Blocks.LeadLAG
    - IndustrialControlSystems.Controllers.Blocks.P
    - IndustrialControlSystems.Controllers.Logic.Relay
    - IndustrialControlSystems.Controllers.Logic.RelayHysteresis
  linear-continuous:
    role: physics
    level: CL0
    title: 'Continuous-time linear systems'
    summary: 'First order, integrator, lead-lag, complex poles, two-poles-two-zeroes, general transfer function, pure delay and the Smith-predictor delay term, in continuous time.'
    classes:
    - IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles
    - IndustrialControlSystems.LinearSystems.Continuous.Delay
    - IndustrialControlSystems.LinearSystems.Continuous.FirstOrder
    - IndustrialControlSystems.LinearSystems.Continuous.Integrator
    - IndustrialControlSystems.LinearSystems.Continuous.LeadLag
    - IndustrialControlSystems.LinearSystems.Continuous.SmithDelay
    - IndustrialControlSystems.LinearSystems.Continuous.TransferFunction
    - IndustrialControlSystems.LinearSystems.Continuous.TwoPolesTwoZeroes
  linear-discrete:
    role: physics
    level: CL0
    title: 'Sampled linear systems and discretisation'
    summary: 'The sampled counterparts of the linear systems, the multi-step delay, the BE/FE/TU recurrence functions, the discretisation-method type and the base class that maps it to alfa.'
    classes:
    - IndustrialControlSystems.LinearSystems.Interfaces.DiscreteBaseBlock
    - IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles
    - IndustrialControlSystems.LinearSystems.Discrete.Delay
    - IndustrialControlSystems.LinearSystems.Discrete.FirstOrder
    - IndustrialControlSystems.LinearSystems.Discrete.Integrator
    - IndustrialControlSystems.LinearSystems.Discrete.LeadLag
    - IndustrialControlSystems.LinearSystems.Discrete.MultiStepsDelay
    - IndustrialControlSystems.LinearSystems.Discrete.TransferFunction
    - IndustrialControlSystems.LinearSystems.Discrete.TwoPolesTwoZeroes
    - IndustrialControlSystems.LinearSystems.Discrete.Functions.f1Pole
    - IndustrialControlSystems.LinearSystems.Discrete.Functions.f1p1z
    - IndustrialControlSystems.LinearSystems.Discrete.Functions.f2p2z
    - IndustrialControlSystems.LinearSystems.Discrete.Functions.fCmplx
    - IndustrialControlSystems.LinearSystems.Discrete.Functions.fDerivator
    - IndustrialControlSystems.LinearSystems.Discrete.Functions.fIntegrator
    - IndustrialControlSystems.LinearSystems.Discrete.Types.discrMethod
  timers-counters:
    role: physics
    level: CL0
    title: 'PLC timers and counters'
    summary: 'Sampled pulse and delay timers (rising/falling-edge variants, residual time), the up/down counter, and their edge, hold and timing functions.'
    classes:
    - IndustrialControlSystems.Logical.Timers.Timer_OffDelay
    - IndustrialControlSystems.Logical.Timers.Timer_OffDelay_Fedge
    - IndustrialControlSystems.Logical.Timers.Timer_OffDelay_Redge
    - IndustrialControlSystems.Logical.Timers.Timer_On
    - IndustrialControlSystems.Logical.Timers.Timer_On_Redge
    - IndustrialControlSystems.Logical.Timers.Functions.fallingEdge
    - IndustrialControlSystems.Logical.Timers.Functions.hold
    - IndustrialControlSystems.Logical.Timers.Functions.odt
    - IndustrialControlSystems.Logical.Timers.Functions.odts
    - IndustrialControlSystems.Logical.Timers.Functions.positiveEdge
    - IndustrialControlSystems.Logical.Timers.Functions.risingEdge
    - IndustrialControlSystems.Logical.Timers.Functions.tim
    - IndustrialControlSystems.Logical.Counter.Counter
    - IndustrialControlSystems.Logical.Counter.Functions.count
  logic-comparisons:
    role: physics
    level: CL0
    title: 'Logic gates, flip-flop and comparisons'
    summary: 'Sampled or continuous Boolean gates, the SR flip-flop (reset- or set-dominant), their Boolean functions, and the Real and Integer comparisons.'
    classes:
    - IndustrialControlSystems.Logical.LogicalOperations.And
    - IndustrialControlSystems.Logical.LogicalOperations.FlipFlopSR
    - IndustrialControlSystems.Logical.LogicalOperations.Nand
    - IndustrialControlSystems.Logical.LogicalOperations.Nor
    - IndustrialControlSystems.Logical.LogicalOperations.Not
    - IndustrialControlSystems.Logical.LogicalOperations.Or
    - IndustrialControlSystems.Logical.LogicalOperations.Xnor
    - IndustrialControlSystems.Logical.LogicalOperations.Xor
    - IndustrialControlSystems.Logical.LogicalOperations.Functions.And
    - IndustrialControlSystems.Logical.LogicalOperations.Functions.Not
    - IndustrialControlSystems.Logical.LogicalOperations.Functions.Or
    - IndustrialControlSystems.Logical.LogicalOperations.Functions.SR
    - IndustrialControlSystems.Logical.LogicalOperations.Functions.Xor
    - IndustrialControlSystems.Logical.Comparisons.RealType.Equal
    - IndustrialControlSystems.Logical.Comparisons.RealType.Great
    - IndustrialControlSystems.Logical.Comparisons.RealType.GreatEq
    - IndustrialControlSystems.Logical.Comparisons.RealType.Less
    - IndustrialControlSystems.Logical.Comparisons.RealType.LessEq
    - IndustrialControlSystems.Logical.Comparisons.RealType.NotEqual
    - IndustrialControlSystems.Logical.Comparisons.IntegerType.Equal
    - IndustrialControlSystems.Logical.Comparisons.IntegerType.Great
    - IndustrialControlSystems.Logical.Comparisons.IntegerType.GreatEq
    - IndustrialControlSystems.Logical.Comparisons.IntegerType.Less
    - IndustrialControlSystems.Logical.Comparisons.IntegerType.LessEq
    - IndustrialControlSystems.Logical.Comparisons.IntegerType.NotEqual
  math-operations:
    role: physics
    level: CL0
    title: 'Real and Integer arithmetic with optional fixed point'
    summary: 'Add, Sub, Mult, Div, Pow, Mod and user Expression blocks on Real (optionally fixed-point, Nbit, scaleFactor) and Integer signals, and toFixedPoint.'
    classes:
    - IndustrialControlSystems.MathOperations.RealType.Add
    - IndustrialControlSystems.MathOperations.RealType.Div
    - IndustrialControlSystems.MathOperations.RealType.Expression
    - IndustrialControlSystems.MathOperations.RealType.Mult
    - IndustrialControlSystems.MathOperations.RealType.Pow
    - IndustrialControlSystems.MathOperations.RealType.Sub
    - IndustrialControlSystems.MathOperations.RealType.Functions.toFixedPoint
    - IndustrialControlSystems.MathOperations.IntegerType.Add
    - IndustrialControlSystems.MathOperations.IntegerType.Div
    - IndustrialControlSystems.MathOperations.IntegerType.Expression
    - IndustrialControlSystems.MathOperations.IntegerType.Mod
    - IndustrialControlSystems.MathOperations.IntegerType.Mult
    - IndustrialControlSystems.MathOperations.IntegerType.Pow
    - IndustrialControlSystems.MathOperations.IntegerType.Sub
  signals:
    role: physics
    level: CL0
    title: 'Set-point and test signals'
    summary: 'Smooth step and tooth set-point generators with parabolic junctions, their obsolete misspelled aliases, the smooth-step functions and the filtered noise generator.'
    classes:
    - IndustrialControlSystems.MathOperations.RealType.Functions.f
    - IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep
    - IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep
    - IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStepSignal
    - IndustrialControlSystems.MathOperations.RealType.Signals.SmoothThooth
    - IndustrialControlSystems.MathOperations.RealType.Signals.SmoothThoothSignal
    - IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth
    - IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal
    - IndustrialControlSystems.MathOperations.RealType.Signals.noiseGen
  interfaces:
    role: structural
    level: CL0
    title: 'Interfaces: connectors-only partial models and partial functions'
    summary: 'Partial models that declare only connectors and parameters (no behavioural equations) and the partial function signatures that blocks redeclare. Their level is their own and never constrains a task.'
    classes:
    - IndustrialControlSystems.LinearSystems.Interfaces.BaseBlock
    - IndustrialControlSystems.Controllers.Interfaces.BaseBlock
    - IndustrialControlSystems.MathOperations.RealType.Interfaces.RealNinOperation
    - IndustrialControlSystems.MathOperations.RealType.Interfaces.RealSimpleOperation
    - IndustrialControlSystems.MathOperations.IntegerType.Interfaces.IntNinOperation
    - IndustrialControlSystems.MathOperations.IntegerType.Interfaces.IntSimpleOperation
    - IndustrialControlSystems.Logical.Timers.Interfaces.BaseResidualTimer
    - IndustrialControlSystems.Logical.Timers.Interfaces.BaseTimer
    - IndustrialControlSystems.Logical.LogicalOperations.Interfaces.LogicalBlock
    - IndustrialControlSystems.Logical.LogicalOperations.Interfaces.LogicalBlock2x2
    - IndustrialControlSystems.Logical.Counter.Interfaces.BaseCounter
    - IndustrialControlSystems.Logical.Comparisons.RealType.Interfaces.RealComparison
    - IndustrialControlSystems.Logical.Comparisons.IntegerType.Interfaces.IntComparison
    - IndustrialControlSystems.MathOperations.RealType.Functions.GeneralFunction
    - IndustrialControlSystems.MathOperations.RealType.Functions.GeneralReScalingFunction
    - IndustrialControlSystems.MathOperations.IntegerType.Functions.GeneralFunction
```

## 3. Existing evidence

### 3.1 The `Tests` library

`Tests` is a separate top-level library beside `IndustrialControlSystems` (both are in `.impact/project.json`). It has
316 non-partial models:

| Group | Cases | What it checks |
|---|---|---|
| `Tests.Controllers.MCDC` | 187 | MC/DC: per controller class, a `Base` with every option off and one variant per option change (P 18, I 20, D 18, PI 22, PD 18, PID 20, Digital 33, AutoTuning 12, Blocks 20, Logic 6). All self-checking. |
| `Tests.LinearSystems.MCDC` | 14 | Continuous (6) and Discrete (8) `TransferFunction`: init flags and methods against MSL `Continuous.TransferFunction` |
| `Tests.Logical.MCDC` | 19 | And/Or/Xor/Not (sampled, two-input), FlipFlopSR, the five timers, Counter |
| `Tests.MathOperations.MCDC` | 27 | RealType Add/Sub/Mult/Div/Pow (4 each), Expression (5); IntegerType Expression (2); float and fixed point |
| `Tests.BugFixes` | 11 | One self-checking regression per fixed defect of 2.0.1 |
| `Tests.FunctionChecks` | 1 | Direct checks of every library function that no other test calls (`fIntegrator`, `f1Pole`, `f1p1z`, `fDerivator`, Boolean, edge, timer, set-point and fixed-point functions) |
| Other unit tests | 54 | `Tests.Controllers.Test*` (bias, tracking, init, gain scheduling), `Tests.LinearSystems.*`, `Tests.Logical.*`, `Tests.MathOperations.*` |
| `Tests.Utilities` | — | Reusable check blocks `CheckReal`, `CheckRealWhile`, `CheckBoolean`, `CheckInteger`, `Never`, `Witness`, function `near`. `CheckReal` asserts `|actual − expected| ≤ absTol + relTol·|expected|` at sampled instants, keeps the worst ratio, and gives a warning-level assert at `terminal()`. |

The self-checking tests are already CMP-shaped. Each one has a named referent (`expected`), a tolerance, a
check window, and a Boolean verdict. Examples:
`Tests.Controllers.MCDC.PI.Base.chkRef` compares `dut.CS` with MSL `Continuous.TransferFunction` `Kp·(1 + 1/(s·Ti))`
(1e-3 continuous; 0.05 + 5 % sampled, outside 2 s after each set-point step).
`Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital.Base` compares the tuned `K` and `TI` with the closed-form tuning at
the exact −90° point of `1/(s+1)³` (ω = tan 30°), within 20 %.
`Tests.Controllers.TestInit_CSstart` checks the start-up ramps in closed form (`0.3 + 0.1·t`, `0.2 + 0.1·e^(−10t)`, …) to 1e-4.
These are the `__CMP_Establishes` candidates. Plan rule P2 is to use existing tests first.

### 3.2 Regression references (ModCheck)

| File | Cases | Notes |
|---|---|---|
| `IndustrialControlSystems/Resources/regression_cases.yaml` | 10 | `Applications`. `SmithPredictor`, `DecoupledControl.DecoupledControl` and `TypicalTF` have no `experiment` annotation, so they have no case. |
| `Tests/Resources/regression_cases.yaml` | 313 | Every `Tests` model; generated by `Tests/Scripts/generate_modcheck_cases.py` (hand overrides there, with reasons) |
| `*/Resources/ReferenceResults/*.npz` + `manifest.json` | 10 + 313 | Trajectories with full provenance (FMU GUID, model-description hash, solver metrics, Impact experiment id) |
| `IndustrialControlSystems/Resources/Testing/` | — | `export_references.py` exports the references for csv-compare and OpenModelica LibraryTesting (`interop.yaml` names both case lists) |

Facts about the stored references:

- **Recorded with 2.0.1, not 2.0.4.** 309 references were stored on 2026-11-18/19 at commit `15f05ba3`: 301 `Tests` and
  1 `Applications` with a **dirty** tree, 7 `Applications` clean. 14 were re-stored on 2026-12-04 at `2120e23f`, also dirty,
  after the 2.0.1 fixes (12 `Tests`, 2 `Applications`). The release notes for 2.0.2, 2.0.3 and 2.0.4 say
  "no model changes, the simulation results are those of 2.0.1". A diff of every `.mo` file from `4e9364f` (the 2.0.1
  references) to `HEAD` shows only documentation, license and copyright lines. The manifest commits do not identify the exact
  source, because the trees were dirty. A run at `43b7f6b` on Impact is therefore the first evidence that is traceable to a commit.
- **Stored verdicts:** of the 313 `Tests` references, 272 record `passed`, and **all 272 end `true`**. 41 are trajectory-only
  (no `passed`): `Tests.Controllers.Test{P,PI,PD,PID,D}_{bias,tracking}`, `TestPD_proportional`, `TestPID_initCSstart`,
  `TestPI_initFromFBstart`, `TestTracking_bumpless`, the `Blocks`, `Digital`, `AutoTuning` and `Logic` demonstration tests,
  `LinearSystems.Basic*`/`ComparisonTFunction`/`testDelay`, `Logical.Counter.*`, `Logical.Timers.testT_*`,
  `LogicalOperations.FlipFlop`/`basicLogicOperations`, `MathOperations.SetPointGeneration`. Several of them state expected
  values in their documentation only. They are regression evidence (does not change), not verification (is right),
  until a `passed` check is added. None of the 10 `Applications` references records a verdict.
- **Hand-set tolerances** in the generator (`OVERRIDES`): `Applications_ProcessControl_LevelControl` (signed integral
  of `CS`), `ATProcessControl` (`R_iD.CS` 5e-2), four endpoint bands, and the reference `rtol = 1e-9` for eight
  autotuner MC/DC cases. Each one has a written reason. The report must cite them, not loosen them further.
- **Cost on Impact, as last recorded:** 340 s of simulation CPU for the 313 `Tests` cases (largest 13 s,
  `Controllers_Digital_TestPID_TDO`), 12 s for the 10 `Applications`. The store run took about 54 min of wall time
  (median 5 s between cases). The TDO cases are the slowest (`PID_2dof_TDO` samples at `Ts/TDsteps`).

### 3.3 Coverage gaps (classes with no regression case)

Besides the structural classes:

| Class | Why | What would close it |
|---|---|---|
| `LinearSystems.Continuous.SmithDelay` | used only by `Applications.ControlProblems.SmithPredictor`, which has no `experiment` annotation | a self-checking test: `y = u − u(t−T)` against MSL `Nonlinear.FixedDelay` |
| `LinearSystems.Discrete.Functions.f2p2z` | no direct call; reached only through `Discrete.TwoPolesTwoZeroes` (`TwoPolesTwoZeroesDiscrete` is self-checking) | cite the indirect test, or add a row to `FunctionChecks` |
| `MathOperations.RealType.Signals.SmoothThooth`, `SmoothThoothSignal` | obsolete aliases | none needed (inheritance) |

Classes with cases but **no self-checking case**: `LinearSystems.Discrete.FirstOrder`, `.Integrator`, `.LeadLag`;
`LinearSystems.Continuous.Delay`, `.FirstOrder`, `.Integrator`; `Signals.SmoothStep`, `SmoothStepSignal`, `SmoothTooth`,
`SmoothToothSignal`. A CL1 claim on these needs a `passed` check (a new test, or `CheckReal` blocks added to the
existing `LinearSystems.BasicComparison*` and `MathOperations.SetPointGeneration`). That is a change to `Tests`, not to the library.

## 4. Published sources

| Source | On disk | What it can support |
|---|---|---|
| Bonvini, M., Leva, A. (2012). *A Modelica Library for Industrial Control Systems*. 9th Int. Modelica Conference, Munich. doi:10.3384/ecp12076477 (cited in `README.md` and `UserGuide.ReleaseNotes`) | no | the controller structures and options (design intent); `published-analytical` for the control laws |
| Leva, A., Bonvini, M. (2011). *Efficient hybrid simulation of autotuning PI controllers*. 8th Modelica Conference, Dresden (cited in both autotuners) | **yes**: `IndustrialControlSystems/Resources/References/EffHybPITuning.pdf` | the autotuning method and formulas (`Pox = π²ΔPV/(8ΔCS)`, `Ti = tan(pm)/ω_ox`, `K`), the period-settling test, and the digital vs mixed-mode comparison (3 908 vs 24 007 steps over 240 s, per the skill §6). **Not re-read in this survey**: no PDF text tool is installed in this environment (`pdftotext`, `pdftoppm`, `pypdf` are missing). P must read the pages before it cites a number. |
| Leva, A., Bonvini, M., Maggio, M. (2012). *Object-oriented modelling of industrial PID controllers*. IFAC PID'12, IFAC Proc. Vol. 45(3), 152–157 | no | consistency of the continuous and digital representations (the `Ts` switch) |
| Åström, K.J., Hägglund, T. (2000). *Benchmark systems for PID control*. IFAC Workshop PID'00, Terrassa (cited in `LinearSystems` package documentation) | no | the benchmark process set of `Applications.TransferFunctions.TypicalTF` (which processes, not results) |
| IEC 61131-3 (cited in the timer and flip-flop documentation) | no (paid standard) | the TP/TON/RS/SR semantics. ICS names differ: `Timer_On` is a pulse (TP), `Timer_OffDelay` is the on-delay (TON). |

## 5. Referents per family

Referent classes as in RotorDynamics' `ValidationPlan.md`: `closed-form`, `cross-model` (an independent implementation,
here MSL), `published-analytical`, `published-experiment`, `measured`. "Internal cross-model" means a twin inside ICS,
for example continuous against sampled. It shows consistency, not correctness, and it never stands alone as a claim's only
referent. That is the same rule as RotorDynamics' hypoid "self-consistency only" wording.

### `pid-controllers` (P, I, D, PI, PD, PID, `Interfaces.Controller`)

- **Closed form.**
  - Static P law `CS = Kp·(SP−PV) + bias`.
  - Open-loop step responses: I ramp; PI `Kp·e·(1 + t/Ti)`; PD/D `Kp·e·(1 + N·e^(−N·t/Td))`. PID
    `Kp·[b·ΔSP + ΔSP·t/Ti + c·ΔSP·N·e^(−N·t/Td)]`, with the derivative kick `Kp·N·c·ΔSP`.
  - Start-up `CS(0) = sat(CS_start)`, with the per-class rules of the skill §3, and `FBstart`.
  - Anti-windup bounds `CSmin ≤ CS ≤ CSmax` only with `AntiWindup=true` (with `false`: no clamping, a limitation claim).
  - PI automatic reset: no windup, so the recovery after a saturation ends is immediate.
  - PID back-calculation with time constant `Tt`. The default `Tt = max(1e3·eps, sqrt(Ti·Td))` is ≥ 100 s, which is a limitation claim.
  - Tracking `CS → TR` with time constant `eps`, and a bumpless release.
  - Gain scheduling (P, PI, I only; `useGS` is inert on PID, PD, D: a limitation).
  - The sampled branch against the BE/FE/TU recurrence computed in Python from the textbook formula. It agrees at the
    sample instants to round-off (an exact referent).
  - The sampled branch against the continuous response: error O(Ts) for BE/FE and O(Ts²) for TU, with FE unstable for
    `Ts ≥ 2·τ` (a domain bound).
  - Closed loop: PI on a first-order lag gives a second-order loop with a known ωn and ζ (one point and a sweep, by the multi-point rule).
- **MSL cross-model** (re-read in MSL 4.1.0 first):
  - `Modelica.Blocks.Continuous.PID` (`k`, `Ti`, `Td`, `Nd`): same transfer function as ICS `PID` with `b = c = 1`,
    `AntiWindup=false` (`k=Kp`, `Nd=N`).
  - `Continuous.LimPID`: `wp = b`, `wd = c`, `Nd = N`, `yMax/yMin = CSmax/CSmin`, `Ni·Ti = Tt`. Agreement is exact
    unsaturated. In saturation, the two back-calculation implementations must be read side by side before a tolerance is
    claimed. LimPID's `Ni·Ti` is its anti-windup time constant ("Ni*Ti is time constant of anti-windup compensation").
  - `Continuous.PI` (`k`, `T`) against ICS `PI` without limits.
  - `Continuous.Integrator` against `I`.
  - `Continuous.Derivative` (`k = Kp·Td`, `T = Td/N`) against `D`.
  - `Continuous.TransferFunction` as the "continuous ideal" (already used by every MC/DC `chkRef`).
- **Published.** Bonvini & Leva (2012) for the structures, and Leva, Bonvini & Maggio (2012) for continuous/digital
  consistency. Neither is on disk, so both are `published-analytical` at most.
- **Existing tests:** MC/DC P/I/D/PI/PD/PID (116 cases, self-checking), `TestInit_CSstart`, `TestTracking_bias`,
  `TestGainScheduling`, `TestI_biasNoDrift` (self-checking). The `Test*_bias` and `_tracking` tests are trajectory-only.
  Applications: `PI_ContinuousVsDigital`, `CascadeAntiWindup`, `CascadeControl`, `LevelControl`.

### `digital-pid` (`PID_2dof`, `PID_2dof_TDO`, `PID_2dof_TDO_FullyEventBased`, `Digital.Interfaces.Controller`)

- **Closed form.**
  - The incremental algorithm `cs[k] = cs[k−1] + ΔP + ΔI + ΔD + Δbias`, recomputed in Python from the sampled SP/PV (exact).
  - Manual mode: `CS += CSinc` per sample (MC/DC `Base` already checks `csMan0 + 0.01/0.1·(t − 6.55)`).
  - Forbid inputs block the increment or the decrement.
  - The clamp with `AntiWindup=true`.
  - TDO: the PWM mean over each `Ts` equals the PID output, and the duty cycle is proportional (MC/DC checks the mean over 1 s windows).
  - `CS_start` is ignored: the output starts at 0 (a limitation claim; the skill §3).
- **Internal cross-model.** `TDO` against `TDO_FullyEventBased` (the same PWM with at most two events per `Ts`); `PID_2dof`
  against the sampled `Controllers.PID` in the unsaturated region.
- **MSL cross-model.** `Modelica.Blocks.Discrete.TransferFunction` with the z-domain coefficients of the velocity form,
  computed in Python. This needs care with MSL's sample-and-hold timing (the skill §1: `ZeroOrderHold` outputs `pre(ySample)`).
- **Published.** Bonvini & Leva (2012) (not on disk).
- **Existing tests:** MC/DC Digital (33, self-checking), `Tests.Controllers.Digital.TestPID`, `TestPID_TDO`, `TestPID_TDOe`
  (trajectory-only), `Applications.ControlProblems.PI_ContinuousVsDigital`.

### `autotuning` (`ATPIrelayNCdigital`, `ATPIrelayNCmixedMode`)

- **Closed form.** Relay with an integrator in cascade: the loop oscillates at the frequency where the process phase is
  −90°. For `1/(s+1)³` that is ω = tan 30°, and `|P(jω)| = (1+ω²)^(−3/2)`. The tuning `Ti = tan(pm)/ω`,
  `K = ω·Ti/(|P|·sqrt(1+(ω·Ti)²))` is checked in two layers:
  - (a) The formula against the oscillation the run measured: exact, recomputed in Python from `ΔPV`, `ΔCS` and the period.
  - (b) The measured point against the analytical −90° point. This is a describing-function approximation; the existing
    MC/DC tolerance is 20 %.
  Both make one point. The multi-point rule asks for a second process (an FOPDT, an integrator with a lag) and a sweep of `pm`.
- **Internal cross-model.** `digital` against `mixedMode`: the same tuning, with far fewer steps for `mixedMode`. The step
  count is a solver-efficiency observation, not a claim about the control law.
- **Published.** Leva & Bonvini (2011), shipped with the library. It is the only published source on disk for any family.
  Reproducing its figures (processes, `pm`, tuned `K`/`Ti`) is `published-analytical`, a stronger referent than (b). It is
  still verification: the paper is a simulation by the same authors.
- **Limitations to annotate:** `Ts > 0` required (assert); `ATreq` must be driven; `CS` is not clamped while tuning; no abort
  (`iMode` stays 1 or 2); `CS_start` is ignored.
- **Existing tests:** MC/DC AutoTuning (12, self-checking), `BugFixes.ATPIrelayNC{digital,mixedMode}Bumpless` (self-checking),
  `Tests.Controllers.AutoTuning.Test_ATPIrelayNC*` (trajectory-only), `Applications.ControlProblems.ATProcessControl`,
  `Applications.ProcessControl.VelocityDriveControl_AutoTuning`.

### `blocks-relays` (`Controllers.Blocks.{P, I, FO, LeadLAG, ComplexPoles}`, `Interfaces.Block`, `Logic.{Relay, RelayHysteresis}`)

- **Closed form.**
  - Static gain; integrator ramp; first-order step `1 − e^(−t/T)`; lead-lag step; second-order step (ωn, ζ).
  - Limiter only with `AntiWindup=true`.
  - Tracking: `y → TR` with time constant `eps` (critically damped for `ComplexPoles`).
  - Relay output switches at `Th`, with no hysteresis. `RelayHysteresis` switches at `ThL`/`ThH`; the default `ThL = ThH = 0`
    means no hysteresis (a limitation).
- **MSL cross-model.** `Continuous.FirstOrder`, `Continuous.SecondOrder` (already the `ref` of MC/DC `Blocks.ComplexPoles`),
  `Continuous.TransferFunction`, `Nonlinear.Limiter`; `Logical.Hysteresis` + `Logical.Switch` and `Logical.OnOffController`
  for the relays.
- **Existing tests:** MC/DC Blocks (20) and Logic (6), all self-checking. `Tests.Controllers.Blocks.*` (5) and
  `Tests.Controllers.Logic.TestRelay` are trajectory-only.

### `linear-continuous` (`LinearSystems.Continuous.*`)

- **Closed form.**
  - Step, ramp and impulse responses of `FirstOrder` (`mu(1 − e^(−t/tau))`), `Integrator`, `LeadLag` (with the `y_start`
    semantics), `ComplexPoles` and `TwoPolesTwoZeroes` (`mu(1+sT1)(1+sT2)/(s(1+sT3))`, assert `T2 ≠ T3`).
  - `Delay`: `y = u(t−T)`. `SmithDelay`: `y = u − u(t−T)`.
  - Steady-state sinusoid gain and phase at chosen ω (a frequency-response referent, multi-point by construction).
  - The initialisation flags (`initOutput`, `initSteadyOutput`, `initSteadyState`; none set means no initial equations,
    a limitation).
- **MSL cross-model.** `Continuous.FirstOrder`, `SecondOrder`, `Integrator`, `TransferFunction` (already the referent of
  `TwoPolesTwoZeroesContinuous` and the `ContinuousTransferFunction` MC/DC tests), `Nonlinear.FixedDelay`.
- **Published.** Åström & Hägglund (2000) only names benchmark processes. It gives no results to compare with.
- **Existing tests:** MC/DC `ContinuousTransferFunction` (6), `TwoPolesTwoZeroesContinuous`, `BugFixes.LeadLagInitOutput`,
  `ComplexPolesDiscreteSlope` (self-checking). The 23 test models that use `TransferFunction` as a plant exercise it but
  do not verify it. `FirstOrder`, `Integrator` and `Delay` have no self-checking case (section 3.3).

### `linear-discrete` (`LinearSystems.Discrete.*`, `Discrete.Functions`, `discrMethod`, `Interfaces.DiscreteBaseBlock`)

- **Closed form.**
  - The generalised recurrence of `f1Pole`: `y = (A·k·u + B·k·u_pre − D·y_pre)/C` with `A = α·Ts`, `B = (1−α)·Ts`,
    `C = A + τ`, `D = B − τ`, for α = 0 (FE), 1 (BE), 0.5 (TU), recomputed in Python (exact). The same for `fIntegrator`,
    `f1p1z`, `f2p2z`, `fCmplx` and `fDerivator` (assert `alpha > 0`: no FE pure derivative).
  - DC gain preserved by all three methods.
  - Error against the exact ZOH discretisation (`a = e^(−Ts/τ)`) bounded by O(Ts/τ) for BE/FE and O((Ts/τ)²) for TU.
  - FE unstable for `Ts > 2τ`.
  - `Delay`: one sample, with `y_start` during the first period. `MultiStepsDelay`: N samples (the 2.0.1 fix from N−1).
  - The `pre()` input history (the 2.0.1 fix): u[n−1] is the stored sample, not the current value.
- **MSL cross-model.** `Modelica.Blocks.Discrete.TransferFunction` with coefficients computed for BE/TU (exact at the samples,
  apart from the hold timing); `Discrete.UnitDelay` against `Delay`. The `ZeroOrderHold` one-sample trap must be designed out
  of the test (connect the continuous signal, or offset the hold).
- **Internal cross-model.** Each `Discrete.X` against `Continuous.X` as Ts → 0 (`Tests.LinearSystems.BasicComparison*`; trajectory-only today).
- **Existing tests:** MC/DC `DiscreteTransferFunction` (8), `DiscreteDelay`, `TwoPolesTwoZeroesDiscrete`, `FunctionChecks`,
  `BugFixes.ComplexPolesDiscreteSlope` (self-checking).

### `timers-counters` (`Logical.Timers.*`, `Logical.Counter.*` and their functions)

- **Closed form (specification).** On a sampled grid: `Q` rises at the first sample at or after `t_edge + PV` for the on-delay
  (`Timer_OffDelay*`), and `Q` is true for `PV` from the edge for the pulse timers (`Timer_On*`). Also: the residual time
  `tr` (0 once `Q`, `PV` while idle); edges shorter than `Ts` are not seen (a limitation); the counter increments and
  decrements on the edges of `CU`/`CD`, `S` presets to `PV`, `R` resets, modulo `Max`.
- **Standard.** IEC 61131-3 TP/TON/CTUD semantics are the external referent, but the standard is not on disk. Cite the clause
  only once it has been read.
- **MSL cross-model.** `Modelica.Blocks.MathBoolean.OnDelay` against `Timer_OffDelay` (TON) for Ts small against `PV`;
  `Modelica.Blocks.Logical.Timer` for elapsed time. MSL has no counter, so the counter has no MSL referent.
- **Existing tests:** MC/DC Timer (5) and Counter (1), `BugFixes.TimerOffDelay{,Edge}ResidualTime`, `TimerOnEdgeBetweenSamples`,
  `FunctionChecks` (timer and edge functions), all self-checking. `Logical.Timers.testT_*` and `Logical.Counter.*` are trajectory-only.

### `logic-comparisons` (`Logical.LogicalOperations.*`, `Logical.Comparisons.*`)

- **Closed form.** Exhaustive truth tables (2 inputs, 4 combinations, plus the n-input forms). `FlipFlopSR` is reset-dominant by
  default (IEC RS); `setDominant=true` gives IEC SR. Real/Integer comparisons are exact at each sample.
  The `Ts = 0.1` default (sampled, a 0–100 ms delay) is a limitation claim, and `FlipFlopSR` cannot be continuous.
- **MSL cross-model.** `Logical.And/Or/Xor/Nand/Nor/Not`, `MathBoolean.*`, `Logical.RSFlipFlop` (check its dominance before
  pairing it), `Logical.Greater/GreaterEqual/Less/LessEqual`. Exact with `Ts = 0`.
- **Existing tests:** MC/DC And/Or/Xor/Not/FlipFlopSR (13), `Logical.Comparisons.{RealComparisons, IntegerComparisons}`,
  `LogicalOperations.NegatedGates`, `BugFixes.FlipFlopSRDominance` (self-checking).

### `math-operations` (`MathOperations.RealType` and `IntegerType` blocks, `toFixedPoint`)

- **Closed form.**
  - Floating-point arithmetic is exact to round-off: `y = u1 ⊕ u2`.
  - Integer `Div` and `Mod` semantics.
  - Fixed point: quantisation error ≤ 0.5/`scaleFactor`; `toFixedPoint` rounds half away from zero (the 2.0.1 fix for
    negative values); the overflow assert at ±2^(Nbit−1); fixed-point `Div` rounds to the output scale.
  - `Pow` domain assert (a base below `eps` with an exponent ≤ 0).
  - The `Ts = 0.1` default (a limitation).
- **MSL cross-model.** `Modelica.Blocks.Math.Add`, `Product`, `Division`, `MathInteger.*`. Trivial, but independent.
- **Existing tests:** MC/DC RealType (25) and IntegerType Expression (2), `MathOperations.IntegerOperations`,
  `FunctionChecks.toFixedPoint`, `BugFixes.PowNonPositiveExponent`, all self-checking.

### `signals` (`Signals.*`, `fSmoothStep`, `Functions.f`)

- **Closed form.** The parabolic-junction smooth step (the transition lasts `(1 + alfa)·D/m`, per the class documentation).
  The tooth is a rise then a fall. `noiseGen` is zero-mean (`BugFixes.NoiseGenZeroMean`) with amplitude `amp` and filter `Tf`.
- **MSL cross-model.** `Sources.Ramp` and `Sources.Trapezoid` agree only away from the junctions, so the referent is the closed
  form. MSL `Noise` blocks give statistics only.
- **Existing tests:** `MathOperations.SetPointGeneration` (trajectory-only), `BugFixes.NoiseGenZeroMean` (self-checking).
  This is the weakest family. CL1 needs one self-checking test of `fSmoothStep`.

### `interfaces` (structural)

No referent. The checks are static: every class is in exactly one family, and no structural class carries a `__CMP_Evidence` record.

## 6. The ceiling: no validation referent

> **Correction, 2026-12-21.** There is no such ceiling. The owner decided that ICS is a mathematical library (role
> `mathematical-algorithmic`): validation against nature does not apply, verification can reach CL3, CL2 and CL3 need a
> signature, and CL4 needs a comparison with a real product per product and version. The comparison with control-system products
> (Foxboro, ABB 800 or similar) is deferred. The text below is kept as the survey's record.

As in RotorDynamics, everything above is **verification**. It shows that ICS implements its stated control laws, discretisations
and logic correctly. It does not show that a block reproduces a real industrial controller. For a control library the analogue
of RotorDynamics' measured data is a **recorded trace of a real device**, for example a PLC PID function block (CODESYS, or
a vendor's `PID_Compact`), or a real IEC 61131-3 timer, driven with the same SP/PV sequence. The incremental digital PIDs and
the TDO output are the obvious first candidates, because they claim to model device behaviour (scan time, velocity form, PWM).
No such trace is on disk. It is the owner's call whether to obtain one (section 8).

## 7. Which checks are static and which need Impact

| Check | Static | Needs Impact | Notes |
|---|---|---|---|
| Every class in exactly one family (`csp modelica families --lint`) | yes | | needs qualified-name support (section 2) |
| `__CMP_*` annotation schema, claim-id uniqueness, `__CMP_Establishes` targets exist (`csp modelica check`) | yes | | |
| No `__CMP_Evidence` in a structural family | yes | | |
| `regression_cases.yaml` against the `Tests` model list (`generate_modcheck_cases.py` re-run plus a diff) | yes | | no simulation |
| Reference provenance (versions, commits, dirty flags) and stored `passed` values from the `.npz` | yes | | done in this survey (section 3.2). It is **not** a current verdict. |
| Closed-form recurrences and tuning formulas evaluated in Python (the referent side of a check) | yes | | the referent side only. Comparing it with the model needs a run. |
| Copyright and license check (no MBI notice on ICS classes) | yes | | |
| `csp modelica report-lint`, `gate` (non-strict) | yes | | after P has written the report parts |
| A current verdict for any claim: the 272 self-checking cases at `43b7f6b` | | **yes** | under 6 min of simulation CPU (340 s for all 313 `Tests` cases). The last store took about 54 min of wall time (compile per case), so split it across several `flock` holds |
| ModCheck regression of all 323 cases against the stored references | | **yes** | same runs, so record the trajectories once and use them for both |
| New verification tests (MSL `PID`/`LimPID` cross-model, `SmithDelay`, `fSmoothStep`, multi-point autotuning, sampled-vs-continuous error order) | | **yes** | compile and run. New test models go into `Tests`, never into the library |
| Reproducing figures of Leva & Bonvini (2011) | | **yes** | the pages must be read first (no PDF tool here) |
| Notebook parts (`ics_validation.py` `verify_*`) | | **yes** | one family per lock hold |

Impact route: `~/modelon-auto` (`impact_session.py`), every call wrapped in `flock ~/.impact/overnight.lock`, own workspaces
prefixed `overnight-`. The existing references were produced in the workspaces `industrialcontrol` and `ics-v201-check`.
Do not delete or overwrite them.

## 8. Open items for the owner and for P

1. **Qualified class names** in `families.yaml` and in the toolchain (section 2). Without them the ICS families do not lint.
2. (Superseded on 2026-12-21, section 6.) **CL1 is the ceiling** without a device trace. Should a PLC PID/timer trace be obtained as the first validation referent?
3. **Self-checks to add to `Tests`** for CL1 on the classes in section 3.3 (`SmithDelay`, `fSmoothStep`/the smooth signals,
   `Discrete.FirstOrder/Integrator/LeadLag`, `Continuous.FirstOrder/Integrator/Delay`). The 41 trajectory-only cases could gain
   `passed` checks the same way.
4. **References recorded on dirty trees at 2.0.1.** Re-store them at a clean 2.0.4 commit once the pilot run has shown them unchanged?
5. **Leva & Bonvini (2011)** must be read (pages rendered) before any number from it is cited. The other sources are not on disk.
6. **IEC 61131-3** would make the timer, counter and flip-flop semantics citable (a purchase; low priority).
7. **Role name**: `physics` for a control library (cosmetic; P5).
8. The human CMP steps (Verify*, Assure*, Derive*Verdict, Decide*) stay open (plan D6).
9. **`/Resources/` is git-ignored at the repository root** (`.gitignore` line 37: "Files only for Modelon Impact"; `.impact/project.json`
   puts `Resources/Views`, `Favorites`, `CustomFunctions`, `Custom` and `ExperimentDefinitions` there). This file was committed with
   `git add -f`. The plan's layout (`Resources/Traceability/`, `Resources/Notebooks/`, `credible-process.yaml` beside them) needs
   negation lines such as `!/Resources/Traceability/`, `!/Resources/Notebooks/`, `!/Resources/planning/` after line 37 (P1), or
   `csp modelica init` must warn when its output paths are ignored (P5).

## Appendix A. Classes, family, and regression cases that instantiate them

"Cases" counts the cases that instantiate the class, or extend an MC/DC `Base` that does. Functions called through an
`import` alias in `FunctionChecks` are counted; functions called only from inside library classes are not.

| Class (in `IndustrialControlSystems`) | Family | Cases | Self-checking |
|---|---|---|---|
| `Controllers.D` | pid-controllers | 21 | 19 |
| `Controllers.I` | pid-controllers | 26 | 26 |
| `Controllers.P` | pid-controllers | 21 | 19 |
| `Controllers.PD` | pid-controllers | 21 | 18 |
| `Controllers.PI` | pid-controllers | 30 | 25 |
| `Controllers.PID` | pid-controllers | 26 | 21 |
| `Controllers.Interfaces.Controller` | pid-controllers | 0 | 0 |
| `Controllers.Digital.PID_2dof` | digital-pid | 15 | 11 |
| `Controllers.Digital.PID_2dof_TDO` | digital-pid | 12 | 11 |
| `Controllers.Digital.PID_2dof_TDO_FullyEventBased` | digital-pid | 12 | 11 |
| `Controllers.Digital.Interfaces.Controller` | digital-pid | 0 | 0 |
| `Controllers.AutoTuning.ATPIrelayNCdigital` | autotuning | 9 | 7 |
| `Controllers.AutoTuning.ATPIrelayNCmixedMode` | autotuning | 9 | 7 |
| `Controllers.Interfaces.Block` | blocks-relays | 0 | 0 |
| `Controllers.Blocks.ComplexPoles` | blocks-relays | 5 | 4 |
| `Controllers.Blocks.FO` | blocks-relays | 6 | 4 |
| `Controllers.Blocks.I` | blocks-relays | 6 | 4 |
| `Controllers.Blocks.LeadLAG` | blocks-relays | 6 | 4 |
| `Controllers.Blocks.P` | blocks-relays | 6 | 4 |
| `Controllers.Logic.Relay` | blocks-relays | 3 | 2 |
| `Controllers.Logic.RelayHysteresis` | blocks-relays | 5 | 4 |
| `LinearSystems.Continuous.ComplexPoles` | linear-continuous | 3 | 1 |
| `LinearSystems.Continuous.Delay` | linear-continuous | 1 | 0 |
| `LinearSystems.Continuous.FirstOrder` | linear-continuous | 2 | 0 |
| `LinearSystems.Continuous.Integrator` | linear-continuous | 1 | 0 |
| `LinearSystems.Continuous.LeadLag` | linear-continuous | 3 | 1 |
| `LinearSystems.Continuous.SmithDelay` | linear-continuous | 0 | 0 |
| `LinearSystems.Continuous.TransferFunction` | linear-continuous | 37 | 21 |
| `LinearSystems.Continuous.TwoPolesTwoZeroes` | linear-continuous | 1 | 1 |
| `LinearSystems.Interfaces.DiscreteBaseBlock` | linear-discrete | 0 | 0 |
| `LinearSystems.Discrete.ComplexPoles` | linear-discrete | 3 | 1 |
| `LinearSystems.Discrete.Delay` | linear-discrete | 1 | 1 |
| `LinearSystems.Discrete.FirstOrder` | linear-discrete | 2 | 0 |
| `LinearSystems.Discrete.Integrator` | linear-discrete | 1 | 0 |
| `LinearSystems.Discrete.LeadLag` | linear-discrete | 2 | 0 |
| `LinearSystems.Discrete.MultiStepsDelay` | linear-discrete | 2 | 1 |
| `LinearSystems.Discrete.TransferFunction` | linear-discrete | 9 | 8 |
| `LinearSystems.Discrete.TwoPolesTwoZeroes` | linear-discrete | 1 | 1 |
| `LinearSystems.Discrete.Functions.f1Pole` | linear-discrete | 1 | 1 |
| `LinearSystems.Discrete.Functions.f1p1z` | linear-discrete | 1 | 1 |
| `LinearSystems.Discrete.Functions.f2p2z` | linear-discrete | 0 | 0 |
| `LinearSystems.Discrete.Functions.fCmplx` | linear-discrete | 1 | 1 |
| `LinearSystems.Discrete.Functions.fDerivator` | linear-discrete | 1 | 1 |
| `LinearSystems.Discrete.Functions.fIntegrator` | linear-discrete | 1 | 1 |
| `LinearSystems.Discrete.Types.discrMethod` | linear-discrete | 131 | 126 |
| `Logical.Timers.Timer_OffDelay` | timers-counters | 3 | 2 |
| `Logical.Timers.Timer_OffDelay_Fedge` | timers-counters | 3 | 2 |
| `Logical.Timers.Timer_OffDelay_Redge` | timers-counters | 3 | 2 |
| `Logical.Timers.Timer_On` | timers-counters | 3 | 2 |
| `Logical.Timers.Timer_On_Redge` | timers-counters | 3 | 2 |
| `Logical.Timers.Functions.fallingEdge` | timers-counters | 1 | 1 |
| `Logical.Timers.Functions.hold` | timers-counters | 1 | 1 |
| `Logical.Timers.Functions.odt` | timers-counters | 1 | 1 |
| `Logical.Timers.Functions.odts` | timers-counters | 1 | 1 |
| `Logical.Timers.Functions.positiveEdge` | timers-counters | 1 | 1 |
| `Logical.Timers.Functions.risingEdge` | timers-counters | 1 | 1 |
| `Logical.Timers.Functions.tim` | timers-counters | 1 | 1 |
| `Logical.Counter.Counter` | timers-counters | 3 | 1 |
| `Logical.Counter.Functions.count` | timers-counters | 1 | 1 |
| `Logical.LogicalOperations.And` | logic-comparisons | 4 | 3 |
| `Logical.LogicalOperations.FlipFlopSR` | logic-comparisons | 4 | 3 |
| `Logical.LogicalOperations.Nand` | logic-comparisons | 1 | 1 |
| `Logical.LogicalOperations.Nor` | logic-comparisons | 1 | 1 |
| `Logical.LogicalOperations.Not` | logic-comparisons | 3 | 2 |
| `Logical.LogicalOperations.Or` | logic-comparisons | 4 | 3 |
| `Logical.LogicalOperations.Xnor` | logic-comparisons | 1 | 1 |
| `Logical.LogicalOperations.Xor` | logic-comparisons | 4 | 3 |
| `Logical.LogicalOperations.Functions.And` | logic-comparisons | 1 | 1 |
| `Logical.LogicalOperations.Functions.Not` | logic-comparisons | 1 | 1 |
| `Logical.LogicalOperations.Functions.Or` | logic-comparisons | 1 | 1 |
| `Logical.LogicalOperations.Functions.SR` | logic-comparisons | 1 | 1 |
| `Logical.LogicalOperations.Functions.Xor` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.RealType.Equal` | logic-comparisons | 2 | 1 |
| `Logical.Comparisons.RealType.Great` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.RealType.GreatEq` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.RealType.Less` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.RealType.LessEq` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.RealType.NotEqual` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.IntegerType.Equal` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.IntegerType.Great` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.IntegerType.GreatEq` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.IntegerType.Less` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.IntegerType.LessEq` | logic-comparisons | 1 | 1 |
| `Logical.Comparisons.IntegerType.NotEqual` | logic-comparisons | 1 | 1 |
| `MathOperations.RealType.Add` | math-operations | 4 | 4 |
| `MathOperations.RealType.Div` | math-operations | 4 | 4 |
| `MathOperations.RealType.Expression` | math-operations | 5 | 5 |
| `MathOperations.RealType.Mult` | math-operations | 4 | 4 |
| `MathOperations.RealType.Pow` | math-operations | 5 | 5 |
| `MathOperations.RealType.Sub` | math-operations | 4 | 4 |
| `MathOperations.RealType.Functions.toFixedPoint` | math-operations | 1 | 1 |
| `MathOperations.IntegerType.Add` | math-operations | 1 | 1 |
| `MathOperations.IntegerType.Div` | math-operations | 1 | 1 |
| `MathOperations.IntegerType.Expression` | math-operations | 2 | 2 |
| `MathOperations.IntegerType.Mod` | math-operations | 1 | 1 |
| `MathOperations.IntegerType.Mult` | math-operations | 1 | 1 |
| `MathOperations.IntegerType.Pow` | math-operations | 1 | 1 |
| `MathOperations.IntegerType.Sub` | math-operations | 1 | 1 |
| `MathOperations.RealType.Functions.f` | signals | 1 | 1 |
| `MathOperations.RealType.Functions.fSmoothStep` | signals | 1 | 1 |
| `MathOperations.RealType.Signals.SmoothStep` | signals | 1 | 0 |
| `MathOperations.RealType.Signals.SmoothStepSignal` | signals | 1 | 0 |
| `MathOperations.RealType.Signals.SmoothThooth` | signals | 0 | 0 |
| `MathOperations.RealType.Signals.SmoothThoothSignal` | signals | 0 | 0 |
| `MathOperations.RealType.Signals.SmoothTooth` | signals | 1 | 0 |
| `MathOperations.RealType.Signals.SmoothToothSignal` | signals | 1 | 0 |
| `MathOperations.RealType.Signals.noiseGen` | signals | 2 | 1 |
| `LinearSystems.Interfaces.BaseBlock` | interfaces | 0 | 0 |
| `Controllers.Interfaces.BaseBlock` | interfaces | 0 | 0 |
| `MathOperations.RealType.Interfaces.RealNinOperation` | interfaces | 0 | 0 |
| `MathOperations.RealType.Interfaces.RealSimpleOperation` | interfaces | 0 | 0 |
| `MathOperations.IntegerType.Interfaces.IntNinOperation` | interfaces | 0 | 0 |
| `MathOperations.IntegerType.Interfaces.IntSimpleOperation` | interfaces | 0 | 0 |
| `Logical.Timers.Interfaces.BaseResidualTimer` | interfaces | 0 | 0 |
| `Logical.Timers.Interfaces.BaseTimer` | interfaces | 0 | 0 |
| `Logical.LogicalOperations.Interfaces.LogicalBlock` | interfaces | 0 | 0 |
| `Logical.LogicalOperations.Interfaces.LogicalBlock2x2` | interfaces | 0 | 0 |
| `Logical.Counter.Interfaces.BaseCounter` | interfaces | 0 | 0 |
| `Logical.Comparisons.RealType.Interfaces.RealComparison` | interfaces | 0 | 0 |
| `Logical.Comparisons.IntegerType.Interfaces.IntComparison` | interfaces | 0 | 0 |
| `MathOperations.RealType.Functions.GeneralFunction` | interfaces | 0 | 0 |
| `MathOperations.RealType.Functions.GeneralReScalingFunction` | interfaces | 0 | 0 |
| `MathOperations.IntegerType.Functions.GeneralFunction` | interfaces | 0 | 0 |

## License

This file is part of the IndustrialControlSystems repository and is distributed under the library's BSD 3-Clause License;
see [LICENSE.md](../../LICENSE.md).
