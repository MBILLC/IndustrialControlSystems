within Tests.MathOperations;
function smoothProfile
  "Expected value of a smooth step, by superposition of four parabolas (independent of fSmoothStep)"
  extends Modelica.Icons.Function;
  input Real tau "Time since the start of the transition [s]";
  input Real alfa "Duration of each junction, as a fraction of |yfin - yin|/m (> 0)";
  input Real m "Slope of the ramp (> 0)";
  input Real yin "Initial value";
  input Real yfin "Final value (different from yin)";
  output Real y "Value at tau";
protected
  Real T = abs(yfin - yin)/m "Time the change would take at the full slope [s]";
  Real Tb = alfa*T "Duration of one junction [s]";
algorithm
  y := yin + (yfin - yin)/(2*Tb*T)*(max(0, tau)^2 - max(0, tau - Tb)^2 - max(0, tau - T)^2 + max(0, tau - T - Tb)^2);
  annotation (Documentation(info="<html>
<p>The slope of a smooth step is a trapezoid: it rises linearly to <code>m</code> during the first junction of
duration <code>Tb = alfa*T</code>, with <code>T = |yfin - yin|/m</code>, stays there until <code>T</code>, and falls to 0
during the second junction, until <code>T + Tb</code>. A trapezoid is the sum of four ramps, starting at 0, <code>Tb</code>,
<code>T</code> and <code>T + Tb</code>, so its integral is the sum of four parabolas:</p>
<pre>
y = yin + (yfin - yin)/(2*Tb*T)*(p(tau) - p(tau - Tb) - p(tau - T) + p(tau - T - Tb)),   p(x) = max(0, x)^2
</pre>
<p>This is the expected value of the self-checking tests of the smooth-step signal blocks. It does not use the
piecewise form of
<a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep\">fSmoothStep</a>.
It needs <code>yfin</code> different from <code>yin</code>, <code>m &gt; 0</code> and <code>0 &lt; alfa &le; 1</code>.</p>
</html>"));
end smoothProfile;
