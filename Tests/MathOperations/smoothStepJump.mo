within Tests.MathOperations;
function smoothStepJump
  "Largest change of fSmoothStep within 1e-9 s of its four segment boundaries (0 up to the slope if continuous)"
  extends Modelica.Icons.Function;
  input Real alfa "Duration of each junction, as a fraction of |yfin - yin|/|M|";
  input Real M "Slope";
  input Real yin "Initial value";
  input Real yfin "Final value (different from yin)";
  output Real jump "Largest change, to the left or to the right of a boundary";
protected
  constant Real tin = 1 "Start of the transition [s]";
  constant Real d = 1e-9 "Distance from the boundary [s]";
  Real T = abs((yfin - yin)/M) "Time the change would take at the full slope [s]";
  Real tb[4] = {tin, tin + alfa*T, tin + T, tin + (1 + alfa)*T} "Segment boundaries [s]";
  Real y "Value at the boundary";
algorithm
  jump := 0;
  for i in 1:4 loop
    y := IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep(tb[i], tin, alfa, M, yin, yfin);
    jump := max(jump, abs(y - IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep(tb[i] - d, tin, alfa, M, yin, yfin)));
    jump := max(jump, abs(y - IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep(tb[i] + d, tin, alfa, M, yin, yfin)));
  end for;
  annotation (Documentation(info="<html>
<p>Calls <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep\">fSmoothStep</a>
at the start of the transition, at the end of the first junction, at the start of the second one and at the end of the
transition, and 1e-9 s before and after each. For a continuous function the result is at most 1e-9 times the slope.
With <code>alfa = 0</code> the boundaries coincide in pairs (no junctions), with <code>alfa = 1</code> the second and the
third one do (no linear part). Use values for which the boundaries are exact in binary arithmetic.</p>
</html>"));
end smoothStepJump;
