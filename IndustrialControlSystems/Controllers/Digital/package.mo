within IndustrialControlSystems.Controllers;
package Digital "Digital controllers"
  extends Modelica.Icons.Package;






  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This sub-package contains the algorithmic (incremental, sampled) implementation of the two degree of
  freedom PID controller, with automatic, tracking and manual modes, bias, and increment/decrement lock:
  </p>
  <ul>
  <li><b>PID_2dof</b> &mdash; digital PID with a continuous-valued output.</li>
  <li><b>PID_2dof_TDO</b> &mdash; the same PID with Time Division Output: the output is CSmin or CSmax,
      with a duty cycle given by the control action; each period Ts is divided into TDsteps sub-intervals.</li>
  <li><b>PID_2dof_TDO_FullyEventBased</b> &mdash; Time Division Output in which the switching instant inside
      each period is computed, so no sub-sampling is needed.</li>
  </ul>
  <p>
  All of them are sampled with period Ts, which must be positive.
  </p>
  </HTML>",
          revisions="<html>
</html>"));
end Digital;
