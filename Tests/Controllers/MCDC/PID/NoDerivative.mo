within Tests.Controllers.MCDC.PID;
model NoDerivative "PID: derivative path removed (Td = 0)"
  extends Base(Td=0);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PID: derivative path removed (Td = 0). Configuration: <code>Td=0</code>.</p>
<p>MC/DC role: pairs with Base for `Td > 0`.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-controller.continuous-law/ideal-transfer-function",
                "pid-controller.initialisation/cs-start",
                "pid-controller.output-limits/not-applied-without-antiwindup"}));
end NoDerivative;
