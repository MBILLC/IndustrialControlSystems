within IndustrialControlSystems.LinearSystems.Discrete;
model ComplexPoles "Process with complex poles"
  extends Interfaces.DiscreteBaseBlock;
  parameter Real xi = 0.8 "Damping coefficient"
    annotation(Dialog(group = "Block parameters"));
  parameter Real omegan(min=Modelica.Constants.small) = 0.1 "Natural frequency"
    annotation(Dialog(group = "Block parameters"));
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "Output initial value"
    annotation(Dialog(group = "Initial conditions"));
  parameter Real dy_start = 0 "Slope initial value (dy/dt of the output before the first sample)"
    annotation(Dialog(group = "Initial conditions"));
protected
  discrete Real u_s "Input at the last sampling instant (u[n-1] at the next one)";
  discrete Real u_pre1 "Input sample one step ago u[n-1] (u[n-2] at the next instant)";
  Real y_pre1 "Output sample one step ago y[n-1]";
initial equation
  pre(y) = y_start;
  pre(y_pre1) = y_start - dy_start*Ts;
  pre(u_s) = u;
  pre(u_pre1) = u;
equation
  assert(omegan > Modelica.Constants.small, "Discrete.ComplexPoles: the natural frequency omegan = " + String(omegan)
    + " rad/s must be greater than 0");
  assert(xi>= 0 and xi <= 1,"Damping coefficient must be between 0 and 1.");

  when sample(0,Ts) then
    y = Functions.fCmplx(alfa,u,pre(u_s),pre(u_pre1),pre(y),pre(y_pre1),Ts,mu,xi,omegan);
    u_s = u;
    u_pre1 = pre(u_s);
    y_pre1 = pre(y);
  end when;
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
  Discretised version of the continuous time transfer function of a process with complex poles.
  <pre>
   Y(s)                      1
   ----  = mu ------------------------------------
   U(s)        (1 + s*2*xi/omegan + (s/omegan)^2)
  </pre>
  <br>
  The damping coefficient <FONT FACE=Courier>xi</FONT> must be between <FONT FACE=Courier>[0,1]</FONT>.
  With xi &gt; 1 the system has two real poles: use two first-order blocks in series, or TransferFunction.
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
  Initialisation: the recursion needs two past outputs. The output before the first sample is
  <FONT FACE=Courier>y_start</FONT>; <FONT FACE=Courier>dy_start</FONT> is the initial slope of the output, as in the continuous-time block,
  so the output two samples before is set to <FONT FACE=Courier>y_start - dy_start*Ts</FONT>. The two past inputs are set to the
  initial input <FONT FACE=Courier>u</FONT>. (Up to version 2.0.0 the output two samples before was set to
  <FONT FACE=Courier>dy_start</FONT> itself; results are unchanged when <FONT FACE=Courier>y_start = dy_start = 0</FONT>.)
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
      semanticHash = "be06f157a41a5f5fad3a2c23875fff0463ad4e26231547ccf9664d91833d3def",
      effects = {
        __CMP_Effect(
          id = "complexpoles-discrete.equilibrium",
          provides = {"y"},
          domain = "started at equilibrium with zero slope",
          claims = {
            __CMP_Claim(
              id = "complexpoles-discrete.equilibrium/stays-at-y-start",
              referent = "closed-form",
              statement = "started at equilibrium with zero initial slope y stays at y_start",
              tolerance = "chkRest absTol 1e-9; report sec 3.6",
              evidence = "report sec 3.6; Tests.BugFixes.ComplexPolesDiscreteSlope")
          }),
        __CMP_Effect(
          id = "complexpoles-discrete.response",
          provides = {"y"},
          domain = "BE, FE, TU; Ts = 0.1 s, mu = 2, xi = 0.3, omegan = 2 rad/s (omegan*Ts = 0.2) and Ts = 0.4 s, mu = 1.5, xi = 0.7, omegan = 1.2 rad/s (omegan*Ts = 0.48); from rest; unit step between two samples; complex discrete poles",
          claims = {
            __CMP_Claim(
              id = "complexpoles-discrete.response/closed-form-step-response",
              referent = "closed-form",
              statement = "at every sample y follows the generalised-Euler discretisation of mu/(1 + 2*xi*s/omegan + (s/omegan)^2) (s = (z - 1)/(Ts*(a*z + 1 - a)), a = 1 BE, 0 FE, 0.5 TU): the step response from rest equals the sum of the residues of H(z)*z^k/(z - 1), written in the test from the definition, not from fCmplx",
              tolerance = "chk1_BE absTol 1e-9; chk1_FE absTol 1e-9; chk1_TU absTol 1e-9; chk2_BE absTol 1e-9; chk2_FE absTol 1e-9; chk2_TU absTol 1e-9; report sec 3.6",
              evidence = "report sec 3.6; Tests.LinearSystems.ComplexPolesDiscrete")
          })
      },
      limitations = {"the response is checked with two parameter sets and complex discrete poles; real discrete poles (large omegan*Ts) are not checked",
                      "Forward Euler is unstable for omegan*Ts > 2*xi (|p|^2 = 1 - 2*xi*omegan*Ts + (omegan*Ts)^2)",
                      "xi outside 0 to 1 is refused (assert)"}));
end ComplexPoles;
