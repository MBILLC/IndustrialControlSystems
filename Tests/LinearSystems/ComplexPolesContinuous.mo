within Tests.LinearSystems;
model ComplexPolesContinuous
  "Continuous ComplexPoles against the closed-form second-order response and the MSL SecondOrder block"
  extends Modelica.Icons.Example;
  parameter Real h = 2 "Step height";
  parameter Real t0 = 1 "Step time [s]";
  Modelica.Blocks.Sources.Step step(height=h, startTime=t0) "Step of height h at t0";
  Modelica.Blocks.Sources.Sine sine(f=0.2, amplitude=1.5, offset=0.3) "Sine input for the comparison with the MSL";
  IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles cpStep(xi=0.3, omegan=2, mu=1.5) "Lightly damped, from rest";
  Utilities.CheckReal chk_cpStep(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1) "Closed-form free and step response";
  IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles cpFree(xi=0.6, omegan=1.2, mu=2, y_start=0.5, dy_start=-0.8) "Initial value and slope";
  Utilities.CheckReal chk_cpFree(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1) "Closed-form free and step response";
  IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles cpUndamped(xi=0, omegan=1.5, mu=0.8, dy_start=0.6) "No damping, the lower limit of xi";
  Utilities.CheckReal chk_cpUndamped(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1) "Closed-form free and step response";
  IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles cpDefault "Default parameters: xi = 0.8, omegan = 0.1, mu = 1";
  Utilities.CheckReal chk_cpDefault(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1) "Closed-form free and step response";
  IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles cpCritical(xi=1, omegan=1.4, mu=2, y_start=0.4, dy_start=0.5)
    "Critically damped, the upper limit of xi";
  Utilities.CheckReal chk_cpCritical(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1) "Closed-form free and step response";
  IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles cpSine(xi=0.25, omegan=1.8, mu=1.7, y_start=-0.4, dy_start=0.9)
    "Sine input, initial value and slope";
  Modelica.Blocks.Continuous.SecondOrder msl(w=1.8, D=0.25, k=1.7, y_start=-0.4, yd_start=0.9,
    initType=Modelica.Blocks.Types.Init.InitialState) "MSL block with w = omegan, D = xi, k = mu, yd_start = dy_start";
  Utilities.CheckReal chk_msl(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1) "Output of the MSL block";
  Utilities.CheckReal chk_mslSlope(absTol=1e-5, relTol=1e-5, tStart=0.05, dt=0.1) "Output slope of the MSL block";
  Boolean passed = chk_cpStep.passed and chk_cpFree.passed and chk_cpUndamped.passed and chk_cpDefault.passed
    and chk_cpCritical.passed and chk_msl.passed and chk_mslSlope.passed "true if every check in this test passed";
protected
  function free "Free response from y0 with slope dy0, 0 <= xi < 1"
    input Real t "Time since the initial state";
    input Real xi "Damping coefficient";
    input Real w "Natural frequency [rad/s]";
    input Real y0 "Initial value";
    input Real dy0 "Initial slope";
    output Real y "Value at t";
  protected
    Real s = xi*w "Decay rate";
    Real wd = w*sqrt(1 - xi^2) "Damped frequency";
  algorithm
    y := exp(-s*t)*(y0*cos(wd*t) + (dy0 + s*y0)/wd*sin(wd*t));
  end free;
  function freeCritical "Free response from y0 with slope dy0, xi = 1"
    input Real t "Time since the initial state";
    input Real w "Natural frequency [rad/s]";
    input Real y0 "Initial value";
    input Real dy0 "Initial slope";
    output Real y "Value at t";
  algorithm
    y := exp(-w*t)*(y0 + (dy0 + w*y0)*t);
  end freeCritical;
equation
  connect(step.y, cpStep.u);
  connect(step.y, cpFree.u);
  connect(step.y, cpUndamped.u);
  connect(step.y, cpDefault.u);
  connect(step.y, cpCritical.u);
  connect(sine.y, cpSine.u);
  connect(sine.y, msl.u);
  // y = free response + (after the step) mu*h + free response from -mu*h at rest
  chk_cpStep.actual = cpStep.y;
  chk_cpStep.expected = free(time, 0.3, 2, 0, 0) + (if time < t0 then 0 else 1.5*h + free(time - t0, 0.3, 2, -1.5*h, 0));
  chk_cpFree.actual = cpFree.y;
  chk_cpFree.expected = free(time, 0.6, 1.2, 0.5, -0.8) + (if time < t0 then 0 else 2*h + free(time - t0, 0.6, 1.2, -2*h, 0));
  chk_cpUndamped.actual = cpUndamped.y;
  chk_cpUndamped.expected = free(time, 0, 1.5, 0, 0.6) + (if time < t0 then 0 else 0.8*h + free(time - t0, 0, 1.5, -0.8*h, 0));
  chk_cpDefault.actual = cpDefault.y;
  chk_cpDefault.expected = free(time, 0.8, 0.1, 0, 0) + (if time < t0 then 0 else 1*h + free(time - t0, 0.8, 0.1, -1*h, 0));
  chk_cpCritical.actual = cpCritical.y;
  chk_cpCritical.expected = freeCritical(time, 1.4, 0.4, 0.5) + (if time < t0 then 0 else 2*h + freeCritical(time - t0, 1.4, -2*h, 0));
  chk_msl.actual = cpSine.y;
  chk_msl.expected = msl.y;
  chk_mslSlope.actual = cpSine.dy;
  chk_mslSlope.expected = msl.yd;
  annotation (
    experiment(StopTime=20, Interval=0.01, Tolerance=1e-8),
    Documentation(info="<html>
<p>Checks <a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles\">ComplexPoles</a>,
<code>mu/(1 + 2*xi/omegan*s + (s/omegan)^2)</code>, in two independent ways.</p>
<ul>
<li>Closed form: the response to a step of height 2 at 1 s from the initial state (<code>y_start</code>, <code>dy_start</code>),
derived in this test from the characteristic roots <code>-xi*omegan &plusmn; j*omegan*sqrt(1 - xi^2)</code>:
<code>y = free(t; y_start, dy_start)</code> before the step, plus <code>mu*h + free(t - t0; -mu*h, 0)</code> after it.
<code>chk_cpStep</code> xi = 0.3; <code>chk_cpFree</code> xi = 0.6 with an initial value and slope; <code>chk_cpUndamped</code>
xi = 0; <code>chk_cpDefault</code> the default parameters; <code>chk_cpCritical</code> xi = 1 (double root,
<code>exp(-omegan*t)*(y0 + (dy0 + omegan*y0)*t)</code>).</li>
<li>Another implementation: the output and its slope equal those of the MSL 4.1.0 block
<a href=\"modelica://Modelica.Blocks.Continuous.SecondOrder\">SecondOrder</a> for a sine input (xi = 0.25), with
<code>w = omegan</code>, <code>D = xi</code>, <code>k = mu</code>, <code>yd_start = dy_start</code>. This shows the parameter
conventions: <code>omegan</code> is the undamped natural frequency in rad/s, <code>xi</code> the damping ratio and
<code>mu</code> the static gain.</li>
</ul>
<p>Check instants every 0.1 s from 0.05 s, away from the step; tolerance 1e-5 absolute + 1e-5 relative (states integrated at
Tolerance = 1e-8). There is no diagram: the checks are equations. The verdict is <code>passed</code>.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"complexpoles-continuous.response/closed-form",
                "complexpoles-continuous.response/matches-msl-second-order"}));
end ComplexPolesContinuous;
