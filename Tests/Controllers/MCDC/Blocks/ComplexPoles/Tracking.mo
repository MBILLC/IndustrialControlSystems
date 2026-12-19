within Tests.Controllers.MCDC.Blocks.ComplexPoles;
model Tracking "Blocks.ComplexPoles: tracking inputs on"
  extends Base(useTS=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Blocks.ComplexPoles: tracking inputs on. Configuration: <code>useTS=true</code>.</p>
<p>MC/DC role: pairs with Base for useTS, and gives TS both values within the run.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"blk-complexpoles.output-limits/not-applied-without-antiwindup",
                "blk-complexpoles.tracking/y-equals-tr"}));
end Tracking;
