within IndustrialControlSystems.LinearSystems.Continuous;
model SmithDelay "Time delay block for Smith's predictor"
  extends LinearSystems.Interfaces.BaseBlock;
  parameter Real T(min=0) = 1 "Fixed delay time, greater than 0";
equation
  assert(T > 0, "SmithDelay: the delay time T = " + String(T) + " s must be greater than 0");

  y = u - delay(u,T);
  annotation (Icon(graphics={Text(
          extent={{-60,28},{30,-22}},
          lineColor={0,0,0},
          textString="1-e"),
                           Text(
          extent={{10,38},{50,10}},
          lineColor={0,0,0},
          textString="-sT")}),  Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Continuous-time delay block intended for use inside a Smith predictor
  structure.  The block outputs the difference between the current input
  and its delayed version, effectively modelling the part of the process
  response that is attributable to the dead time alone:
  <pre>
   Y(s) = (1 - e^(-s*T)) * U(s)
  </pre>
  When placed in feedback around a process model without delay, this block
  allows the Smith predictor to compensate for the dead time T and achieve
  better closed-loop performance compared to a standard feedback controller.
  The delay time T must be greater than 0: an assertion stops the simulation otherwise
  (<code>min = 0</code> alone would admit 0). The Modelica Language Specification 3.6 still admits a delay time of 0 in <code>delay()</code>; its draft 3.8 requires it to be greater than 0, and so does this library.
  </p>
  <h4>Parameters</h4>
  <table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
    <tr><th>Name</th><th>Default</th><th>Description</th></tr>
    <tr><td>T</td><td>1</td><td>Fixed delay time [s], must satisfy T &gt; 0</td></tr>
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
      updated = "2026-12-21T20:32:00Z",
      semanticHash = "1c42ded95f19c01b9ea04dbfd3cdf56e16687331bd935011f49241372f1b4ff1",
      effects = {
        __CMP_Effect(
          id = "smithdelay-continuous.response",
          provides = {"y"},
          domain = "T = 1.5 s; 0.2 Hz unit sine",
          claims = {
            __CMP_Claim(
              id = "smithdelay-continuous.response/closed-form",
              referent = "closed-form",
              statement = "y(t) = u(t) - u(t - T) (the Smith predictor's mismatch term), with u at the start for the delayed term while t < T",
              tolerance = "chk_smith absTol 1e-4; report sec 3.5",
              evidence = "report sec 3.5; Tests.LinearSystems.ContinuousClosedForms")
          })
      },
      limitations = {"T = 0 is refused (assert): the delay time must be greater than 0; shown by the regression case LinearSystems_ContinuousClosedForms_Refuse_SmithDelay_T_Zero, not by this report"}));
end SmithDelay;
