within Tests.LinearSystems;
model DiscreteClosedForms
  "Discrete FirstOrder, Integrator and LeadLag (BE, FE, Tustin) against the closed form of their recurrences"
  extends Modelica.Icons.Example;
  import IndustrialControlSystems.LinearSystems.Discrete.Types.discrMethod;
  parameter Real Ts = 0.1 "Sampling time [s]";
  parameter Real h = 2 "Step height";
  parameter Real t0 = 1.05 "Step time, between the samples at 1.0 s and 1.1 s [s]";
  parameter Real mu = 2 "Gain of every block";
  parameter Real tau = 0.5 "FirstOrder time constant [s]";
  parameter Real T1 = 2 "LeadLag zero time constant [s]";
  parameter Real T2 = 0.5 "LeadLag pole time constant [s]";
  parameter Real y0 = 1 "Integrator initial output";
  Real m = max(0, noEvent(floor(time/Ts)) - 10)
    "Number of samples since the step, counting the current one (valid between samples)";
  Modelica.Blocks.Sources.Step step(height=h, startTime=t0) "Step of height h at t0";
  IndustrialControlSystems.LinearSystems.Discrete.FirstOrder fo_BE(Ts=Ts, method=discrMethod.BE, mu=mu, tau=tau) "First order, BE";
  IndustrialControlSystems.LinearSystems.Discrete.FirstOrder fo_FE(Ts=Ts, method=discrMethod.FE, mu=mu, tau=tau) "First order, FE";
  IndustrialControlSystems.LinearSystems.Discrete.FirstOrder fo_TU(Ts=Ts, method=discrMethod.TU, mu=mu, tau=tau) "First order, Tustin";
  IndustrialControlSystems.LinearSystems.Discrete.Integrator int_BE(Ts=Ts, method=discrMethod.BE, mu=mu, y_start=y0) "Integrator, BE";
  IndustrialControlSystems.LinearSystems.Discrete.Integrator int_FE(Ts=Ts, method=discrMethod.FE, mu=mu, y_start=y0) "Integrator, FE";
  IndustrialControlSystems.LinearSystems.Discrete.Integrator int_TU(Ts=Ts, method=discrMethod.TU, mu=mu, y_start=y0) "Integrator, Tustin";
  IndustrialControlSystems.LinearSystems.Discrete.LeadLag ll_BE(Ts=Ts, method=discrMethod.BE, mu=mu, T1=T1, T2=T2) "Lead-lag, BE";
  IndustrialControlSystems.LinearSystems.Discrete.LeadLag ll_FE(Ts=Ts, method=discrMethod.FE, mu=mu, T1=T1, T2=T2) "Lead-lag, FE";
  IndustrialControlSystems.LinearSystems.Discrete.LeadLag ll_TU(Ts=Ts, method=discrMethod.TU, mu=mu, T1=T1, T2=T2) "Lead-lag, Tustin";
  Utilities.CheckReal chk_fo_BE(absTol=1e-9, tStart=Ts/2, dt=Ts) "FirstOrder BE closed form";
  Utilities.CheckReal chk_fo_FE(absTol=1e-9, tStart=Ts/2, dt=Ts) "FirstOrder FE closed form";
  Utilities.CheckReal chk_fo_TU(absTol=1e-9, tStart=Ts/2, dt=Ts) "FirstOrder Tustin closed form";
  Utilities.CheckReal chk_int_BE(absTol=1e-9, tStart=Ts/2, dt=Ts) "Integrator BE closed form";
  Utilities.CheckReal chk_int_FE(absTol=1e-9, tStart=Ts/2, dt=Ts) "Integrator FE closed form";
  Utilities.CheckReal chk_int_TU(absTol=1e-9, tStart=Ts/2, dt=Ts) "Integrator Tustin closed form";
  Utilities.CheckReal chk_ll_BE(absTol=1e-9, tStart=Ts/2, dt=Ts) "LeadLag BE closed form";
  Utilities.CheckReal chk_ll_FE(absTol=1e-9, tStart=Ts/2, dt=Ts) "LeadLag FE closed form";
  Utilities.CheckReal chk_ll_TU(absTol=1e-9, tStart=Ts/2, dt=Ts) "LeadLag Tustin closed form";
  Boolean passed = chk_fo_BE.passed and chk_fo_FE.passed and chk_fo_TU.passed and chk_int_BE.passed
    and chk_int_FE.passed and chk_int_TU.passed and chk_ll_BE.passed and chk_ll_FE.passed and chk_ll_TU.passed
    "true if every check in this test passed";

