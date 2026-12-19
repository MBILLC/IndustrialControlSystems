within Tests.BugFixes;
model TimerOnEdgeBetweenSamples "Timer_On and Timer_On_Redge: edges of S between the samples"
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
  IndustrialControlSystems.Logical.Timers.Timer_On on "Timer under test (Ts = 0.01)"
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  IndustrialControlSystems.Logical.Timers.Timer_On_Redge onR "Timer under test (Ts = 0.01)"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  Tests.Utilities.CheckRealWhile chkOnQ(
      actual=if on.Q then 1 else 0,
      expected=if s.y and not r.y and time - tRise <= PV then 1 else 0,
      active=abs((time - floor(time)) - 0.033) > 0.05 and abs((time - floor(time)) - 1.033) > 0.05 and abs((time - floor(time)) - 0.533) > 0.05,
      absTol=0.5,
      tStart=0.01,
      dt=0.02)
    "Timer_On: Q true while S is true, R false and less than PV since the rising edge"
    annotation (Placement(transformation(extent={{30,50},{50,70}})));
  Tests.Utilities.CheckRealWhile chkOnTr(
      actual=on.tr,
      expected=if s.y and not r.y and time - tRise <= PV then PV - (time - tRise) else 0,
      active=abs((time - floor(time)) - 0.033) > 0.05 and abs((time - floor(time)) - 1.033) > 0.05 and abs((time - floor(time)) - 0.533) > 0.05,
      absTol=0.025,
      tStart=0.01,
      dt=0.02)
    "Timer_On: tr = PV - elapsed time while Q, else 0"
    annotation (Placement(transformation(extent={{30,20},{50,40}})));
  Tests.Utilities.CheckRealWhile chkOnRQ(
      actual=if onR.Q then 1 else 0,
      expected=if latchRise and not r.y and time - tRise <= PV then 1 else 0,
      active=abs((time - floor(time)) - 0.033) > 0.05 and abs((time - floor(time)) - 1.033) > 0.05 and abs((time - floor(time)) - 0.533) > 0.05,
      absTol=0.5,
      tStart=0.01,
      dt=0.02)
    "Timer_On_Redge: Q true for PV after a rising edge of S, also if S falls; R ends it"
    annotation (Placement(transformation(extent={{30,-40},{50,-20}})));
  Tests.Utilities.CheckRealWhile chkOnRTr(
      actual=onR.tr,
      expected=if latchRise and not r.y and time - tRise <= PV then PV - (time - tRise) else 0,
      active=abs((time - floor(time)) - 0.033) > 0.05 and abs((time - floor(time)) - 1.033) > 0.05 and abs((time - floor(time)) - 0.533) > 0.05,
      absTol=0.025,
      tStart=0.01,
      dt=0.02)
    "Timer_On_Redge: tr = PV - elapsed time while Q, else 0"
    annotation (Placement(transformation(extent={{30,-70},{50,-50}})));
  Boolean passed = chkOnQ.passed and chkOnTr.passed and chkOnRQ.passed and chkOnRTr.passed
    "true if every check in this test passed";
equation
  connect(s.y, on.S) annotation (Line(points={{-49,20},{-30,20},{-30,44},{-8,44}}, color={255,0,255}));
  connect(r.y, on.R) annotation (Line(points={{-49,-10},{-20,-10},{-20,36},{-8,36}}, color={255,0,255}));
  connect(pv.y, on.PV) annotation (Line(points={{-49,-40},{-40,-40},{-40,26},{-4,26},{-4,32}}, color={0,0,127}));
  connect(s.y, onR.S) annotation (Line(points={{-49,20},{-30,20},{-30,-36},{-8,-36}}, color={255,0,255}));
  connect(r.y, onR.R) annotation (Line(points={{-49,-10},{-20,-10},{-20,-44},{-8,-44}}, color={255,0,255}));
  connect(pv.y, onR.PV) annotation (Line(points={{-49,-40},{-40,-40},{-40,-54},{-4,-54},{-4,-48}}, color={0,0,127}));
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
<p>Checks <a href=\"modelica://IndustrialControlSystems.Logical.Timers.Timer_On\">Timer_On</a> and
<a href=\"modelica://IndustrialControlSystems.Logical.Timers.Timer_On_Redge\">Timer_On_Redge</a> (output Q and residual time tr) with S on [1.033, 6.033] (longer than PV = 2 s), [8.033, 9.033] (shorter) and [11.033, 16.033], R on [13.033, 13.533]. The inputs switch between the samples of the timers (Ts = 0.01); check instants within 0.05 s of a switch or of an expiry are skipped.</p>
<p>Up to version 2.0.0, <code>Timer_On</code> compared <code>S</code> with its value at the last event instead of the last sample,
so a rising edge between two samples was missed (Q stayed false), and <code>Timer_On_Redge</code> could not be translated by
OpenModelica (implicit equation for <code>startTime</code>).</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"timer-on-redge.output/q-law",
                "timer-on-redge.output/residual-time",
                "timer-on.output/q-law",
                "timer-on.output/residual-time"}));
end TimerOnEdgeBetweenSamples;
