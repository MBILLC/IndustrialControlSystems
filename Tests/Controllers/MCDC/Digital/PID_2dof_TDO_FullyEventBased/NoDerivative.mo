within Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased;
model NoDerivative "Digital.PID_2dof_TDO_FullyEventBased: derivative path removed (Td = 0)"
  extends Base(Td=0);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Digital.PID_2dof_TDO_FullyEventBased: derivative path removed (Td = 0). Configuration: <code>Td=0</code>.</p>
<p>MC/DC role: pairs with Base for `Td > 0`.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-2dof-tdo-feb.incremental-law/starts-at-zero",
                "pid-2dof-tdo-feb.incremental-law/within-band-of-continuous-ideal",
                "pid-2dof-tdo-feb.output-limits/not-applied-without-antiwindup",
                "pid-2dof-tdo-feb.time-division-output/pwm-of-the-control-signal"}));
end NoDerivative;
