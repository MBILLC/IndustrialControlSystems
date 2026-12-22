within Tests.BugFixes;
model ComplexPolesDiscreteSlope "Discrete ComplexPoles: dy_start is the initial slope, as in the continuous block"
  extends Modelica.Icons.Example;
  parameter Real mu = 1 "Gain";
  parameter Real xi = 0.5 "Damping";
  parameter Real omegan = 1 "Natural frequency";
  parameter Real y0 = 2 "y_start";
  parameter Real dy0 = 0.5 "dy_start";
  IndustrialControlSystems.LinearSystems.Continuous.ComplexPoles cont(mu=mu, xi=xi, omegan=omegan,
    y_start=y0, dy_start=dy0, u=1) "Continuous reference";
  IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles dig(Ts=0.01,
    method=IndustrialControlSystems.LinearSystems.Discrete.Types.discrMethod.TU,
    mu=mu, xi=xi, omegan=omegan, y_start=y0, dy_start=dy0, u=1) "Discrete (Tustin), same start values";
  IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles rest(Ts=0.01, mu=mu, xi=xi, omegan=omegan,
    y_start=y0, dy_start=0, u=y0/mu) "Discrete (Backward Euler), started at rest at equilibrium";
  Tests.Utilities.CheckReal chkDig(actual=dig.y, expected=cont.y, absTol=0.02, tStart=0.005, dt=0.05)
    "Discrete follows the continuous response from the same y_start and dy_start";
  Tests.Utilities.CheckReal chkRest(actual=rest.y, expected=y0, absTol=1e-9, tStart=0.005, dt=0.05)
    "Started at equilibrium with zero slope: y stays at y_start";
  Boolean passed = chkDig.passed and chkRest.passed "true if every check in this test passed";
  annotation (
    experiment(StopTime=15, Interval=0.01, Tolerance=1e-8),
    Documentation(info="<html>
<p>Checks the initialisation of
<a href=\"modelica://IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles\">Discrete.ComplexPoles</a>:</p>
<ul>
<li>with <code>y_start = 2</code>, <code>dy_start = 0.5</code> and a unit step input, the Tustin
discretisation (<code>Ts = 0.01</code>) follows the continuous block with the same start values
within 0.02;</li>
<li>started at equilibrium (<code>u = y_start/mu</code>, <code>dy_start = 0</code>), the output stays
at <code>y_start</code>.</li>
</ul>
<p>Up to version 2.0.0, <code>dy_start</code> was used as the output two samples before the first
sample, so both cases started with a large spurious transient.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"complexpoles-discrete.equilibrium/stays-at-y-start"}));
end ComplexPolesDiscreteSlope;
