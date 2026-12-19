within Tests.LinearSystems;
model ContinuousClosedForms
  "Continuous FirstOrder, Integrator, LeadLag, Delay and SmithDelay against their closed-form responses"
  extends Modelica.Icons.Example;
  parameter Real h = 2 "Step height";
  parameter Real t0 = 1 "Step time [s]";
  parameter Real T = 1.5 "Delay time of Delay and SmithDelay [s]";
  parameter Real w = 2*Modelica.Constants.pi*0.2 "Angular frequency of the sine input [rad/s]";
  Modelica.Blocks.Sources.Step step(height=h, startTime=t0) "Step of height h at t0";
  Modelica.Blocks.Sources.Sine sine(f=0.2) "Unit sine from t = 0 (sin(w*t))";
  IndustrialControlSystems.LinearSystems.Continuous.FirstOrder fo(mu=2, tau=3, y_start=0.5)
    "mu/(1 + s*tau), y(0) = y_start";
  Utilities.CheckReal chk_fo(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1)
    "y = y_start*exp(-t/tau) before the step, mu*h + (y(t0) - mu*h)*exp(-(t - t0)/tau) after";
  IndustrialControlSystems.LinearSystems.Continuous.Integrator int(mu=0.5, y_start=1)
    "mu/s, y(0) = y_start";
  Utilities.CheckReal chk_int(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1)
    "y = y_start before the step, y_start + mu*h*(t - t0) after";
  IndustrialControlSystems.LinearSystems.Continuous.LeadLag ll(mu=2, T1=3, T2=5, y_start=0.2)
    "mu*(1 + s*T1)/(1 + s*T2); initOutput = false: y_start is the lag state";
  Utilities.CheckReal chk_ll(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1)
    "y = mu*T1/T2*u + dy, dy = y_start*exp(-t/T2) before the step, mu*(1 - T1/T2)*h + (dy(t0) - mu*(1 - T1/T2)*h)*exp(-(t - t0)/T2) after";
  IndustrialControlSystems.LinearSystems.Continuous.Delay del(T=T) "Pure delay T";
  Utilities.CheckReal chk_del(absTol=1e-4, tStart=0.05, dt=0.1)
    "y = 0 (= u at the start) for t < T, sin(w*(t - T)) after";
  IndustrialControlSystems.LinearSystems.Continuous.SmithDelay smith(T=T) "u - delay(u, T)";
  Utilities.CheckReal chk_smith(absTol=1e-4, tStart=0.05, dt=0.1)
    "y = sin(w*t) for t < T, sin(w*t) - sin(w*(t - T)) after";
  Boolean passed = chk_fo.passed and chk_int.passed and chk_ll.passed and chk_del.passed and chk_smith.passed
    "true if every check in this test passed";
equation
  connect(step.y, fo.u);
  connect(step.y, int.u);
  connect(step.y, ll.u);
  connect(sine.y, del.u);
  connect(sine.y, smith.u);
  chk_fo.actual = fo.y;
  chk_fo.expected = if time < t0 then 0.5*exp(-time/3) else 2*h + (0.5*exp(-t0/3) - 2*h)*exp(-(time - t0)/3);
  chk_int.actual = int.y;
  chk_int.expected = if time < t0 then 1 else 1 + 0.5*h*(time - t0);
  chk_ll.actual = ll.y;
  chk_ll.expected = if time < t0 then 0.2*exp(-time/5) else 2*(3/5)*h + 2*(1 - 3/5)*h + (0.2*exp(-t0/5) - 2*(1 - 3/5)*h)*exp(-(time - t0)/5);
  chk_del.actual = del.y;
  chk_del.expected = if time < T then 0 else sin(w*(time - T));
  chk_smith.actual = smith.y;
  chk_smith.expected = sin(w*time) - (if time < T then 0 else sin(w*(time - T)));
  annotation (
    experiment(StopTime=10, Interval=0.01, Tolerance=1e-8),
    Documentation(info="<html>
<p>Checks five continuous blocks against the closed-form solution of their defining equation, stated
independently in this test (no reference model):</p>
<ul>
<li><code>chk_fo</code>: <a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.FirstOrder\">FirstOrder</a>
(mu = 2, tau = 3, y_start = 0.5): the free decay from y_start, then the step response to a step of 2 at t = 1 s.</li>
<li><code>chk_int</code>: <a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.Integrator\">Integrator</a>
(mu = 0.5, y_start = 1): constant, then a ramp of slope mu*h.</li>
<li><code>chk_ll</code>: <a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.LeadLag\">LeadLag</a>
(mu = 2, T1 = 3, T2 = 5, initOutput = false, y_start = 0.2 as the lag state): y = mu*T1/T2*u + dy, with the lag state
dy decaying from y_start and then rising to mu*(1 - T1/T2)*h. (initOutput = true is checked by
<a href=\"modelica://Tests.BugFixes.LeadLagInitOutput\">BugFixes.LeadLagInitOutput</a>.)</li>
<li><code>chk_del</code>: <a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.Delay\">Delay</a>
(T = 1.5 s) of a 0.2 Hz unit sine: 0 (the input at the start) for t &lt; T, the input shifted by T after.</li>
<li><code>chk_smith</code>: <a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.SmithDelay\">SmithDelay</a>
(T = 1.5 s), the Smith predictor's mismatch term u - delay(u, T).</li>
</ul>
<p>Check instants every 0.1 s from 0.05 s, away from the step at t = 1 s and from the delay time. Tolerances:
1e-5 absolute + 1e-5 relative for the states (integrated at Tolerance = 1e-8), 1e-4 absolute for the delays
(the tool interpolates the delay buffer). The verdict is <code>passed</code>.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"delay-continuous.response/closed-form",
                "fo-continuous.response/closed-form",
                "int-continuous.response/closed-form",
                "leadlag-continuous.response/closed-form",
                "smithdelay-continuous.response/closed-form"}));
end ContinuousClosedForms;
