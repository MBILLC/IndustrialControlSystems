within IndustrialControlSystems.Controllers;
package Blocks "Simple linear blocks for control purposes"
  extends Modelica.Icons.Package;








  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This sub-package contains the basic building blocks for control system design. Unlike the
  blocks in the LinearSystems package, these components include output saturation with
  configurable limits (Ymin, Ymax, active if AntiWindup = true) and a tracking mode that allows bumpless transfer
  between automatic control and an externally supplied reference signal. The following
  blocks are provided:
  <ul>
  <li><b>P</b> &mdash; proportional block with gain Kp, saturation and tracking mode.</li>
  <li><b>I</b> &mdash; pure integrator with time constant T, saturation and tracking mode.</li>
  <li><b>FO</b> &mdash; first-order (lag) filter with gain and time constant, saturation
      and tracking mode.</li>
  <li><b>LeadLAG</b> &mdash; lead-lag compensator, saturation and tracking mode.</li>
  <li><b>ComplexPoles</b> &mdash; second-order block with complex conjugate poles, saturation
      and tracking mode.</li>
  </ul>
  All blocks are continuous-time (they have no sampling time parameter). In tracking mode
  (TS = true) the output follows TR and the internal states follow it with the small time
  constant eps, so that the return to normal operation is bumpless.
  <br/><br/>
  The time constants T, Tp and eps and the natural frequency omega must be greater than 0: an assertion stops the
  simulation otherwise. An unstable pole (a negative time constant) is modelled with
  <a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.TransferFunction\">LinearSystems.Continuous.TransferFunction</a>.
  </p>
  </HTML>",
          revisions="<html>
</html>"));
end Blocks;
