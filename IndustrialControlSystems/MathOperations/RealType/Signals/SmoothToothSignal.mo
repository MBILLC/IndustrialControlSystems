within IndustrialControlSystems.MathOperations.RealType.Signals;
model SmoothToothSignal "Smooth tooth Set Point generator, driven by signals"
  extends Interfaces.RealNinOperation(final useInputs=true,final nInput = 2, final FixedPoint=false, final Nbit = 1, final scaleFactor = 1, final MAX = 1, final MIN = 0);
  Modelica.Blocks.Interfaces.BooleanInput ENup "Rising edge starts the rise from u[1] to u[2]" annotation (Placement(
        transformation(extent={{-100,36},{-60,76}}), iconTransformation(extent={{-100,40},
            {-60,80}})));
  Modelica.Blocks.Interfaces.BooleanInput ENdown "Rising edge starts the fall back to u[1]" annotation (Placement(
        transformation(extent={{-100,-70},{-60,-30}}),
                                                     iconTransformation(extent={{-100,
            -80},{-60,-40}})));
  Real ts "Rising transition start time";
  Real td "Falling transition start time";
  Boolean Sali(start=false) "True after the first rising edge of ENup";
  Boolean Scendi(start=false) "True after the first rising edge of ENdown";
  parameter Real alfa(min=0, max=1) =  0.1
    "Portion of time for parabolic junctions"
    annotation(Dialog(group = "Smooth step"));
  parameter Real m =     0.1 "Slope of the ramp"
    annotation(Dialog(group = "Smooth step"));
  parameter Real wait_s = 0 "Rising delay"
    annotation(Dialog(group = "Smooth step"));
  parameter Real wait_d = 0 "Falling delay"
    annotation(Dialog(group = "Smooth step"));
protected
  discrete Boolean Ed_d "Sampled ENdown (edge detection)";
  discrete Boolean Es_d "Sampled ENup (edge detection)";
equation
  // here too: the assertion of fSmoothStep is reached only after the first rising edge of ENup
  assert(alfa>=0 and alfa<=1, "SmoothToothSignal: alfa = " + String(alfa) + " is outside its valid range 0 to 1");
  Ed_d = ENdown;
  Es_d = ENup;

  when
      (pre(Ed_d)== false and Ed_d==true) then
    td = time + wait_d;
    Scendi = true;
  end when;

  when
      (pre(Es_d)== false and Es_d==true) then
    ts = time + wait_s;
    Sali = true;
  end when;

  y = Functions.f(
    Sali,
    Scendi,
    time,
    ts,
    td,
    alfa,
    m,
    u_set[1],
    u_set[2]);

  // No Fixed Point here
  Ufp = zeros(nInput);
  Yfp = 0;

  annotation (Icon(graphics={Line(
          points={{-82,-72},{-66,-72},{-60,-70},{-58,-68},{-54,-62},{-48,-48},{-30,
              38},{-26,48},{-20,52},{-16,54},{26,54},{32,52},{38,48},{42,40},{54,
              -46},{58,-60},{62,-66},{66,-70},{72,-72},{88,-72}},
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
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Math/RealType/Signals/SmoothToothSignal.png\">
  <br><br>
  The output ( <FONT FACE=Courier>y</FONT> ) remains at its initial value, given by the input <FONT FACE=Courier>u[1]</FONT>,
  as long as the enabling input <FONT FACE=Courier>ENup</FONT> has not had a rising edge.<br>
  Then the signal changes smoothly. After the smoth start the signal grows up linearly with a slope <FONT FACE=Courier>m</FONT>.
  When the output signal is close to the final value, given by the input <FONT FACE=Courier>u[2]</FONT>, it is reached smoothly.<br>
  The signal returns to its initial value in a specular way after a rising edge of the input <FONT FACE=Courier>ENdown</FONT>
  (only if <FONT FACE=Courier>ENup</FONT> has already had a rising edge).<br>
  The parameter <FONT FACE=Courier>alfa</FONT> (that has to be coprises between 0 and 1), indicates the portion of the rising 
  time occupied by the smooth junction.<br>
  The rising is delayed by <FONT FACE=Courier>wait_s</FONT> seconds, while the falling is delayed by <FONT FACE=Courier>wait_d</FONT> seconds.<br>
  Initial and final values are externally defined.
  </p>
  <p>
  Limit cases: before the start of the rise the output is <FONT FACE=Courier>u[1]</FONT>, also at negative time; with <FONT FACE=Courier>u[1] = u[2]</FONT> it is that value;
  with <FONT FACE=Courier>m = 0</FONT> the rise stays at <FONT FACE=Courier>u[1]</FONT>. The fall always starts from <FONT FACE=Courier>u[2]</FONT>: a rising edge of <FONT FACE=Courier>ENdown</FONT> before the rise has
  ended (with <FONT FACE=Courier>m = 0</FONT> it never ends) makes the output jump to <FONT FACE=Courier>u[2]</FONT>. An assertion stops the simulation if <FONT FACE=Courier>alfa</FONT> is
  outside [0, 1].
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
    Diagram(graphics),
    __CMP_Evidence(
      schema = "0.1",
      updated = "2026-12-21T20:32:00Z",
      semanticHash = "1706cc90910d41cbac9bcaf882a020b35109d849f95ef2605b7c2ad93928868a",
      effects = {
        __CMP_Effect(
          id = "smoothtooth-signal.output",
          provides = {"y"},
          domain = "0 <= alfa <= 1 (asserted); one parameter set per check; run from t = 0",
          claims = {
            __CMP_Claim(
              id = "smoothtooth-signal.output/passes-inputs-on",
              referent = "closed-form",
              statement = "y changes from u[1] to u[2] from wait_s after the rising edge of ENup and back from wait_d after the rising edge of ENdown with the slope m and the junctions of alfa: the parameters and inputs reach the smooth-step function correctly (expected value: a superposition of four parabolas, not the function)",
              tolerance = "chk_toothSig absTol 1e-8; chk_toothSig0 absTol 1e-8; chk_toothSig1 absTol 1e-8; report sec 3.10",
              domain = "distinct values of every parameter; alfa = 0, 1 and one value between",
              evidence = "report sec 3.10; Tests.MathOperations.SmoothSignalBlocks; Tests.MathOperations.SmoothAlfaLimits"),
            __CMP_Claim(
              id = "smoothtooth-signal.output/limit-cases",
              referent = "closed-form",
              statement = "with equal levels y is that constant, and with m = 0 y holds the initial value",
              tolerance = "chk_toothSigEqual absTol 1e-12; chk_toothSigFlat absTol 1e-12; report sec 3.10",
              evidence = "report sec 3.10; Tests.MathOperations.SmoothSignalEdgeCases")
          })
      },
      limitations = {"alfa outside 0 to 1 stops the simulation (assert); shown by the regression cases MathOperations_SmoothAlfaLimits_Refuse*, not by this report",
                      "a start before time 0 is shown by the regression case MathOperations_SmoothSignalNegativeStart, not by this report",
                      "the fall starts from u[2] whatever the rise has reached: ENdown before the end of the rise makes the output jump"}));
end SmoothToothSignal;
