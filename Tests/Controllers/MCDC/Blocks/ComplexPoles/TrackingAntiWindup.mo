within Tests.Controllers.MCDC.Blocks.ComplexPoles;
model TrackingAntiWindup "Blocks.ComplexPoles: tracking and anti-windup on"
  extends Base(useTS=true, AntiWindup=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Blocks.ComplexPoles: tracking and anti-windup on. Configuration: <code>useTS=true, AntiWindup=true</code>.</p>
<p>MC/DC role: pairs with Tracking for AntiWindup inside the tracking branch (TR = 1.5 is limited to CSmax).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"blk-complexpoles.output-limits/clamped-and-recovers",
                "blk-complexpoles.tracking/y-equals-tr"}));
end TrackingAntiWindup;
