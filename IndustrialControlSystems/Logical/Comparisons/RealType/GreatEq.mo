within IndustrialControlSystems.Logical.Comparisons.RealType;
model GreatEq "Greater or equal (>=)"
  extends Interfaces.RealComparison;
equation
  if Ts > 0 then
    when sample(0,Ts) then
      y = if (u1 >= u2) then true else false;
    end when;
  else
     y = if (u1 >= u2) then true else false;
  end if;
  annotation (Icon(graphics={Text(
          extent={{-56,46},{72,-30}},
          lineColor={0,0,0},
          textString=">=")}),
          Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of a comparison for Real numbers.<br>
  The output <FONT FACE=Courier>y</FONT> is true if the inputs <FONT FACE=Courier>u1</FONT> is higher or equal than <FONT FACE=Courier>u2</FONT>.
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
      semanticHash = "0df26200f2b4cfbd89ce884f9afc9ce933cbf7e137d460f03435ac6975c7af05",
      effects = {
        __CMP_Effect(
          id = "real-greateq.continuous",
          provides = {"y"},
          domain = "Ts = 0; eps = 1e-6",
          claims = {
            __CMP_Claim(
              id = "real-greateq.continuous/comparison",
              referent = "closed-form",
              statement = "y is the GreatEq comparison of u1 and u2 exactly (inputs differing by eps/10 are ordered), for inputs below, equal to and above each other",
              tolerance = "chk_greateq_c (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.Logical.Comparisons.RealComparisons")
          }),
        __CMP_Effect(
          id = "real-greateq.sampled",
          provides = {"y"},
          domain = "Ts = 0.1 s; eps = 1e-6",
          claims = {
            __CMP_Claim(
              id = "real-greateq.sampled/comparison",
              referent = "closed-form",
              statement = "y is the GreatEq comparison of u1 and u2 exactly (inputs differing by eps/10 are ordered), for inputs below, equal to and above each other",
              tolerance = "chk_greateq_s (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.Logical.Comparisons.RealComparisons")
          })
      },
      limitations = {"default Ts = 0.1 s samples and holds the output: set Ts = 0 in a continuous loop"}));
end GreatEq;
