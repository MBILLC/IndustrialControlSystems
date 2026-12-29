within IndustrialControlSystems.LinearSystems.Continuous;
model LeadLag "Lead lag process: mu(1+T1*s)/(1+T2*s)"
  extends Interfaces.BaseBlock;
  parameter Real T1 = 3 "zero's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T2(min=Modelica.Constants.small) = 5 "pole's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Boolean initOutput = false
    "= true: y_start is the initial output y(0); = false: y_start is the initial lag state dy (as in previous versions)"
    annotation(Evaluate = true, Dialog(group = "Initial conditions"));
  parameter Real y_start = 0
    "Initial output y(0) if initOutput, else initial value of the lag state dy (y(0) = mu*T1/T2*u(0) + y_start)"
    annotation(Dialog(group = "Initial conditions"));
  Real dy "Lag state variable (pole output)";
protected
  parameter Real A = if T2 > Modelica.Constants.small then T1/T2 else 0
    "Ratio T1/T2 for partial fraction (0 is a placeholder where T2 is not positive: the assert reports it)";
  parameter Real B = 1 - A "Complement of A (= 1 - T1/T2)";
initial equation
  if initOutput then
    y = y_start;
  else
    dy = y_start;
  end if;
equation
  assert(T2 > Modelica.Constants.small, "Continuous.LeadLag: the pole time constant T2 = " + String(T2)
    + " s must be greater than 0");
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
  Initialisation: with <FONT FACE=Courier>initOutput = true</FONT>, <FONT FACE=Courier>y_start</FONT> is the initial output,
  <FONT FACE=Courier>y(0) = y_start</FONT>, as in the other blocks of this package and in <code>Modelica.Blocks.Continuous</code>.
  With <FONT FACE=Courier>initOutput = false</FONT> (the default, kept so that existing models do not change),
  <FONT FACE=Courier>y_start</FONT> initialises the state <FONT FACE=Courier>dy</FONT> of the lag, not the output: at
  <FONT FACE=Courier>t = 0</FONT> the output is <FONT FACE=Courier>y = mu*T1/T2*u + y_start</FONT>. To start with the output at a value
  <FONT FACE=Courier>y0</FONT> in that mode, set <FONT FACE=Courier>y_start = y0 - mu*T1/T2*u(0)</FONT> (as done in
  <a href=\"modelica://IndustrialControlSystems.Applications.ControlStrategies.LeadLagFilter\">LeadLagFilter</a>),
  or set <FONT FACE=Courier>initOutput = true</FONT> and <FONT FACE=Courier>y_start = y0</FONT>.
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
<dd>Copyright &copy; 2010-2026, Marco Bonvini and Alberto Leva (Politecnico di Milano).<br/></dd>
<dd><i>The IndustrialControlSystems package is <b>free</b> software; it can be redistributed and/or modified under the terms of the <a href=\"modelica://IndustrialControlSystems.UserGuide.License\">BSD 3-Clause License</a>.</i><br/></dd>
</dl></html>"),
    __CMP_Evidence(
      schema = "0.1",
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "e61c42f91f7ef001e9b806e9f55412ce2b4b77053870def5cd769337a97b7649",
      effects = {
        __CMP_Effect(
          id = "leadlag-continuous.response",
          provides = {"y"},
          domain = "mu = 2, T1 = 3 s, T2 = 5 s, initOutput = false, y_start = 0.2; step of 2",
          claims = {
            __CMP_Claim(
              id = "leadlag-continuous.response/closed-form",
              referent = "closed-form",
              statement = "y = mu*T1/T2*u + dy with T2*der(dy) + dy = mu*(1 - T1/T2)*u and dy(0) = y_start (initOutput = false): the free decay and the step response equal their closed forms",
              tolerance = "chk_ll absTol 1e-5, relTol 1e-5; report sec 3.5",
              evidence = "report sec 3.5; Tests.LinearSystems.ContinuousClosedForms"),
            __CMP_Claim(
              id = "leadlag-continuous.response/init-output",
              referent = "closed-form",
              statement = "with initOutput = true y(0) = y_start and y relaxes to mu*u with time constant T2; with initOutput = false y(0) = mu*T1/T2*u + y_start",
              tolerance = "chkOut absTol 1e-5; chkState absTol 1e-5; report sec 3.5",
              domain = "constant input; one parameter set (Tests.BugFixes.LeadLagInitOutput)",
              evidence = "report sec 3.5; Tests.BugFixes.LeadLagInitOutput")
          })
      },
      limitations = {"T1 = T2 is refused (assert)",
                      "y_start is the lag state, not the output, unless initOutput = true"}));
end LeadLag;
