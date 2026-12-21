within Tests.LinearSystems;
model ComplexPolesDiscrete
  "Discrete ComplexPoles (BE, FE, Tustin) against the closed-form step response of the discretised second-order system"
  extends Modelica.Icons.Example;
  import IndustrialControlSystems.LinearSystems.Discrete.Types.discrMethod;
  parameter Real t0 = 1.05 "Step time, between two samples of either sampling time [s]";
  parameter Real h = 1 "Step height";
  parameter Real Ts1 = 0.1 "Sampling time of set 1 [s]";
  parameter Real mu1 = 2 "Gain, set 1";
  parameter Real xi1 = 0.3 "Damping coefficient, set 1";
  parameter Real w1 = 2 "Natural frequency, set 1 [rad/s]";
  parameter Real Ts2 = 0.4 "Sampling time of set 2 [s]";
  parameter Real mu2 = 1.5 "Gain, set 2";
  parameter Real xi2 = 0.7 "Damping coefficient, set 2";
  parameter Real w2 = 1.2 "Natural frequency, set 2 [rad/s]";
  Real m1 = max(0, noEvent(floor(time/Ts1)) - floor(t0/Ts1))
    "Samples of set 1 since the step, counting the current one (valid between samples)";
  Real m2 = max(0, noEvent(floor(time/Ts2)) - floor(t0/Ts2))
    "Samples of set 2 since the step, counting the current one (valid between samples)";
  Modelica.Blocks.Sources.Step step(height=h, startTime=t0) "Step of height h at t0";
  IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles cp1_BE(Ts=Ts1, method=discrMethod.BE, mu=mu1, xi=xi1, omegan=w1) "Set 1, BE";
  IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles cp1_FE(Ts=Ts1, method=discrMethod.FE, mu=mu1, xi=xi1, omegan=w1) "Set 1, FE";
  IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles cp1_TU(Ts=Ts1, method=discrMethod.TU, mu=mu1, xi=xi1, omegan=w1) "Set 1, Tustin";
  IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles cp2_BE(Ts=Ts2, method=discrMethod.BE, mu=mu2, xi=xi2, omegan=w2) "Set 2, BE";
  IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles cp2_FE(Ts=Ts2, method=discrMethod.FE, mu=mu2, xi=xi2, omegan=w2) "Set 2, FE";
  IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles cp2_TU(Ts=Ts2, method=discrMethod.TU, mu=mu2, xi=xi2, omegan=w2) "Set 2, Tustin";
  Utilities.CheckReal chk1_BE(absTol=1e-9, tStart=Ts1/2, dt=Ts1) "Set 1, BE, closed form";
  Utilities.CheckReal chk1_FE(absTol=1e-9, tStart=Ts1/2, dt=Ts1) "Set 1, FE, closed form";
  Utilities.CheckReal chk1_TU(absTol=1e-9, tStart=Ts1/2, dt=Ts1) "Set 1, Tustin, closed form";
  Utilities.CheckReal chk2_BE(absTol=1e-9, tStart=Ts2/2, dt=Ts2) "Set 2, BE, closed form";
  Utilities.CheckReal chk2_FE(absTol=1e-9, tStart=Ts2/2, dt=Ts2) "Set 2, FE, closed form";
  Utilities.CheckReal chk2_TU(absTol=1e-9, tStart=Ts2/2, dt=Ts2) "Set 2, Tustin, closed form";
  Boolean passed = chk1_BE.passed and chk1_FE.passed and chk1_TU.passed and chk2_BE.passed and chk2_FE.passed
    and chk2_TU.passed "true if every check in this test passed";

protected
  function yStep "Step response from rest of the discretised second-order system, m samples after the step"
    input Real a "alfa: 1 BE, 0 FE, 0.5 TU";
    input Real m "Samples since the step, counting the current one";
    input Real Ts "Sampling time [s]";
    input Real mu "Gain";
    input Real xi "Damping coefficient, the poles must be complex";
    input Real w "Natural frequency [rad/s]";
    input Real h "Step height";
    output Real y "Output";
  protected
    Real c = w*Ts;
    Real b = 1 - a;
    Real d2 = 1 + 2*xi*c*a + c^2*a^2 "Denominator of H(z): d2*z^2 + d1*z + d0";
    Real d1 = -2 + 2*xi*c*(b - a) + 2*c^2*a*b;
    Real d0 = 1 - 2*xi*c*b + c^2*b^2;
    Real re = -d1/(2*d2) "Pole p = re + j*im";
    Real im = sqrt(4*d2*d0 - d1^2)/(2*d2);
    Real nr = a*re + b "a*p + b, real part";
    Real ni = a*im "a*p + b, imaginary part";
    Real Nr = mu*c^2*(nr^2 - ni^2) "Numerator mu*c^2*(a*p + b)^2 at the pole, real part";
    Real Ni = mu*c^2*2*nr*ni "Imaginary part";
    Real Dr = -2*d2*im^2 "d2*(p - conj(p))*(p - 1), real part";
    Real Di = 2*d2*im*(re - 1) "Imaginary part";
    Real Rr = (Nr*Dr + Ni*Di)/(Dr^2 + Di^2) "Residue factor R = N(p)/(d2*(p - conj(p))*(p - 1)), real part";
    Real Ri = (Ni*Dr - Nr*Di)/(Dr^2 + Di^2) "Imaginary part";
    Real r = sqrt(re^2 + im^2) "|p|";
    Real th = atan2(im, re) "arg(p)";
  algorithm
    y := if m < 1 then 0 else h*(mu + 2*r^(m - 1)*(Rr*cos((m - 1)*th) - Ri*sin((m - 1)*th)));
  end yStep;
