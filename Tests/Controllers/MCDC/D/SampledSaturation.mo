within Tests.Controllers.MCDC.D;
model SampledSaturation "D: saturation outputs on, anti-windup off, sampled (Ts = 0.05)"
  extends Base(useSAT=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>D: saturation outputs on, anti-windup off, sampled (Ts = 0.05). Configuration: <code>useSAT=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with SampledSaturationAntiWindup for AntiWindup in `CS >= CSmax and AntiWindup` (satHI/satLOW stay false).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"d-controller.initialisation/cs-start",
                "d-controller.output-limits/not-applied-without-antiwindup",
                "d-controller.sampled-law/within-band-of-continuous-ideal",
                "d-controller.saturation-flags/only-with-antiwindup"}));
end SampledSaturation;
