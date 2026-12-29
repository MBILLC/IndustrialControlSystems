---
name: industrial-control-systems
description: >
  Use when CHOOSING, CONFIGURING or WIRING blocks of the IndustrialControlSystems Modelica library
  (Bonvini/Leva, Politecnico di Milano; MBILLC/IndustrialControlSystems 2.0.6): P/PI/PD/PID controllers with
  tracking, bias, anti-windup and gain scheduling, digital 2-dof PIDs with manual/forbid modes and
  time-division output, relay PI autotuners, linear systems, relays, timers, counters, logic,
  fixed-point math; or when a loop built from them misbehaves (no saturation, windup, bump or
  derivative kick at start, events every 0.1 s, autotuning never ends). Usage, not equation
  authoring. Triggers: "IndustrialControlSystems", "CSmin", "CSmax", "AntiWindup", "CS_start",
  "useTS" tracking, "useBIAS", "useGS", "Tt", "PID_2dof", "TDO", "ATPIrelayNC", "ATreq",
  "discrMethod", "Ts=0" continuous vs digital, "pre(u)" in a when sample(), "Discrete.Delay",
  "MultiStepsDelay", "TwoPolesTwoZeroes", "FixedPoint", "Timer_On", "FlipFlopSR", the `Tests`
  library, a loop, cascade, Smith predictor or decoupler from this library.
metadata:
  layer: "3"
---

# IndustrialControlSystems — Usage, Defaults and Failure Signatures

How to configure the IndustrialControlSystems (ICS) blocks so that they behave like the industrial
controller you mean, and the places where a default or a continuous/discrete inconsistency gives a
different loop than you think. Every entry names the mechanism and the class, so it transfers to
blocks not listed. ICS's value over `Modelica.Blocks.Continuous.LimPID` is the industrial feature
set — tracking, bias, bumpless start, autotuning, incremental digital PIDs, PLC-style logic — and
**one block that is continuous (`Ts=0`) or sampled (`Ts>0`) by a single parameter**, so a loop can
be designed in continuous time and checked as the digital implementation without rewiring.

Grounded on IndustrialControlSystems **2.0.6** (MBILLC), MSL 4.1.0. Everything below was read
from the source. The source of this skill is the library's
`IndustrialControlSystems/Resources/skills/industrial-control-systems`.

Where the continuous and discrete branches of one block differ, that is stated — they are **not**
always equivalent.

## 0. How to work with this skill

1. Copy a library example first. Find which ones use a block:
   ```bash
   python3 scripts/find_examples.py <checkout>/IndustrialControlSystems <checkout>/Tests Controllers.PI --mods
   ```
   (Give both roots: the examples are in the separate library `Tests`.)
   Map of the examples worth copying is in §8.
2. For any block you instantiate, **set `Ts` explicitly** (§1) and decide `AntiWindup` explicitly (§2).
3. Before trusting a closed-loop result, check t = 0: the start of `CS` (§3; the digital PIDs and
   the autotuners ignore `CS_start`) and the derivative kick at a set-point step (§4.2) are where
   this library most often differs from what was intended.
4. Check the version, in the directory that holds `IndustrialControlSystems/`:
   `grep -o 'version="[0-9.]*"' IndustrialControlSystems/package.mo`. This skill describes 2.0.6;
   on another version read the class source before relying on a statement here.

---

## 1. `Ts`: continuous or sampled, and the defaults differ by package

Where a block has both a continuous and a sampled branch, `Ts>0` selects the `when sample(0,Ts)`
branch (`Ts` is `Evaluate=true` on the controllers, so this is structural there). Some blocks are
**sampled only** and need `Ts>0`: `LinearSystems.Discrete.*`, `Logical.Timers.*`,
`Logical.Counter.*`, `LogicalOperations.FlipFlopSR`, `Controllers.Digital.*`, the autotuners.
**The default is not the same across packages:**

