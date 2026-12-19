within Tests.Controllers.MCDC.D;
model Saturation "D: saturation outputs on, anti-windup off"
  extends Base(useSAT=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>D: saturation outputs on, anti-windup off. Configuration: <code>useSAT=true</code>.</p>
<p>MC/DC role: pairs with SaturationAntiWindup for AntiWindup in `CS >= CSmax and AntiWindup` (satHI/satLOW stay false).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"d-controller.continuous-law/ideal-transfer-function",
                "d-controller.initialisation/cs-start",
                "d-controller.output-limits/not-applied-without-antiwindup",
                "d-controller.saturation-flags/only-with-antiwindup"}));
end Saturation;
