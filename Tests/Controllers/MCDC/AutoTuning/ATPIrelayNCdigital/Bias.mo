within Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital;
model Bias "AutoTuning.ATPIrelayNCdigital: bias input on"
  extends Base(useBIAS=true);
  annotation (experiment(StopTime=260, Interval=0.05, Tolerance=1e-6), Documentation(info="<html>
<p>AutoTuning.ATPIrelayNCdigital: bias input on. Configuration: <code>useBIAS=true</code>.</p>
<p>MC/DC role: pairs with Base for useBIAS (output = reference + bias).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"at-digital.pi-mode/bias-added",
                "at-digital.pi-mode/not-applied-without-antiwindup",
                "at-digital.relay-tuning/within-20pct-of-exact-crossover-design"}));
end Bias;
