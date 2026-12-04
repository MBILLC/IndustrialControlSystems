within IndustrialControlSystems.LinearSystems.Continuous;
model LeadLag "Lead lag process: mu(1+T1*s)/(1+T2*s)"
  extends Interfaces.BaseBlock;
  parameter Real T1 = 3 "zero's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T2 = 5 "pole's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "Initial value of the lag state dy (y(0) = mu*T1/T2*u(0) + y_start)"
    annotation(Dialog(group = "Initial conditions"));
  Real dy "Lag state variable (pole output)";
protected
  parameter Real A = T1/T2 "Ratio T1/T2 for partial fraction";
  parameter Real B = 1 - A "Complement of A (= 1 - T1/T2)";
initial equation
  dy = y_start;
equation
  assert(abs(A-1)>1e-8,"T1 must be != T2");
  dy + T2*der(dy) = mu*B*u;
  y = u*mu*A + dy;
  annotation (Icon(graphics={
        Text(
          extent={{-42,30},{60,8}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1+s*T1"),
        Line(
          points={{-40,0},{54,0}},
          color={0,0,0},
          smooth=Smooth.None),
        Text(
          extent={{-42,-14},{60,-36}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1+s*T2")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Continuous time transfer function of a lead lag process.
  <pre>
   Y(s)        (1 + s*T1)
   ----  = mu ------------
   U(s)        (1 + s*T2)
  </pre>
  <br>
  The time constant <FONT FACE=Courier>T1</FONT> must be different from <FONT FACE=Courier>T2</FONT>.
  </p>
    <p>
  The block is implemented as the sum of a static gain and a first order lag:
  </p>
  <pre>
   y = mu*A*u + dy,   dy + T2*der(dy) = mu*(1 - A)*u,   A = T1/T2
  </pre>
  <p>
  The parameter <FONT FACE=Courier>y_start</FONT> initialises the state <FONT FACE=Courier>dy</FONT> of the lag, not the output: at
  <FONT FACE=Courier>t = 0</FONT> the output is <FONT FACE=Courier>y = mu*T1/T2*u + y_start</FONT>. To start with the output at a value
  <FONT FACE=Courier>y0</FONT>, set <FONT FACE=Courier>y_start = y0 - mu*T1/T2*u(0)</FONT> (as done in
  <a href=\"modelica://IndustrialControlSystems.Applications.ControlStrategies.LeadLagFilter\">LeadLagFilter</a>).
  <FONT FACE=Courier>T1</FONT> must be different from <FONT FACE=Courier>T2</FONT> (assertion).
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
<dd>Copyright &copy; 2010-2012, Marco Bonvini and Alberto Leva.<br/></dd>
<dd><i>The IndustrialControlSystems package is <b>free</b> software; it can be redistributed and/or modified under the terms of the <b>Modelica license</b>.</i><br/></dd>
</dl></html>"));
end LeadLag;
