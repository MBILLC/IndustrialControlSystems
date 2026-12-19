within Tests.BugFixes;
model LeadLagInitOutput "Continuous LeadLag: y_start as initial output (initOutput = true) and as lag state (default)"
  extends Modelica.Icons.Example;
  parameter Real mu = 2 "Gain";
  parameter Real T1 = 3 "Zero time constant";
  parameter Real T2 = 5 "Pole time constant";
  parameter Real u0 = 1 "Constant input";
  parameter Real y0 = 3 "y_start";
  IndustrialControlSystems.LinearSystems.Continuous.LeadLag llOut(mu=mu, T1=T1, T2=T2, u=u0,
    initOutput=true, y_start=y0) "y_start is the initial output";
  IndustrialControlSystems.LinearSystems.Continuous.LeadLag llState(mu=mu, T1=T1, T2=T2, u=u0,
    y_start=y0) "Default: y_start is the initial lag state (behaviour of previous versions)";
  Tests.Utilities.CheckReal chkOut(actual=llOut.y, expected=mu*u0 + (y0 - mu*u0)*exp(-time/T2),
    absTol=1e-5, tStart=0, dt=0.5) "y(t) = mu*u + (y_start - mu*u)*exp(-t/T2), y(0) = y_start";
  Tests.Utilities.CheckReal chkState(actual=llState.y,
    expected=mu*u0 + (mu*T1/T2*u0 + y0 - mu*u0)*exp(-time/T2),
    absTol=1e-5, tStart=0, dt=0.5) "y(0) = mu*T1/T2*u + y_start";
  Boolean passed = chkOut.passed and chkState.passed "true if every check in this test passed";
  annotation (
    experiment(StopTime=20, Interval=0.05, Tolerance=1e-8),
    Documentation(info="<html>
<p>Step response from a non-zero initial condition of
<a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.LeadLag\">Continuous.LeadLag</a>
(mu = 2, T1 = 3, T2 = 5, constant u = 1, y_start = 3), compared with the analytic solution:</p>
<ul>
<li><code>initOutput = true</code>: <code>y(0) = y_start</code>, as in the other continuous blocks;</li>
<li>default <code>initOutput = false</code> (behaviour of previous versions): <code>y(0) = mu*T1/T2*u + y_start</code>.</li>
</ul>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"leadlag-continuous.response/init-output"}));
end LeadLagInitOutput;