| Package / base class | `Ts` default | Meaning of default |
|---|---|---|
| `Controllers.P/PI/PD/PID/I/D` (`Controllers.Interfaces.Controller`), `Controllers.Logic.Relay*` (`Controllers.Interfaces.BaseBlock`) | `0` | continuous |
| `Controllers.Blocks.*` (`Controllers.Interfaces.Block`) | no `Ts` | continuous only |
| `Controllers.Digital.*` (`Controllers.Digital.Interfaces.Controller`) | `0` | **invalid** — digital-only algorithms run `when sample(0,Ts)`; an assertion stops the run, so **always set `Ts>0`** |
| `Controllers.AutoTuning.*` | `0` | invalid — asserts `"Ts MUST be >0"` |
| `LinearSystems.Discrete.*` (`LinearSystems.Interfaces.DiscreteBaseBlock`) | `0.01` | sampled at 100 Hz |
| `Logical.Timers.*`, `Logical.Counter.*` | `0.01` | sampled |
| `Logical.Comparisons.*`, `Logical.LogicalOperations.*` (incl. `FlipFlopSR`), `MathOperations.RealType.*`, `MathOperations.IntegerType.*` | **`0.1`** | **sampled at 10 Hz** |

**Consequence:** a `Logical.Comparisons.RealType.Great` or a `MathOperations.RealType.Add` dropped
into a continuous loop silently samples and holds its output every 0.1 s — a 0–100 ms delay and
an event every 100 ms. In a model with fast dynamics this is both wrong and slow. Set `Ts=0`
(comparisons, logical operations and math blocks support it — except `FlipFlopSR`, which is
sampled only) unless the PLC scan time is the point. A `Ts` of 0 or less in a sampled-only block stops the run
with an assertion that names `Ts`.

Further sampling semantics:
- The sampled branches read inputs inside the `when` — that is sample-and-hold of SP and PV at
  each tick, with **no anti-alias filter**. Add one if the PV is noisy.
- **`pre(x)` inside `when sample()` is the left limit of x at the instant.** For a discrete
  (held) x that is the value of the previous sample; for a **continuous** x it is the current value,
  `pre(u) == u`. The `LinearSystems.Discrete` blocks and the sampled `Controllers.I`, `D`, `PD`, `PID`
  therefore store the input in a discrete variable at each sample (`u_s = u`, `SP_s`, `PV_s`) and use
  its `pre()` as u[n−1]; the first sample's history is the initial input, and `Delay` outputs
  `y_start` during the first period. Write your own sampled blocks the same way.
- `bias` enters the discrete controllers as `pre(bias)`: for a continuous bias that is its current
  value at the sample (not one sample late).
- **Bias increments:** the sampled `I` and the digital PIDs sample the bias (`bias_s`, `bs`; `bs` starts
  at 0, so a constant bias enters a digital PID in full at the first sample).
- `Controllers.Logic.Relay` sampled tests `pre(u) >= Th`, which for a continuous u is the sampled u
  — no extra delay over sample-and-hold.
- **`Modelica.Blocks.Discrete.ZeroOrderHold` outputs `pre(ySample)`** (an infinitesimal delay that
  breaks algebraic loops). A block that samples at the same instants as the hold reads the
  *previous* held value: one extra sample in the chain. ICS blocks sample their input themselves;
  connect the continuous signal directly, or offset the hold (`startTime = Ts/2`).
- The sampled linear blocks offer `method = discrMethod.FE | BE | TU` (Forward Euler, Backward
  Euler — the default — and Tustin) in `Controllers.Interfaces.Controller` and
  `LinearSystems.Interfaces.DiscreteBaseBlock`. Tustin is closest to the continuous block in
  phase; FE can be unstable for `Ts` comparable to the fastest time constant.
- `Controllers.Digital.*` are **only** digital (incremental/velocity form via an `algorithm`); they
  are not the `Ts>0` branch of `Controllers.PID` and have different defaults (§5).

Applications to compare the two representations: `Applications.ControlProblems.PI_ContinuousVsDigital`,
`Tests.LinearSystems.Basic*`, `Tests.LinearSystems.ComparisonTFunction`.

## 2. Saturation and anti-windup: `CSmin`/`CSmax` do nothing unless `AntiWindup=true`

In `Controllers.Interfaces.Controller` (and `Controllers.Interfaces.Block` for `Controllers.Blocks`
with `Ymin`/`Ymax`), `AntiWindup=false` is the default and **then the output is not limited at
all** — `CSmin=0`, `CSmax=1` are ignored, and the `satHI`/`satLOW` outputs (`useSAT=true`) stay
false forever. `AntiWindup=true` both clamps the output and enables the anti-windup mechanism.
So: an actuator command in 0…1 needs `AntiWindup=true`; otherwise the plant receives values
outside its range. With `AntiWindup=true` swapped limits (`CSmin > CSmax`, `Ymin > Ymax`) stop the run with an
assertion; the two time-division-output PIDs check the order always. The autotuners follow the same rule in PI mode, and `ATPIrelayNCmixedMode` also
limits `TR` while tracking with `AntiWindup=true`.

