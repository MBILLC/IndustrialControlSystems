within Tests.MathOperations;
model SmoothSignalEdgeCases
  "Equal levels and zero slope in the smooth-step and smooth-tooth blocks"
  extends Modelica.Icons.Example;
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep stepEqual(tin=1, alfa=0.3, yin=2.5, yfin=2.5, m=0.5) "Equal levels";
  Utilities.CheckReal chk_stepEqual(absTol=1e-12, tStart=0, dt=0.25) "y = 2.5 throughout";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep stepFlat(tin=1, alfa=0.3, yin=1, yfin=4, m=0) "Zero slope, parabolic junctions";
  Utilities.CheckReal chk_stepFlat(absTol=1e-12, tStart=0, dt=0.25) "y = 1 throughout";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep stepFlatRamp(tin=1, alfa=0, yin=1, yfin=4, m=0) "Zero slope, pure ramp";
  Utilities.CheckReal chk_stepFlatRamp(absTol=1e-12, tStart=0, dt=0.25) "y = 1 throughout";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStepSignal stepSigEqual(alfa=0.3, yin=2.5, yfin=2.5, m=0.5) "Equal levels";
  Utilities.CheckReal chk_stepSigEqual(absTol=1e-12, tStart=0, dt=0.25) "y = 2.5 throughout";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStepSignal stepSigFlat(alfa=0.3, yin=1, yfin=4, m=0) "Zero slope";
  Utilities.CheckReal chk_stepSigFlat(absTol=1e-12, tStart=0, dt=0.25) "y = 1 throughout";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth toothEqual(ts=1, td=5, alfa=0.3, yin=2.5, yfin=2.5, m=0.5) "Equal levels";
  Utilities.CheckReal chk_toothEqual(absTol=1e-12, tStart=0, dt=0.25) "y = 2.5 throughout";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth toothEqualFlat(ts=1, td=5, alfa=0.3, yin=2.5, yfin=2.5, m=0) "Equal levels and zero slope";
  Utilities.CheckReal chk_toothEqualFlat(absTol=1e-12, tStart=0, dt=0.25) "y = 2.5 throughout";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal toothSigEqual(alfa=0.3, m=0.5) "Equal levels, rise and fall";
  Utilities.CheckReal chk_toothSigEqual(absTol=1e-12, tStart=0, dt=0.25) "y = 2.5 throughout";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal toothSigFlat(alfa=0.3, m=0) "Zero slope, rise only";
  Utilities.CheckReal chk_toothSigFlat(absTol=1e-12, tStart=0, dt=0.25) "y = 1 throughout";
  Boolean passed = chk_stepEqual.passed and chk_stepFlat.passed and chk_stepFlatRamp.passed and chk_stepSigEqual.passed and
    chk_stepSigFlat.passed and chk_toothEqual.passed and chk_toothEqualFlat.passed and chk_toothSigEqual.passed and
    chk_toothSigFlat.passed
    "true if every check in this test passed";
equation
  stepSigEqual.ENup = time >= 1;
  stepSigFlat.ENup = time >= 1;
  toothSigEqual.ENup = time >= 1;
  toothSigEqual.ENdown = time >= 5;
  toothSigEqual.u = {2.5, 2.5};
  toothSigFlat.ENup = time >= 1;
  toothSigFlat.ENdown = false;
  toothSigFlat.u = {1, 4};
  chk_stepEqual.actual = stepEqual.y;
  chk_stepEqual.expected = 2.5;
  chk_stepFlat.actual = stepFlat.y;
  chk_stepFlat.expected = 1;
  chk_stepFlatRamp.actual = stepFlatRamp.y;
  chk_stepFlatRamp.expected = 1;
  chk_stepSigEqual.actual = stepSigEqual.y;
  chk_stepSigEqual.expected = 2.5;
  chk_stepSigFlat.actual = stepSigFlat.y;
  chk_stepSigFlat.expected = 1;
  chk_toothEqual.actual = toothEqual.y;
  chk_toothEqual.expected = 2.5;
  chk_toothEqualFlat.actual = toothEqualFlat.y;
  chk_toothEqualFlat.expected = 2.5;
  chk_toothSigEqual.actual = toothSigEqual.y;
  chk_toothSigEqual.expected = 2.5;
  chk_toothSigFlat.actual = toothSigFlat.y;
  chk_toothSigFlat.expected = 1;
  annotation (
    experiment(StopTime=10, Interval=0.05),
    Documentation(info="<html>
<p>The two limits of the transition in which its duration is 0 or infinite. Until version 2.0.3 both divided by zero.</p>
<ul>
<li>Equal levels (<code>yfin = yin</code>, <code>u[1] = u[2]</code>): the output is that constant, before, at and after the
start of the transition, also with <code>m = 0</code> (<code>toothEqualFlat</code>).</li>
<li>Zero slope (<code>m = 0</code>): the output holds the initial value, the limit of a vanishing slope.
<a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth\">SmoothTooth</a> refuses <code>m = 0</code> with different levels (assertion), because the rise cannot end before
<code>td</code>; that case is therefore not in this test. <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal\">SmoothToothSignal</a> is checked for the rise only: a fall
always starts from <code>u[2]</code>.</li>
</ul>
<p>Check instants every 0.25 s from 0, the start of the transitions at 1 s and 5 s included; tolerance 1e-12 absolute.
There is no diagram: the inputs and checks are equations. The verdict is <code>passed</code>.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"smoothstep-signal.output/limit-cases",
                "smoothstep.output/limit-cases",
                "smoothtooth-signal.output/limit-cases",
                "smoothtooth.output/limit-cases"}));
end SmoothSignalEdgeCases;
