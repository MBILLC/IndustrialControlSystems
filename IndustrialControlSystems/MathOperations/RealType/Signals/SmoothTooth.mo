within IndustrialControlSystems.MathOperations.RealType.Signals;
model SmoothTooth "Smooth tooth Set point generator"
  extends Interfaces.RealNinOperation(final useInputs=false, final FixedPoint=false, final Nbit = 1, final scaleFactor = 1, final MAX = 1, final MIN = 0);
  parameter Real ts = 10 "Initial rising time"
    annotation(Dialog(group = "Smooth step"));
  parameter Real td = 29 "Initial falling time"
    annotation(Dialog(group = "Smooth step"));
  parameter Real alfa(min=0, max=1) = 0.1
    "Portion of time for parabolic junctions"
    annotation(Dialog(group = "Smooth step"));
  parameter Real yin = 0 "Output initial value"
    annotation(Dialog(group = "Smooth step"));
  parameter Real yfin = 1 "Output final value"
    annotation(Dialog(group = "Smooth step"));
  parameter Real m(min=0) = 0.1 "Size of the slope of the ramps (not negative)"
    annotation(Dialog(group = "Smooth step"));
equation
  assert(alfa>=0 and alfa<=1, "SmoothTooth: alfa = " + String(alfa) + " is outside its valid range 0 to 1");
  assert(m >= 0, "SmoothTooth: m = " + String(m) + " is the size of the slope of the ramps and must be >= 0 (yin and yfin give the direction)");
  assert(if abs(m) > 0 then td>ts+(abs(yin-yfin)/m)*(1+alfa) else abs(yin-yfin) <= 0,
    "SmoothTooth: the fall starts at td = " + String(td) + " s, before the end of the rise that starts at ts = " + String(ts)
    + " s; td > ts + (1 + alfa)*|yfin - yin|/m is required (alfa = " + String(alfa) + ", m = " + String(m) + ", yin = "
    + String(yin) + ", yfin = " + String(yfin) + "; with m = 0 the rise never ends: set m > 0)");

  y = if (time<td) then
         Functions.fSmoothStep(time,ts,alfa,m,yin,yfin) else
         Functions.fSmoothStep(time,td,alfa,m,yfin,yin);

  // No Fixed Point here
  Ufp = zeros(nInput);
  Yfp = 0;

  annotation (Icon(graphics={Line(
          points={{-86,-64},{-70,-64},{-64,-62},{-62,-60},{-58,-54},{
              -52,-40},{-34,46},{-30,56},{-24,60},{-20,62},{22,62},{
              28,60},{34,56},{38,48},{50,-38},{54,-52},{58,-58},{62,
              -62},{68,-64},{84,-64}},
          color={0,0,0},
          thickness=0.5,
          smooth=Smooth.None), Text(
          extent={{-102,126},{100,108}},
          lineColor={0,0,0},
          textString="smooth thooth")}),
                                 Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of a smooth tooth signal.
  <br><br>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Math/RealType/Signals/SmoothTooth.png\">
  <br><br>
  The output ( <FONT FACE=Courier>y</FONT> ) remains at its initial value <FONT FACE=Courier>yin</FONT> until time 
  is equal to <FONT FACE=Courier>ts</FONT>.<br>
  Then the signal changes smoothly. After the smoth start the signal grows up linearly with a slope <FONT FACE=Courier>m</FONT>.
  When the output signal is close to the final value <FONT FACE=Courier>yfin</FONT>, it is reached smoothly.<br>
  At time <FONT FACE=Courier>td</FONT> the signal returns at its initial value in a specular way.<br>
  The parameter <FONT FACE=Courier>alfa</FONT> (that has to be coprises between 0 and 1), indicates the portion of the rising 
  time occupied by the smooth junction.<br>
  In figure are compared two models that have respectively <FONT FACE=Courier>alfa = 0.1</FONT> and <FONT FACE=Courier>alfa = 0.4</FONT>.
  </p>
  <p><br><b>Fixed Point not available in this model</b>  </p>
    <p>
  With <FONT FACE=Courier>D = abs(yfin - yin)</FONT>, each parabolic junction lasts <FONT FACE=Courier>alfa*D/m</FONT> and the whole transition
  lasts <FONT FACE=Courier>(1 + alfa)*D/m</FONT> (see <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep\">fSmoothStep</a>).
  </p>
  <p>
  Limit cases: before <FONT FACE=Courier>ts</FONT> the output is <FONT FACE=Courier>yin</FONT>, also at negative time; with <FONT FACE=Courier>yfin = yin</FONT> it is that constant.
  <FONT FACE=Courier>m = 0</FONT> with different levels is refused (assertion), because the rise cannot end before <FONT FACE=Courier>td</FONT>. <FONT FACE=Courier>m</FONT> is the size of the slope
  and must be &gt;= 0 (<FONT FACE=Courier>min = 0</FONT> and an assertion); until version 2.0.3 a negative <FONT FACE=Courier>m</FONT> was accepted and switched off the check that the rise ends before <FONT FACE=Courier>td</FONT>.
  The fall must start after the end of the rise, <FONT FACE=Courier>td &gt; ts + (1 + alfa)*D/m</FONT>: otherwise an assertion
  that names the values stops the simulation.
  An assertion stops the simulation if <FONT FACE=Courier>alfa</FONT> is outside [0, 1].
  </p>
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
      updated = "2026-12-21T20:32:00Z",
      semanticHash = "439ba9ce1f01fb90213a44edfe622fd4e18199af81f713ac52762e790826ecfc",
      effects = {
        __CMP_Effect(
          id = "smoothtooth.output",
          provides = {"y"},
          domain = "0 <= alfa <= 1 (asserted); one parameter set per check; run from t = 0",
          claims = {
            __CMP_Claim(
              id = "smoothtooth.output/passes-inputs-on",
              referent = "closed-form",
              statement = "y changes from yin to yfin from ts and back from td with the slope m and the junctions of alfa: the parameters and inputs reach the smooth-step function correctly (expected value: a superposition of four parabolas, not the function)",
              tolerance = "chk_tooth absTol 1e-8; chk_tooth0 absTol 1e-8; chk_tooth1 absTol 1e-8; report sec 3.10",
              domain = "distinct values of every parameter; alfa = 0, 1 and one value between",
              evidence = "report sec 3.10; Tests.MathOperations.SmoothSignalBlocks; Tests.MathOperations.SmoothAlfaLimits; Tests.MathOperations.SmoothToothTiming"),
            __CMP_Claim(
              id = "smoothtooth.output/limit-cases",
              referent = "closed-form",
              statement = "with equal levels y is that constant, also with m = 0",
              tolerance = "chk_toothEqual absTol 1e-12; chk_toothEqualFlat absTol 1e-12; report sec 3.10",
              evidence = "report sec 3.10; Tests.MathOperations.SmoothSignalEdgeCases")
          })
      },
      limitations = {"alfa outside 0 to 1 stops the simulation (assert); shown by the regression cases MathOperations_SmoothAlfaLimits_Refuse*, not by this report",
                      "a start before time 0 is shown by the regression case MathOperations_SmoothSignalNegativeStart, not by this report",
                      "td before the end of the rise, and m = 0 with different levels, are refused (assert); shown by the regression case MathOperations_SmoothToothTiming_Refuse_tooth_td_DuringRise, not by this report",
                      "a negative m is refused (assert): m is the size of the slope; shown by the regression case MathOperations_SmoothToothTiming_Refuse_tooth_m_Negative, not by this report"}));
end SmoothTooth;
