within Tests.LinearSystems.MCDC.DiscreteTransferFunction;
model InitSteadyState "DiscreteTransferFunction: initialised at steady state"
  extends Base(initSteadyState=true);
  annotation (experiment(StopTime=10, Interval=0.005, Tolerance=1e-8), Documentation(info="<html>
<p>DiscreteTransferFunction: initialised at steady state. Configuration: <code>initSteadyState=true</code>.</p>
<p>MC/DC role: pairs with Base for initSteadyState.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"tf-discrete.initialisation/start-values",
                "tf-discrete.response/within-band-of-continuous"}));
end InitSteadyState;
