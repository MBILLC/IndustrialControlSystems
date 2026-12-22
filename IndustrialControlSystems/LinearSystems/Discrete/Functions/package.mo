within IndustrialControlSystems.LinearSystems.Discrete;
package Functions "Functions"
  extends IndustrialControlSystems.Icons.FunctionsPackage;







annotation (Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package collects the low-level discrete-time functions used internally
  by the discrete linear system blocks.  Each function implements one
  particular continuous-time transfer function structure and evaluates the
  corresponding discrete recurrence equation for one time step.
  </p>
  <p>
  Available functions:
  <ul>
    <li><b>fIntegrator</b> &mdash; pure integrator k/s</li>
    <li><b>fDerivator</b> &mdash; pure derivative k*s</li>
    <li><b>f1Pole</b> &mdash; first-order lag k/(1+s*tau)</li>
    <li><b>f1p1z</b> &mdash; lead-lag k*(1+s*T1)/(1+s*T2)</li>
    <li><b>f2p2z</b> &mdash; integrator with pole and two zeros k*(1+s*T1)*(1+s*T2)/(s*(1+s*T3))</li>
    <li><b>fCmplx</b> &mdash; second-order system with complex poles mu*omegan^2/(s^2+2*xi*omegan*s+omegan^2)</li>
  </ul>
  All functions accept a discretisation parameter <code>alfa</code> that
  selects the numerical integration scheme: 0 for Forward Euler, 1 for
  Backward Euler, and 0.5 for Tustin (bilinear) approximation.
  </p>
  </HTML>", revisions="<html>
</html>"),
    __CMP_Evidence(
      schema = "0.3",
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "52bc90862c181ecb2b4ff36aaa7f69c3e0321c672cf239a805ec2d047f1f7384",
      effects = {
        __CMP_Effect(
          id = "recurrence.integrator",
          provides = {"y"},
          covers = {"fIntegrator"},
          domain = "alfa = 1 (BE), 0 (FE), 0.5 (TU); one set of arguments with Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "recurrence.integrator/textbook-recurrence",
              referent = "closed-form",
              statement = "one step equals the textbook recurrence of k/s, written without the alfa-form of the library",
              tolerance = "ok_fIntegrator 1e-10*(1 + |expected|); report sec 3.6",
              evidence = "report sec 3.6; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "recurrence.first-order",
          provides = {"y"},
          covers = {"f1Pole"},
          domain = "alfa = 1 (BE), 0 (FE), 0.5 (TU); one set of arguments with Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "recurrence.first-order/textbook-recurrence",
              referent = "closed-form",
              statement = "one step equals the textbook recurrence of k/(1 + s*tau), written without the alfa-form of the library",
              tolerance = "ok_f1Pole 1e-10*(1 + |expected|); report sec 3.6",
              evidence = "report sec 3.6; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "recurrence.lead-lag",
          provides = {"y"},
          covers = {"f1p1z"},
          domain = "alfa = 1 (BE), 0 (FE), 0.5 (TU); one set of arguments with Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "recurrence.lead-lag/textbook-recurrence",
              referent = "closed-form",
              statement = "one step equals the textbook recurrence of k*(1 + s*T1)/(1 + s*T2), written without the alfa-form of the library",
              tolerance = "ok_f1p1z 1e-10*(1 + |expected|); report sec 3.6",
              evidence = "report sec 3.6; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "recurrence.derivative",
          provides = {"y"},
          covers = {"fDerivator"},
          domain = "alfa = 1 (BE), 0.5 (TU); one set of arguments with Ts = 0.1 s, k = 1 and 3; alfa = 0 is refused (assert)",
          claims = {
            __CMP_Claim(
              id = "recurrence.derivative/textbook-recurrence",
              referent = "closed-form",
              statement = "one step equals the textbook recurrence of k*s, written without the alfa-form of the library",
              tolerance = "ok_fDerivator_unitGain 1e-10*(1 + |expected|); ok_fDerivator_gain 1e-10*(1 + |expected|); report sec 3.6",
              evidence = "report sec 3.6; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "recurrence.complex-poles",
          provides = {"y"},
          covers = {"fCmplx"},
          domain = "alfa = 1 (BE), 0.5 (TU): one set of arguments; alfa = 0 (FE): steady state only",
          claims = {
            __CMP_Claim(
              id = "recurrence.complex-poles/textbook-recurrence",
              referent = "closed-form",
              statement = "one step equals the textbook recurrence of mu*omegan^2/(s^2 + 2*xi*omegan*s + omegan^2) for BE and Tustin, and Forward Euler keeps the steady state mu*u",
              tolerance = "ok_fCmplx 1e-10*(1 + |expected|); report sec 3.6",
              evidence = "report sec 3.6; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "recurrence.two-poles-two-zeroes",
          provides = {"y"},
          covers = {"f2p2z"},
          domain = "alfa = 1, 0, 0.5; Ts = 0.01 s; mu = 1, T1 = 2, T2 = 0.03, T3 = 0.5; called through the block LinearSystems.Discrete.TwoPolesTwoZeroes",
          claims = {
            __CMP_Claim(
              id = "recurrence.two-poles-two-zeroes/within-band-of-continuous",
              referent = "closed-form",
              statement = "through its block, the recurrence stays within 0.02 + 2 % of k*(1 + s*T1)*(1 + s*T2)/(s*(1 + s*T3)): an approximation band, not the recurrence itself; the function is not called directly by a test",
              tolerance = "chk_step_BE absTol 0.02, relTol 0.02; chk_step_FE absTol 0.02, relTol 0.02; chk_step_TU absTol 0.02, relTol 0.02; chk_sine_TU absTol 0.02, relTol 0.02; report sec 3.6",
              evidence = "report sec 3.6; Tests.LinearSystems.TwoPolesTwoZeroesDiscrete")
          })
      },
      limitations = {"fDerivator refuses alfa = 0 (assert): a pure derivative has no Forward Euler recurrence",
                      "fCmplx with alfa = 0 is checked at the steady state only",
                      "f2p2z is checked through its block, within a band"}));
end Functions;
