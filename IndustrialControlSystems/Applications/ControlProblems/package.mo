within IndustrialControlSystems.Applications;
package ControlProblems "Package that contains a list of control oriented examples"
  extends IndustrialControlSystems.Icons.ExamplesPackage;








  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This sub-package contains various examples that show the usage of the library blocks:
  </p>
  <ul>
  <li><b>ProcessControl</b> &mdash; PID control of the typical processes of
      <a href=\"modelica://IndustrialControlSystems.Applications.TransferFunctions.TypicalTF\">TypicalTF</a>,
      compared with their open-loop step responses.</li>
  <li><b>ATProcessControl</b> &mdash; the same processes controlled by the auto-tuning PI controller.</li>
  <li><b>PI_ContinuousVsDigital</b> &mdash; comparison of continuous-time and digital PI controllers.</li>
  <li><b>CascadeControl</b> and <b>CascadeAntiWindup</b> &mdash; cascade control loops, without and with
      anti-windup handling.</li>
  <li><b>SmithPredictor</b> &mdash; control of a process with time delay using a Smith predictor.</li>
  <li><b>DecoupledControl</b> &mdash; control of a two-input two-output process with and
      without a decoupler (sub-package).</li>
  </ul>
  <p>
  </p>
  </HTML>"));
end ControlProblems;
