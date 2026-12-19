within Tests.Controllers.MCDC.PD;
model SampledTracking "PD: tracking inputs on, sampled (Ts = 0.05)"
  extends Base(useTS=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PD: tracking inputs on, sampled (Ts = 0.05). Configuration: <code>useTS=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with Sampled for useTS, and gives TS both values within the run.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pd-controller.initialisation/cs-start",
                "pd-controller.output-limits/not-applied-without-antiwindup",
                "pd-controller.tracking/cs-equals-tr"}));
end SampledTracking;
