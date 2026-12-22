within IndustrialControlSystems.Logical.LogicalOperations;
model Xnor "Model of a n-bit XNOR"
  extends
    IndustrialControlSystems.Logical.LogicalOperations.Interfaces.LogicalBlock(
     nInput=2, final nOutput=1);
equation
  assert(nInput>=2,"nIinput must be >= than 2");

  if Ts > 0 then
    when sample(0,Ts) then
      y[1] = not Functions.Xor(u[:], nInput);
  end when;
  else
     y[1] = not Functions.Xor(u[:], nInput);
  end if;
  annotation (Icon(graphics={Text(
          extent={{-100,92},{100,60}},
          lineColor={0,0,0},
          fillColor={170,170,255},
          fillPattern=FillPattern.Solid,
          textString="XNOR")}),
          Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of a n bit XNOR gate.<br>
  The number of the input (<FONT FACE=Courier>nInput</FONT>) signals must be 2 or higher, while the number of output 
  (<FONT FACE=Courier>nOutput</FONT>) signals is equal to 1.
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
<dl><dt>First release of the Industrial Control Systems: April-May 2012</dt>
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
      semanticHash = "d30ef049f4f849c80cc321e545905c9669bca0d98d472e955736c687ab5d3470",
      effects = {
        __CMP_Effect(
          id = "xnor-gate.continuous",
          provides = {"y"},
          domain = "Ts = 0; 3 and 2 inputs",
          claims = {
            __CMP_Claim(
              id = "xnor-gate.continuous/truth-table",
              referent = "closed-form",
              statement = "y is true for an even number of true inputs of the inputs for every combination",
              tolerance = "chk_xnor3c (exact); chk_xnor2c (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.Logical.LogicalOperations.NegatedGates")
          }),
        __CMP_Effect(
          id = "xnor-gate.sampled",
          provides = {"y"},
          domain = "Ts = 0.1 s; 3 inputs",
          claims = {
            __CMP_Claim(
              id = "xnor-gate.sampled/truth-table",
              referent = "closed-form",
              statement = "y is true for an even number of true inputs of the inputs for every combination, at the samples",
              tolerance = "chk_xnor3s (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.Logical.LogicalOperations.NegatedGates")
          })
      },
      limitations = {"default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop"}));
end Xnor;
