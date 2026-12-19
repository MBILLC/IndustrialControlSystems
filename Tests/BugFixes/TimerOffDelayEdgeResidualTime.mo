within Tests.BugFixes;
model TimerOffDelayEdgeResidualTime "Timer_OffDelay_Fedge and Timer_OffDelay_Redge: residual time tr"
  extends Modelica.Icons.Example;
  parameter Real PV = 2 "Programmed time";
  discrete Real tRise(start=-100, fixed=true) "Time of the last rising edge of S";
  discrete Real tFall(start=-100, fixed=true) "Time of the last falling edge of S";
  discrete Boolean latchRise(start=false, fixed=true) "Set by a rising edge of S, cleared by R";
  discrete Boolean latchFall(start=false, fixed=true) "Set by a falling edge of S, cleared by R";
  Modelica.Blocks.Sources.BooleanTable s(table={1.033, 6.033, 8.033, 9.033, 11.033, 16.033}, startValue=false)
    "Set: long (> PV), short (< PV), long with a reset inside; switches between the samples"
    annotation (Placement(transformation(extent={{-70,10},{-50,30}})));
  Modelica.Blocks.Sources.BooleanTable r(table={13.033, 13.533}, startValue=false) "Reset"
    annotation (Placement(transformation(extent={{-70,-20},{-50,0}})));
  Modelica.Blocks.Sources.Constant pv(k=PV) "Programmed time"
    annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  IndustrialControlSystems.Logical.Timers.Timer_OffDelay_Fedge fe "Timer under test (Ts = 0.01)"
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  IndustrialControlSystems.Logical.Timers.Timer_OffDelay_Redge re "Timer under test (Ts = 0.01)"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  Tests.Utilities.CheckRealWhile chkFeQ(
      actual=if fe.Q then 1 else 0,
      expected=if latchFall and not r.y and time - tFall >= PV then 1 else 0,
      active=abs((time - floor(time)) - 0.033) > 0.05 and abs((time - floor(time)) - 1.033) > 0.05 and abs((time - floor(time)) - 0.533) > 0.05,
      absTol=0.5,
      tStart=0.01,
      dt=0.02)
    "Fedge: Q true PV after a falling edge of S, until R"
    annotation (Placement(transformation(extent={{30,50},{50,70}})));
  Tests.Utilities.CheckRealWhile chkFeTr(
      actual=fe.tr,
      expected=if latchFall and not r.y and time - tFall >= PV then 0 elseif latchFall and not r.y then PV - (time - tFall) else PV,
      active=abs((time - floor(time)) - 0.033) > 0.05 and abs((time - floor(time)) - 1.033) > 0.05 and abs((time - floor(time)) - 0.533) > 0.05,
      absTol=0.025,
      tStart=0.01,
      dt=0.02)
    "Fedge: tr = 0 once Q, PV - elapsed while counting, PV while idle"
    annotation (Placement(transformation(extent={{30,20},{50,40}})));
  Tests.Utilities.CheckRealWhile chkReQ(
      actual=if re.Q then 1 else 0,
      expected=if latchRise and not r.y and time - tRise >= PV then 1 else 0,
      active=abs((time - floor(time)) - 0.033) > 0.05 and abs((time - floor(time)) - 1.033) > 0.05 and abs((time - floor(time)) - 0.533) > 0.05,
      absTol=0.5,
      tStart=0.01,
      dt=0.02)
    "Redge: Q true PV after a rising edge of S, until R"
    annotation (Placement(transformation(extent={{30,-40},{50,-20}})));
  Tests.Utilities.CheckRealWhile chkReTr(
      actual=re.tr,
      expected=if latchRise and not r.y and time - tRise >= PV then 0 elseif latchRise and not r.y then PV - (time - tRise) else PV,
      active=abs((time - floor(time)) - 0.033) > 0.05 and abs((time - floor(time)) - 1.033) > 0.05 and abs((time - floor(time)) - 0.533) > 0.05,
      absTol=0.025,
      tStart=0.01,
      dt=0.02)
    "Redge: tr = 0 once Q, PV - elapsed while counting, PV while idle"
    annotation (Placement(transformation(extent={{30,-70},{50,-50}})));
  Boolean passed = chkFeQ.passed and chkFeTr.passed and chkReQ.passed and chkReTr.passed
    "true if every check in this test passed";
equation
  connect(s.y, fe.S) annotation (Line(points={{-49,20},{-30,20},{-30,44},{-8,44}}, color={255,0,255}));
  connect(r.y, fe.R) annotation (Line(points={{-49,-10},{-20,-10},{-20,36},{-8,36}}, color={255,0,255}));
  connect(pv.y, fe.PV) annotation (Line(points={{-49,-40},{-40,-40},{-40,26},{-4,26},{-4,32}}, color={0,0,127}));
  connect(s.y, re.S) annotation (Line(points={{-49,20},{-30,20},{-30,-36},{-8,-36}}, color={255,0,255}));
  connect(r.y, re.R) annotation (Line(points={{-49,-10},{-20,-10},{-20,-44},{-8,-44}}, color={255,0,255}));
  connect(pv.y, re.PV) annotation (Line(points={{-49,-40},{-40,-40},{-40,-54},{-4,-54},{-4,-48}}, color={0,0,127}));
  when s.y then
    tRise = time;
  end when;
  when not s.y then
    tFall = time;
  end when;
  when {s.y, r.y} then
    latchRise = s.y and not r.y;
  end when;
  when {not s.y, r.y} then
    latchFall = not s.y and not r.y;
  end when;
  annotation (
    experiment(StopTime=20, Interval=0.005, Tolerance=1e-6),
    Diagram(coordinateSystem(extent={{-80,-80},{60,80}}, grid={1,1})),
    Documentation(info="<html>
<p>Checks the output Q and the residual time tr of
<a href=\"modelica://IndustrialControlSystems.Logical.Timers.Timer_OffDelay_Fedge\">Timer_OffDelay_Fedge</a> and
<a href=\"modelica://IndustrialControlSystems.Logical.Timers.Timer_OffDelay_Redge\">Timer_OffDelay_Redge</a> with S on [1.033, 6.033] (longer than PV = 2 s), [8.033, 9.033] (shorter) and [11.033, 16.033], R on [13.033, 13.533]. The inputs switch between the samples of the timers (Ts = 0.01); check instants within 0.05 s of a switch or of an expiry are skipped.
Expected <code>tr</code> (as in <code>Timer_OffDelay</code>, IEC 61131-3): <code>PV</code> minus the time since the triggering edge
while counting, 0 once Q is true, <code>PV</code> while idle. Up to version 2.0.0, <code>tr</code> was <code>PV</code> while Q was true.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"timer-offdelay-fedge.output/q-law",
                "timer-offdelay-fedge.output/residual-time",
                "timer-offdelay-redge.output/q-law",
                "timer-offdelay-redge.output/residual-time"}));
end TimerOffDelayEdgeResidualTime;
