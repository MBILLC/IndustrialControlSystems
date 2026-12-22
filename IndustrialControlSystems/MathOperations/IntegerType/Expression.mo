within IndustrialControlSystems.MathOperations.IntegerType;
model Expression "User defined function integer function"
  extends
    IndustrialControlSystems.MathOperations.IntegerType.Interfaces.IntNinOperation;
  replaceable function f =
      IndustrialControlSystems.MathOperations.IntegerType.Functions.GeneralFunction
    "generic integer function" annotation (Documentation(info="<html>
<p>Replaceable integer function <code>y = f(u)</code> evaluated by the block on the input vector. Redeclare it with a function that extends
<a href=\"modelica://IndustrialControlSystems.MathOperations.IntegerType.Functions.GeneralFunction\">GeneralFunction</a>.</p>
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
equation

  if Ts > 0 then
    when sample(0,Ts) then
      y = f(u[:]);
    end when;
  else
     y = f(u[:]);
  end if;
  annotation (Diagram(graphics), Icon(graphics={Text(
          extent={{-100,84},{100,58}},
          lineColor={0,0,0},
          textString="%fname")}),Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of a generic function of n integers.<br>
  The output ( <FONT FACE=Courier>y</FONT> ) is the result of the generic function <FONT FACE=Courier>f(.)</FONT> of the 
  inputs ( <FONT FACE=Courier>u(:)</FONT> ) signals.
  <pre>
    y = f(u[:])
  </pre>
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
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "6c1133a3c188a0e3c44ed3343ff9233b81b605c7676027dd500881f9344b81fd",
      effects = {
        __CMP_Effect(
          id = "int-expression.continuous",
          provides = {"y"},
          domain = "Ts = 0",
          claims = {
            __CMP_Claim(
              id = "int-expression.continuous/operation",
              referent = "closed-form",
              statement = "y is the user function (here the sum of the squares of the inputs)",
              tolerance = "chkY absTol 0.5; report sec 3.9",
              evidence = "report sec 3.9; Tests.MathOperations.MCDC.IntegerType.Expression.Base")
          }),
        __CMP_Effect(
          id = "int-expression.sampled",
          provides = {"y"},
          domain = "Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "int-expression.sampled/operation",
              referent = "closed-form",
              statement = "y is the user function (here the sum of the squares of the inputs)",
              tolerance = "chkY absTol 0.5; report sec 3.9",
              evidence = "report sec 3.9; 1 MC/DC variant(s) of Tests.MathOperations.MCDC.IntegerType.Expression")
          })
      }));
end Expression;
