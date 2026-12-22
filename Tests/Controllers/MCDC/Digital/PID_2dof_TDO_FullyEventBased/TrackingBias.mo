within Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased;
model TrackingBias "Digital.PID_2dof_TDO_FullyEventBased: tracking and bias on"
  extends Base(useTS=true, useBIAS=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Digital.PID_2dof_TDO_FullyEventBased: tracking and bias on. Configuration: <code>useTS=true, useBIAS=true</code>.</p>
<p>MC/DC role: pairs with Tracking for useBIAS (no bias while tracking).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-2dof-tdo-feb.incremental-law/starts-at-zero",
                "pid-2dof-tdo-feb.output-limits/not-applied-without-antiwindup",
                "pid-2dof-tdo-feb.time-division-output/pwm-of-the-control-signal",
                "pid-2dof-tdo-feb.tracking/cs-equals-tr"}));
end TrackingBias;
