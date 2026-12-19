within Tests.Controllers.MCDC.PID;
model SampledSaturationAntiWindup "PID: saturation outputs and anti-windup on, sampled (Ts = 0.05)"
  extends Base(useSAT=true, AntiWindup=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PID: saturation outputs and anti-windup on, sampled (Ts = 0.05). Configuration: <code>useSAT=true, AntiWindup=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with SampledAntiWindup for useSAT, and with Saturation for AntiWindup (satHI and satLOW both occur).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-controller.initialisation/cs-start",
                "pid-controller.output-limits/clamped-and-recovers",
                "pid-controller.saturation-flags/only-with-antiwindup"}));
end SampledSaturationAntiWindup;
