within IndustrialControlSystems.LinearSystems.Discrete;
model TransferFunction " Model of a generic rational transfer function
  [a(m)*s^m + a(m-1)*s^(m-1) + ... + a(1)*s + a(0) ]/[b(n)*s^n + b(n-1)*s^(n-1) + ... + b(1)*s + b(0) ] "
  extends Interfaces.DiscreteBaseBlock;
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
  discrete Real Y[D] "Derivative, value and integrals of w";
  discrete Real U[D-1] "Input u and its repeated integrals";
  Real A "terms used if the system is not strictly proper";
  discrete Real w "proper part of the output";
initial equation
  // The first sample is at t = 0, after the initialisation: the flags set the discrete states
  // (the values before that sample) so that the first sample starts from the requested point.
  if initOutput then
    // output y_start: state w = y_start - A*u, derivative state 0
    pre(w) = y_start - A*u;
    pre(Y[1]) = 0;
  elseif initSteadyState or initSteadyOutput then
    // steady state (for a constant input also the steady output): derivative state 0 and the
    // state equation at rest
    pre(Y[1]) = 0;
    b[2]*pre(w) + sum(b[i]*pre(Y[i]) for i in 3:D) = c[1]*u + sum(c[i]*pre(U[i]) for i in 2:D-1);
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

  when sample(0,Ts) then
    Y[1] = Functions.fDerivator(1,w,pre(w),pre(Y[1]),Ts,1);
    Y[2] = w;
    for i in 3:D loop
      Y[i] = Functions.fIntegrator(alfa,Y[i-1],pre(Y[i-1]),pre(Y[i]),Ts,1);
    end for;

    U[1] = u;
    for i in 2:D-1 loop
      U[i] = Functions.fIntegrator(alfa,U[i-1],pre(U[i-1]),pre(U[i]),Ts,1);
    end for;

    w = (sum(c[i]*U[i] for i in 1:D-1) - b[1]*Y[1] - sum(b[i]*Y[i] for i in 3:D))/b[2];

    y = A*u + w;

  end when;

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
  Discretised version of the continuous time transfer function, defined by its numerator and denominator.
  <pre>
   Y(s)     a(m)*s^m + a(m-1)*s^(m-1) + ... + a(1)*s + a(0) 
   ----  = -------------------------------------------------
   U(s)     b(n)*s^n + b(n-1)*s^(n-1) + ... + b(1)*s + b(0)
  </pre>
  <br>
  The order of the numerator cannot be higher than the order of the denominator: <FONT FACE=Courier>m &lt;= n</FONT>.
  </p>
  <p>
  <h4>Discretisation</h4>
  The discretisation of the continuos time transfer function has been performed with the bilinear transformation formula
  <pre>
                 z - 1 
  s = ------------------------------
        z*alpha*Ts - (alpha - 1)*Ts
  </pre>
  that is equivalent to<br>
  <ul>
  <li>Forward Euler (FE) if <pre><FONT FACE=Courier>alpha = 0</FONT></pre></li>
  <li>Backward Euler (BE) if <pre><FONT FACE=Courier>alpha = 1</FONT></pre></li>
  <li>Tustin (TU) if <pre><FONT FACE=Courier>alpha = 0.5</FONT></pre></li>
  </ul>
  </p>
    <p>
  The coefficients are given with the highest power of <FONT FACE=Courier>s</FONT> first: <FONT FACE=Courier>num = {a(m), ..., a(0)}</FONT>,
  <FONT FACE=Courier>den = {b(n), ..., b(0)}</FONT>, with <FONT FACE=Courier>b(n)</FONT> different from zero. The denominator must have at least
  degree 1 (<FONT FACE=Courier>size(den, 1)</FONT> &ge; 2).
  </p>
  <p>
  Initialisation: with <FONT FACE=Courier>initOutput = true</FONT> the output starts at <FONT FACE=Courier>y_start</FONT>;
  <FONT FACE=Courier>initSteadyState</FONT> and <FONT FACE=Courier>initSteadyOutput</FONT> start the block in steady state (constant input).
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
      semanticHash = "506b11c905466433556faa80cd82d08f40657c0f8c34ea8a2417d9d6845a7597",
      effects = {
        __CMP_Effect(
          id = "tf-discrete.response",
          provides = {"y"},
          domain = "Ts = 0.01 s; BE (default), FE, TU; den {2, 1}, {4, 2}; num {1}, {2}, {3, 1}; unit step",
          claims = {
            __CMP_Claim(
              id = "tf-discrete.response/within-band-of-continuous",
              referent = "cross-model",
              statement = "the sampled y stays within 0.02 + 2 % of the MSL 4.1.0 continuous TransferFunction with the same coefficients away from t = 0 and the input step, for BE, FE and Tustin: an approximation band",
              tolerance = "chkY absTol 0.02, relTol 0.02; report sec 3.6",
              evidence = "report sec 3.6; Tests.LinearSystems.MCDC.DiscreteTransferFunction.Base; 7 MC/DC variant(s) of Tests.LinearSystems.MCDC.DiscreteTransferFunction")
          }),
        __CMP_Effect(
          id = "tf-discrete.initialisation",
          provides = {"y"},
          domain = "initOutput, initSteadyState, initSteadyOutput (one at a time) or none; Ts = 0.01 s",
          claims = {
            __CMP_Claim(
              id = "tf-discrete.initialisation/start-values",
              referent = "closed-form",
              statement = "the start value is 0 without an init flag (1.5 biproper), y_start with initOutput, and the steady state for u = 1 with initSteadyState or initSteadyOutput",
              tolerance = "chkStart absTol 0.02; report sec 3.6",
              evidence = "report sec 3.6; Tests.LinearSystems.MCDC.DiscreteTransferFunction.Base; 7 MC/DC variant(s) of Tests.LinearSystems.MCDC.DiscreteTransferFunction")
          })
      }));
end TransferFunction;
