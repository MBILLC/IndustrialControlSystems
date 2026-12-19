within Tests.BugFixes;
model NoiseGenZeroMean "noiseGen: zero-mean noise within [-amp/2, amp/2]"
  extends Modelica.Icons.Example;
  parameter Real amp = 1 "Amplitude";
  IndustrialControlSystems.MathOperations.RealType.Signals.noiseGen noise(amp=amp, Ts=0.01, Tf=1e-6)
    "Noise generator, filter time constant negligible (y = raw sample)";
  discrete Real ySum(start=0, fixed=true) "Sum of the samples";
  discrete Integer n(start=0, fixed=true) "Number of samples";
  discrete Real yMax(start=-1e10, fixed=true) "Largest sample";
  discrete Real yMin(start=1e10, fixed=true) "Smallest sample";
  Real mean = if n > 0 then ySum/n else 0 "Mean of the samples";
  Boolean passed = n > 10000 and abs(mean) < 0.01*amp and yMax <= 0.5*amp and yMin >= -0.5*amp
    "true if the mean is zero within 0.01*amp and every sample is in [-amp/2, amp/2]";
equation
  when sample(0.005, 0.01) then
    ySum = pre(ySum) + noise.y;
    n = pre(n) + 1;
    yMax = max(pre(yMax), noise.y);
    yMin = min(pre(yMin), noise.y);
  end when;
  when terminal() then
    assert(passed, "noiseGen: mean = " + String(mean) + ", range [" + String(yMin) + ", " + String(yMax)
      + "], expected mean 0 and range within [-amp/2, amp/2]", AssertionLevel.warning);
  end when;
  annotation (
    experiment(StopTime=200, Interval=0.1, Tolerance=1e-6),
    Documentation(info="<html>
<p>Samples <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Signals.noiseGen\">noiseGen</a>
(<code>amp = 1</code>, <code>Ts = 0.01</code>, negligible filter time constant, so the output is the raw
sample) 20000 times. The raw sample is uniform in <code>[-0.5, 0.5)*amp</code>: the mean must be
0 within <code>0.01*amp</code> (the standard error of the mean is about <code>0.002*amp</code>) and
every sample must be in <code>[-amp/2, amp/2]</code>. Up to version 2.0.0 the state was divided by
<code>2e9</code> instead of <code>2^31 - 1</code>, giving a mean of about <code>+0.037*amp</code> and
samples up to <code>0.57*amp</code>.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"noisegen.statistics/zero-mean-bounded"}));
end NoiseGenZeroMean;
