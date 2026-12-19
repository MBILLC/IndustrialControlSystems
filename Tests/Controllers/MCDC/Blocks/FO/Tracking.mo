within Tests.Controllers.MCDC.Blocks.FO;
model Tracking "Blocks.FO: tracking inputs on"
  extends Base(useTS=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Blocks.FO: tracking inputs on. Configuration: <code>useTS=true</code>.</p>
<p>MC/DC role: pairs with Base for useTS, and gives TS both values within the run.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"blk-fo.output-limits/not-applied-without-antiwindup",
                "blk-fo.tracking/y-equals-tr"}));
end Tracking;
