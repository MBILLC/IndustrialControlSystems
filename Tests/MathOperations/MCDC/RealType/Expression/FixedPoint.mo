within Tests.MathOperations.MCDC.RealType.Expression;
model FixedPoint "RealType.Expression: fixed point"
  extends Base(FixedPoint=true);
  annotation (experiment(StopTime=4.5, Interval=0.005, Tolerance=1e-6), Documentation(info="<html>
<p>RealType.Expression: fixed point. Configuration: <code>FixedPoint=true</code>.</p>
<p>MC/DC role: pairs with Base for FixedPoint.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"real-expression.fixed-point/quantised-and-saturated"}));
end FixedPoint;
