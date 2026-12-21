within Tests.MathOperations;
model SmoothSignalBlocks
  "The smooth-step and smooth-tooth blocks pass their parameters and inputs on correctly"
  extends Modelica.Icons.Example;
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep step(
    tin=2, alfa=0.3, yin=1, yfin=4, m=0.5) "Rises from t = 2 s to 9.8 s";
  Utilities.CheckReal chk_step(absTol=1e-8, tStart=0.05, dt=0.1) "smoothProfile started at tin";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStepSignal stepSig(
    alfa=0.4, yin=3, yfin=-1, m=0.8, delay=1.5, tin=7)
    "Falls 1.5 s after each rising edge of ENup (at 3 s and 20 s); tin is not used";
  Utilities.CheckReal chk_stepSig(absTol=1e-8, tStart=0.05, dt=0.1) "smoothProfile started at the last edge plus delay";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth tooth(
    ts=2, td=15, alfa=0.25, yin=1, yfin=3, m=0.4) "Rises from 2 s to 8.25 s, falls from 15 s to 21.25 s";
  Utilities.CheckReal chk_tooth(absTol=1e-8, tStart=0.05, dt=0.1) "Rise minus fall, from smoothProfile";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal toothSig(
    alfa=0.2, m=0.6, wait_s=1, wait_d=0.7) "Rises 1 s after ENup (3 s), falls 0.7 s after ENdown (14 s)";
  Utilities.CheckReal chk_toothSig(absTol=1e-8, tStart=0.05, dt=0.1) "Rise minus fall, from smoothProfile";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothThooth toothOld(
    ts=2, td=15, alfa=0.25, yin=1, yfin=3, m=0.4) "Obsolete name of SmoothTooth, same parameters as tooth";
  Utilities.CheckReal chk_toothOld(absTol=1e-8, tStart=0.05, dt=0.1) "As chk_tooth";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothThoothSignal toothSigOld(
    alfa=0.2, m=0.6, wait_s=1, wait_d=0.7) "Obsolete name of SmoothToothSignal, same parameters as toothSig";
  Utilities.CheckReal chk_toothSigOld(absTol=1e-8, tStart=0.05, dt=0.1) "As chk_toothSig";
  Real toothExp = smoothProfile(time - 2, 0.25, 0.4, 1, 3) + smoothProfile(time - 15, 0.25, 0.4, 3, 1) - 3
    "Expected tooth: 1 -> 3 at 2 s, 3 -> 1 at 15 s";
  Real toothSigExp = smoothProfile(time - 4, 0.2, 0.6, 0.5, 3.5) + smoothProfile(time - 14.7, 0.2, 0.6, 3.5, 0.5) - 3.5
    "Expected triggered tooth: 0.5 -> 3.5 at 3 + 1 s, 3.5 -> 0.5 at 14 + 0.7 s";
  Boolean passed = chk_step.passed and chk_stepSig.passed and chk_tooth.passed and chk_toothSig.passed
    and chk_toothOld.passed and chk_toothSigOld.passed "true if every check in this test passed";
equation
  stepSig.ENup = time >= 3 and time < 6 or time >= 20;
  toothSig.ENup = time >= 3 and time < 5;
  toothSig.ENdown = time >= 14;
  toothSig.u = {0.5, 3.5};
  toothSigOld.ENup = time >= 3 and time < 5;
  toothSigOld.ENdown = time >= 14;
  toothSigOld.u = {0.5, 3.5};
  chk_step.actual = step.y;
  chk_step.expected = smoothProfile(time - 2, 0.3, 0.5, 1, 4);
  chk_stepSig.actual = stepSig.y;
  chk_stepSig.expected = smoothProfile(time - (if time < 20 then 4.5 else 21.5), 0.4, 0.8, 3, -1);
  chk_tooth.actual = tooth.y;
  chk_tooth.expected = toothExp;
  chk_toothSig.actual = toothSig.y;
  chk_toothSig.expected = toothSigExp;
  chk_toothOld.actual = toothOld.y;
  chk_toothOld.expected = toothExp;
  chk_toothSigOld.actual = toothSigOld.y;
  chk_toothSigOld.expected = toothSigExp;
  annotation (
    experiment(StopTime=30, Interval=0.05),
    Documentation(info="<html>
<p>Shows that the four set-point blocks and their two obsolete names call the smooth-step functions with the right
arguments: every parameter and input has a different value, so an exchanged or ignored one changes the output. The
expected value is <a href=\"modelica://Tests.MathOperations.smoothProfile\">smoothProfile</a>, which does not use the
library's functions. The mathematics of the functions themselves is checked in
<a href=\"modelica://Tests.FunctionChecks\">FunctionChecks</a>.</p>
<ul>
<li><a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep\">SmoothStep</a>: from 1 to 4 at slope 0.5, from tin = 2 s.</li>
<li><a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStepSignal\">SmoothStepSignal</a>: from 3 down to -1 at slope 0.8, 1.5 s after the rising edge of ENup at 3 s. The falling
edge at 6 s has no effect; the second rising edge at 20 s starts the transition again from the initial value. tin has no
effect.</li>
<li><a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth\">SmoothTooth</a>: from 1 to 3 at 2 s and back at 15 s, slope 0.4.</li>
<li><a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal\">SmoothToothSignal</a>: from u[1] = 0.5 to u[2] = 3.5, 1 s after ENup rises at 3 s, and back 0.7 s after
ENdown rises at 14 s, slope 0.6.</li>
<li><a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothThooth\">SmoothThooth</a> and <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothThoothSignal\">SmoothThoothSignal</a> (obsolete names): as the two blocks they extend.</li>
</ul>
<p>Check instants every 0.1 s from 0.05 s, away from the switching instants; tolerance 1e-8 absolute (algebraic
functions of time). There is no diagram: the inputs and checks are equations. The verdict is <code>passed</code>.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"obsolete-smoothtooth.output/same-as-renamed-block",
                "obsolete-smoothtoothsignal.output/same-as-renamed-block",
                "smoothstep-signal.output/passes-inputs-on",
                "smoothstep.output/passes-inputs-on",
                "smoothtooth-signal.output/passes-inputs-on",
                "smoothtooth.output/passes-inputs-on"}));
end SmoothSignalBlocks;
