within Tests.Controllers.MCDC.Digital.PID_2dof_TDO;
model ManualTracking "Digital.PID_2dof_TDO: manual and tracking inputs on"
  extends Base(useMAN=true, useTS=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Digital.PID_2dof_TDO: manual and tracking inputs on. Configuration: <code>useMAN=true, useTS=true</code>.</p>
<p>MC/DC role: pairs with Tracking for `man` (manual has priority over tracking).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-2dof-tdo.incremental-law/starts-at-zero",
                "pid-2dof-tdo.manual/increments-by-csinc",
                "pid-2dof-tdo.output-limits/not-applied-without-antiwindup",
                "pid-2dof-tdo.time-division-output/pwm-of-the-control-signal",
                "pid-2dof-tdo.tracking/cs-equals-tr"}));
end ManualTracking;
