within IndustrialControlSystems.LinearSystems.Continuous;
model FirstOrder "First order process: mu/(1+tau*s)"
  extends Interfaces.BaseBlock;
  parameter Real tau(min=Modelica.Constants.small) = 2 "pole's time constant"
    annotation(Dialog(group = "Block parameters"));
  parameter Real mu = 1 "Gain"
    annotation(Dialog(group = "Block parameters"));
  parameter Real y_start = 0 "output initial value"
    annotation(Dialog(group = "Initial conditions"));
initial equation
  y = y_start;
equation
  assert(tau > Modelica.Constants.small, "Continuous.FirstOrder: the time constant tau = " + String(tau)
    + " s must be greater than 0");
  y + tau*der(y) = mu*u;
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
  Continuous-time first-order lag block with gain mu and time constant tau.
  The block filters its input signal through a first-order low-pass transfer
  function:
  <pre>
   Y(s)          mu
   ----  = ------------
   U(s)     (1 + s*tau)
  </pre>
  In the time domain: <code>y + tau*der(y) = mu*u</code>.
  An initial output value <code>y_start</code> can be specified.
  </p>
  <h4>Parameters</h4>
  <table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
    <tr><th>Name</th><th>Default</th><th>Description</th></tr>
    <tr><td>tau</td><td>2</td><td>Pole time constant [s]</td></tr>
    <tr><td>mu</td><td>1</td><td>Static gain</td></tr>
    <tr><td>y_start</td><td>0</td><td>Initial value of the output y</td></tr>
  </table>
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
      semanticHash = "989596992ee34667795ab2e6ca7191f0b330bbbf6e1682b2d5e6e5152bc854e5",
      effects = {
        __CMP_Effect(
          id = "fo-continuous.response",
          provides = {"y"},
          domain = "mu = 2, tau = 3 s, y_start = 0.5; step of 2 (linear in mu and the step height: stated, not swept)",
          claims = {
            __CMP_Claim(
              id = "fo-continuous.response/closed-form",
              referent = "closed-form",
              statement = "y = mu/(1 + s*tau) of u from y(0) = y_start: the free decay and the step response equal their closed forms",
              tolerance = "chk_fo absTol 1e-5, relTol 1e-5; report sec 3.5",
              evidence = "report sec 3.5; Tests.LinearSystems.ContinuousClosedForms")
          })
      }));
end FirstOrder;
