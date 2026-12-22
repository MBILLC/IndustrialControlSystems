within Tests.MathOperations;
model SmoothAlfaLimits
  "The limits of the junction parameter alfa: 0 (pure ramp) and 1 (no linear part); values outside are refused"
  extends Modelica.Icons.Example;
  import MF = IndustrialControlSystems.MathOperations.RealType.Functions;
  parameter Real alfa_fSmoothStep = 0.5 "alfa of the direct call of fSmoothStep (1.2 and -0.1 must be refused)";
  parameter Real alfa_f = 0.5 "alfa of the direct call of f (1.2 and -0.1 must be refused)";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep step0(alfa=0, tin=1, yin=1, yfin=4, m=1.5) "alfa = 0, tin = 1 s, up";
  Utilities.CheckReal chk_step0(absTol=1e-8, tStart=0, dt=0.25) "Straight line, segment boundaries included";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStepSignal stepSig0(alfa=0, yin=4, yfin=1, m=1.5) "alfa = 0, ENup at 1 s, down";
  Utilities.CheckReal chk_stepSig0(absTol=1e-8, tStart=0, dt=0.25) "Straight line, segment boundaries included";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth tooth0(alfa=0, ts=1, td=6, yin=1, yfin=4, m=1.5) "alfa = 0, up at 1 s, down at 6 s";
  Utilities.CheckReal chk_tooth0(absTol=1e-8, tStart=0, dt=0.25) "Straight line, segment boundaries included";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal toothSig0(alfa=0, m=1.5) "alfa = 0, ENup at 1 s, ENdown at 6 s";
  Utilities.CheckReal chk_toothSig0(absTol=1e-8, tStart=0, dt=0.25) "Straight line, segment boundaries included";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStep step1(alfa=1, tin=1, yin=1, yfin=4, m=1.5) "alfa = 1, tin = 1 s, up";
  Utilities.CheckReal chk_step1(absTol=1e-8, tStart=0, dt=0.25) "Two parabolas, segment boundaries included";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothStepSignal stepSig1(alfa=1, yin=4, yfin=1, m=1.5) "alfa = 1, ENup at 1 s, down";
  Utilities.CheckReal chk_stepSig1(absTol=1e-8, tStart=0, dt=0.25) "Two parabolas, segment boundaries included";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth tooth1(alfa=1, ts=1, td=6, yin=1, yfin=4, m=1.5) "alfa = 1, up at 1 s, down at 6 s";
  Utilities.CheckReal chk_tooth1(absTol=1e-8, tStart=0, dt=0.25) "Two parabolas, segment boundaries included";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal toothSig1(alfa=1, m=1.5) "alfa = 1, ENup at 1 s, ENdown at 6 s";
  Utilities.CheckReal chk_toothSig1(absTol=1e-8, tStart=0, dt=0.25) "Two parabolas, segment boundaries included";
  Utilities.CheckReal chk_fSmoothStep(absTol=1e-8, tStart=0, dt=0.25) "Direct call against smoothProfile";
  Utilities.CheckReal chk_f(absTol=1e-8, tStart=0, dt=0.25) "Direct call against smoothProfile";
  Real rise0 = 1 + 1.5*max(0, min(2, time - 1)) "Expected pure ramp from 1 to 4, from 1 s to 3 s";
  Real fall0 = 1.5*max(0, min(2, time - 6)) "Expected pure ramp by 3, from 6 s to 8 s";
  Real rise1 = if time < 1 then 1 elseif time < 3 then 1 + 0.375*(time - 1)^2 elseif time < 5 then 4 - 0.375*(time - 5)^2 else 4
    "Expected two parabolas from 1 to 4, from 1 s to 5 s, slope 1.5 at 3 s";
  Real fall1 = if time < 6 then 0 elseif time < 8 then 0.375*(time - 6)^2 elseif time < 10 then 3 - 0.375*(time - 10)^2 else 3
    "Expected two parabolas by 3, from 6 s to 10 s";
  Boolean passed = chk_step0.passed and chk_stepSig0.passed and chk_tooth0.passed and chk_toothSig0.passed and
    chk_step1.passed and chk_stepSig1.passed and chk_tooth1.passed and chk_toothSig1.passed and
    chk_fSmoothStep.passed and chk_f.passed "true if every check in this test passed";
equation
  stepSig0.ENup = time >= 1;
  toothSig0.ENup = time >= 1;
  toothSig0.ENdown = time >= 6;
  toothSig0.u = {1, 4};
  stepSig1.ENup = time >= 1;
  toothSig1.ENup = time >= 1;
  toothSig1.ENdown = time >= 6;
  toothSig1.u = {1, 4};
  chk_step0.actual = step0.y;
  chk_step0.expected = rise0;
  chk_stepSig0.actual = stepSig0.y;
  chk_stepSig0.expected = 5 - rise0;
  chk_tooth0.actual = tooth0.y;
  chk_tooth0.expected = rise0 - fall0;
  chk_toothSig0.actual = toothSig0.y;
  chk_toothSig0.expected = rise0 - fall0;
  chk_step1.actual = step1.y;
  chk_step1.expected = rise1;
  chk_stepSig1.actual = stepSig1.y;
  chk_stepSig1.expected = 5 - rise1;
  chk_tooth1.actual = tooth1.y;
  chk_tooth1.expected = rise1 - fall1;
  chk_toothSig1.actual = toothSig1.y;
  chk_toothSig1.expected = rise1 - fall1;
  chk_fSmoothStep.actual = MF.fSmoothStep(time, 1, alfa_fSmoothStep, 1.5, 1, 4);
  chk_fSmoothStep.expected = smoothProfile(time - 1, alfa_fSmoothStep, 1.5, 1, 4);
  chk_f.actual = MF.f(true, false, time, 1, 6, alfa_f, 1.5, 1, 4);
  chk_f.expected = smoothProfile(time - 1, alfa_f, 1.5, 1, 4);
  annotation (
    experiment(StopTime=12, Interval=0.05),
    Documentation(info="<html>
<p>The junction parameter <code>alfa</code> of the smooth-step functions and blocks is valid from 0 to 1.</p>
<ul>
<li><code>alfa = 0</code>: the transition is a straight line at the slope m. <code>alfa = 1</code>: it is two parabolas that
meet at half the height, without a linear part. Each block is checked for both, against these shapes written in this test.
The check instants, every 0.25 s from 0, include the segment boundaries (1, 3, 5, 6, 8 and 10 s): until version 2.0.3 a pure
ramp returned 0 at the instant at which it ended.</li>
<li>Outside the range the simulation must stop with an assertion that names the class, the value and the range. The
regression cases <code>MathOperations_SmoothAlfaLimits_Refuse*</code> run this model with <code>alfa</code> = 1.2 and = -0.1 in
each block and in the direct calls of the functions, and expect that failure (<code>expect_failure</code>).</li>
</ul>
<p>Tolerance 1e-8 absolute. There is no diagram: the inputs and checks are equations. The verdict is <code>passed</code>.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"smoothstep-signal.output/passes-inputs-on",
                "smoothstep.output/passes-inputs-on",
                "smoothtooth-signal.output/passes-inputs-on",
                "smoothtooth.output/passes-inputs-on"}));
end SmoothAlfaLimits;