How each controller winds down, which matters when choosing the gains (controller tuning, design).
This is design iteration, not tuning of a plant model; see `iterate-plant-design`.
- **`PI`** is the automatic-reset (positive-feedback) realisation: `cs = sat(FBout + Kp·e)`,
  `Ti·der(FBout) = cs − FBout`, `CS = sat(cs + bias)` (bias outside the reset loop). The saturation sits *inside* the loop, so with `AntiWindup=true`
  there is no windup at all and no extra parameter. This is the cleanest anti-windup in the library.
- **`PID`** uses back-calculation: `der(Iaction) = Kp/Ti·e + (cs − satin)/Tt`, with
  `Tt = max(1e3*eps, sqrt(Ti*Td))` by default. With the default `eps=0.1` that is
  **`Tt ≥ 100 s`** (the default scales with `eps`) whatever `Ti` and `Td` are — far slower than the integrator for any loop
  with `Ti` of seconds, so the PID still winds up badly. The parameter's own description says
  `Td < Tt < Ti`; **set `Tt` explicitly**, e.g. `Tt=sqrt(Ti*Td)` (or `≈Ti/2` for small `Td`).
  This default is the single most important trap in the library.
- `I`, `D`, `PD`, `P` clamp the output; `I` and the `Controllers.Blocks` integrators/first orders
  use the `eps`-fast pull-back `der(Y) = … + (y − Y)/eps`.
- **Continuous `Controllers.I` with `useBIAS`:** the pull-back is `((CS − bias) − Iout)/eps`, so
  the bias does not make the integrator drift.
- Cascades: connect the inner controller's `satHI`/`satLOW` to the outer **digital** PID's
  `Finc`/`Fdec` (`useForbid=true`), so the outer loop stops pushing the set point further in the
  saturated direction — `Applications.ControlProblems.CascadeAntiWindup` ("external lock").

## 3. Start-up: where `CS` begins at t = 0

`sat(x)` = `max(CSmin, min(CSmax, x))`, applied only with `AntiWindup=true`.

| Block | Initial output | Mechanism |
|---|---|---|
| `Controllers.P` | `Kp·(SP−PV) + bias` (saturated if `AntiWindup`) | no state |
| `Controllers.PI` | **`sat(CS_start)`**, also with a gain schedule | `FBout(0) = sat(CS_start) − bias − Kp_act·(SP−PV)` (sampled: `pre(FBout)`) |
| `Controllers.PI`, `initFromFBstart=true` | reset state `FBstart` (default 0) plus P term and bias, **not** `CS_start` | `FBout(0) = FBstart` (sampled: `pre(FBout)`) |
| `Controllers.I` | `sat(CS_start)`; sampled: `CS_start` plus one integration step | `Iout(0) = sat(CS_start) − bias`; sampled `pre(CS) = sat(CS_start)` |
| `Controllers.D` | `sat(CS_start)`; sampled one filter step later | `Fin(0) = (SP−PV) − (sat(CS_start) − bias)/N` |
| `Controllers.PD` | `sat(CS_start)`; sampled one filter step later | `Fin(0) = Kp·(1+N)·(SP−PV) + bias − sat(CS_start)` |
| `Controllers.PID` | `sat(CS_start)`; derivative action 0 at t=0 (no kick for a constant error); sampled: states set one sample before t=0 | `Iaction(0) = sat(CS_start) − bias − Kp·(b·SP−PV)`, `Fder(0) = Kp·N·(c·SP−PV)` |
| `Controllers.Digital.PID_2dof*` | **ignores `CS_start`**: the discrete `cs` starts at its default 0 and moves by increments | velocity form |
| `ATPIrelayNC*` | **ignores `CS_start`**; `Kp`, `Ti` are only the initial tuning; integral starts at 0 | |

In `PI` and `PID` the inner clamp acts before the bias is added: with `AntiWindup=true` and a bias,
`CS(0) = sat(CS_start)` only while `sat(CS_start) − bias` is within the limits (read, not simulated).

Practical rules:
- To start a loop at a steady operating point, set `CS_start` to the operating value (`P` has
  none: use the bias), or feed the operating point through `useBIAS` / `BIAS`, or hold the
  controller in tracking (`useTS`, `TS=true`, `TR=operating value`) until the plant has initialised.
