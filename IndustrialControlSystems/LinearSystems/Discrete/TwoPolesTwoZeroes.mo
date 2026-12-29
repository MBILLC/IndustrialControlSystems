within IndustrialControlSystems.LinearSystems.Discrete;
model TwoPolesTwoZeroes
  "Process with an integrator, 1 pole and 2 zeroes: mu(1+sT1)(1+sT2)/(1+sT3)s"
  extends Interfaces.DiscreteBaseBlock;
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T1 = 2 "first zero's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T2 = 0.03 "second zero's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real T3(min=Modelica.Constants.small) = 0.5 "pole's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "Output initial value"
    annotation(Dialog(group = "Initial conditions"));
protected
  discrete Real u_s "Input at the last sampling instant (u[n-1] at the next one)";
  discrete Real u_pre "Input sample one step ago u[n-1] (u[n-2] at the next instant)";
  Real y_pre "Output sample one step ago y[n-1]";
initial equation
  pre(y) = y_start;
  pre(u_s) = u;
  pre(u_pre) = u;
equation
  assert(T3 > Modelica.Constants.small, "Discrete.TwoPolesTwoZeroes: the pole time constant T3 = " + String(T3)
    + " s must be greater than 0");
  assert(abs(T2-T3)>1e-8 and abs(T1-T3)>1e-8,"T1 and T2 must be != T3");

  when sample(0,Ts) then
    y = IndustrialControlSystems.LinearSystems.Discrete.Functions.f2p2z(
      alfa,
      T1,
      T2,
      T3,
      u,
      pre(u_s),
      pre(u_pre),
      pre(y),
      pre(y_pre),
      Ts,
      mu);
    u_s = u;
    u_pre = pre(u_s);
    y_pre = pre(y);
  end when;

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
  Discretised version of the continuous time transfer function of a process with an integrator, one pole and two zeroes.
  <pre>
   Y(s)        (1 + s*T1)*(1 + s*T2)
   ----  = mu ----------------------
   U(s)            s*(1 + s*T3)
  </pre>
  <br>
  The time constants <FONT FACE=Courier>T1</FONT> and <FONT FACE=Courier>T2</FONT> must be different from <FONT FACE=Courier>T3</FONT>.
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
      semanticHash = "988dec7a64e6f13bd68d9d288e1174ceb0279135754f84a753272db45c81cd5d",
      effects = {
        __CMP_Effect(
          id = "tpz-discrete.response",
          provides = {"y"},
          domain = "Ts = 0.01 s; BE, FE, TU; mu = 1, T1 = 2, T2 = 0.03, T3 = 0.5; unit step and 0.5 Hz sine (TU)",
          claims = {
            __CMP_Claim(
              id = "tpz-discrete.response/within-band-of-continuous",
              referent = "closed-form",
              statement = "the sampled y stays within 0.02 + 2 % of mu(1+sT1)(1+sT2)/(s(1+sT3)) realised by an MSL 4.1.0 TransferFunction, from t = 1 s",
              tolerance = "chk_step_BE absTol 0.02, relTol 0.02; chk_step_FE absTol 0.02, relTol 0.02; chk_step_TU absTol 0.02, relTol 0.02; chk_sine_TU absTol 0.02, relTol 0.02; report sec 3.6",
              evidence = "report sec 3.6; Tests.LinearSystems.TwoPolesTwoZeroesDiscrete")
          })
      }));
end TwoPolesTwoZeroes;
