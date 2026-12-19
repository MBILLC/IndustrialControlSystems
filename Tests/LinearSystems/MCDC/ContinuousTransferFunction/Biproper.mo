within Tests.LinearSystems.MCDC.ContinuousTransferFunction;
model Biproper "ContinuousTransferFunction: biproper (3s + 1)/(2s + 1)"
  extends Base(num={3, 1});
  annotation (experiment(StopTime=10, Interval=0.005, Tolerance=1e-8), Documentation(info="<html>
<p>ContinuousTransferFunction: biproper (3s + 1)/(2s + 1). Configuration: <code>num={3, 1}</code>.</p>
<p>MC/DC role: pairs with Base for `D == N`.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"tf-continuous.initialisation/start-values",
                "tf-continuous.response/matches-msl-transfer-function"}));
end Biproper;
