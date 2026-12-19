within Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased;
model TrackingAntiWindup "Digital.PID_2dof_TDO_FullyEventBased: tracking and anti-windup on"
  extends Base(useTS=true, AntiWindup=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Digital.PID_2dof_TDO_FullyEventBased: tracking and anti-windup on. Configuration: <code>useTS=true, AntiWindup=true</code>.</p>
<p>MC/DC role: pairs with Tracking for AntiWindup (TR = 1.5 limited to CSmax).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-2dof-tdo-feb.incremental-law/starts-at-zero",
                "pid-2dof-tdo-feb.output-limits/clamped-and-recovers",
                "pid-2dof-tdo-feb.time-division-output/pwm-of-the-control-signal",
                "pid-2dof-tdo-feb.tracking/cs-equals-tr"}));
end TrackingAntiWindup;
