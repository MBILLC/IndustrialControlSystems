within Tests.Controllers.MCDC.I;
model SampledTustin "I: sampled, Tustin"
  extends Base(Ts=0.05, method=IndustrialControlSystems.LinearSystems.Discrete.Types.discrMethod.TU);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>I: sampled, Tustin. Configuration: <code>Ts=0.05, method=IndustrialControlSystems.LinearSystems.Discrete.Types.discrMethod.TU</code>.</p>
<p>MC/DC role: covers method = TU in the discretisation decision.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"i-controller.initialisation/cs-start",
                "i-controller.output-limits/not-applied-without-antiwindup",
                "i-controller.sampled-law/within-band-of-continuous-ideal"}));
end SampledTustin;
