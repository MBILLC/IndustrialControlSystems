within Tests.Controllers.MCDC.PID;
model SampledTracking "PID: tracking inputs on, sampled (Ts = 0.05)"
  extends Base(useTS=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PID: tracking inputs on, sampled (Ts = 0.05). Configuration: <code>useTS=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with Sampled for useTS, and gives TS both values within the run.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-controller.initialisation/cs-start",
                "pid-controller.output-limits/not-applied-without-antiwindup",
                "pid-controller.tracking/cs-equals-tr"}));
end SampledTracking;
