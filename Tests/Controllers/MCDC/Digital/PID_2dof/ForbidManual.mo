within Tests.Controllers.MCDC.Digital.PID_2dof;
model ForbidManual "Digital.PID_2dof: forbid and manual inputs on"
  extends Base(useForbid=true, useMAN=true);
  annotation (experiment(StopTime=40, Interval=0.01, Tolerance=1e-6), Documentation(info="<html>
<p>Digital.PID_2dof: forbid and manual inputs on. Configuration: <code>useForbid=true, useMAN=true</code>.</p>
<p>MC/DC role: pairs with Forbid for `not man` in the forbid decisions (manual increments pass F_inc).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"pid-2dof.forbid/blocks-only-the-forbidden-direction",
                "pid-2dof.incremental-law/starts-at-zero",
                "pid-2dof.manual/increments-by-csinc",
                "pid-2dof.output-limits/not-applied-without-antiwindup"}));
end ForbidManual;
