within Tests.BugFixes;
model PowNonPositiveExponent "Pow with a non-zero base and a zero or negative exponent"
  extends Modelica.Icons.Example;
  IndustrialControlSystems.MathOperations.RealType.Pow dut(Ts=0, u1=2, u2=time - 1)
    "Continuous Pow, u1 = 2, u2 = time - 1 (from -1 to 1)";
  IndustrialControlSystems.MathOperations.RealType.Pow dutSampled(Ts=0.1, u1=0.5, u2=-2)
    "Sampled Pow, u1 = 0.5, u2 = -2";
  Tests.Utilities.CheckReal chk(actual=dut.y, expected=2^(time - 1), absTol=1e-9, relTol=1e-9,
    tStart=0, dt=0.05) "y = 2^(time - 1)";
  Tests.Utilities.CheckReal chkSampled(actual=dutSampled.y, expected=4, absTol=1e-9,
    tStart=0.05, dt=0.1) "y = 0.5^(-2) = 4";
  Boolean passed = chk.passed and chkSampled.passed "true if every check in this test passed";
  annotation (
    experiment(StopTime=2, Interval=0.01, Tolerance=1e-6),
    Documentation(info="<html>
<p>Checks that <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Pow\">Pow</a>
accepts a non-zero base with a zero or negative exponent: <code>2^u2</code> with <code>u2</code>
going from -1 to 1, and the sampled <code>0.5^(-2) = 4</code>. Up to version 2.0.0 the
assertion was inverted and stopped the simulation at <code>t = 0</code> (any <code>u1 &ne; 0</code>
with <code>u2 &le; 0</code>).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"real-pow.continuous/non-positive-exponent"}));
end PowNonPositiveExponent;