protected
  function yFO "Step response of the generalised-Euler first order after m samples"
    input Real a "alfa: 1 BE, 0 FE, 0.5 TU";
    input Real m "Samples since the step";
    input Real Ts;
    input Real k;
    input Real tau;
    input Real h;
    output Real y;
  algorithm
    y := if m < 1 then 0 else k*h*(1 - tau/(a*Ts + tau)*((tau - (1 - a)*Ts)/(tau + a*Ts))^(m - 1));
  end yFO;
  function yInt "Step response of the generalised-Euler integrator after m samples"
    input Real a;
    input Real m;
    input Real Ts;
    input Real k;
    input Real y0;
    input Real h;
    output Real y;
  algorithm
    y := if m < 1 then y0 else y0 + k*h*Ts*(m - 1 + a);
  end yInt;
  function yLL "Step response of the generalised-Euler lead-lag after m samples"
    input Real a;
    input Real m;
    input Real Ts;
    input Real k;
    input Real T1;
    input Real T2;
    input Real h;
    output Real y;
  algorithm
    y := if m < 1 then 0 else k*h*(1 + (T1 - T2)/(a*Ts + T2)*((T2 - (1 - a)*Ts)/(T2 + a*Ts))^(m - 1));
  end yLL;
equation
  connect(step.y, fo_BE.u);
  connect(step.y, fo_FE.u);
  connect(step.y, fo_TU.u);
  connect(step.y, int_BE.u);
  connect(step.y, int_FE.u);
  connect(step.y, int_TU.u);
  connect(step.y, ll_BE.u);
  connect(step.y, ll_FE.u);
  connect(step.y, ll_TU.u);
  chk_fo_BE.actual = fo_BE.y;
  chk_fo_BE.expected = yFO(1, m, Ts, mu, tau, h);
  chk_fo_FE.actual = fo_FE.y;
  chk_fo_FE.expected = yFO(0, m, Ts, mu, tau, h);
  chk_fo_TU.actual = fo_TU.y;
  chk_fo_TU.expected = yFO(0.5, m, Ts, mu, tau, h);
  chk_int_BE.actual = int_BE.y;
  chk_int_BE.expected = yInt(1, m, Ts, mu, y0, h);
  chk_int_FE.actual = int_FE.y;
  chk_int_FE.expected = yInt(0, m, Ts, mu, y0, h);
  chk_int_TU.actual = int_TU.y;
  chk_int_TU.expected = yInt(0.5, m, Ts, mu, y0, h);
  chk_ll_BE.actual = ll_BE.y;
  chk_ll_BE.expected = yLL(1, m, Ts, mu, T1, T2, h);
  chk_ll_FE.actual = ll_FE.y;
  chk_ll_FE.expected = yLL(0, m, Ts, mu, T1, T2, h);
  chk_ll_TU.actual = ll_TU.y;
  chk_ll_TU.expected = yLL(0.5, m, Ts, mu, T1, T2, h);
  annotation (
    experiment(StopTime=4, Interval=0.01, Tolerance=1e-8),
    Documentation(info="<html>
<p>Checks the sampled
<a href=\"modelica://IndustrialControlSystems.LinearSystems.Discrete.FirstOrder\">FirstOrder</a>,
<a href=\"modelica://IndustrialControlSystems.LinearSystems.Discrete.Integrator\">Integrator</a> and
<a href=\"modelica://IndustrialControlSystems.LinearSystems.Discrete.LeadLag\">LeadLag</a>, each with Backward Euler,
Forward Euler and Tustin (Ts = 0.1 s), against the closed-form solution of the generalised-Euler recurrence
(a = 1 BE, 0 FE, 0.5 TU; the discretisation s = (z - 1)/(Ts*(a*z + 1 - a))) for a step of 2 at t = 1.05 s, between
two samples. With m the number of samples since the step (counting the current one), for m &gt;= 1:</p>
<ul>
<li>FirstOrder mu/(1 + s*tau): y = mu*h*(1 - tau/(a*Ts + tau)*rho^(m - 1)), rho = (tau - (1 - a)*Ts)/(tau + a*Ts);</li>
<li>Integrator mu/s: y = y_start + mu*h*Ts*(m - 1 + a);</li>
<li>LeadLag mu*(1 + s*T1)/(1 + s*T2): y = mu*h*(1 + (T1 - T2)/(a*Ts + T2)*rho^(m - 1)), rho = (T2 - (1 - a)*Ts)/(T2 + a*Ts);</li>
</ul>
<p>and y = y_start (0 for FirstOrder and LeadLag) for m = 0. The closed forms are derived in this test, independently of
the library's recurrence functions. Check instants are half-way between samples; tolerance 1e-9 absolute (the
recurrence is exact up to rounding). The verdict is <code>passed</code>.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"fo-discrete.recurrence/closed-form-step-response",
                "int-discrete.recurrence/closed-form-step-response",
                "leadlag-discrete.recurrence/closed-form-step-response"}));
end DiscreteClosedForms;
