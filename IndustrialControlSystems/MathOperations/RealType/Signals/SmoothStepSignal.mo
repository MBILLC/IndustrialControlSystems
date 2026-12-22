within IndustrialControlSystems.MathOperations.RealType.Signals;
model SmoothStepSignal "Smooth step Set Point generator, driven by signals"
  extends Interfaces.RealNinOperation(final useInputs=false, final FixedPoint=false, final Nbit = 1, final scaleFactor = 1, final MAX = 1, final MIN = 0);
  Modelica.Blocks.Interfaces.BooleanInput ENup "Rising edge starts the transition" annotation (Placement(
        transformation(extent={{-100,40},{-60,80}}), iconTransformation(extent={{-100,40},
            {-60,80}})));
  parameter Real alfa(min=0, max=1) = 0.1
    "Portion of time for parabolic junctions"
    annotation(Dialog(group = "Smooth step"));
  parameter Real yin = 0 "Output initial value"
    annotation(Dialog(group = "Smooth step"));
  parameter Real yfin = 1 "Output final value"
    annotation(Dialog(group = "Smooth step"));
  parameter Real m = 0.1 "Slope of the ramp"
    annotation(Dialog(group = "Smooth step"));
  parameter Real tin = 10
    "Not used: the transition starts at the rising edge of ENup plus delay (kept for compatibility)"
    annotation(Dialog(group = "Smooth step", enable = false));
  parameter Real delay = 0 "Delay"
    annotation(Dialog(group = "Smooth step"));
protected
  discrete Boolean En_d "Sampled ENup (edge detection)";
  discrete Boolean St(start=false) "Flag: transition started";
  Real StartTime(   start=0) "Time of the last rising edge of ENup [s]";
equation
  // here too: the assertion of fSmoothStep is reached only after the first rising edge of ENup
  assert(alfa>=0 and alfa<=1, "SmoothStepSignal: alfa = " + String(alfa) + " is outside its valid range 0 to 1");
  En_d = ENup;
  when
      (pre(En_d)== false and En_d==true) then
    StartTime = time;
    St = true;
  end when;
  y = if
        (St==false) then
                        yin else Functions.fSmoothStep(time,StartTime+delay,alfa,m,yin,yfin);

  // No Fixed Point here
  Ufp = zeros(nInput);
  Yfp = 0;

  annotation (Icon(graphics={Line(
          points={{-94,-86},{-62,-86},{-56,-84},{-50,-80},{-42,-72},{-32,-58},{22,
              60},{30,70},{38,76},{48,80},{62,82},{82,82}},
          color={0,0,0},
          smooth=Smooth.None,
          thickness=0.5), Text(
          extent={{-100,124},{100,104}},
          lineColor={0,0,0},
          textString="smooth step")}),
                            Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of a smooth step signal.
  <br><br>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Math/RealType/Signals/SmoothStepSignal.png\">
  <br><br>
  The output ( <FONT FACE=Courier>y</FONT> ) remains at its initial value <FONT FACE=Courier>yin</FONT> 
  until the enabling input <FONT FACE=Courier>ENup</FONT> remains <FONT FACE=Courier>false</FONT>.<br>
  Then the signal changes smoothly. After the smoth start the signal grows up linearly with a slope <FONT FACE=Courier>m</FONT>.
  When the output signal is close to the final value <FONT FACE=Courier>yfin</FONT>, it is reached smoothly.<br>
  The parameter <FONT FACE=Courier>alfa</FONT> (that has to be coprises between 0 and 1), indicates the portion of the rising 
  time occupied by the smooth junction.<br>
  In this case <FONT FACE=Courier>alfa = 0.1</FONT>, this indicates that each junction occupy the 10 % of the total rising time.<br>
  The additional parameter <FONT FACE=Courier>Delay = 1.5</FONT>, indicates that the output has to be delayed by <FONT FACE=Courier>1.5</FONT> seconds. 
    </p>
  <p><br><b>Fixed Point not available in this model</b>  </p>
    <p>
  The transition starts at the time of the last rising edge of <FONT FACE=Courier>ENup</FONT> plus <FONT FACE=Courier>delay</FONT>, and is computed
  with <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep\">fSmoothStep</a>.
  The parameter <FONT FACE=Courier>tin</FONT> is not used by this block (the start time comes from <FONT FACE=Courier>ENup</FONT>);
  it is kept, greyed out in the parameter dialog, so that existing models that set it still load.
  </p>
  <p>
  With <FONT FACE=Courier>D = abs(yfin - yin)</FONT>, each parabolic junction lasts <FONT FACE=Courier>alfa*D/m</FONT> and the whole transition
  lasts <FONT FACE=Courier>(1 + alfa)*D/m</FONT> (see <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep\">fSmoothStep</a>).
  </p>
  <p>
  Limit cases: before the start of the transition the output is <FONT FACE=Courier>yin</FONT>, also at negative time; with <FONT FACE=Courier>yfin = yin</FONT> it is that
  constant; with <FONT FACE=Courier>m = 0</FONT> it stays at <FONT FACE=Courier>yin</FONT>. An assertion stops the simulation
  if <FONT FACE=Courier>alfa</FONT> is outside [0, 1].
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
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "4cd70a912ff8b00746ac32b16fbd41f3c485945d180c5126d931fd12dda5a247",
      effects = {
        __CMP_Effect(
          id = "smoothstep-signal.output",
          provides = {"y"},
          domain = "0 <= alfa <= 1 (asserted); one parameter set per check; run from t = 0",
          claims = {
            __CMP_Claim(
              id = "smoothstep-signal.output/passes-inputs-on",
              referent = "closed-form",
              statement = "y changes from yin to yfin from delay after the rising edge of ENup with the slope m and the junctions of alfa: the parameters and inputs reach the smooth-step function correctly (expected value: a superposition of four parabolas, not the function)",
              tolerance = "chk_stepSig absTol 1e-8; chk_stepSig0 absTol 1e-8; chk_stepSig1 absTol 1e-8; report sec 3.10",
              domain = "distinct values of every parameter; alfa = 0, 1 and one value between",
              evidence = "report sec 3.10; Tests.MathOperations.SmoothSignalBlocks; Tests.MathOperations.SmoothAlfaLimits"),
            __CMP_Claim(
              id = "smoothstep-signal.output/limit-cases",
              referent = "closed-form",
              statement = "with equal levels y is that constant, and with m = 0 y holds the initial value",
              tolerance = "chk_stepSigEqual absTol 1e-12; chk_stepSigFlat absTol 1e-12; report sec 3.10",
              evidence = "report sec 3.10; Tests.MathOperations.SmoothSignalEdgeCases")
          })
      },
      limitations = {"alfa outside 0 to 1 stops the simulation (assert); shown by the regression cases MathOperations_SmoothAlfaLimits_Refuse*, not by this report",
                      "a start before time 0 is shown by the regression case MathOperations_SmoothSignalNegativeStart, not by this report",
                      "the parameter tin is not used"}));
end SmoothStepSignal;
