within IndustrialControlSystems;
package Logical "Binary and logic operations"
  extends Modelica.Icons.Package;


  annotation (Icon(graphics={Line(
          points={{-86,-22},{-50,-22},{-50,22},{48,22},{48,-22},{88,-24}},
          color={255,0,255})}), Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package groups all sampled-data Boolean and logic components of the Industrial Control
  Systems library. It is organised into the following sub-packages:
  </p>
  <ul>
  <li><b>Comparisons</b> &mdash; relational operator blocks (==, !=, &gt;, &lt;, &gt;=, &lt;=)
  for both integer and real-valued signals.</li>
  <li><b>LogicalOperations</b> &mdash; configurable Boolean logic blocks (AND, NAND, OR, NOR,
  NOT, XOR, XNOR) and an SR flip-flop.</li>
  <li><b>Timers</b> &mdash; timer blocks (pulse-type ON timers and delay timers), including
  edge-triggered variants, with a residual-time output.</li>
  <li><b>Counter</b> &mdash; modular up/down counter blocks with Set, Reset, Count-Up, and
  Count-Down inputs.</li>
  </ul>
  <p>
  The comparison and logical-operation blocks are sampled with period <em>Ts</em> if <em>Ts</em> &gt; 0
  and work in continuous time if <em>Ts</em> &le; 0. The flip-flop, the timers and the counter are
  always sampled with period <em>Ts</em>, which must be positive.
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
</dl></html>"));
end Logical;
