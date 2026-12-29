within IndustrialControlSystems.LinearSystems.Discrete;
model LeadLag "Lead lag process: mu(1+T1*s)/(1+T2*s)"
  extends Interfaces.DiscreteBaseBlock;
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T1 = 0.001 "Zero time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T2(min=Modelica.Constants.small) = 0.25 "Pole time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "Output initial value"
    annotation(Dialog(group = "Initial conditions"));
protected
  discrete Real u_s "Input at the last sampling instant (u[n-1] at the next one)";
initial equation
  pre(u_s) = u;
  pre(y) = y_start;
equation
  assert(T2 > Modelica.Constants.small, "Discrete.LeadLag: the pole time constant T2 = " + String(T2)
    + " s must be greater than 0");
  assert(abs(T1-T2)>1e-8,"T1 must be != T2");

  when sample(0,Ts) then
    y = Functions.f1p1z(alfa,T1,T2,u,pre(u_s),pre(y),Ts,mu);
    u_s = u;
  end when;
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
  Discretised version of the continuous time transfer function of a lead lag process.
  <pre>
   Y(s)        (1 + s*T1)
   ----  = mu ------------
   U(s)        (1 + s*T2)
  </pre>
  <br>
  The time constant <FONT FACE=Courier>T1</FONT> must be different from <FONT FACE=Courier>T2</FONT>.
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
      semanticHash = "a6a0a5d5c7a7aaf7f47cce4ac27d594e3d6677b1edec79a16f68c78c01c5d845",
      effects = {
        __CMP_Effect(
          id = "leadlag-discrete.recurrence",
          provides = {"y"},
          domain = "Ts = 0.1 s; BE, FE, TU; one parameter set (Tests.LinearSystems.DiscreteClosedForms); step between two samples",
          claims = {
            __CMP_Claim(
              id = "leadlag-discrete.recurrence/closed-form-step-response",
              referent = "closed-form",
              statement = "at every sample y follows the generalised-Euler discretisation of mu*(1 + s*T1)/(1 + s*T2) (s = (z - 1)/(Ts*(a*z + 1 - a)), a = 1 BE, 0 FE, 0.5 TU): the step response equals the closed form of the recurrence",
              tolerance = "chk_ll_BE absTol 1e-9; chk_ll_FE absTol 1e-9; chk_ll_TU absTol 1e-9; report sec 3.6",
              evidence = "report sec 3.6; Tests.LinearSystems.DiscreteClosedForms")
          })
      },
      limitations = {"sampled only (default Ts = 0.01 s); the input is read at the samples without an anti-alias filter",
                      "Forward Euler can be unstable for Ts comparable to the fastest time constant"}));
end LeadLag;
