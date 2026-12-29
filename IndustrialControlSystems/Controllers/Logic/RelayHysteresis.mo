within IndustrialControlSystems.Controllers.Logic;
model RelayHysteresis "Relay with hysteresis"
  extends IndustrialControlSystems.Controllers.Interfaces.BaseBlock;
  parameter Real Ymax = 1 "maximum output value" annotation(Evaluate = true);
  parameter Real Ymin = 0 "minimum output value" annotation(Evaluate = true);
  parameter Real ThL = 0 "Input threshold (low) value" annotation(Evaluate = true);
  parameter Real ThH = 0 "Input threshold (high) value" annotation(Evaluate = true);
  parameter Boolean initState = false "initial state" annotation(Evaluate = true);
protected
  discrete Boolean state( start = initState) "Relay state (true: y = Ymax)";
initial equation
  pre(state) = initState;
equation
  assert(ThL <= ThH, "RelayHysteresis: the low threshold ThL = " + String(ThL) + " must not be greater than the high threshold ThH = "
    + String(ThH) + ": between the two both switching conditions would hold");
  if Ts > 0 then
    // Discrete time relay
    when sample(0,Ts) then

      if (u >= ThH and not pre(state)) or (u <= ThL and pre(state)) then
        state = not pre(state);
      else
        state = pre(state);
      end if;

      if state then
        y = Ymax;
      else
        y = Ymin;
      end if;

    end when;
  else
    // continuous time relay
    if state then
      y = Ymax;
    else
      y = Ymin;
    end if;

    when (u >= ThH and not pre(state)) or (u <= ThL and pre(state)) then
      state = not pre(state);
    end when;
  end if;

  annotation (Icon(graphics={
        Line(
          points={{-76,-82},{22,-82},{22,88},{90,88}},
          color={0,0,255},
          smooth=Smooth.None),
        Polygon(
          points={{10,-6},{22,26},{34,-6},{10,-6}},
          lineColor={0,0,255},
          smooth=Smooth.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Line(
          points={{-88,-82},{-34,-82},{-34,88},{34,88}},
          color={0,0,255},
          smooth=Smooth.None),
        Polygon(
          points={{-46,24},{-34,-8},{-22,24},{-46,24}},
          lineColor={0,0,255},
          smooth=Smooth.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid)}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  On-Off relay with hysteresis controller.<br>
  <pre>
            Ymax  if u(t) >= ThH and y was Ymin
   y(t)  = 
            Ymin  if u(t) &lt;= ThL and y was Ymax
  </pre>
  
  <h4>Characteristic</h4><br>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Controllers/Logic/RelayHystChar.png\"><br>
  If the sampling time parameter <FONT FACE=Courier>Ts</FONT> is less or equal to zero, ( <FONT FACE=Courier>Ts &lt;= 0</FONT> )
  The continuous time version is used, otherwise the discrete time one, in which the switching conditions are
  checked at the sampling instants <FONT FACE=Courier>sample(0, Ts)</FONT>. The initial state is given by
  <FONT FACE=Courier>initState</FONT> (true: output Ymax). ThL must not be greater than ThH: an assertion
  stops the simulation otherwise. Equal thresholds (both default to 0) are accepted and give no hysteresis.
  
  </p>
  </HTML>",
        revisions="<html>
<dl><dt>Industrial Control Systems (v 1.0.0) : April-May 2012</dt>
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
      semanticHash = "dd1c019139e59727888fb81aa9ed16ae5706d5141c88705d05678bbfd0430915",
      effects = {
        __CMP_Effect(
          id = "relay-hysteresis.switching-continuous",
          provides = {"y"},
          domain = "Ts = 0; ThL = -0.3, ThH = 0.3",
          claims = {
            __CMP_Claim(
              id = "relay-hysteresis.switching-continuous/switching-law",
              referent = "closed-form",
              statement = "y = Ymax after u reached ThH, Ymin after u reached ThL, and initState before either, with initState false and true, away from the thresholds by more than the input moves in one sample",
              tolerance = "chkRelay absTol 1e-9; report sec 3.4",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Logic.RelayHysteresis.Base; 1 MC/DC variant(s) of Tests.Controllers.MCDC.Logic.RelayHysteresis")
          }),
        __CMP_Effect(
          id = "relay-hysteresis.switching-sampled",
          provides = {"y"},
          domain = "Ts = 0.1 s; ThL = -0.3, ThH = 0.3",
          claims = {
            __CMP_Claim(
              id = "relay-hysteresis.switching-sampled/switching-law",
              referent = "closed-form",
              statement = "y = Ymax after u reached ThH, Ymin after u reached ThL, and initState before either, with initState false and true, away from the thresholds by more than the input moves in one sample",
              tolerance = "chkRelay absTol 1e-9; report sec 3.4",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Logic.RelayHysteresis")
          })
      },
      limitations = {"no hysteresis by default (Relay: none; RelayHysteresis: ThL = ThH = 0): chatters on a noisy or slowly crossing input"}));
end RelayHysteresis;
