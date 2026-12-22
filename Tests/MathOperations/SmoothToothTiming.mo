within Tests.MathOperations;
model SmoothToothTiming
  "The fall of a smooth tooth starts after its rise has ended: the boundary cases that hold; the refused cases are modifiers of this model"
  extends Modelica.Icons.Example;
  import MF = IndustrialControlSystems.MathOperations.RealType.Functions;
  parameter Real tDown = 4 "Rising edge of ENdown of toothSig [s]; the rise ends at 4 s (3 and 0.5 must be refused)";
  parameter Real td_f = 4 "Start of the fall in the direct call of f [s]; the rise ends at 4 s (3 must be refused)";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothToothSignal toothSig(alfa=0.5, m=1)
    "ENup at 1 s: the rise from 0 to 2 lasts (1 + alfa)*2/m = 3 s, until 4 s; the fall starts at tDown";
  Utilities.CheckReal chk_toothSig(absTol=1e-8, tStart=0, dt=0.25) "Rise, then fall from tDown";
  IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth tooth(ts=1, td=4.5, alfa=0.5, yin=0, yfin=2, m=1)
    "Rise from 1 s to 4 s, fall from 4.5 s";
  Utilities.CheckReal chk_tooth(absTol=1e-8, tStart=0, dt=0.25) "Rise, then fall from 4.5 s";
  Utilities.CheckReal chk_f(absTol=1e-8, tStart=0, dt=0.25) "Direct call of f: rise from 1 s, fall from td_f";
  Real rise = smoothProfile(time - 1, 0.5, 1, 0, 2) "Expected rise from 0 to 2, from 1 s to 4 s";
  Boolean passed = chk_toothSig.passed and chk_tooth.passed and chk_f.passed "true if every check in this test passed";
equation
  toothSig.ENup = time >= 1;
  toothSig.ENdown = time >= tDown;
  toothSig.u = {0, 2};
  chk_toothSig.actual = toothSig.y;
  chk_toothSig.expected = if time < tDown then rise else smoothProfile(time - tDown, 0.5, 1, 2, 0);
  chk_tooth.actual = tooth.y;
  chk_tooth.expected = if time < 4.5 then rise else smoothProfile(time - 4.5, 0.5, 1, 2, 0);
  chk_f.actual = MF.f(time >= 1, time >= td_f, time, 1, td_f, 0.5, 1, 0, 2);
  chk_f.expected = if time < td_f then rise else smoothProfile(time - td_f, 0.5, 1, 2, 0);
  annotation (
    experiment(StopTime=10, Interval=0.05),
    Documentation(info="<html>
<p>A smooth tooth rises from its low to its high level and falls back. Its fall starts from the high level, so it must not
start before the rise has ended: the rise lasts <code>(1 + alfa)*|yfin - yin|/|m|</code>. Here the rise from 0 to 2 with
<code>alfa</code> = 0.5 and <code>m</code> = 1 lasts 3 s, from 1 s to 4 s.</p>
<ul>
<li><code>toothSig</code> (SmoothToothSignal): ENup at 1 s, ENdown at 4 s, exactly when the rise ends. This is the boundary
case; it is accepted and the output is continuous.</li>
<li><code>tooth</code> (SmoothTooth): rise from 1 s, fall from 4.5 s.</li>
<li>The function <code>f</code> called directly, with the fall at 4 s.</li>
</ul>
<p>Each is checked every 0.25 s against
<a href=\"modelica://Tests.MathOperations.smoothProfile\">smoothProfile</a>, 1e-8 absolute. The verdict is <code>passed</code>.</p>
<p>Until version 2.0.3 a fall that started during the rise, or an ENdown edge before the ENup edge, was accepted and the output
jumped. The regression cases <code>MathOperations_SmoothToothTiming_Refuse*</code> run this model with <code>tDown</code> = 3
(during the rise) and 0.5 (before ENup), <code>td_f</code> = 3, <code>tooth.td</code> = 3.5, a negative
<code>tooth.m</code> (until version 2.0.3 it switched off the timing check of SmoothTooth), and a negative
<code>wait_s</code> or <code>wait_d</code> of <code>toothSig</code>, and expect the simulation to stop with an assertion
(<code>expect_failure</code>). There is no diagram: the inputs and checks are equations.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"smoothtooth-function.profile/closed-form",
                "smoothtooth-signal.output/passes-inputs-on",
                "smoothtooth.output/passes-inputs-on"}));
end SmoothToothTiming;
