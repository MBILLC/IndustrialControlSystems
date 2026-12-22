within Tests.Controllers.MCDC.PD;
model SampledForwardEuler "PD: sampled, Forward Euler"
  extends Base(Ts=0.05, method=IndustrialControlSystems.LinearSystems.Discrete.Types.discrMethod.FE);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PD: sampled, Forward Euler. Configuration: <code>Ts=0.05, method=IndustrialControlSystems.LinearSystems.Discrete.Types.discrMethod.FE</code>.</p>
<p>MC/DC role: covers method = FE in the discretisation decision.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pd-controller.initialisation/cs-start",
                "pd-controller.output-limits/not-applied-without-antiwindup",
                "pd-controller.sampled-law/within-band-of-continuous-ideal"}));
end SampledForwardEuler;
