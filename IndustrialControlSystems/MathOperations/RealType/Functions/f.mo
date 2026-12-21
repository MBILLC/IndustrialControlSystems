within IndustrialControlSystems.MathOperations.RealType.Functions;
function f
  "Smooth step transition between two values, controlled by up/down signals"
  input Boolean up "Rising transition started";
  input Boolean down "Falling transition started (used only if up)";
  input Real t "Current time [s]";
  input Real ts "Start time of the rising transition [s]";
  input Real td "Start time of the falling transition [s]";
  input Real alfa(min=0, max=1) "Parabolic junction parameter (0: pure ramp, 1: no linear part)";
  input Real m "Slope of the ramps";
  input Real yin "Low (initial) value";
  input Real yfin "High (final) value";
  output Real x "Output value";
algorithm
  assert(not (up and down) or ts > td or (if yfin == yin then true elseif m <> 0 then td >= ts + (1 + alfa)*abs(yfin - yin)/abs(m) else false),
    "f: the fall starts at td = " + String(td) + " s, before the end of the rise that starts at ts = " + String(ts)
    + " s; td >= ts + (1 + alfa)*|yfin - yin|/|m| is required (alfa = " + String(alfa) + ", m = " + String(m)
    + ", yin = " + String(yin) + ", yfin = " + String(yfin) + "; with m = 0 the rise never ends)");
  if
    (up == true and down==false) then
    x := fSmoothStep(t,ts,alfa,m,yin,yfin);
  elseif
        (up==true) then
    x := fSmoothStep(t,td,alfa,m,yfin,yin);
  else
    x := yin;
  end if;
  annotation (Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  This function implements a smooth step transition between two real values, controlled by
  Boolean rise and fall signals. It is the core logic used by the triggered smooth-step
  signal generators in <code>RealType.Signals</code>.
  </p>
  <p>
  <b>Inputs:</b>
  </p>
  <ul>
    <li><b>up</b> — Boolean flag: when true the signal moves from <code>yin</code> toward
        <code>yfin</code>.</li>
    <li><b>down</b> — Boolean flag: when true together with <code>up</code>, the signal
        moves in the reverse direction (from <code>yfin</code> toward <code>yin</code>).</li>
    <li><b>t</b> — current simulation time.</li>
    <li><b>ts</b> — time stamp at which the rising transition was triggered.</li>
    <li><b>td</b> — time stamp at which the falling transition was triggered.</li>
    <li><b>alfa</b> — parabolic blending coefficient for the transition shape, valid from 0 to 1
        (checked by <code>fSmoothStep</code> as soon as a transition has started).</li>
    <li><b>m</b> — maximum rate of change (slope) of the transition. With <code>m=0</code> a transition
        holds its start value.</li>
    <li><b>yin</b> — initial (start) value of the signal.</li>
    <li><b>yfin</b> — final (end) value of the signal.</li>
  </ul>
  <p>
  <b>Output:</b>
  </p>
  <ul>
    <li><b>x</b> — the current signal value computed by the smooth-step profile.</li>
  </ul>
  <p>
  <b>Algorithm:</b> when <code>up=true</code> and <code>down=false</code>, the function
  delegates to <code>fSmoothStep(t, ts, alfa, m, yin, yfin)</code> for a rising transition.
  When both <code>up=true</code> and <code>down=true</code>, it calls
  <code>fSmoothStep(t, td, alfa, m, yfin, yin)</code> for a falling transition.
  Otherwise the output holds the initial value <code>yin</code>.
  </p>
  <p>
  <b>Limit cases:</b> before <code>ts</code> the output is <code>yin</code>, and with <code>down=true</code>
  before <code>td</code> it is <code>yfin</code>, at any time, negative time included. With
  <code>yfin = yin</code> the output is that constant. The falling transition starts from
  <code>yfin</code>, so it must not start before the rise has ended: with <code>up</code> and <code>down</code> true,
  a <code>td</code> earlier than <code>ts + (1 + alfa)*|yfin - yin|/|m|</code> (with <code>m = 0</code> and different levels the
  rise never ends) stops the simulation with an assertion that names the values; until version 2.0.3 the output jumped to
  <code>yfin</code>. A <code>td</code> before <code>ts</code> is accepted: it is a rise requested after a complete tooth, which
  <code>f</code> ignores.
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
end f;
