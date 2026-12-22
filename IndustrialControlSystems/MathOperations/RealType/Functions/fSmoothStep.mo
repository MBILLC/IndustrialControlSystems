within IndustrialControlSystems.MathOperations.RealType.Functions;
function fSmoothStep "This function generates a smooth set point signal"
  input Real t "Current time [s]";
  input Real tin "Start time of the transition [s]";
  input Real alfa(min=0, max=1) "Parabolic junction parameter (0: pure ramp, 1: no linear part)";
  input Real M "Slope of the ramp (sign ignored)";
  input Real yin "Initial value";
  input Real yfin "Final value";
  output Real y "Smooth step value at time t";
protected
  Real a "Parabolic acceleration coefficient";
  Real tp "Duration of parabolic segment";
  Real tr "Duration of linear ramp segment";
  Real parAsc "Parabolic ascending segment value";
  Real parDisc "Parabolic descending segment value";
  Real retta "Linear ramp segment value";
  Real hp "Height covered by parabolic segment";
  Real m "Magnitude of maximum slope";
algorithm
  assert(alfa >= 0 and alfa <= 1,
    "IndustrialControlSystems.MathOperations.RealType.Functions.fSmoothStep: alfa = " + String(alfa) + " is outside its valid range 0 to 1");
  if t < tin or M == 0 or yfin == yin then
    // before the transition (at any sign of t), with a zero slope, or with nothing to change:
    // the initial value. The formulas below would divide by M and by yfin - yin.
    y := yin;
  else
    // modulus of m
    if
      (M>=0) then
      m := M;
    else
      m := -M;
    end if;

    if
      (alfa<=0) then
      // if alfa equals to zero, the set point signal is a ramp
      tp := 0;
      hp := 0;
      parAsc := yin;
      parDisc := yfin;
      if
        (yfin>=yin) then
        tr := ((yfin-yin)-2*hp)/m;
        retta := m*(t-tin)+yin;
      else
        tr := ((yin-yfin)-2*hp)/m;
        retta := -m*(t-tin)+yin;
      end if;
    else
      // if alfa is different from zero, the set point signal is a ramp with parabolic connection
      if
        (yfin>=yin) then
        a := m/2/(alfa*(yfin-yin)/m);
        tp := m/(2*a);
        hp := m^2/(4*a);
        tr := ((yfin-yin)-2*hp)/m;
        parAsc := a*(t-tin)^2+yin;
        parDisc := -a*(t-tin-tr-2*tp)^2+yfin;
        retta := m*(t-tin-tp)+hp+yin;
      else
        a := m/2/(alfa*(yin-yfin)/m);
        tp := m/(2*a);
        hp := m^2/(4*a);
        tr := ((yin-yfin)-2*hp)/m;
        parAsc := -a*(t-tin)^2+yin;
        parDisc := a*(t-tin-tr-2*tp)^2+yfin;
        retta := -m*(t-tin-tp)+yin-hp;
      end if;
    end if;

    if (t>=tin and t<tin+tp) then
      y := parAsc;
    elseif (t>=tin+tp and t<tin+tp+tr) then
      y := retta;
    elseif (t>=tin+tp+tr and t<=tin+2*tp+tr) then
      y := parDisc;
    else
      y := yfin;
    end if;
  end if;

  annotation (Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  This function generates a smooth, trapezoidal-velocity set-point profile that transitions
  from an initial value <code>yin</code> to a final value <code>yfin</code> starting at time
  <code>tin</code>. The profile consists of three phases: a parabolic acceleration segment,
  a linear ramp segment, and a parabolic deceleration segment.
  </p>
  <p>
  <b>Inputs:</b>
  </p>
  <ul>
    <li><b>t</b> — current simulation time.</li>
    <li><b>tin</b> — start time of the transition.</li>
    <li><b>alfa</b> — parabolic blending coefficient, valid from 0 to 1. When <code>alfa=0</code>
        the output is a pure linear ramp; when <code>alfa&gt;0</code> parabolic segments
        are added at both ends to provide smooth acceleration and deceleration; with <code>alfa=1</code>
        they meet and no linear segment is left.</li>
    <li><b>M</b> — maximum rate of change (slope) of the linear segment; the sign is
        handled internally so only the magnitude matters. With <code>M=0</code> the output holds
        <code>yin</code>.</li>
    <li><b>yin</b> — initial value of the signal.</li>
    <li><b>yfin</b> — final value of the signal.</li>
  </ul>
  <p>
  <b>Output:</b>
  </p>
  <ul>
    <li><b>y</b> — the smooth set-point value at time <code>t</code>.</li>
  </ul>
  <p>
  <b>Algorithm:</b> the transition duration and parabolic segment length are derived from
  <code>alfa</code> and <code>M</code>. Four time intervals are identified: before
  <code>tin</code> (hold <code>yin</code>), parabolic rise, linear ramp, parabolic descent,
  and after the transition (hold <code>yfin</code>). Both rising and falling directions are
  supported. With <code>D = abs(yfin - yin)</code> each parabolic segment lasts <code>alfa*D/abs(M)</code>,
  the linear one <code>(1 - alfa)*D/abs(M)</code>, and the whole transition <code>(1 + alfa)*D/abs(M)</code>.
  </p>
  <p>
  <b>Limit cases:</b>
  </p>
  <ul>
    <li>Before <code>tin</code> the output is <code>yin</code> at any time, negative time included.</li>
    <li><code>yfin = yin</code>: the output is that constant (the transition has no duration).</li>
    <li><code>M = 0</code>: the output is <code>yin</code> at any time, the limit of a vanishing slope.</li>
  </ul>
  <p>
  <b>Valid range:</b> <code>alfa</code> must be between 0 and 1, both included; an assertion stops the simulation
  otherwise. Above 1 the linear segment would have a negative duration, and a negative junction has no meaning.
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
end fSmoothStep;