- With the digital PIDs and the autotuners `CS_start` does not set the initial output — a plant
  initialised in steady state gets a bump at t = 0. Use bias or tracking.

## 4. Controller details that change the loop

### 4.1 Tracking (`useTS=true`: inputs `TR`, `TS`)
With `TS=true` **every controller outputs `CS = TR`** (saturated if `AntiWindup`; the continuous `I` without `AntiWindup` reaches `TR` after an `eps` lag, `eps*der(Iout) = TR - bias - Iout`), without the
bias. The integral state follows the value that gives `TR` on release — `PID`:
`Iaction + eps·der(Iaction) = sat(TR) − bias − P − D`; `PI`: `FBout` toward `sat(TR) − bias − Kp_act·(SP−PV)`
with time constant `eps`; `I`: `TR − bias`; the autotuners in PI mode likewise — so after a few `eps`
(default 0.1 s; 0.001 in `Controllers.Blocks`) the **release is bumpless**, continuing from `TR` with
only integral action. The digital `PID_2dof` controllers are incremental and always bumpless. `P`,
`PD`, `D` have no integral state and step from `TR` to their control law on release: release only
when the error is small, or ramp `TR` first.

### 4.2 `PID`: two degrees of freedom and the derivative kick
`CS = Kp·[(b·SP − PV) + (SP−PV)/(s·Ti) + s·Td/(1+s·Td/N)·(c·SP − PV)]`, defaults `Kp=5, Ti=1,
Td=1, N=10, b=1, c=1`. With `c=1` a set-point step produces a derivative spike of `Kp·N·c·ΔSP` —
50× the step with defaults. At t = 0 the filter starts in steady state (`Fder(0) = Kp·N·(c·SP−PV)`):
no kick for a constant initial error. Industrial
practice and the digital PIDs' default: **`c=0`** (derivative on measurement). `b<1` softens the
proportional kick. `Td=0` removes the D path structurally (`Evaluate=true`).

### 4.3 Gain scheduling (`useGS=true`)
`P` gets input `Kp_GS`, `PI` gets `Kp_GS` and `Ti_GS`, `I` gets `T_GS`. Both branches use the
scheduled values (`Kp_act`, `Ti_act`, `T_act`; sampled: read at each sample), and a scheduled `PI`
starts at `CS_start`. The active integral time of `PI` (`Ti`, or `Ti_GS`) must stay greater than 0 during the
whole run, or an assertion stops it. `PID`, `PD`, `D` have no
gain-scheduling inputs (`useGS` is inherited but inert).

### 4.4 `PD` and `D`
`Controllers.PD` is `CS = Kp·[(SP−PV) + sTd/(1+sTd/N)·(SP−PV)] + bias`, starting at `CS_start`
(§3). Measured with `Kp=2`: steady output 2 for e = 1; a set-point step kicks to `Kp·(1+N)` and
decays to `Kp·e`. Continuous with `Td=0` it is `P`: no state, and `CS_start` has no effect. `Controllers.D` is
derivative-only by design. `N` must be greater than 0 in `PID`, `PD` and `D` (assert).

### 4.5 Defaults are demo values
`Kp=5`, `Ti=1`, `Td=1` on the analog controllers; `Kp=1`, `Ti=10`, `Td=0`, `N=5`, `c=0` on the
digital ones. Neither is a tuning; set every gain. This is design iteration, not tuning of a plant
model; see `iterate-plant-design`. `Applications.TransferFunctions.TypicalTF` provides the classic
benchmark processes (integrator, integrator+delay, first order, FOPDT, fast/slow, overshooting, …)
to check the gains against before using them on the real plant model.

## 5. Digital PIDs (`Controllers.Digital.PID_2dof`, `PID_2dof_TDO`, `PID_2dof_TDO_FullyEventBased`)

- Incremental (velocity) algorithm: each sample adds `Δcs = ΔP + ΔI + ΔD + Δbias` to `pre(cs)`.
  Windup is limited by the clamp because the increment is applied to the clamped previous
  output — but only with `AntiWindup=true`.
- Extra modes (interface `Controllers.Digital.Interfaces.Controller`): `useMAN` → `MAN`, `CSinc`
  (manual has priority over tracking; `CS += CSinc` each sample); `useForbid` → `Finc`, `Fdec`
  (block increments/decrements — "external locks" for cascades and split range). There is no
  `CSdec` input: decrement with a negative `CSinc`.
