within Tests.Controllers.MCDC.PID;
model SampledBias "PID: bias input on, sampled (Ts = 0.05)"
  extends Base(useBIAS=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PID: bias input on, sampled (Ts = 0.05). Configuration: <code>useBIAS=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with Sampled for useBIAS (output = reference + bias).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-controller.initialisation/cs-start",
                "pid-controller.output-limits/not-applied-without-antiwindup",
                "pid-controller.sampled-law/within-band-of-continuous-ideal"}));
end SampledBias;
