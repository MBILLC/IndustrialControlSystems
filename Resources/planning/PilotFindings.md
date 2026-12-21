# Pilot findings: the CMP toolchain and skills applied to IndustrialControlSystems

Workstream P of the library-onboarding plan (credible-process-tools docs/planning/LibraryOnboardingPlan.md),
2026-12-18/19, run unattended by an agent. IndustrialControlSystems (ICS) is the first library other than
RotorDynamics to go through `csp modelica init`, the records, the report kit and the gate. This file lists
every place where the toolchain or the skills needed manual work, assumed RotorDynamics, or broke, and the
choices left to the owner.

> **Correction, 2026-12-21** (owner decisions, credible-process-tools `docs/planning/MathematicalAlgorithmicRole.md`):
> the families now have the role `mathematical-algorithmic`, not `physics`. A missing validation referent does **not** cap
> the level at CL1; that rule was this pilot's invention, never the standard's. For this role verification can reach CL3,
> CL2 and CL3 need a signature, and CL4 needs a comparison with a real product, which is deferred. The recorded levels stay
> CL1 only because signing is on hold. Function packages now hold records, so the functions and the blocks named as gaps
> below are covered, except the response of the discrete ComplexPoles. Three P, I and LeadLAG claims and the one of the
> continuous TwoPolesTwoZeroes were recorded as cross-model but are closed-form; the sampled TransferFunction claim was
> recorded as closed-form but is cross-model. The digital PID claims gave Ts = 0.05 s; their tests run at 0.1 s. The numbers
> below are those of 2026-12-19; the current ones are in the report.

## 0. Outcome