- Asserted: `Ti > 0`, `N > 0`, `Td >= 0`, and `TDsteps >= 1` in `PID_2dof_TDO`.
- **TDO** (time-division output): `CS` is a PWM between `CSmin` and `CSmax`, the duty cycle
  proportional to the PID output. `PID_2dof_TDO` samples at `Ts/TDsteps` (`TDsteps=100`), which
  makes simulations slow; `PID_2dof_TDO_FullyEventBased` produces the same PWM with at most two
  events per `Ts` — prefer it. With `CSmin = CSmax` the output is constant. `TestPID_TDO` vs `TestPID_TDOe` compare the two.

## 6. Relay autotuners (`Controllers.AutoTuning.ATPIrelayNCdigital`, `ATPIrelayNCmixedMode`)

Method (Leva & Bonvini 2011, shipped as `Resources/References/EffHybPITuning.pdf`): on a rising
edge of `ATreq`, a relay with an integrator in cascade replaces the PI; the loop oscillates where
the process phase is −90°; after at least `nOxMin` oscillations whose period changes by less than
`permOxPeriodPerc` %, it computes `Pox = π²·ΔPV/(8·ΔCS)`, `Ti = tan(pm)/ωox`,
`K = tan(pm)/(Pox·√(1+tan²(pm)))` and switches back to PI with the new `K`, `TI` (discrete
variables; the parameters `Kp`, `Ti` are only initial values). Period test:
`period>0 and nOx>=nOxMin and abs(period−pre(period)) < permOxPeriodPerc/100·period`. The return
to PI is **bumpless**: `digital` sets `CSi := cs − bias − K·e − K·Ts/TI·e`, `mixedMode` reinitialises
its reset state to `CSat − bias − K·(SP−PV)` and starts the relay from the last `CS`.

**Choosing pm and slope is controller tuning (design). This is design iteration, not tuning of a plant model; see `iterate-plant-design`.**
State this, with the pointer, whenever you advise on `pm` or `slope`.

Traps:
- **`ATreq` must be connected and driven, and `Ts>0` set** (`useAT` is final `true`; the default
  `Ts=0` is invalid): a `BooleanPulse` or `BooleanStep` gives the rising edge that starts the
  test. Check both first when a tuner misbehaves.
- **During the test `CS` ramps at ±`slope` per second with no limit** — it is not clamped to
  `CSmin`/`CSmax` in AT mode. Pick `slope` so the excursion stays inside the actuator range
  (the paper uses `slope=0.1`; the library default is 1).
- **No abort.** If PV never crosses SP (load too large, actuator saturates in the plant, slope
  too small for the disturbance) or the period never settles (noise, nonlinearity), the tuner
  stays in AT mode for the rest of the run — in both tuners the test ends only on success.
  Check `iMode` at the end of the run: 0 = PI; AT is 1 in `digital`, 1 (init) or 2 (run) in
  `mixedMode`.
- The tuned loop's crossover is the oscillation frequency `ωox`; the phase margin `pm` holds, but
  overshoot is not directly controlled — the paper notes this is worse with resonances above
  crossover (mechanical systems).
- `mixedMode` (continuous PI, digital tuner) gives the same tuning with far fewer steps (paper:
  3 908 vs 24 007 steps over 240 s). Prefer it in plant studies; use `digital` to replicate a
  real device's scan.

## 7. Linear systems, relays, logic, math

- `LinearSystems.Continuous.TransferFunction(num, den)`: coefficients in descending powers of s
  (as in MSL); asserts `size(den) ≥ size(num)` ("not proper"). Initialization is opt-in with three
  independent flags `initOutput` (`y=y_start`), `initSteadyOutput` (`der(y)=0`),
  `initSteadyState` (`der(w)=0`); with none set there are **no** initial equations (the states
  start from tool defaults) — set one. `FirstOrder` defaults `tau=2`, `mu=1`.
  `Discrete.TransferFunction` has the same flags; they set the discrete states before the first
  sample (`pre(w)`, `pre(Y[1])`), and the update divides by the state's denominator coefficient.
- `Continuous.LeadLag`: `y_start` is the lag state (`y(0) = mu·T1/T2·u(0) + y_start`) unless
  `initOutput=true`, which makes it the initial output.
- `Continuous.Delay(T)` = `delay(u,T)`; `SmithDelay(T)` = `u − delay(u,T)`, the Smith predictor's
  model-mismatch term (`Applications.ControlProblems.SmithPredictor`). `Discrete.MultiStepsDelay`
  delays N samples, default `N=1` (= `Delay`).
