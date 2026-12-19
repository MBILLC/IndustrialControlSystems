within Tests.Controllers.MCDC.PI;
model SampledSaturationAntiWindup "PI: saturation outputs and anti-windup on, sampled (Ts = 0.05)"
  extends Base(useSAT=true, AntiWindup=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PI: saturation outputs and anti-windup on, sampled (Ts = 0.05). Configuration: <code>useSAT=true, AntiWindup=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with SampledAntiWindup for useSAT, and with Saturation for AntiWindup (satHI and satLOW both occur).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pi-controller.initialisation/cs-start",
                "pi-controller.output-limits/clamped-and-recovers",
                "pi-controller.saturation-flags/only-with-antiwindup"}));
end SampledSaturationAntiWindup;
