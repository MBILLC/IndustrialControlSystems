within IndustrialControlSystems.LinearSystems.Continuous;
model ComplexPoles "Process with complex poles"
  extends Interfaces.BaseBlock;
  parameter Real xi = 0.8 "Damping coefficient"
    annotation(Dialog(group = "Block parameters"));
  parameter Real omegan(min=Modelica.Constants.small) = 0.1 "Natural frequency"
    annotation(Dialog(group = "Block parameters"));
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "Output initial value"
    annotation(Dialog(group = "Initial conditions"));
  parameter Real dy_start = 0 "Slope initial value"
    annotation(Dialog(group = "Initial conditions"));
  Real dy "First derivative of output dy/dt";
initial equation
  y  = y_start;
  dy = dy_start;
equation
  assert(omegan > Modelica.Constants.small, "Continuous.ComplexPoles: the natural frequency omegan = " + String(omegan)
    + " rad/s must be greater than 0");
  assert(xi>= 0 and xi <= 1,"Damping coefficient must be between 0 and 1.");

  dy = der(y);
  mu*u = y + 2*xi/omegan*dy + der(dy)/(omegan^2);
  annotation (Icon(graphics={
        Text(
          extent={{-30,28},{28,12}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="mu"),
        Line(
          points={{-46,0},{48,0}},
          color={0,0,0},
          smooth=Smooth.None),
        Text(
          extent={{-46,-2},{52,-48}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1+2*xi*s/w + (s/w)^2")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Continuous time transfer function of a process with complex poles.
  <pre>
   Y(s)                      1
   ----  = mu ------------------------------------
   U(s)        (1 + s*2*xi/omegan + (s/omegan)^2)
  </pre>
  <br>
  The damping coefficient <FONT FACE=Courier>xi</FONT> must be between <FONT FACE=Courier>[0,1]</FONT>.
  </p>
    <p>
  The block is implemented with the second order differential equation
  </p>
  <pre>
   mu*u = y + 2*xi/omegan*der(y) + der(der(y))/omegan^2
  </pre>
  <p>
  with <FONT FACE=Courier>dy = der(y)</FONT>. The output starts at <FONT FACE=Courier>y_start</FONT> with slope <FONT FACE=Courier>dy_start</FONT>.
  The static gain is <FONT FACE=Courier>mu</FONT>, the natural frequency <FONT FACE=Courier>omegan</FONT> [rad/s] and the damping coefficient
  <FONT FACE=Courier>xi</FONT>; an assertion stops the simulation if <FONT FACE=Courier>xi</FONT> is outside [0, 1]
  or <FONT FACE=Courier>omegan</FONT> is not greater than 0.
  With xi &gt; 1 the system has two real poles: use two first-order blocks in series, or TransferFunction.
  </p>
</HTML>", revisions="<html>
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
      semanticHash = "bf18600ea9410e0f2236ff028761b95f21ccf32f83a33e6e6e253e8b53074cd8",
      effects = {
        __CMP_Effect(
          id = "complexpoles-continuous.response",
          provides = {"y",
                      "dy"},
          domain = "0 <= xi <= 1 (asserted), omegan > 0; checked at xi = 0, 0.25, 0.3, 0.6, 0.8, 1 and omegan = 0.1 to 2 rad/s, with initial value and slope",
          claims = {
            __CMP_Claim(
              id = "complexpoles-continuous.response/closed-form",
              referent = "closed-form",
              statement = "y is mu*omegan^2/(s^2 + 2*xi*omegan*s + omegan^2) of u from y(0) = y_start with slope dy_start: the free response and the step response equal their closed forms, undamped, underdamped and critically damped",
              tolerance = "chk_cpStep absTol 1e-5, relTol 1e-5; chk_cpFree absTol 1e-5, relTol 1e-5; chk_cpUndamped absTol 1e-5, relTol 1e-5; chk_cpDefault absTol 1e-5, relTol 1e-5; chk_cpCritical absTol 1e-5, relTol 1e-5; report sec 3.5",
              domain = "step of 2 at 1 s; xi = 0, 0.3, 0.6, 0.8 (defaults) and 1",
              evidence = "report sec 3.5; Tests.LinearSystems.ComplexPolesContinuous"),
            __CMP_Claim(
              id = "complexpoles-continuous.response/matches-msl-second-order",
              referent = "cross-model",
              statement = "y and its slope equal those of the MSL 4.1.0 Modelica.Blocks.Continuous.SecondOrder with w = omegan, D = xi, k = mu and the same initial value and slope",
              tolerance = "chk_msl absTol 1e-5, relTol 1e-5; chk_mslSlope absTol 1e-5, relTol 1e-5; report sec 3.5",
              domain = "xi = 0.25, omegan = 1.8 rad/s, mu = 1.7; 0.2 Hz sine with offset",
              evidence = "report sec 3.5; Tests.LinearSystems.ComplexPolesContinuous")
          })
      },
      limitations = {"xi outside 0 to 1 is refused (assert): no overdamped pair"}));
end ComplexPoles;