- `Continuous.TwoPolesTwoZeroes` (mu(1+sT1)(1+sT2)/(s(1+sT3)), defaults `T1=4`, `T2=2`, `T3=10`,
  asserts `T2 ≠ T3`) integrates `u` (`der(h) = u`).
- `Discrete.ComplexPoles.dy_start` is the initial slope (`pre(y_pre1) = y_start − dy_start·Ts`), as in
  the continuous block.
- `LinearSystems.Discrete.Functions`: `f1Pole`, `f1p1z`, `fIntegrator`, `fCmplx`, `f2p2z` match the
  textbook BE/FE/TU recurrences. `fDerivator` uses its gain `k` and asserts `alpha > 0 and Ts > 0`:
  a pure derivative has no Forward Euler realisation.
- `Controllers.Blocks.{P, I, FO, LeadLAG, ComplexPoles}`: process-like blocks with tracking and
  limiter, for building plant stand-ins or controller pieces; `Ymin`/`Ymax` act only with
  `AntiWindup=true` (§2). In tracking, `Blocks.ComplexPoles` follows `TR` through a critically damped
  lag with time constant `eps` (`tr = Y + 2·eps·dY + eps²·der(dY)`).
- **Time constants and natural frequencies must be greater than 0** (assert) in `Controllers.I`, `Controllers.Blocks` and
  `LinearSystems`; `eps` too. Model an unstable pole with `LinearSystems.Continuous.TransferFunction`. `xi` of every
  `ComplexPoles` block must be 0 to 1 (assert): `xi > 1` is two real poles, so use two first-order blocks in series or a
  `TransferFunction`.
- `Controllers.Logic.Relay(Th)` has **no hysteresis** — in continuous time it chatters on a noisy
  or slowly crossing signal. `RelayHysteresis` defaults `ThL = ThH = 0`, i.e. also no hysteresis;
  set `ThL < ThH` (`ThL > ThH` is refused). `initState` sets the starting state.
- `Logical.Timers` (sampled, `Ts=0.01` by default); the names are not IEC 61131-3's. `Timer_On` is a
  **pulse** timer (`Q` true for `PV` s after the rising edge of `S`, while `S` stays true;
  `Timer_On_Redge` continues if `S` falls). `Timer_OffDelay` is the IEC **on-delay (TON)** (`Q` true
  `PV` s after the rising edge, while `S` is true); `_Redge` keeps timing if `S` falls, `_Fedge`
  starts on a falling edge. `S` is sampled inside the `when` and an edge is two consecutive samples
  that differ, so a pulse that starts and ends between two samples (shorter than `Ts`) is not seen. Residual time `tr` (delay timers, IEC):
  `PV` minus elapsed while counting, 0 once `Q`, `PV` while idle; `Timer_On*`: `PV` minus elapsed
  while `Q`, else 0.
- `Logical.Counter.Counter` (`Max=999` modulus) is PLC-style, sampled at `Ts=0.01` by default.
- `LogicalOperations.FlipFlopSR` (sampled only, `q_start=false`): **reset-dominant** by default —
  `S=R=true` gives `Q=false` (IEC `RS`). `setDominant=true` gives the IEC `SR` (set wins).
- `MathOperations.RealType.*` with `FixedPoint=true`, `Nbit` (default 16),
  `scaleFactor` (default 1, must be greater than 0) emulate fixed-point arithmetic of a PLC/µC, with an overflow assert.
  `toFixedPoint` rounds half away from zero; fixed-point `RealType.Div` rounds the quotient to the
  output scale.
  `Applications.ProcessControl.LevelControl` uses it to size `Nbit`/`scaleFactor` for the
  level measurement (24 bits needed, because the pressure variation is small against its
  absolute value). `Expression` takes the user function by `redeclare function f = …`
  (`g` optionally rescales); `fname` is only the icon label.
- `RealType.Pow` asserts `abs(u1) >= Modelica.Constants.eps or u2 > 0`: only a base below `eps` with exponent ≤ 0 stops
  the run. `Signals.noiseGen` (`amp=0.01`, filter `Tf=1`) is zero-mean (divides by `2^31 − 1`). `SmoothStepSignal.tin` is unused.
