within Tests.Controllers.MCDC.PD;
model SampledSaturation "PD: saturation outputs on, anti-windup off, sampled (Ts = 0.05)"
  extends Base(useSAT=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PD: saturation outputs on, anti-windup off, sampled (Ts = 0.05). Configuration: <code>useSAT=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with SampledSaturationAntiWindup for AntiWindup in `CS >= CSmax and AntiWindup` (satHI/satLOW stay false).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pd-controller.initialisation/cs-start",
                "pd-controller.output-limits/not-applied-without-antiwindup",
                "pd-controller.sampled-law/within-band-of-continuous-ideal",
                "pd-controller.saturation-flags/only-with-antiwindup"}));
end SampledSaturation;
