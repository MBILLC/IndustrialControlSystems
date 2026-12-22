within Tests.Controllers.MCDC.PI;
model TrackingAntiWindup "PI: tracking and anti-windup on"
  extends Base(useTS=true, AntiWindup=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>PI: tracking and anti-windup on. Configuration: <code>useTS=true, AntiWindup=true</code>.</p>
<p>MC/DC role: pairs with Tracking for AntiWindup inside the tracking branch (TR = 1.5 is limited to CSmax).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pi-controller.initialisation/cs-start",
                "pi-controller.output-limits/clamped-and-recovers",
                "pi-controller.tracking/cs-equals-tr"}));
end TrackingAntiWindup;
