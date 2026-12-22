within IndustrialControlSystems;
package Applications "Applicative examples"
  extends Modelica.Icons.ExamplesPackage;




  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package contains a quite large set of examples to better understand and use the library.
  It is organised into the following sub-packages:
  </p>
  <ul>
  <li><b>TransferFunctions</b> &mdash; a collection of typical process transfer functions (first order,
      delay, integrator, overshooting, undershooting, oscillating, ...), used by the other examples.</li>
  <li><b>ControlProblems</b> &mdash; control-oriented examples (PID and auto-tuning control of typical
      processes, cascade control, Smith predictor, decoupling, continuous vs. digital PI).</li>
  <li><b>ProcessControl</b> &mdash; control of models of industrial processes (tank level, drive velocity).</li>
  <li><b>ControlStrategies</b> &mdash; signal conditioning examples (lead-lag filtering of a sensor signal).</li>
  </ul>
  <p>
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
</dl></html>"));
end Applications;
