within Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCmixedMode;
model Tracking "AutoTuning.ATPIrelayNCmixedMode: tracking inputs on"
  extends Base(useTS=true);
  annotation (experiment(StopTime=260, Interval=0.05, Tolerance=1e-6), Documentation(info="<html>
<p>AutoTuning.ATPIrelayNCmixedMode: tracking inputs on. Configuration: <code>useTS=true</code>.</p>
<p>MC/DC role: pairs with Base for useTS, and gives TS both values within the run.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"at-mixed.pi-mode/not-applied-without-antiwindup",
                "at-mixed.pi-mode/tracking-cs-equals-tr",
                "at-mixed.relay-tuning/within-20pct-of-exact-crossover-design"}));
end Tracking;
