within Tests.BugFixes;
model TimerOffDelayResidualTime "Timer_OffDelay: residual time tr while idle, counting and expired"
  extends Modelica.Icons.Example;
  parameter Real PV = 2 "Programmed time";
  discrete Real tRise(start=-100, fixed=true) "Time of the last rising edge of S";
  Modelica.Blocks.Sources.BooleanTable s(table={1.03, 6.03, 8.03, 9.03, 11.03}, startValue=false)
    "Set: long (> PV), short (< PV), long with a reset inside"
    annotation (Placement(transformation(extent={{-70,10},{-50,30}})));
  Modelica.Blocks.Sources.BooleanTable r(table={13.03, 13.53}, startValue=false) "Reset"
    annotation (Placement(transformation(extent={{-70,-20},{-50,0}})));
  Modelica.Blocks.Sources.Constant pv(k=PV) "Programmed time"
    annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  IndustrialControlSystems.Logical.Timers.Timer_OffDelay dut "Timer under test (Ts = 0.01)"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Tests.Utilities.CheckRealWhile chkTr(
      actual=dut.tr,
      expected=if s.y and not r.y and time - tRise >= PV then 0 elseif s.y and not r.y then PV - (time - tRise) else PV,
      active=abs((time - floor(time)) - 0.03) > 0.05 and abs((time - floor(time)) - 1.03) > 0.05
        and abs((time - floor(time)) - 0.53) > 0.05,
      absTol=0.025,
      tStart=0.01,
      dt=0.02)
    "tr = PV while idle, PV - elapsed time while counting, 0 once Q is true"
    annotation (Placement(transformation(extent={{30,0},{50,20}})));
  Tests.Utilities.CheckRealWhile chkBounds(
      actual=min(max(dut.tr, 0), PV),
      expected=dut.tr,
      absTol=1e-9,
      tStart=0.01,
      dt=0.02)
    "0 <= tr <= PV at all times"
    annotation (Placement(transformation(extent={{30,-30},{50,-10}})));
  Boolean passed = chkTr.passed and chkBounds.passed "true if every check in this test passed";
equation
  connect(s.y, dut.S) annotation (Line(points={{-49,20},{-30,20},{-30,4},{-8,4}}, color={255,0,255}));
  connect(r.y, dut.R) annotation (Line(points={{-49,-10},{-20,-10},{-20,-4},{-8,-4}}, color={255,0,255}));
  connect(pv.y, dut.PV) annotation (Line(points={{-49,-40},{-4,-40},{-4,-8}}, color={0,0,127}));
  when s.y then
    tRise = time;
  end when;
  annotation (
    experiment(StopTime=20, Interval=0.005, Tolerance=1e-6),
    Diagram(coordinateSystem(extent={{-80,-60},{60,40}}, grid={1,1})),
    Documentation(info="<html>
<p>Checks the residual time <code>tr</code> of
<a href=\"modelica://IndustrialControlSystems.Logical.Timers.Timer_OffDelay\">Timer_OffDelay</a>
(PV = 2 s) with S on [1.03, 6.03] (longer than PV), [8.03, 9.03] (shorter) and from 11.03, with a
reset on [13.03, 13.53]. Expected: <code>tr = PV</code> while the timer is idle (S false or R true),
<code>PV</code> minus the time since the rising edge of S while counting, and 0 once Q is true;
<code>tr</code> stays in [0, PV]. Up to version 2.0.0, <code>tr</code> stayed at PV once Q was true
and decreased without bound while S was false. Check instants within 0.05 s of an input switch
are skipped.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"timer-offdelay.output/residual-time"}));
end TimerOffDelayResidualTime;
