within IndustrialControlSystems.Logical.Timers;
model Timer_On "ON timer model"
  extends IndustrialControlSystems.Logical.Timers.Interfaces.BaseResidualTimer;
  Boolean run "Flag: true while the timer is counting";
  Real startTime "start time of the timer counting";
  discrete Boolean Sd "Sampled set signal S";
initial equation
  startTime = 0;
  pre(Sd) = false;
equation
  when sample(0,Ts) then
    // S is sampled here, so that pre(Sd) is S at the previous sample (edge detection)
    Sd = S;
    startTime =
      IndustrialControlSystems.Logical.Timers.Functions.positiveEdge(
        pre(Sd),
        Sd,
        R,
        pre(startTime),
        time);
    (run,Q) = IndustrialControlSystems.Logical.Timers.Functions.tim(
        S,
        R,
        PV,
        time,
        startTime);
    tr = if Q then PV - (time - startTime) else 0.0;
  end when;
  annotation (Diagram(graphics),
                      Icon(graphics={
        Text(
          extent={{-78,60},{80,38}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="Pos")}),
  Documentation(
  info="
    <HTML>
    <h4>Description</h4>
    <p>
    The timer is active when the Set signal ( <FONT FACE=Courier>S</FONT> ) is true.<br>
    The output ( <FONT FACE=Courier>Q</FONT> ) of the timer rises up when <FONT FACE=Courier>S</FONT> becomes true and remains high 
    for <FONT FACE=Courier>PV</FONT> seconds.<br>
    If the Set signal become false while counting, the timer stops and the output become false.<br>
    If the Reset signal ( <FONT FACE=Courier>R</FONT> ) becomes true, the output becomes false and the timer stops.<br>
    The rising edge of <FONT FACE=Courier>S</FONT> is detected by comparing <FONT FACE=Courier>S</FONT> at two consecutive samples.<br><br>
    
    Images show:
    <ul>
    <li>Output <FONT FACE=Courier>Q</FONT>,</li>
    <li>Set <FONT FACE=Courier>S</FONT> and Reset <FONT FACE=Courier>R</FONT> signals,</li>
    <li>and the remaining time <FONT FACE=Courier>tr</FONT></li>
    </ul>
    
    <img src=\"modelica://IndustrialControlSystems/Resources/Images/Logical/Timers/Timer_ON_1.png\"><br>
    <img src=\"modelica://IndustrialControlSystems/Resources/Images/Logical/Timers/Timer_ON_2.png\"><br>
    <img src=\"modelica://IndustrialControlSystems/Resources/Images/Logical/Timers/Timer_ON_3.png\">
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
      semanticHash = "5c21fb111fe7bafe63d5312bffdfbaf14773f912d1b6c5bc14ce9931e0377172",
      effects = {
        __CMP_Effect(
          id = "timer-on.output",
          provides = {"Q",
                      "tr"},
          domain = "Ts = 0.01 s; PV = 2 s; inputs switching between samples",
          claims = {
            __CMP_Claim(
              id = "timer-on.output/q-law",
              referent = "closed-form",
              statement = "pulse timer: Q is true while S is true, for at most PV after the last rising edge of S; R forces false",
              tolerance = "chkQ absTol 0.5; chkOnQ absTol 0.5; report sec 3.7",
              evidence = "report sec 3.7; Tests.Logical.MCDC.Timer_On; Tests.BugFixes.TimerOnEdgeBetweenSamples"),
            __CMP_Claim(
              id = "timer-on.output/residual-time",
              referent = "closed-form",
              statement = "the residual time tr is PV minus the elapsed time while timing, 0 otherwise",
              tolerance = "chkOnTr absTol 0.025; report sec 3.7",
              domain = "Ts = 0.01 s; one PV; the scenario of Tests.BugFixes.TimerOnEdgeBetweenSamples",
              evidence = "report sec 3.7; Tests.BugFixes.TimerOnEdgeBetweenSamples")
          })
      },
      limitations = {"sampled only: S is read every Ts, so a pulse that starts and ends between two samples is not seen",
                      "the names differ from IEC 61131-3 (Timer_On is a pulse timer, Timer_OffDelay an on-delay)"}));
end Timer_On;
