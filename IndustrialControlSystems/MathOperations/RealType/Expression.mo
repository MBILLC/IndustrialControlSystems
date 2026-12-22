within IndustrialControlSystems.MathOperations.RealType;
model Expression "User defined real function"
  extends
    IndustrialControlSystems.MathOperations.RealType.Interfaces.RealNinOperation;
  replaceable function f =
      IndustrialControlSystems.MathOperations.RealType.Functions.GeneralFunction
    "generic real function" annotation (Documentation(info="<html>
<p>Replaceable real function <code>y = f(u)</code> evaluated by the block on the input vector (on the fixed-point values <code>Ufp</code> if
<code>FixedPoint = true</code>). Redeclare it with a function that extends
<a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Functions.GeneralFunction\">GeneralFunction</a>.</p>
</html>", revisions="<html>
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
</dl></html>"));
  parameter String fname = "F name"
    "String that represent the name of the implemented function";
  replaceable function g =
      IndustrialControlSystems.MathOperations.RealType.Functions.GeneralReScalingFunction
    "Output re-scaling function" annotation (
   Dialog(group = "Fixed Point"),
   Documentation(info="<html>
<p>Replaceable function <code>y = g(Ufp, Yfp, scaleFactor)</code> that converts the fixed-point result <code>Yfp</code> back to the real
output when <code>FixedPoint = true</code>. Redeclare it with a function that extends
<a href=\"modelica://IndustrialControlSystems.MathOperations.RealType.Functions.GeneralReScalingFunction\">GeneralReScalingFunction</a>,
consistent with the function <code>f</code>.</p>
</html>",
        revisions="<html>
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
</dl></html>"));
equation

  if FixedPoint then

    // Overflow : Numerical error
    for i in 1:nInput loop
      assert(Ufp[i] > MIN and Ufp[i] < MAX, "Overflow error, chose a different scale factor or Nbit");
    end for;

    // FixedPoint variables
    // conversion from Real to Integer
    for i in 1:nInput loop
      Ufp[i] = integer(Functions.toFixedPoint(u_set[i],scaleFactor,MAX,MIN));
    end for;

    // Math operation
    if Ts > 0 then
      when sample(0,Ts) then
        Yfp = max(MIN,min(MAX,integer(f(Ufp[:]))));
      end when;
    else
       Yfp = max(MIN,min(MAX,integer(f(Ufp[:]))));
    end if;

    // Output conversion
    y = g(Ufp[:],Yfp,scaleFactor);

  else

    // FixedPoint variables
    Ufp = zeros(nInput);
    Yfp = 0;

    // Math operation
    if Ts > 0 then
      when sample(0,Ts) then
        y = f(u_set[:]);
      end when;
    else
       y = f(u_set[:]);
    end if;

  end if;

  annotation (Diagram(graphics), Icon(graphics={Text(
          extent={{-100,86},{100,60}},
          lineColor={0,0,0},
          textString="%fname")}), Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of a generic function of n real numbers.<br>
  The output ( <FONT FACE=Courier>y</FONT> ) is the result of the generic function <FONT FACE=Courier>f(.)</FONT> of the 
  inputs ( <FONT FACE=Courier>u(:)</FONT> ) signals.
  <pre>
    y = f(u[:])
  </pre>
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
  With <FONT FACE=Courier>FixedPoint = true</FONT> the replaceable function <FONT FACE=Courier>f</FONT> is applied to the fixed-point inputs
  <FONT FACE=Courier>Ufp</FONT>, its result is converted to an integer and limited to [MIN, MAX] (<FONT FACE=Courier>Yfp</FONT>), and the
  output is computed by the replaceable re-scaling function <FONT FACE=Courier>g(Ufp, Yfp, scaleFactor)</FONT>, which must
  be chosen consistently with <FONT FACE=Courier>f</FONT>. With <FONT FACE=Courier>useInputs = false</FONT> the inputs are replaced by zeros.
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
      semanticHash = "9c041d7ee75266e6c9dd9dbd378ada9741de157d33a460ff3214937d772a26e9",
      effects = {
        __CMP_Effect(
          id = "real-expression.continuous",
          provides = {"y"},
          domain = "Ts = 0; floating point",
          claims = {
            __CMP_Claim(
              id = "real-expression.continuous/operation",
              referent = "closed-form",
              statement = "y is the user function (here the sum of the inputs, 0 without inputs)",
              tolerance = "chkY absTol 1e-9, relTol 1e-9; report sec 3.9",
              evidence = "report sec 3.9; Tests.MathOperations.MCDC.RealType.Expression.Base; 1 MC/DC variant(s) of Tests.MathOperations.MCDC.RealType.Expression")
          }),
        __CMP_Effect(
          id = "real-expression.sampled",
          provides = {"y"},
          domain = "Ts = 0.1 s; floating point",
          claims = {
            __CMP_Claim(
              id = "real-expression.sampled/operation",
              referent = "closed-form",
              statement = "y is the user function (here the sum of the inputs, 0 without inputs)",
              tolerance = "chkY absTol 1e-9, relTol 1e-9; report sec 3.9",
              evidence = "report sec 3.9; 1 MC/DC variant(s) of Tests.MathOperations.MCDC.RealType.Expression")
          }),
        __CMP_Effect(
          id = "real-expression.fixed-point",
          provides = {"y"},
          domain = "FixedPoint = true, Nbit = 16, scaleFactor = 100; Ts = 0 and 0.1 s",
          claims = {
            __CMP_Claim(
              id = "real-expression.fixed-point/quantised-and-saturated",
              referent = "closed-form",
              statement = "y is the user function (here the sum of the inputs, 0 without inputs) limited to the representable range and within the quantisation, and reaches a limit in the saturating phases",
              tolerance = "chkY absTol 0.02, relTol 0.02; saturates (Witness); report sec 3.9",
              evidence = "report sec 3.9; 2 MC/DC variant(s) of Tests.MathOperations.MCDC.RealType.Expression")
          })
      },
      limitations = {"default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop"}));
end Expression;