equation
  connect(step.y, cp1_BE.u);
  connect(step.y, cp1_FE.u);
  connect(step.y, cp1_TU.u);
  connect(step.y, cp2_BE.u);
  connect(step.y, cp2_FE.u);
  connect(step.y, cp2_TU.u);
  chk1_BE.actual = cp1_BE.y;
  chk1_BE.expected = yStep(1, m1, Ts1, mu1, xi1, w1, h);
  chk1_FE.actual = cp1_FE.y;
  chk1_FE.expected = yStep(0, m1, Ts1, mu1, xi1, w1, h);
  chk1_TU.actual = cp1_TU.y;
  chk1_TU.expected = yStep(0.5, m1, Ts1, mu1, xi1, w1, h);
  chk2_BE.actual = cp2_BE.y;
  chk2_BE.expected = yStep(1, m2, Ts2, mu2, xi2, w2, h);
  chk2_FE.actual = cp2_FE.y;
  chk2_FE.expected = yStep(0, m2, Ts2, mu2, xi2, w2, h);
  chk2_TU.actual = cp2_TU.y;
  chk2_TU.expected = yStep(0.5, m2, Ts2, mu2, xi2, w2, h);
  annotation (
    experiment(StopTime=20, Interval=0.05),
    Documentation(info="<html>
<p>Response test of
<a href=\"modelica://IndustrialControlSystems.LinearSystems.Discrete.ComplexPoles\">LinearSystems.Discrete.ComplexPoles</a>
against an expected value written in this test from the definition of the discretisation, not from the recurrence of the
library (<code>Functions.fCmplx</code>).</p>
<p>The block discretises <code>mu/(1 + 2*xi*s/w + (s/w)^2)</code> with
<code>s = (z - 1)/(Ts*(a*z + 1 - a))</code>: <code>a</code> = 1 Backward Euler, 0 Forward Euler, 0.5 Tustin. With
<code>c = w*Ts</code> and <code>b = 1 - a</code> that gives</p>
<pre>
H(z) = mu*c^2*(a*z + b)^2 / (d2*z^2 + d1*z + d0)
d2 = 1 + 2*xi*c*a + c^2*a^2,  d1 = -2 + 2*xi*c*(b - a) + 2*c^2*a*b,  d0 = 1 - 2*xi*c*b + c^2*b^2
</pre>
<p>From rest, the response to a step of height <code>h</code> is the sum of the residues of
<code>H(z)*z^k/(z - 1)</code>. With the complex pole pair <code>p, conj(p)</code>, <code>k</code> samples after the first
sample that sees the step,</p>
<pre>
y[k] = h*(mu + 2*Re(R*p^k)),   R = N(p)/(d2*(p - conj(p))*(p - 1)),   N(z) = mu*c^2*(a*z + b)^2
</pre>
<p>(function <code>yStep</code>). Each method is checked with two parameter sets: <code>Ts</code> = 0.1 s, <code>mu</code> = 2,
<code>xi</code> = 0.3, <code>w</code> = 2 rad/s (<code>w*Ts</code> = 0.2), and <code>Ts</code> = 0.4 s, <code>mu</code> = 1.5,
<code>xi</code> = 0.7, <code>w</code> = 1.2 rad/s (<code>w*Ts</code> = 0.48), from rest (<code>y_start = dy_start = 0</code>), with a
unit step at 1.05 s, between two samples. The poles of every discretisation are complex for both sets. The checks read the
output in the middle of each sampling interval, 1e-9 absolute. The verdict is <code>passed</code>. There is no diagram: the
checks are equations.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"complexpoles-discrete.response/closed-form-step-response"}));
end ComplexPolesDiscrete;
