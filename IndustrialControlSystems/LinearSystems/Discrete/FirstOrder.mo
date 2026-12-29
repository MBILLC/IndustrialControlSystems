within IndustrialControlSystems.LinearSystems.Discrete;
model FirstOrder "First order process: mu/(1+tau*s)"
  extends Interfaces.DiscreteBaseBlock;
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Real tau(min=Modelica.Constants.small) = 0.3 "Time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "Output initial value"
    annotation(Dialog(group = "Initial conditions"));
protected
  discrete Real u_s "Input at the last sampling instant (u[n-1] at the next one)";
initial equation
  pre(u_s) = u;
  pre(y) = y_start;
equation
  assert(tau > Modelica.Constants.small, "Discrete.FirstOrder: the time constant tau = " + String(tau)
    + " s must be greater than 0");
  when sample(0,Ts) then
    y = Functions.f1Pole(alfa,u,pre(u_s),pre(y),Ts,mu,tau);
    u_s = u;
  end when;
  annotation (Icon(graphics={
        Text(
          extent={{-34,40},{32,6}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="mu"),
        Line(
          points={{-48,0},{46,0}},
          color={0,0,0},
          smooth=Smooth.None),
        Text(
          extent={{-42,-2},{36,-42}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1+s*tau")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Discretised version of the continuous time transfer function of first order process.
  <pre>
   Y(s)         mu
   ----  = ------------
   U(s)      (1+s*tau)
  </pre>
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
      semanticHash = "cf8bd14008968f4e7bdb1144a5a60fdbcbcbc404b86d8c8ea74b23dbe57b3acb",
      effects = {
        __CMP_Effect(
          id = "fo-discrete.recurrence",
          provides = {"y"},
          domain = "Ts = 0.1 s; BE, FE, TU; one parameter set (Tests.LinearSystems.DiscreteClosedForms); step between two samples",
          claims = {
            __CMP_Claim(
              id = "fo-discrete.recurrence/closed-form-step-response",
              referent = "closed-form",
              statement = "at every sample y follows the generalised-Euler discretisation of mu/(1 + s*tau) (s = (z - 1)/(Ts*(a*z + 1 - a)), a = 1 BE, 0 FE, 0.5 TU): the step response equals the closed form of the recurrence",
              tolerance = "chk_fo_BE absTol 1e-9; chk_fo_FE absTol 1e-9; chk_fo_TU absTol 1e-9; report sec 3.6",
              evidence = "report sec 3.6; Tests.LinearSystems.DiscreteClosedForms")
          })
      },
      limitations = {"sampled only (default Ts = 0.01 s); the input is read at the samples without an anti-alias filter",
                      "Forward Euler can be unstable for Ts comparable to the fastest time constant"}));
end FirstOrder;
