within Tests.Controllers.MCDC.P;
model Sampled "P: sampled (Ts = 0.05, Backward Euler)"
  extends Base(Ts=0.05);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>P: sampled (Ts = 0.05, Backward Euler). Configuration: <code>Ts=0.05</code>.</p>
<p>MC/DC role: pairs with Base for `Ts > 0` (the sampled branch); compared with the continuous ideal.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"p-controller.output-limits/not-applied-without-antiwindup",
                "p-controller.sampled-law/within-band-of-continuous-ideal"}));
end Sampled;
