within Tests.Controllers.MCDC.PD;
model SaturationAntiWindup "PD: saturation outputs and anti-windup on"
  extends Base(useSAT=true, AntiWindup=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PD: saturation outputs and anti-windup on. Configuration: <code>useSAT=true, AntiWindup=true</code>.</p>
<p>MC/DC role: pairs with AntiWindup for useSAT, and with Saturation for AntiWindup (satHI and satLOW both occur).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pd-controller.initialisation/cs-start",
                "pd-controller.output-limits/clamped-and-recovers",
                "pd-controller.saturation-flags/only-with-antiwindup"}));
end SaturationAntiWindup;
