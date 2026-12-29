within IndustrialControlSystems.MathOperations.RealType.Signals;
model noiseGen "Noise generator"
  extends Interfaces.RealNinOperation(Ts(min=Modelica.Constants.small), final useInputs=false, final FixedPoint=false, final Nbit = 1, final scaleFactor = 1, final MAX = 1, final MIN = 0);
  parameter Real amp = 0.01 "Amplitude"
    annotation(Evaluate = true, Dialog(group = "Noise generator"));
  parameter Real Tf = 1 "First order filter time constant"
    annotation(Evaluate = true, Dialog(group = "Noise generator"));
  parameter Real X_start = 1 "Initial value"
    annotation(Evaluate = true, Dialog(group = "Noise generator"));
  constant Real m = 2^31 - 1 "coefficient"
    annotation(Dialog(group = "Algorithm"));
  constant Real a = 7^5 "coefficient"
    annotation(Dialog(group = "Algorithm"));
  constant Real c= 10 "coefficient"
    annotation(Dialog(group = "Algorithm"));
protected
  discrete Real X "PRNG state variable";
  discrete Real U "Unscaled random sample";
equation
  assert(Ts > Modelica.Constants.small, "RealType.Signals.noiseGen: the sampling time Ts = " + String(Ts)
    + " s must be greater than 0: the generator has no continuous version");
  // No Fixed Point here
  Ufp = zeros(nInput);
  Yfp = 0;
algorithm
  // initialisation
  when initial() then
     X := X_start;
  end when;

  // Random sample generator algorithm
  when sample(0,Ts) then
       X := (a*X+c)-div((a*X+c),m)*m;
       U := (X/m-0.5)*amp;
       y := (Tf*y+Ts*U)/(Tf+Ts);
  end when;
  annotation (Icon(graphics={Line(
          points={{-58,-50},{-46,72},{-42,36},{-32,86},{-32,-16},{-22,8},{-20,-2},
              {-18,0},{-12,72},{0,2},{4,40},{10,20},{22,52},{22,48},{26,-52},{32,
              -50},{32,-58},{40,-40},{44,-56},{50,-38},{54,-48},{56,-44},{66,78},
              {76,30},{76,28},{76,20}},
          color={0,0,0},
          smooth=Smooth.None,
          thickness=0.5), Text(
          extent={{-100,124},{100,102}},
          lineColor={0,0,0},
          lineThickness=0.5,
          textString="Noise")}), Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of a noisy signal.<br><br>
  
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Math/RealType/Signals/Noise.png\">
  <br><br>
  The output ( <FONT FACE=Courier>y</FONT> ) is the result of an algorithm that produces a sequence of pseudo random values.<br>
  The properties of the signal can be modified through the algorithm parameters: <FONT FACE=Courier>amp</FONT> and <FONT FACE=Courier>X_start</FONT>.<br>
  At each sampling instant (<FONT FACE=Courier>sample(0, Ts)</FONT>) the state of a linear congruential generator is updated,
  <FONT FACE=Courier>X := mod(a*X + c, m)</FONT> with <FONT FACE=Courier>a = 7^5</FONT>, <FONT FACE=Courier>c = 10</FONT>, <FONT FACE=Courier>m = 2^31 - 1</FONT>, and starts from <FONT FACE=Courier>X_start</FONT>.
  The raw sample <FONT FACE=Courier>U = (X/m - 0.5)*amp</FONT>, uniformly distributed in <FONT FACE=Courier>[-0.5, 0.5)*amp</FONT> with zero mean,
  is filtered by a sampled first order low pass filter with time
  constant <FONT FACE=Courier>Tf</FONT> (backward Euler): <FONT FACE=Courier>y := (Tf*y + Ts*U)/(Tf + Ts)</FONT>.
  (Up to version 2.0.0, <FONT FACE=Courier>X</FONT> was divided by <FONT FACE=Courier>2e9</FONT> instead of <FONT FACE=Courier>m</FONT>,
  which put <FONT FACE=Courier>U</FONT> in about <FONT FACE=Courier>[-0.5, 0.57]*amp</FONT> with a positive mean.)
  </p>
  <p><br><b>Fixed Point not available in this model</b>  </p>
  </HTML>", revisions="<html>
<dl><dt>Industrial Control Systems (v 1.0.0) : April-May 2012</dt>
<dl><dt>List of revisions:</dt>
<p><ul>
<li>11 May 2012 (author: Marco Bonvini)</li>
</ul></p>
<dl><dt><b>Main Authors:</b> <br/></dt>
<dd>Marco Bonvini; &lt;<a href=\"mailto:bonvini@elet.polimi.it\">bonvini@elet.polimi.it</a>&gt;</dd>
<dd>Alberto Leva &lt;<a href=\"mailto:leva@elet.polimi.it\">leva@elet.polimi.it</a>&gt;<br/></dd>
<dd>Politecnico di Milano</dd>
<dd>Dipartimento di Elettronica e Informazione</dd>
<dd>Via Ponzio 34/5</dd>
<dd>20133 Milano - ITALIA -<br/></dd>
<dt><b>Copyright:</b> </dt>
<dd>Copyright &copy; 2010-2026, Marco Bonvini and Alberto Leva (Politecnico di Milano).<br/></dd>
<dd><i>The IndustrialControlSystems package is <b>free</b> software; it can be redistributed and/or modified under the terms of the <a href=\"modelica://IndustrialControlSystems.UserGuide.License\">BSD 3-Clause License</a>.</i><br/></dd>
</dl></html>"),
    __CMP_Evidence(
      schema = "0.1",
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "a07591be86491c804725af4fda84c7243f3a62305dcb23c191a8af86c1a3fb6a",
      effects = {
        __CMP_Effect(
          id = "noisegen.statistics",
          provides = {"y"},
          domain = "amp = 1, Ts = 0.01 s, negligible filter time constant; 20000 samples",
          claims = {
            __CMP_Claim(
              id = "noisegen.statistics/zero-mean-bounded",
              referent = "closed-form",
              statement = "the raw sample is uniform in [-amp/2, amp/2): the mean of 20000 samples is 0 within 0.01*amp and every sample is in [-amp/2, amp/2]",
              tolerance = "passed of NoiseGenZeroMean; report sec 3.10",
              evidence = "report sec 3.10; Tests.BugFixes.NoiseGenZeroMean")
          })
      },
      limitations = {"pseudo-random, deterministic for a given seed; only the mean and the range are verified, not the spectrum"}));
end noiseGen;
