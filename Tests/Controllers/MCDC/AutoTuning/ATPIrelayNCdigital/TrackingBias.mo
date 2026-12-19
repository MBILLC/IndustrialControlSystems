within Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital;
model TrackingBias "AutoTuning.ATPIrelayNCdigital: tracking and bias on"
  extends Base(useTS=true, useBIAS=true);
  annotation (experiment(StopTime=260, Interval=0.05, Tolerance=1e-6), Documentation(info="<html>
<p>AutoTuning.ATPIrelayNCdigital: tracking and bias on. Configuration: <code>useTS=true, useBIAS=true</code>.</p>
<p>MC/DC role: pairs with Tracking for useBIAS inside the tracking branch (the bias is not added while tracking).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"at-digital.pi-mode/bias-added",
                "at-digital.pi-mode/not-applied-without-antiwindup",
                "at-digital.pi-mode/tracking-cs-equals-tr",
                "at-digital.relay-tuning/within-20pct-of-exact-crossover-design"}));
end TrackingBias;