- OpenModelica: the library translates, including the `MathOperations` blocks, `Timer_OffDelay`
  and `Timer_On_Redge`, and all 333 models and blocks of `Tests` check.

## 8. Which example to copy

The examples are in the separate library `Tests` (load it with the library), as `Tests.X.Y` for
package `IndustrialControlSystems.X` (e.g. `Tests.Controllers.Digital.TestPID`); `Applications` is
in the library.
`Tests` also holds **self-checking tests** with a Boolean `passed` (and assertion warnings on
failure): `Tests.LinearSystems.{TwoPolesTwoZeroesContinuous, TwoPolesTwoZeroesDiscrete,
DiscreteDelay}`, `Tests.Logical.Comparisons.{IntegerComparisons, RealComparisons}`,
`Tests.Logical.LogicalOperations.NegatedGates`, `Tests.MathOperations.IntegerOperations`,
`Tests.FunctionChecks` (every library function), `Tests.BugFixes` (regression tests of fixed defects).
Check blocks `Tests.Utilities.Check{Real, Boolean, Integer, RealWhile}` are reusable for new tests.
The **MC/DC tests** are in `Tests.Controllers.MCDC` (187 tests: every controller class) and in
`Tests.Logical.MCDC`, `Tests.MathOperations.MCDC` and `Tests.LinearSystems.MCDC` (60 tests). Each
class has a `Base` with every option off, and one self-checking variant per option change. To
check a configuration of a class, look for its variant there first; the generators are in
`Tests/Scripts`.

| Task | Copy |
|---|---|
| PI loop on a fluid process (MSL Fluid tank, valve, actuator lag) | `Applications.ProcessControl.LevelControl` |
| Cascade (level → flow) | `Applications.ProcessControl.CascadeLevelControl`, `Applications.ControlProblems.CascadeControl` |
| Cascade with external lock / anti-windup across loops | `Applications.ControlProblems.CascadeAntiWindup` |
| Continuous vs digital comparison | `Applications.ControlProblems.PI_ContinuousVsDigital` |
| Autotuning a PI on typical processes / a drive | `Applications.ControlProblems.ATProcessControl`, `Applications.ProcessControl.VelocityDriveControl_AutoTuning`, `Tests.Controllers.AutoTuning.*` |
| Smith predictor | `Applications.ControlProblems.SmithPredictor` |
| 2×2 decoupling | `Applications.ControlProblems.DecoupledControl.{DecoupledControl, NoDecoupledControl, Decoupler}` |
| Noisy sensor: low-pass plus lead-lag phase compensation | `Applications.ControlStrategies.LeadLagFilter` |
| Bias and tracking behaviour of each controller | `Tests.Controllers.Test{P,PI,PD,PID,I,D}_{bias,tracking}` |
| Start-up, bumpless tracking, gain scheduling (self-checking) | `Tests.Controllers.{TestInit_CSstart, TestPID_initCSstart, TestPI_initFromFBstart, TestTracking_bias, TestTracking_bumpless, TestGainScheduling, TestI_biasNoDrift, TestPD_proportional}` |
| Digital PID with manual/forbid/TDO | `Tests.Controllers.Digital.{TestPID, TestPID_TDO, TestPID_TDOe}` |
| Benchmark processes for checking controller gains | `Applications.TransferFunctions.TypicalTF` |
| Timers, counters, flip-flops | `Tests.Logical.Timers.*`, `Tests.Logical.Counter.*`, `Tests.Logical.LogicalOperations.FlipFlop`, `Tests.BugFixes.{TimerOnEdgeBetweenSamples, FlipFlopSRDominance}` |

## 9. Symptom → mechanism → fix

