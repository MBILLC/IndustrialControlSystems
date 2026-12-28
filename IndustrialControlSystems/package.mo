within ;
package IndustrialControlSystems "Modelica Industrial Control Systems Library"
  extends Modelica.Icons.Package;
  annotation (Icon(coordinateSystem(extent={{-100.0,-100.0},{100.0,100.0}},
          preserveAspectRatio=true), graphics={
        Rectangle(
          origin={0.0,35.1488},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          extent={{-30.0,-20.1488},{30.0,20.1488}}),
        Rectangle(
          origin={0.0,-34.8512},
          fillColor={128,128,128},
          fillPattern=FillPattern.Solid,
          extent={{-30.0,-20.1488},{30.0,20.1488}}),
        Line(origin={-51.25,0.0}, points={{21.25,-35.0},{-13.75,-35.0},{-13.75,
              35.0},{6.25,35.0}}),
        Polygon(
          origin={-40.0,35.0},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid,
          points={{10.0,0.0},{-5.0,5.0},{-5.0,-5.0}}),
        Line(origin={51.25,0.0}, points={{-21.25,35.0},{13.75,35.0},{13.75,-35.0},
              {-6.25,-35.0}}),
        Polygon(
          origin={40.0,-35.0},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid,
          points={{-10.0,0.0},{5.0,5.0},{5.0,-5.0}})}), Documentation(info="<html>
<p><br/>Package <b>Industrial Control Systems</b> is a library that is developed with the Modelica language <a href=\"http://www.Modelica.org\">http://www.Modelica.org</a> and provides a set of continuous and discrete control systems. This library can be used to set up or replicate the majority of industrial controllers. 
<br>
<img src=\"modelica://IndustrialControlSystems/Resources/Images/Applications/ControlProblems/LevelControl_Scheme.png\"/><br>

</p>
<p>The library is organised into the following packages:</p>
<ul>
<li><b>UserGuide</b> &mdash; information for the users of the library.</li>
<li><b>Logical</b> &mdash; comparisons, Boolean logic, flip-flop, timers and counters.</li>
<li><b>MathOperations</b> &mdash; integer and real mathematical operations (with optional fixed-point arithmetic) and set-point and noise signal generators.</li>
<li><b>LinearSystems</b> &mdash; continuous-time and discrete-time linear systems (integrator, first order, lead-lag, complex poles, delays, generic transfer functions).</li>
<li><b>Controllers</b> &mdash; P, I, D, PI, PD and PID controllers (continuous or discretised), digital PID controllers, relays, auto-tuning PI controllers and basic control blocks with tracking and saturation.</li>
<li><b>Applications</b> &mdash; examples of use of the library.</li>
<li><b>Icons</b> &mdash; icons used in the library.</li>
</ul>
</html>"),
    uses(Modelica(version="4.1.0")),
    version="2.0.6",
    conversion(from(
	  version={"1.2.0","1.1.0"},
	  script="modelica://IndustrialControlSystems/Resources/Scripts/Conversion/ConvertFromIndustrialControlSystems_1.2.0.mos"),
	  noneFromVersion="2.0.0",
	  noneFromVersion="2.0.1",
	  noneFromVersion="2.0.2",
	  noneFromVersion="2.0.3",
	  noneFromVersion="2.0.4",
	  noneFromVersion="2.0.5"));
end IndustrialControlSystems;
