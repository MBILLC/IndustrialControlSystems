within IndustrialControlSystems.LinearSystems.Continuous;
model TransferFunction " Model of a generic rational transfer function
  [a(m)*s^m + a(m-1)*s^(m-1) + ... + a(1)*s + a(0) ]/[b(n)*s^n + b(n-1)*s^(n-1) + ... + b(1)*s + b(0) ] "
  extends Interfaces.BaseBlock;
  parameter Real num[:] = {1,1}
    "Numerator coefficients, highest power first: (4*s + 2) is {4,2}"
    annotation(Dialog(group = "Block parameters"));
  parameter Real den[:] = {2,1,1}
    "Denominator coefficients, highest power first: (4*s + 2) is {4,2}"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "Output initial value"
    annotation(Dialog(group = "Initial conditions"));
  parameter Boolean initOutput = false
    "Initialise the output"
    annotation(Dialog(group = "Initial conditions"));
  parameter Boolean initSteadyState = false
    "Initialise at steady state"
    annotation(Dialog(group = "Initial conditions"));
  parameter Boolean initSteadyOutput = false
    "Initialise at steady output"
    annotation(Dialog(group = "Initial conditions"));
protected
  parameter Integer N = size(num,1) "Number of numerator coefficients (degree + 1)";
  parameter Integer D = size(den,1) "Number of denominator coefficients (degree + 1)";
  parameter Real b[D] = den[:] "den. coefficients";
  Real a[D] "num. coefficients";
  Real c[D-1] "num. coefficients (proper part)";
  Real Y[D] "State variable vector (canonical form)";
  Real U[D-1] "Delayed input vector";
  Real A "terms used if the system is not strictly proper";
  Real w "proper part of the output";
initial equation
  if initOutput then
    y = y_start;
  end if;
  if initSteadyOutput then
    der(y) = 0;
  end if;
  if initSteadyState then
    der(w) = 0;
  end if;
equation
  assert(D >= N,"The system is not proper");

  if D==N then
    a[1:D] = num[1:D];
  else
    a[1:D-N] = zeros(D-N);
    a[D-N+1:D] = num[1:N];
  end if;

  A = a[1]/b[1];

  for i in 1:D-1 loop
    c[i] = a[i+1] - A*b[i+1];
  end for;

  Y[1] = der(w);
  Y[2] = w;
  for i in 3:D loop
    der(Y[i]) = Y[i-1];
  end for;

  U[1] = u;
  for i in 2:D-1 loop
    der(U[i]) = U[i-1];
  end for;

  y = A*u + w;

  b[:]*Y[:] = c[:]*U[:];

  annotation (Icon(graphics={
        Text(
          extent={{-26,28},{32,12}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="A(s)"),
        Line(
          points={{-42,0},{52,0}},
          color={0,0,0},
          smooth=Smooth.None),
        Text(
          extent={{-30,-8},{36,-26}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="B(s)")}),  Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Continuous time transfer function, defined by its numerator and denominator.
  <pre>
   Y(s)     a(m)*s^m + a(m-1)*s^(m-1) + ... + a(1)*s + a(0) 
   ----  = -------------------------------------------------
   U(s)     b(n)*s^n + b(n-1)*s^(n-1) + ... + b(1)*s + b(0)
  </pre>
  <br>
  The order of the numerator cannot be higher than the order of the denominator: <FONT FACE=Courier>m &lt;= n</FONT>.
  </p>
    <p>
  The coefficients are given with the highest power of <FONT FACE=Courier>s</FONT> first: <FONT FACE=Courier>num = {a(m), ..., a(0)}</FONT>,
  <FONT FACE=Courier>den = {b(n), ..., b(0)}</FONT>, with <FONT FACE=Courier>b(n)</FONT> different from zero. The denominator must have at least
  degree 1 (<FONT FACE=Courier>size(den, 1)</FONT> &ge; 2).
  </p>
  <p>
  Initialisation: with <FONT FACE=Courier>initOutput = true</FONT> the output starts at <FONT FACE=Courier>y_start</FONT>;
  <FONT FACE=Courier>initSteadyOutput</FONT> adds <FONT FACE=Courier>der(y) = 0</FONT> and <FONT FACE=Courier>initSteadyState</FONT> adds <FONT FACE=Courier>der(w) = 0</FONT>, where <FONT FACE=Courier>w = y - A*u</FONT> is the
  strictly proper part of the output (<FONT FACE=Courier>A = a(n)/b(n)</FONT>).
  If none of the flags is set, no initial equation is given for the states, so the tool uses their
  start values (zero).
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
      updated = "2026-12-21T20:32:00Z",
      semanticHash = "0c044e9cc6f2123ab2dc7c45bcc92398910e163875cfbb57b816ede7c6c1a4d3",
      effects = {
        __CMP_Effect(
          id = "tf-continuous.response",
          provides = {"y"},
          domain = "proper and biproper num/den (den {2, 1}, {4, 2}; num {1}, {2}, {3, 1}); unit step input",
          claims = {
            __CMP_Claim(
              id = "tf-continuous.response/matches-msl-transfer-function",
              referent = "cross-model",
              statement = "y equals the MSL 4.1.0 Modelica.Blocks.Continuous.TransferFunction with the same coefficients and the corresponding initialisation, for proper, biproper and scaled-denominator coefficients",
              tolerance = "chkY absTol 1e-4, relTol 1e-4; report sec 3.5",
              evidence = "report sec 3.5; Tests.LinearSystems.MCDC.ContinuousTransferFunction.Base; 5 MC/DC variant(s) of Tests.LinearSystems.MCDC.ContinuousTransferFunction")
          }),
        __CMP_Effect(
          id = "tf-continuous.initialisation",
          provides = {"y"},
          domain = "initOutput, initSteadyState, initSteadyOutput (one at a time) or none",
          claims = {
            __CMP_Claim(
              id = "tf-continuous.initialisation/start-values",
              referent = "closed-form",
              statement = "y(0) is 0 without an init flag (states 0; 1.5 biproper), y_start with initOutput, and the steady state for u = 1 with initSteadyState or initSteadyOutput",
              tolerance = "chkStart absTol 1e-3; report sec 3.5",
              evidence = "report sec 3.5; Tests.LinearSystems.MCDC.ContinuousTransferFunction.Base; 5 MC/DC variant(s) of Tests.LinearSystems.MCDC.ContinuousTransferFunction")
          })
      },
      limitations = {"with no init flag set the states start from 0 (tool default): set one of initOutput, initSteadyState, initSteadyOutput"}));
end TransferFunction;