| Symptom | Mechanism | Fix |
|---|---|---|
| actuator command outside 0…1 although `CSmin=0, CSmax=1` | `AntiWindup=false` (default) disables clamping | `AntiWindup=true` |
| PID overshoots badly after saturation | back-calculation `Tt` defaults to ≥100 s | set `Tt` (≈`sqrt(Ti·Td)`, between `Td` and `Ti`) |
| huge `CS` spike at a set-point step | derivative on error with `c=1`: `Kp·N·c·ΔSP` | `c=0`, ramp the set point |
| bump at t=0 despite `CS_start` | digital PIDs and autotuners ignore `CS_start`; `PI`/`PID` with `AntiWindup` and `sat(CS_start) − bias` outside the limits (§3) | bias or tracking |
| events every 0.1 s, slow run, staircase signals | a comparison/logic/math block at its default `Ts=0.1` | `Ts=0` (not possible for `FlipFlopSR`) |
| run stops with "the sampling time Ts = 0 s must be greater than 0" | `Controllers.Digital.*` left at the default `Ts=0`, or `Ts=0` set on a sampled-only block | `Ts>0` |
| run stops with "the damping ratio xi = … must be between 0 and 1" | `Controllers.Blocks.ComplexPoles` with `xi > 1`: two real poles | two `Blocks.FO` in series, or a `TransferFunction` |
| a model that ran with an older version stops with "… must be greater than 0" | since 2.0.6 time constants, `N`, `eps` and `scaleFactor` are checked | correct the value; an unstable pole goes into a `TransferFunction` |
| run stops with "CSmin ... must not be greater than CSmax" (or `Ymin`, `Ymax`) | swapped limits, or only one limit set: the defaults are 0 and 1 | set both limits |
| gain schedule has no effect | `PID`/`PD`/`D` have no GS inputs | a different structure |
| autotuning never finishes, `iMode` stays 1 (`digital`) or 2 (`mixedMode`) | PV never crosses SP, or period never settles; no abort | larger `slope`, smaller load, filtered PV, check actuator range |
| actuator driven far out of range during autotuning | relay+integrator ramp is not clamped | smaller `slope`, shorter test |
| relay chattering | `Logic.Relay`, or `RelayHysteresis` with `ThL=ThH` | `RelayHysteresis` with `ThL<ThH` |
| transfer function starts at an odd value | no init flag set | `initSteadyState=true` or `initOutput=true` |
| TDO controller makes the run very slow | `PID_2dof_TDO` samples at `Ts/TDsteps` | `PID_2dof_TDO_FullyEventBased` |
| timer never starts on a short `S` pulse | `S` is sampled every `Ts`; a pulse that starts and ends between two samples (shorter than `Ts`) is not seen | `Ts` below the shortest pulse |
| `S=R=true` resets a `FlipFlopSR` | reset-dominant default | `setDominant=true` |
| run stops with "division by zero" from `Pow` | only for `abs(u1)` below `Modelica.Constants.eps` with `u2 <= 0` | keep the base away from 0 |
| `fDerivator` assertion `alpha > 0` | only on a direct call with `alpha=0` (Forward Euler has no pure-derivative realisation); the only library caller, `Discrete.TransferFunction`, passes `alpha=1` | BE or TU |
| one sample too many after a `ZeroOrderHold` | MSL hold outputs `pre(ySample)`; same-instant sampling reads the old value | connect the continuous signal; or offset the hold |

## 10. Literature

- Bonvini, M., Leva, A. (2012). *A Modelica Library for Industrial Control Systems*. Proc. 9th
  Int. Modelica Conference, Munich, doi:10.3384/ecp12076477 (library design; 2nd prize, free
  library award). Abstract: https://2012.international.conference.modelica.org/proceedings/html/pdf/abstract48.pdf
- Leva, A., Bonvini, M. (2011). *Efficient hybrid simulation of autotuning PI controllers*. Proc.
  8th Modelica Conference, Dresden — **ships with the library** at
  `Resources/References/EffHybPITuning.pdf` (§6 method, formulas and step counts).
- Leva, A., Bonvini, M., Maggio, M. (2012). *Object-oriented modelling of industrial PID
  controllers*. IFAC PID'12, IFAC Proceedings Volumes 45(3), 152–157 — consistent continuous/digital
  controller representations and their trade-off (variable-step efficiency vs realistic digital
  operation).
- Library home: https://github.com/MBILLC/IndustrialControlSystems (BSD 3-Clause); site
  https://industrialcontrol.modelbased.cloud. Upstream origin: Bonvini/Leva (Politecnico di Milano),
  https://github.com/mbonvini/IndustrialControlSystems.

## 11. Related skills

- `modelica-library-grounding`: read the installed class and record the library version before instantiating; this skill adds what is specific to IndustrialControlSystems.
- `modelica-standard-library` — `Modelica.Blocks.Continuous.LimPID` (the plain alternative when
  tracking, bias and the industrial form do not matter), MSL Fluid plants used in the applications.
- `buildings-library` — CDL/G36 controllers for HVAC; use ICS for process and drive loops.
- `requirements-verification`, `design-requirement-tests` — when a loop's performance is a requirement.
- `impact-execution-debugging` — the library is checked to compile and run in Modelon Impact.
