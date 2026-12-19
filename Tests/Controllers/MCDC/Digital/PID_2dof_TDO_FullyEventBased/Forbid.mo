within Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased;
model Forbid "Digital.PID_2dof_TDO_FullyEventBased: forbid inputs on"
  extends Base(useForbid=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Digital.PID_2dof_TDO_FullyEventBased: forbid inputs on. Configuration: <code>useForbid=true</code>.</p>
<p>MC/DC role: pairs with Base for useForbid; F_inc while CS rises and falls, F_dec while it falls and rises (each condition of `F_inc and (not man) and cs > pre(cs)`).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-2dof-tdo-feb.forbid/blocks-only-the-forbidden-direction",
                "pid-2dof-tdo-feb.incremental-law/starts-at-zero",
                "pid-2dof-tdo-feb.output-limits/not-applied-without-antiwindup",
                "pid-2dof-tdo-feb.time-division-output/pwm-of-the-control-signal"}));
end Forbid;
