within Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCmixedMode;
model TrackingAntiWindup "AutoTuning.ATPIrelayNCmixedMode: tracking and anti-windup on"
  extends Base(useTS=true, AntiWindup=true);
  annotation (experiment(StopTime=260, Interval=0.05, Tolerance=1e-6), Documentation(info="<html>
<p>AutoTuning.ATPIrelayNCmixedMode: tracking and anti-windup on. Configuration: <code>useTS=true, AntiWindup=true</code>.</p>
<p>MC/DC role: pairs with Tracking for AntiWindup inside the tracking branch (TR = 1.5 is limited to CSmax).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"at-mixed.pi-mode/clamped-and-recovers",
                "at-mixed.pi-mode/tracking-cs-equals-tr",
                "at-mixed.relay-tuning/within-20pct-of-exact-crossover-design"}));
end TrackingAntiWindup;
