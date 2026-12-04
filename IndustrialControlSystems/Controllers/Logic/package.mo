within IndustrialControlSystems.Controllers;
package Logic "Logic controllers"
  extends Modelica.Icons.Package;




  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This sub-package contains basic discontinuous (logic) controllers that produce a
  binary or quantised control output rather than a continuously variable signal. The
  following models are provided:
  <ul>
  <li><b>Relay</b> &mdash; an ideal two-position relay. The output is Ymax when the input
      <em>u</em> is at or above the threshold Th, and Ymin otherwise. No hysteresis is applied.</li>
  <li><b>RelayHysteresis</b> &mdash; a relay with a hysteresis band. The output switches to
      Ymax when <em>u</em> reaches the upper threshold ThH and back to Ymin only when <em>u</em>
      falls to the lower threshold ThL. The hysteresis reduces chattering near the switching point.</li>
  </ul>
  Both blocks have a single input <em>u</em> (to use them as controllers, connect for example the
  control error) and work in continuous time (Ts &le; 0) or sampled (Ts &gt; 0). The auto-tuning
  controllers in the <b>AutoTuning</b> sub-package implement their own relay and do not use these blocks.
  Simulation examples are provided in the separate <b>Tests</b> library (Tests.Controllers.Logic).
  </p>
  </HTML>",
          revisions="<html>
</html>"));
end Logic;
