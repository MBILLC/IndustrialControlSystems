within IndustrialControlSystems.Applications;
package ProcessControl "Package that contains a list of control oriented applications"
  extends IndustrialControlSystems.Icons.ExamplesPackage;




  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  In this sub-package the library blocks are used to control models of industrial processes:
  </p>
  <ul>
  <li><b>LevelControl</b> &mdash; level control of a tank.</li>
  <li><b>CascadeLevelControl</b> &mdash; level control of a tank with an inner loop on the outlet mass flow rate (cascade).</li>
  <li><b>VelocityDriveControl_AutoTuning</b> &mdash; velocity control of a permanent magnet DC motor driving
      an elastic load, with an auto-tuning PI controller.</li>
  </ul>
  <p>
  </p>
  </HTML>"));
end ProcessControl;
