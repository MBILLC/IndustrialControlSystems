within Tests.Controllers.MCDC.I;
model Tracking "I: tracking inputs on"
  extends Base(useTS=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>I: tracking inputs on. Configuration: <code>useTS=true</code>.</p>
<p>MC/DC role: pairs with Base for useTS, and gives TS both values within the run.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"i-controller.initialisation/cs-start",
                "i-controller.output-limits/not-applied-without-antiwindup",
                "i-controller.tracking/cs-equals-tr"}));
end Tracking;
