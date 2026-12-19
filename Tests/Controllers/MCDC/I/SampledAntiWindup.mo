within Tests.Controllers.MCDC.I;
model SampledAntiWindup "I: anti-windup on, sampled (Ts = 0.05)"
  extends Base(AntiWindup=true, Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>I: anti-windup on, sampled (Ts = 0.05). Configuration: <code>AntiWindup=true, Ts=0.05</code>.</p>
<p>MC/DC role: pairs with Sampled for AntiWindup (limits held, recovery after the set-point reversal vs. the output leaving the limits).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"i-controller.initialisation/cs-start",
                "i-controller.output-limits/clamped-and-recovers"}));
end SampledAntiWindup;
