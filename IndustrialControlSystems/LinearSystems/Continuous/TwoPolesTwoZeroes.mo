within IndustrialControlSystems.LinearSystems.Continuous;
model TwoPolesTwoZeroes
  "Process with an integrator, 1 pole and 2 zeroes: mu(1+sT1)(1+sT2)/(1+sT3)s"
  extends Interfaces.BaseBlock;
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T1 = 4 "first zero's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T2 = 2 "second zero's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T3(min=Modelica.Constants.small) = 10 "pole's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "Output initial value"
    annotation(Dialog(group = "Initial conditions"));
  Real dy "Pole state (lag output)";
  Real z "Intermediate signal (zero output)";
  Real h "First zero state variable";
protected
  parameter Real A = if T3 > Modelica.Constants.small then T2/T3 else 0
    "Ratio T2/T3 for partial fraction (0 is a placeholder where T3 is not positive: the assert reports it)";
  parameter Real B = 1 - A "Complement of A (= 1 - T2/T3)";
initial equation
  y = y_start;
equation
  assert(T3 > Modelica.Constants.small, "Continuous.TwoPolesTwoZeroes: the pole time constant T3 = " + String(T3)
    + " s must be greater than 0");
  assert(abs(A-1)>1e-8,"T2 must be != T3");

  z = T1*u + h;

  der(h) = u;

  dy + T3*der(dy) = mu*B*z;

  y = z*mu*A + dy;

  annotation (Icon(graphics={
        Text(
          extent={{-64,22},{78,6}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="mu(1+s*T1)(1+s*T2)"),
        Line(
          points={{-58,0},{76,0}},
          color={0,0,0},
          smooth=Smooth.None),
        Text(
          extent={{-44,-6},{58,-28}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="s*(1+s*T3)")}),
                                 Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Continuous time transfer function of a process with an integrator, one pole and two zeroes.
  <pre>
   Y(s)        (1 + s*T1)*(1 + s*T2)
   ----  = mu ----------------------
   U(s)            s*(1 + s*T3)
  </pre>
  <br>
  The time constant <FONT FACE=Courier>T2</FONT> must be different from <FONT FACE=Courier>T3</FONT> (checked by an assertion).
  </p>
    <p>
  Implementation: <FONT FACE=Courier>z = T1*u + h</FONT> with <FONT FACE=Courier>der(h) = u</FONT> gives <FONT FACE=Courier>z = (1 + s*T1)/s*u</FONT>; the lead-lag
  part <FONT FACE=Courier>mu*(1 + s*T2)/(1 + s*T3)</FONT> is written as <FONT FACE=Courier>y = mu*A*z + dy</FONT>, <FONT FACE=Courier>dy + T3*der(dy) = mu*(1 - A)*z</FONT>,
  with <FONT FACE=Courier>A = T2/T3</FONT>. Only the output is initialised (<FONT FACE=Courier>y = y_start</FONT>); the split of the initial value
  between the two states is left to the tool.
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
      semanticHash = "741669073c4b6687e1887ea44ed245a1592537b0017bb2cc5d32cacf9ad0c5d9",
      effects = {
        __CMP_Effect(
          id = "tpz-continuous.response",
          provides = {"y"},
          domain = "the parameter set of Tests.LinearSystems.TwoPolesTwoZeroesContinuous",
          claims = {
            __CMP_Claim(
              id = "tpz-continuous.response/matches-msl-transfer-function",
              referent = "closed-form",
              statement = "y equals mu(1+sT1)(1+sT2)/(s(1+sT3)) of u, evaluated by an MSL 4.1.0 TransferFunction whose coefficients the test computes from mu, T1, T2 and T3",
              tolerance = "chk_T1 absTol 1e-4, relTol 1e-3; report sec 3.5",
              evidence = "report sec 3.5; Tests.LinearSystems.TwoPolesTwoZeroesContinuous")
          })
      }));
end TwoPolesTwoZeroes;
