within Tests.BugFixes;
model TDOEqualLimits "PIDs with time division output and CSmin = CSmax: the output is constant"
  extends Modelica.Icons.Example;
  parameter Real lim = 0.6 "Value of both limits";
  Real sp = if time < 0.52 then 0 else if time < 1.52 then 1 else -1 "Set point: steps at 0.52 s and 1.52 s";
  IndustrialControlSystems.Controllers.Digital.PID_2dof_TDO tdo(Ts=0.1, TDsteps=10, Kp=2, Ti=5, CSmin=lim, CSmax=lim,
    SP=sp, PV=0) "Sampled at Ts/TDsteps";
  IndustrialControlSystems.Controllers.Digital.PID_2dof_TDO tdoAW(Ts=0.1, TDsteps=10, Kp=2, Ti=5, CSmin=lim, CSmax=lim,
    AntiWindup=true, SP=sp, PV=0) "The same with AntiWindup";
  IndustrialControlSystems.Controllers.Digital.PID_2dof_TDO_FullyEventBased feb(Ts=0.1, Kp=2, Ti=5, CSmin=lim, CSmax=lim,
    SP=sp, PV=0) "Event based";
  Tests.Utilities.CheckReal chkTdo(actual=tdo.CS, expected=lim, absTol=1e-9, tStart=0.005, dt=0.01) "Constant output";
  Tests.Utilities.CheckReal chkTdoAW(actual=tdoAW.CS, expected=lim, absTol=1e-9, tStart=0.005, dt=0.01) "Constant output";
  Tests.Utilities.CheckReal chkFeb(actual=feb.CS, expected=lim, absTol=1e-9, tStart=0.005, dt=0.01) "Constant output";
  Tests.Utilities.Witness moves(u=abs(tdo.cs - lim) > 0.5) "The controller itself is active: its internal signal moves";
  Boolean passed = chkTdo.passed and chkTdoAW.passed and chkFeb.passed and moves.passed
    "true if every check in this test passed";
  annotation (
    experiment(StopTime=3, Interval=0.01, Tolerance=1e-6),
    Documentation(info="<html>
<p>With <code>CSmin = CSmax = 0.6</code> the output of
<a href=\"modelica://IndustrialControlSystems.Controllers.Digital.PID_2dof_TDO\">PID_2dof_TDO</a> (without and with
<code>AntiWindup</code>) and of
<a href=\"modelica://IndustrialControlSystems.Controllers.Digital.PID_2dof_TDO_FullyEventBased\">PID_2dof_TDO_FullyEventBased</a>
must be 0.6 from the first sample on, while the set point steps at 0.52 s and 1.52 s move the internal signal <code>cs</code>.</p>
<p>Up to version 2.0.5 <code>PID_2dof_TDO</code> divided by the difference of the limits, and this test stopped with a division by zero.</p>
</html>", revisions="<html>
<p>Copyright © 2026 Model Based Innovation LLC. All rights reserved.</p>
</html>"));
end TDOEqualLimits;
