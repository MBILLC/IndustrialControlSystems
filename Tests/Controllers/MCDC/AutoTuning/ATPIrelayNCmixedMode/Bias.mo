within Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCmixedMode;
model Bias "AutoTuning.ATPIrelayNCmixedMode: bias input on"
  extends Base(useBIAS=true);
  annotation (experiment(StopTime=260, Interval=0.05, Tolerance=1e-6), Documentation(info="<html>
<p>AutoTuning.ATPIrelayNCmixedMode: bias input on. Configuration: <code>useBIAS=true</code>.</p>
<p>MC/DC role: pairs with Base for useBIAS (output = reference + bias).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"at-mixed.pi-mode/bias-added",
                "at-mixed.pi-mode/not-applied-without-antiwindup",
                "at-mixed.relay-tuning/within-20pct-of-exact-crossover-design"}));
end Bias;
