within Tests.MathOperations;
model SmoothSignalNegativeStart
  "The smooth-step and smooth-tooth blocks in a simulation that starts before time 0"
  extends Modelica.Icons.Example;
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep stepNeg(
    tin=-1, alfa=0.3, yin=1, yfin=4, m=2) "Rises from -1 s to 0.95 s, through time 0";
  Utilities.CheckReal chk_stepNeg(absTol=1e-8, tStart=-2.95, dt=0.1) "smoothProfile started at tin";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep stepPos(
    tin=2, alfa=0.3, yin=1, yfin=4, m=2) "Rises from 2 s to 3.95 s";
  Utilities.CheckReal chk_stepPos(absTol=1e-8, tStart=-2.95, dt=0.1) "yin at negative time, then smoothProfile";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStepSignal stepSig(
    alfa=0.3, yin=1, yfin=4, m=2, delay=1.5) "ENup rises at -2 s: rises from -0.5 s";
  Utilities.CheckReal chk_stepSig(absTol=1e-8, tStart=-2.95, dt=0.1) "smoothProfile started at the edge plus delay";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth tooth(
    ts=1, td=4, alfa=0.3, yin=1, yfin=4, m=2) "Rises from 1 s, falls from 4 s";
  Utilities.CheckReal chk_tooth(absTol=1e-8, tStart=-2.95, dt=0.1) "Rise minus fall, from smoothProfile";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal toothSig(
    alfa=0.3, m=2, wait_s=1.5, wait_d=0.5) "Rises from -0.5 s, falls from 4 s";
  Utilities.CheckReal chk_toothSig(absTol=1e-8, tStart=-2.95, dt=0.1) "Rise minus fall, from smoothProfile";
  Boolean passed = chk_stepNeg.passed and chk_stepPos.passed and chk_stepSig.passed and chk_tooth.passed
    and chk_toothSig.passed "true if every check in this test passed";
equation
  stepSig.ENup = time >= -2;
  toothSig.ENup = time >= -2;
  toothSig.ENdown = time >= 3.5;
  toothSig.u = {1, 4};
  chk_stepNeg.actual = stepNeg.y;
  chk_stepNeg.expected = smoothProfile(time + 1, 0.3, 2, 1, 4);
  chk_stepPos.actual = stepPos.y;
  chk_stepPos.expected = smoothProfile(time - 2, 0.3, 2, 1, 4);
  chk_stepSig.actual = stepSig.y;
  chk_stepSig.expected = smoothProfile(time + 0.5, 0.3, 2, 1, 4);
  chk_tooth.actual = tooth.y;
  chk_tooth.expected = smoothProfile(time - 1, 0.3, 2, 1, 4) + smoothProfile(time - 4, 0.3, 2, 4, 1) - 4;
  chk_toothSig.actual = toothSig.y;
  chk_toothSig.expected = smoothProfile(time + 0.5, 0.3, 2, 1, 4) + smoothProfile(time - 4, 0.3, 2, 4, 1) - 4;
  annotation (
    experiment(StartTime=-3, StopTime=8, Interval=0.05),
    Documentation(info="<html>
<p>Until version 2.0.3 the smooth-step function returned the final value at every negative time before the start of the
transition, so in a simulation that starts before time 0 the blocks jumped to <code>yfin</code>. Here every block starts at
-3 s and must hold its initial value until its transition starts, before or after time 0. The expected value is
<a href=\"modelica://Tests.MathOperations.smoothProfile\">smoothProfile</a>.</p>
<p>The simulation must start at -3 s (<code>StartTime</code> of the experiment annotation). Check instants every 0.1 s from
-2.95 s; tolerance 1e-8 absolute. There is no diagram: the inputs and checks are equations. The verdict is
<code>passed</code>.</p>
</html>"));
end SmoothSignalNegativeStart;
