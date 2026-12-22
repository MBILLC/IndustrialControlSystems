within IndustrialControlSystems.Logical.Timers;
model Timer_OffDelay_Redge "OFF delay timer model, active on rising edge"
  extends IndustrialControlSystems.Logical.Timers.Interfaces.BaseResidualTimer;
  discrete Boolean run "Flag: true while the timer is counting";
  Real startTime "start time of the timer counting";
  discrete Boolean Sd "Sampled set signal S";
initial equation
  startTime = 0;
  run = false;
equation
  when sample(0,Ts) then
    Sd = S;
    (startTime,run) =
      IndustrialControlSystems.Logical.Timers.Functions.risingEdge(
        pre(Sd),
        Sd,
        R,
        startTime,
        time,
        pre(run));
    Q = IndustrialControlSystems.Logical.Timers.Functions.odts(
        R,
        PV,
        time,
        startTime,
        run);
    // residual time: 0 once Q is true, PV - elapsed time while counting, PV while idle
    tr = if Q then 0 else if run then PV - (time - startTime) else PV;
  end when;
annotation(Icon(graphics={Line(
          points={{40,24},{62,24},{62,82},{84,82}},
          color={0,0,0},
          smooth=Smooth.None), Polygon(
          points={{56,50},{62,64},{68,50},{56,50}},
          lineColor={0,0,0},
          smooth=Smooth.None,
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-78,56},{80,34}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="Off")}),
Documentation(
info="
  <HTML>
  <h4>Description</h4>
    <p>
    The timer is active after a rising edge of the set signal ( <FONT FACE=Courier>S</FONT> ).<br>
    The output ( <FONT FACE=Courier>Q</FONT> ) of the timer rises up <FONT FACE=Courier>PV</FONT> seconds after the Set ( <FONT FACE=Courier>S</FONT> )
    becomes true.<br>
    If the Set signal become false while counting, the timer does not stop.<br>
    If the Reset signal ( <FONT FACE=Courier>R</FONT> ) becomes true, the output remains false and the timer stops.<br><br>
    
    The residual time <FONT FACE=Courier>tr</FONT> is <FONT FACE=Courier>PV</FONT> minus the time elapsed since the rising edge of
    <FONT FACE=Courier>S</FONT> while the timer is counting, <FONT FACE=Courier>0</FONT> once <FONT FACE=Courier>Q</FONT> is true, and
    <FONT FACE=Courier>PV</FONT> while the timer is idle (as in <a href=\"modelica://IndustrialControlSystems.Logical.Timers.Timer_OffDelay\">Timer_OffDelay</a>;
    up to version 2.0.0 <FONT FACE=Courier>tr</FONT> was <FONT FACE=Courier>PV</FONT> while <FONT FACE=Courier>Q</FONT> was true).<br><br>
    Images show:
    <ul>
    <li>Set <FONT FACE=Courier>S</FONT> and Reset <FONT FACE=Courier>R</FONT> signals,</li>
    <li>Output <FONT FACE=Courier>Q</FONT>,</li>
    <li>and the remaining time <FONT FACE=Courier>tr</FONT></li>
    </ul>
    
    <img src=\"modelica://IndustrialControlSystems/Resources/Images/Logical/Timers/T_OffDelay_Redge_1.png\"><br>
    <img src=\"modelica://IndustrialControlSystems/Resources/Images/Logical/Timers/T_OffDelay_Redge_2.png\"><br>
    <img src=\"modelica://IndustrialControlSystems/Resources/Images/Logical/Timers/T_OffDelay_Redge_3.png\">
    </p>
  </HTML>", revisions="<html>
<dl><dt>First release of the Industrial Control Systems: April-May 2012</dt>
<dl><dt>List of revisions:</dt>
<p><ul>
<li>11 May 2012 (author: Marco Bonvini)</li>
</ul></p>
<dl><dt><b>Main Authors:</b> <br/></dt>
<dd>Marco Bonvini; &lt;<a href=\"mailto:bonvini@elet.polimi.it\">bonvini@elet.polimi.it</a>&gt;</dd>
<dd>Alberto Leva &lt;<a href=\"mailto:leva@elet.polimi.it\">leva@elet.polimi.it</a>&gt;<br/></dd>
<dd>Politecnico di Milano</dd>
<dd>Dipartimento di Elettronica e Informazione</dd>
<dd>Via Ponzio 34/5</dd>
<dd>20133 Milano - ITALIA -<br/></dd>
<dt><b>Copyright:</b> </dt>
<dd>Copyright &copy; 2010-2026, Marco Bonvini and Alberto Leva (Politecnico di Milano).<br/></dd>
<dd><i>The IndustrialControlSystems package is <b>free</b> software; it can be redistributed and/or modified under the terms of the <a href=\"modelica://IndustrialControlSystems.UserGuide.License\">BSD 3-Clause License</a>.</i><br/></dd>
</dl></html>"),
    __CMP_Evidence(
      schema = "0.1",
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "7dc3a553e5c7f2f8b730aa41eb94e5e2667f014c617278a0d76a1f40ba00f265",
      effects = {
        __CMP_Effect(
          id = "timer-offdelay-redge.output",
          provides = {"Q",
                      "tr"},
          domain = "Ts = 0.01 s; PV = 2 s; inputs switching between samples",
          claims = {
            __CMP_Claim(
              id = "timer-offdelay-redge.output/q-law",
              referent = "closed-form",
              statement = "Q rises PV after a rising edge of S and stays true until R",
              tolerance = "chkQ absTol 0.5; chkReQ absTol 0.5; report sec 3.7",
              evidence = "report sec 3.7; Tests.Logical.MCDC.Timer_OffDelay_Redge; Tests.BugFixes.TimerOffDelayEdgeResidualTime"),
            __CMP_Claim(
              id = "timer-offdelay-redge.output/residual-time",
              referent = "closed-form",
              statement = "the residual time tr is PV minus the elapsed time while timing, 0 once Q is true and PV while idle",
              tolerance = "chkReTr absTol 0.025; report sec 3.7",
              domain = "Ts = 0.01 s; one PV; the scenario of Tests.BugFixes.TimerOffDelayEdgeResidualTime",
              evidence = "report sec 3.7; Tests.BugFixes.TimerOffDelayEdgeResidualTime")
          })
      },
      limitations = {"sampled only: S is read every Ts, so a pulse that starts and ends between two samples is not seen",
                      "the names differ from IEC 61131-3 (Timer_On is a pulse timer, Timer_OffDelay an on-delay)"}));
end Timer_OffDelay_Redge;