- 11 families (10 physics, 1 structural); every one of the 123 classes outside UserGuide/Applications is in exactly one family.
- 345 records: __CMP_Evidence on 73 classes (174 effects, 215 claims: 208 closed-form, 7 cross-model, 0 validation)
  and __CMP_Establishes on 272 test models (the existing Tests library, MC/DC variants included, plus two new
  self-checking tests for the survey's gaps: Tests.LinearSystems.ContinuousClosedForms and DiscreteClosedForms).
- Report run on Modelon Impact (workspace overnight-ics-credibility), 2026-12-19 05:59-06:46 UTC, shared run by run with
  the RotorDynamics re-run: 272 test runs, every mapped check enabled, evaluated and passed; 215 of 215 claims hold.
  No failing check, so no diagnosis was needed.
- Levels: the 10 physics families CL1 (verification only, as the survey said); interfaces CL1 nominally (structural).
- csp modelica validate, lint, families --lint, report-lint, check (12/12 conformant, 12 open sign-off items) and the
  gate (non-strict): all pass.
- Open human steps, evidence prepared, nothing signed: VerifyAnalysis, VerifyRequirements, VerifyDesignSpecification,
  AssureSimulationSetupQuality, DeriveSimulationSetupQualityVerdict, DecideModelingObjectiveFulfillment
  (DecideModelingObjectiveFulfillment-Output is the open item in each of the 12 records).


## 1. Toolchain (credible-process-tools)

| # | Where | What happened | Status |
|---|---|---|---|
| T1 | `csp modelica init` | Wrote `library.test_models_dir: UserGuide` (its first excluded dir) for ICS, whose tests are the sibling top-level library `Tests`. | Fixed on library-onboarding fb5c8b0: init writes it only for a TestModels/Tests package inside the library; nothing reads it. |
| T2 | validate, records.Context, links, the gate | Scanned only `library.root`: the establishing tests of a library whose tests are a separate library were invisible (validate failed every claim as unestablished). | Fixed in fb5c8b0: `library.test_roots` (read for __CMP_Establishes only). ICS pins it. |
| T3 | `setup-tooling.sh` (from init) | Runs `pip install -e` of the pinned clones into the active environment. With one shared conda env (`credible`) used by several worktrees this silently re-points every other worktree's `credible_process` to the clone. | Worked around: clones checked out under Resources/ without installing. Proposal: install into a per-library venv, or only verify the pin. |
| T4 | report kit, `run()` | Assumes the notebook runs inside the Impact JupyterHub, where the workspace already holds the working tree. From outside (WSL via ~/modelon-auto) nothing uploads the tree, and a run would silently use whatever the workspace held. | Worked around: Resources/Notebooks/ics_impact_sync.py (zip of the two libraries, import into an overnight- workspace). Proposal: a `csp report sync` / kit `upload()` step. |
| T5 | `csp modelica init` | Names the analysis module `<library>_validation.py` (here industrialcontrolsystems_validation.py); the plan and the notebooks wanted `ics_validation.py`. | Renamed by hand; proposal: `--module` option. |
| T6 | `families --propose` | One family per top-level package (controllers, linear-systems, ...), names mixed short and qualified (ICS has 30 short names shared by two or more classes), level CL0, which the schema rejects. | Replaced by the survey's partition by referent; levels set from the runs. |
| T7 | families: role physics | A physics family must have claims, but the functions, types and partial base classes that belong to it cannot hold a record (the validator refuses them). Families.yaml has no way to mark such members. | Accepted: they are listed as structural-by-keyword in report sec 3.11. |
| T8 | role name | "physics" for a control library's behaviour (control laws, discretisation, logic). | Naming only; consider "behaviour". |
| T9 | no record generator | RotorDynamics' records were written by hand. For ICS (73 classes, 215 claims, 272 test models with MC/DC variants) a generator was needed: Resources/Traceability/pilot/write_annotations.py. It reads every check block's tolerance from the test source and evaluates MC/DC enable expressions per variant. A library with a self-checking test convention (check blocks with an accepted bound) could get this generically. | Pilot generator committed for review. |
| T10 | __CMP_Establishes on MC/DC variants | Annotations are not inherited, so every variant (`extends Base(...)`) needs its own record: 250+ files touched. | Accepted; proposal: allow an Establishes record on a Base to name per-variant claims, or a sidecar map. |
| T11 | report-lint run() checks | Only literals whose model constant starts with the library name are checked; ICS's report runs `Tests.*` models, so horizon and tolerance tiers of the test runs are not linted. | Open. |
| T12 | lint EVIDENCE_STALE | The documented placeholder hash for a record written before its run is reported as 73 stale findings, so `lint` and the gate's "one class per file" are red until the runs pass. | Expected by the skill; the lint could name the placeholder state instead of "stale". |
| T13 | Impact sharing | Two reports on one single-worker Impact server: an external flock per notebook part (hours) starved the other report, and a section-wide hold did the same in reverse; flock is not fair. | Fixed in the kit (eece426, 889cf87): CREDIBLE_IMPACT_LOCK held around each Impact call, with a pause after release. ICS sets it when ~/.impact exists. |
| T14 | structural family level | The schema accepts CL1-CL4 only, so a structural family with no evidence must still carry a level; set to CL1 nominally, as RotorDynamics does. | Proposal: allow "n/a" for role structural. |
| T15 | kernel restarts | A restarted report kernel re-runs everything. ics_validation.py keeps a per-test result cache keyed by the hash of both libraries' sources. | Proposal: a kit-level run cache keyed by source. |

## 2. Skills

| # | Skill | Finding |
|---|---|---|
| S1 | se:cmp-modelica-annotations | Effect and claim ids must be unique library-wide, but the examples use class-agnostic names (`sensor.lateral-displacement`); in ICS six controllers share every effect, so ids need a class prefix (`pi-controller.tracking`). State it. |
| S2 | se:cmp-modelica-annotations | "Tolerance holds the accepted bound": ICS's bounds are often conditional on the configuration (`absTol = if Ts > 0 then 0.05 else 1e-3`). The pilot evaluates the expression per establishing variant; the skill should say which form to record. |
| S3 | se:cmp-modelica-annotations | "One effect per mode (Ts = 0 / Ts > 0)" vs MC/DC: a variant that switches mode establishes claims of the other effect; handled by selecting variants by their parameters. Worth an example. |
| S4 | referent-rules | A closed form realised by an MSL TransferFunction in the test is closed-form; an MSL block of the same function (Controllers.Blocks vs Modelica.Blocks) was recorded as cross-model. The boundary between the two is not stated. |
| S5 | sim:industrial-control-systems | Front-matter says 2.0.3, body says 2.0.4 (the installed version). |
| S6 | library-credibility | Assumes the tests are inside the library (TestModels package) and the report runs inside the Impact JupyterHub (see T2, T4). |

## 3. Decisions for the owner

- Identity and signing: credible-process.yaml names Hubertus Tummescheit / Model Based Innovation LLC as library
  owner for the records of a library MBI does not own. Who signs the CMP human steps for ICS?
- ICS is BSD-3-Clause by Bonvini and Leva. No MBI copyright was added to any .mo class; ics_validation.py,
  ics_impact_sync.py and write_annotations.py carry no header. Which notice, if any, should the MBI-authored
  report code carry inside a BSD library?
- (Superseded on 2026-12-21, see the correction at the top.) CL1 is the ceiling: there is no validation referent. A trace from a real PLC or controller running the same
  configuration would be the first validation evidence.
- The 272 stored regression references date from 2.0.1 on dirty trees; they are guards and establish nothing.
  Re-store them on the released library?
- The timers' names differ from IEC 61131-3 (Timer_On is a pulse timer, Timer_OffDelay an on-delay): rename,
  alias or document?
- The gaps of report sec 3.11 (continuous ComplexPoles, the smooth-step/tooth blocks): add tests?

## License

This file is part of IndustrialControlSystems and is distributed under the terms of
[LICENSE.md](../../LICENSE.md).
