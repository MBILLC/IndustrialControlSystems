within IndustrialControlSystems.MathOperations.RealType;
model Pow "Power of two real numbers"
  extends
    IndustrialControlSystems.MathOperations.RealType.Interfaces.RealSimpleOperation;
equation

  if FixedPoint then

    // Overflow : Numerical error
    assert(U1fp > MIN and U1fp < MAX, "Overflow error, chose a different scale factor or Nbit");
    assert(U2fp > MIN and U2fp < MAX, "Overflow error, chose a different scale factor or Nbit");

    // FixedPoint variables
    // conversion from Real to Integer
    U1fp = integer(Functions.toFixedPoint(u1,scaleFactor,MAX,MIN));
    U2fp = integer(Functions.toFixedPoint(u2,1,MAX,MIN));

    assert(abs(u1) >= Modelica.Constants.eps or u2 > 0,"division by zero: u1 = 0 with u2 <= 0");

    // Math operation
    if Ts > 0 then
      when sample(0,Ts) then
        Yfp = max(MIN,min(MAX,integer(U1fp^U2fp)));
      end when;
    else
      Yfp = max(MIN,min(MAX,integer(U1fp^U2fp)));
    end if;

    // Output conversion
    y = Yfp/(scaleFactor^U2fp);

  else

    // FixedPoint variables
    U1fp = 0;
    U2fp = 0;
    Yfp = 0;

    assert(abs(u1) >= Modelica.Constants.eps or u2 > 0,"division by zero: u1 = 0 with u2 <= 0");

    // Math operation
    if Ts > 0 then
      when sample(0,Ts) then
        y = u1^u2;
      end when;
    else
      y = u1^u2;
    end if;

  end if;

  annotation (Icon(graphics={Text(
          extent={{-58,28},{68,-64}},
          lineColor={0,0,0},
          textString="**")}), Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Power of two real numbers.
  The output ( <FONT FACE=Courier>y</FONT> ) is the inputs ( <FONT FACE=Courier>u1</FONT> ) to the power of the input( <FONT FACE=Courier>u2</FONT> ) signal.
  <pre>
    y = u1 ^ u2
  </pre>
  <br>
  <FONT FACE=Courier>u1</FONT> cannot be zero when <FONT FACE=Courier>u2</FONT> is zero or negative: the assertion
  <FONT FACE=Courier>abs(u1) &ge; eps or u2 &gt; 0</FONT> stops the simulation in that case (division by zero).
  A negative <FONT FACE=Courier>u1</FONT> with a non-integer <FONT FACE=Courier>u2</FONT> has no real result.
  </p>
  <h4>Fixed Point numbers</h4>
  <p>
  When using fixed point real numbers, <FONT FACE=Courier>Nbit</FONT> is the number of bits that 
  can be represented. The range is
  <pre>
  Xfp in [-2<sup>Nbit - 1</sup> + 1  ,...,  2<sup>Nbit - 1</sup>]
  </pre>
  Then it is possible to define a <FONT FACE=Courier>scaleFactor</FONT>
  <br><pre>
  X = Xfp/scaleFactor
  </pre>
  When the Fixed Point representation is selected (through the selection of the boolean flag 
  <FONT FACE=Courier>FixedPoint</FONT>), each input number <FONT FACE=Courier>u</FONT> is converted 
  into an integer <FONT FACE=Courier>Ufp</FONT>
  <br><pre>
  Ufp = u*scaleFactor
  </pre>
  then the result of the math operation <FONT FACE=Courier>Yfp</FONT> is computed and converted into the 
  output value <FONT FACE=Courier>y</FONT>. The output conversion depends on the math operation performed.
  </p>
  
  <h4>Saturation</h4>
  <p>
  To note that the Fixed Point numbers have a maximum and minimum value. In order to avoid saturation when 
  performing the computations, the number of bit as well the scale factor have to be choosen carefully. 
  </p>
    <h4>Sampling</h4>
  <p>
  If <FONT FACE=Courier>Ts</FONT> &gt; 0 the result is computed at the sampling instants <FONT FACE=Courier>sample(0, Ts)</FONT> and held
  in between; if <FONT FACE=Courier>Ts</FONT> &le; 0 the block works in continuous time.
  </p>
  <h4>Fixed-point computation in this block</h4>
  <p>
  With <FONT FACE=Courier>FixedPoint = true</FONT>: the exponent is rounded to an integer, <FONT FACE=Courier>U2fp = round(u2)</FONT> (scale factor 1), <FONT FACE=Courier>Yfp = U1fp^U2fp</FONT> (limited to [MIN, MAX]) and <FONT FACE=Courier>y = Yfp/scaleFactor^U2fp</FONT>.
  The inputs are converted with
  <a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Functions.toFixedPoint\">toFixedPoint</a>
  (rounded to the nearest integer and limited to [MIN, MAX]); an assertion stops the simulation if a converted
  input reaches MIN or MAX.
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
      semanticHash = "99c031189ceb810623c2e5e7026d933a874a64608e5dfa1d920dd7323246838b",
      effects = {
        __CMP_Effect(
          id = "real-pow.continuous",
          provides = {"y"},
          domain = "Ts = 0; floating point",
          claims = {
            __CMP_Claim(
              id = "real-pow.continuous/operation",
              referent = "closed-form",
              statement = "y is u1^u2",
              tolerance = "chkY absTol 1e-9, relTol 1e-9; report sec 3.9",
              evidence = "report sec 3.9; Tests.MathOperations.MCDC.RealType.Pow.Base"),
            __CMP_Claim(
              id = "real-pow.continuous/non-positive-exponent",
              referent = "closed-form",
              statement = "a base away from 0 with a non-positive exponent is computed, continuous and sampled (2^(t - 1), 0.5^(-2) = 4)",
              tolerance = "chk absTol 1e-9, relTol 1e-9; chkSampled absTol 1e-9; report sec 3.9",
              domain = "base >= eps; Ts = 0 and Ts > 0",
              evidence = "report sec 3.9; Tests.BugFixes.PowNonPositiveExponent")
          }),
        __CMP_Effect(
          id = "real-pow.sampled",
          provides = {"y"},
          domain = "Ts = 0.1 s; floating point",
          claims = {
            __CMP_Claim(
              id = "real-pow.sampled/operation",
              referent = "closed-form",
              statement = "y is u1^u2",
              tolerance = "chkY absTol 1e-9, relTol 1e-9; report sec 3.9",
              evidence = "report sec 3.9; 1 MC/DC variant(s) of Tests.MathOperations.MCDC.RealType.Pow")
          }),
        __CMP_Effect(
          id = "real-pow.fixed-point",
          provides = {"y"},
          domain = "FixedPoint = true, Nbit = 16, scaleFactor = 100; Ts = 0 and 0.1 s",
          claims = {
            __CMP_Claim(
              id = "real-pow.fixed-point/quantised-and-saturated",
              referent = "closed-form",
              statement = "y is u1^u2 limited to the representable range and within the quantisation, and reaches a limit in the saturating phases",
              tolerance = "chkY absTol 0.02, relTol 0.02; saturates (Witness); report sec 3.9",
              evidence = "report sec 3.9; 2 MC/DC variant(s) of Tests.MathOperations.MCDC.RealType.Pow")
          })
      },
      limitations = {"default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop",
                      "a base below Modelica.Constants.eps with an exponent <= 0 stops the run (assert)"}));
end Pow;
