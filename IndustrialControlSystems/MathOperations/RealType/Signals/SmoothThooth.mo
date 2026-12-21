within IndustrialControlSystems.MathOperations.RealType.Signals;
model SmoothThooth "Obsolete: misspelled name of SmoothTooth, use SmoothTooth instead"
  extends SmoothTooth;
  extends Modelica.Icons.ObsoleteModel;
  annotation (obsolete="Misspelled class name, use IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth instead",
    Documentation(info="<html>
<p>This class is obsolete and will be removed in a later version.
It is kept so that models built with version 2.0.0 or earlier still work.
Use <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.SmoothTooth\">SmoothTooth</a> instead,
which has the same parameters, connectors and behaviour.</p>
</html>"),
    __CMP_Evidence(
      schema = "0.1",
      updated = "1970-01-01T00:00:00Z",
      semanticHash = "unset-until-the-generator-exists",
      effects = {
        __CMP_Effect(
          id = "obsolete-smoothtooth.output",
          provides = {"y"},
          domain = "as SmoothTooth, which it extends; one parameter set",
          claims = {
            __CMP_Claim(
              id = "obsolete-smoothtooth.output/same-as-renamed-block",
              referent = "closed-form",
              statement = "the obsolete name gives the output of SmoothTooth for the same parameters: the same expected value holds",
              tolerance = "chk_toothOld absTol 1e-8; report sec 3.10",
              evidence = "report sec 3.10; Tests.MathOperations.SmoothSignalBlocks")
          })
      },
      limitations = {"obsolete: use SmoothTooth"}));
end SmoothThooth;
