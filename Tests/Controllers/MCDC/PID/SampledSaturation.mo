within Tests.Controllers.MCDC.PID;
model SampledSaturation "PID: saturation outputs on, anti-windup off, sampled (Ts = 0.05)"
  extends Base(useSAT=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PID: saturation outputs on, anti-windup off, sampled (Ts = 0.05). Configuration: <code>useSAT=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with SampledSaturationAntiWindup for AntiWindup in `CS >= CSmax and AntiWindup` (satHI/satLOW stay false).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-controller.initialisation/cs-start",
                "pid-controller.output-limits/not-applied-without-antiwindup",
                "pid-controller.sampled-law/within-band-of-continuous-ideal",
                "pid-controller.saturation-flags/only-with-antiwindup"}));
end SampledSaturation;
