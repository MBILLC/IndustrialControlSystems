within Tests.LinearSystems.MCDC.ContinuousTransferFunction;
model InitSteadyOutput "ContinuousTransferFunction: initialised at steady output"
  extends Base(initSteadyOutput=true);
  annotation (experiment(StopTime=10, Interval=0.005, Tolerance=1e-8), Documentation(info="<html>
<p>ContinuousTransferFunction: initialised at steady output. Configuration: <code>initSteadyOutput=true</code>.</p>
<p>MC/DC role: pairs with Base for initSteadyOutput.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"tf-continuous.initialisation/start-values",
                "tf-continuous.response/matches-msl-transfer-function"}));
end InitSteadyOutput;
