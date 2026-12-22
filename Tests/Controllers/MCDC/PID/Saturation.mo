within Tests.Controllers.MCDC.PID;
model Saturation "PID: saturation outputs on, anti-windup off"
  extends Base(useSAT=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PID: saturation outputs on, anti-windup off. Configuration: <code>useSAT=true</code>.</p>
<p>MC/DC role: pairs with SaturationAntiWindup for AntiWindup in `CS >= CSmax and AntiWindup` (satHI/satLOW stay false).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-controller.continuous-law/ideal-transfer-function",
                "pid-controller.initialisation/cs-start",
                "pid-controller.output-limits/not-applied-without-antiwindup",
                "pid-controller.saturation-flags/only-with-antiwindup"}));
end Saturation;
