within IndustrialControlSystems.MathOperations.IntegerType;
model Div "Integer division of two integer numbers"
  extends
    IndustrialControlSystems.MathOperations.IntegerType.Interfaces.IntSimpleOperation;
equation
  assert(u2<>0,"Division by zero");

  if Ts > 0 then
    when sample(0,Ts) then
      y = div(u1,u2);
    end when;
  else
     y = div(u1,u2);
  end if;
  annotation (Icon(graphics={Text(
          extent={{-38,28},{54,-22}},
          lineColor={0,0,0},
          textString="div")}),Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of the integer division difference of two integers.<br>
  The output ( <FONT FACE=Courier>y</FONT> ) is the integer division of the inputs ( <FONT FACE=Courier>u1</FONT>, <FONT FACE=Courier>u2</FONT> ) signals.
  <pre>
    y = div(u1,u2)
  </pre>
  <br>
  If the input <FONT FACE=Courier>u2</FONT> is equal to 0, an error is reported.
  </p>
  <p>
  Depending on the value of the sampling time (<FONT FACE=Courier>Ts</FONT>), the model has two different behaviours:
  <ul>
  <li><pre>Ts &gt; 0</pre> it behaves as a discrete time system,</li>
  <li><pre>Ts &lt;= 0</pre> it behaves as a continous time system. No delay is introduced and events are generated when the output changes 
  (this mode reduces the simulation time)</li>
  </ul>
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
      semanticHash = "1ca6002877770db7333e9108f732b993c1dec8998fae3900d1f5840696f48eba",
      effects = {
        __CMP_Effect(
          id = "int-div.continuous",
          provides = {"y"},
          domain = "Ts = 0; operands of both signs and zero (six segments)",
          claims = {
            __CMP_Claim(
              id = "int-div.continuous/operation",
              referent = "closed-form",
              statement = "y is div(a, b), truncated toward zero, with the expected values computed outside Modelica",
              tolerance = "chk_div_c (exact); report sec 3.9",
              evidence = "report sec 3.9; Tests.MathOperations.IntegerOperations")
          }),
        __CMP_Effect(
          id = "int-div.sampled",
          provides = {"y"},
          domain = "Ts = 0.1 s; operands of both signs and zero (six segments)",
          claims = {
            __CMP_Claim(
              id = "int-div.sampled/operation",
              referent = "closed-form",
              statement = "y is div(a, b), truncated toward zero, with the expected values computed outside Modelica",
              tolerance = "chk_div_s (exact); report sec 3.9",
              evidence = "report sec 3.9; Tests.MathOperations.IntegerOperations")
          })
      },
      limitations = {"default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop"}));
end Div;
