within IndustrialControlSystems.Logical.LogicalOperations;
model FlipFlopSR "Model of a Set-reset Flip Flop"
  extends Interfaces.LogicalBlock2x2;
  parameter Boolean q_start = false "Output initial value";
  parameter Boolean setDominant = false
    "= true: S=R=true sets Q (IEC 61131-3 SR); = false: S=R=true resets Q (reset dominant, as in previous versions)";
initial equation
  y1 = q_start;
  y2 = not q_start;
equation

  when sample(0,Ts) then
      y1 = Functions.SR(u1,u2,pre(y1),setDominant);
      y2 = not y1;
  end when;

  annotation (Diagram(graphics), Icon(graphics={
        Text(
          extent={{-100,94},{98,72}},
          lineColor={0,0,0},
          textString="FF SR"),
        Text(
          extent={{-60,58},{-28,36}},
          lineColor={0,0,0},
          textString="S"),
        Text(
          extent={{-60,-40},{-28,-62}},
          lineColor={0,0,0},
          textString="R"),
        Text(
          extent={{48,56},{80,34}},
          lineColor={0,0,0},
          textString="Q")}),
          Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  Model of a Set Reset Flip Flop.<br><br>
  The inputs and outputs follows
  <TABLE BORDER=1 CELLSPACING=0 CELLPADDING=2 >
  <TR bgcolor=#e0e0e0><TH >Name</TH><TH>Description</TH></TR>
  <tr>  <td>u1</td><td>Set</td>  </tr>
  <tr>  <td>u2</td><td>Reset</td>  </tr>
  <tr>  <td>y1</td><td>Q</td>  </tr>
  <tr>  <td>y2</td><td>not Q</td>  </tr>
  </table>
  </p>
  
  <p>
  Behaviour of the FlipFlop, at each time step <FONT FACE=Courier>Ts</FONT> the inputs are read and the new output <FONT FACE=Courier>Q</FONT> <br>
  is computed starting from the <FONT FACE=Courier>S</FONT> and <FONT FACE=Courier>R</FONT> value as well the old value of the output 
  <FONT FACE=Courier>Q<sup>OLD</sup></FONT>.
  <TABLE BORDER=1 CELLSPACING=0 CELLPADDING=2 >
  <TR bgcolor=#e0e0e0><TH >Set</TH><TH >Reset</TH><TH>Q</TH></TR>
  <tr>  <td>0</td><td>0</td><td>Q<sup>OLD</sup></td>  </tr>
  <tr>  <td>0</td><td>1</td><td>0</td>  </tr>
  <tr>  <td>1</td><td>0</td><td>1</td>  </tr>
  <tr>  <td>1</td><td>1</td><td>0 (1 if <FONT FACE=Courier>setDominant</FONT>)</td>  </tr>
  </table><br>
  </p>
  
    <p>
  By default reset is dominant: when <FONT FACE=Courier>S</FONT> and <FONT FACE=Courier>R</FONT> are both true
  the output <FONT FACE=Courier>Q</FONT> becomes 0 (the behaviour of the IEC 61131-3 <code>RS</code> block, and of previous
  versions of this block). With <FONT FACE=Courier>setDominant = true</FONT> set is dominant and <FONT FACE=Courier>Q</FONT> becomes 1
  (the IEC 61131-3 <code>SR</code> block). See <a href=\"modelica://IndustrialControlSystems.Logical.LogicalOperations.Functions.SR\">Functions.SR</a>.
  The output <FONT FACE=Courier>y2</FONT> is always <FONT FACE=Courier>not y1</FONT>.
  </p>
  <p>
  The block is always sampled with period <FONT FACE=Courier>Ts</FONT> (there is no continuous-time mode,
  so <FONT FACE=Courier>Ts</FONT> must be positive). The output starts at <FONT FACE=Courier>q_start</FONT>;
  the first sample is taken at time 0.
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
      semanticHash = "c05f9ff91556f6a1ce8d0f2cc4fc47f58a9fc03d9a998488e02a7af273c11be6",
      effects = {
        __CMP_Effect(
          id = "flipflop-sr.logic",
          provides = {"y1",
                      "y2"},
          domain = "Ts = 0.1 s (sampled only); q_start false and true",
          claims = {
            __CMP_Claim(
              id = "flipflop-sr.logic/reset-dominant",
              referent = "closed-form",
              statement = "y1 follows the set-reset logic, reset-dominant by default, from q_start until the first edge, and y2 = not y1",
              tolerance = "chkQ absTol 0.5; complement (Never); chkReset (exact); chkNot (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.Logical.MCDC.FlipFlopSR.Base; Tests.BugFixes.FlipFlopSRDominance; 1 MC/DC variant(s) of Tests.Logical.MCDC.FlipFlopSR"),
            __CMP_Claim(
              id = "flipflop-sr.logic/set-dominant",
              referent = "closed-form",
              statement = "with setDominant = true S = R = true keeps y1 set (IEC SR)",
              tolerance = "chkSet (exact); report sec 3.8",
              domain = "setDominant = true",
              evidence = "report sec 3.8; Tests.BugFixes.FlipFlopSRDominance")
          })
      },
      limitations = {"sampled only: Ts = 0 is refused (assert)",
                      "reset-dominant by default (IEC RS); setDominant = true gives the IEC SR"}));
end FlipFlopSR;
