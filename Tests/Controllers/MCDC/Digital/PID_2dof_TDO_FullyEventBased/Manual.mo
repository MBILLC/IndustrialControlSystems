within Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased;
model Manual "Digital.PID_2dof_TDO_FullyEventBased: manual inputs on"
  extends Base(useMAN=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Digital.PID_2dof_TDO_FullyEventBased: manual inputs on. Configuration: <code>useMAN=true</code>.</p>
<p>MC/DC role: pairs with Base for useMAN (`not man` in the mode decision; CS += CSinc per sample).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-2dof-tdo-feb.incremental-law/starts-at-zero",
                "pid-2dof-tdo-feb.manual/increments-by-csinc",
                "pid-2dof-tdo-feb.output-limits/not-applied-without-antiwindup",
                "pid-2dof-tdo-feb.time-division-output/pwm-of-the-control-signal"}));
end Manual;
