within IndustrialControlSystems.MathOperations.RealType;
package Functions "Functions"
  extends IndustrialControlSystems.Icons.FunctionsPackage;


annotation (Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package contains function definitions for real-type mathematical operations and
  signal generation in the IndustrialControlSystems library. It provides:
  </p>
  <ul>
    <li><b>GeneralFunction</b> — the partial base function defining the interface for
        real-valued multi-input, single-output functions (input real vector, output real
        scalar).</li>
    <li><b>GeneralReScalingFunction</b> — the partial base function defining the interface
        for fixed-point rescaling functions, called after the main computation to convert
        the raw result back to a physical value.</li>
    <li><b>fSmoothStep</b> — computes a smooth trapezoidal-velocity transition profile
        between two real values, with configurable slope and parabolic blending.</li>
    <li><b>f</b> — wraps <code>fSmoothStep</code> with Boolean rise/fall control signals,
        providing the core logic for triggered smooth-step signal generators.</li>
    <li><b>toFixedPoint</b> — converts a real value to a saturated fixed-point integer
        using a scale factor and configurable bit-width limits.</li>
  </ul>
  </HTML>", revisions="<html>
</html>"),
    __CMP_Evidence(
      schema = "0.3",
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "42c1b25d6ff9a5d8b786cd9e3cf33b3237857dcf4726b293857eec1909d2eefe",
      effects = {
        __CMP_Effect(
          id = "smoothstep-function.profile",
          provides = {"y"},
          covers = {"fSmoothStep"},
          domain = "0 <= alfa <= 1 (asserted); any t, negative included; M of either sign and 0; yfin above, below and equal to yin",
          claims = {
            __CMP_Claim(
              id = "smoothstep-function.profile/closed-form",
              referent = "closed-form",
              statement = "y is yin before tin, then a parabola, a line of slope M and a parabola to yfin, each junction lasting alfa*|yfin - yin|/|M|; it is continuous at the four segment boundaries, also for alfa = 0 (pure ramp) and 1 (no line); it is the constant yin for yfin = yin and for M = 0",
              tolerance = "ok_fSmoothStep 1e-10*(1 + |expected|), 1e-8 across a segment boundary; report sec 3.9",
              domain = "alfa = 0, 0.25 and 1",
              evidence = "report sec 3.9; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "smoothtooth-function.profile",
          provides = {"y"},
          covers = {"f"},
          domain = "0 <= alfa <= 1 (asserted by fSmoothStep); td at or after the end of the rise (asserted)",
          claims = {
            __CMP_Claim(
              id = "smoothtooth-function.profile/closed-form",
              referent = "closed-form",
              statement = "y is yin before up, the smooth step from yin to yfin at ts after up, and the smooth step back to yin at td after down",
              tolerance = "ok_f 1e-10*(1 + |expected|); chk_f absTol 1e-8; report sec 3.9",
              domain = "alfa = 0.25; and alfa = 0.5 with the fall starting exactly at the end of the rise",
              evidence = "report sec 3.9; Tests.FunctionChecks; Tests.MathOperations.SmoothToothTiming")
          }),
        __CMP_Effect(
          id = "fixed-point-function.conversion",
          provides = {"y"},
          covers = {"toFixedPoint"},
          domain = "scaleFactor = 100, limits +-1000; both signs",
          claims = {
            __CMP_Claim(
              id = "fixed-point-function.conversion/rounded-and-saturated",
              referent = "closed-form",
              statement = "y is u*scaleFactor rounded to the nearest integer and limited to [MIN, MAX]",
              tolerance = "ok_toFixedPoint (exact); report sec 3.9",
              evidence = "report sec 3.9; Tests.FunctionChecks")
          })
      },
      limitations = {"alfa outside 0 to 1 stops the simulation (assert in fSmoothStep)",
                      "f refuses (assert) a fall that starts before the end of the rise, td < ts + (1 + alfa)*|yfin - yin|/|m|; shown by the regression case MathOperations_SmoothToothTiming_Refuse_td_f_DuringRise, not by this report; f checks with the levels it is given at each call",
                      "a value exactly halfway between two integers rounds away from zero (toFixedPoint); not checked"}));
end Functions;
