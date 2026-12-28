within IndustrialControlSystems.Controllers.Blocks;
model ComplexPoles "Process with complex poles and tracking mode (and limiter)"
  extends IndustrialControlSystems.Controllers.Interfaces.Block;
  parameter Real mu = 1 "Gain of the system" annotation(Evaluate = true);
  parameter Real omega(min=Modelica.Constants.small) = 1 "natural frequency of the complex poles" annotation(Evaluate = true);
  parameter Real xi(min=0, max=1) = 1 "damping ratio, 0 to 1" annotation(Evaluate = true);
  parameter Real y_start = 0 "output initial value" annotation(Evaluate = true);
  parameter Real y_der_start = 0 "output initial slope" annotation(Evaluate = true);
protected
  Real Y "output before saturation";
  Real dY "derivative of the output";
initial equation
  y  = y_start;
  dY = y_der_start;
equation
  assert(omega > Modelica.Constants.small, "Controllers.Blocks.ComplexPoles: the natural frequency omega = " + String(omega)
    + " rad/s must be greater than 0");
  assert(xi >= 0 and xi <= 1, "Controllers.Blocks.ComplexPoles: the damping ratio xi = " + String(xi)
    + " must be between 0 and 1: a greater value gives two real poles, use two first-order blocks or a transfer function");

  if not ts then
    if AntiWindup then
      y = min(Ymax,max(Ymin,Y));
      mu*u = Y + 2*xi/omega*dY + der(dY)/(omega^2);
      dY = der(Y);
    else
      y = Y;
      mu*u = Y + 2*xi/omega*dY + der(dY)/(omega^2);
      dY = der(Y);
    end if;
  else
    if AntiWindup then
      y = min(Ymax,max(Ymin,tr));
      // the states follow TR through a critically damped second-order lag (time constant eps),
      // so that both states keep a derivative equation and the release is bumpless
      tr = Y + 2*eps*dY + eps^2*der(dY);
      dY = der(Y);
    else
      y = tr;
      tr = Y + 2*eps*dY + eps^2*der(dY);
      dY = der(Y);
    end if;
  end if;
  annotation (Diagram(graphics),
              Icon(graphics={
        Text(
          extent={{-20,16},{38,0}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="mu"),
        Line(
          points={{-56,-12},{72,-12}},
          color={0,0,0},
          smooth=Smooth.None),
        Text(
          extent={{-60,-16},{70,-60}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1+2*xi*s/w + (s/w)^2")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Complex poles continuous time control block.<br>
  <pre>
   Y(s)                      1
   ----  = mu ------------------------------------
   U(s)        (1 + s*2*xi/omega + (s/omega)^2)
  </pre>
  The damping ratio xi must be between 0 and 1 and omega must be greater than 0; an assertion stops the simulation
  otherwise. With xi &gt; 1 the system has two real poles, not complex ones: use two first-order blocks
  (<a href=\"modelica://IndustrialControlSystems.Controllers.Blocks.FO\">FO</a>) in series, or
  <a href=\"modelica://IndustrialControlSystems.LinearSystems.Continuous.TransferFunction\">LinearSystems.Continuous.TransferFunction</a>.
  
  
  <h4>AntiWindUp mode</h4>
  If the boolean flag <FONT FACE=Courier>AntiWindup</FONT> is true the output of the block ( <FONT FACE=Courier>y</FONT> ) saturates
  at the levels specified by <FONT FACE=Courier>Ymin</FONT> and <FONT FACE=Courier>Ymax</FONT>.
  
  <h4>Tracking mode</h4>
  If the boolean flag <FONT FACE=Courier>useTS</FONT>, the inputs <FONT FACE=Courier>TS</FONT> and <FONT FACE=Courier>TR</FONT> are enabled.<br>
  When enabled, if the <FONT FACE=Courier>TS</FONT> signal is true the output <FONT FACE=Courier>y</FONT> is forced to follow the track reference signal <FONT FACE=Courier>TR</FONT>.
  <br><br>
  While the tracking mode is enabled (<FONT FACE=Courier>TS = true</FONT>), the states follow the Track Reference signal (<FONT FACE=Courier>TR</FONT>) through a critically damped second-order lag with time constant <FONT FACE=Courier>eps</FONT>, so the return to normal operation is bumpless.<br>
  In such a way bumpless transitions are guaranteed. 
  </p>
  </p>
  </HTML>",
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
</dl></html>"),
    __CMP_Evidence(
      schema = "0.1",
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "31380a65071c01736b8cc6d7f3758bdd944c82321c9f9a5e417659129f4fcc0d",
      effects = {
        __CMP_Effect(
          id = "blk-complexpoles.law",
          provides = {"y"},
          domain = "continuous only; AntiWindup = false; useTS = false; one parameter set (2/(1 + s + s^2))",
          claims = {
            __CMP_Claim(
              id = "blk-complexpoles.law/matches-msl-reference",
              referent = "cross-model",
              statement = "without limits and tracking y equals 2/(1 + s + s^2) of u as realised by MSL 4.1.0 Modelica.Blocks, from 0 before the first input step",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkStart absTol 1e-3; report sec 3.4",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.ComplexPoles.Base")
          }),
        __CMP_Effect(
          id = "blk-complexpoles.tracking",
          provides = {"y"},
          domain = "useTS = true",
          claims = {
            __CMP_Claim(
              id = "blk-complexpoles.tracking/y-equals-tr",
              referent = "closed-form",
              statement = "with TS true y equals TR (limited with AntiWindup) from 1 s after TS rises",
              tolerance = "chkTrack absTol 0.01; report sec 3.4",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.ComplexPoles")
          }),
        __CMP_Effect(
          id = "blk-complexpoles.output-limits",
          provides = {"y"},
          domain = "Ymin = 0 < Ymax = 1",
          claims = {
            __CMP_Claim(
              id = "blk-complexpoles.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true y stays within [Ymin, Ymax] and leaves Ymax within 3 s of the input reversal",
              tolerance = "limits (Never); recovers (Witness); report sec 3.4",
              domain = "AntiWindup = true",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.ComplexPoles"),
            __CMP_Claim(
              id = "blk-complexpoles.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: y goes above Ymax and below Ymin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.4",
              domain = "AntiWindup = false",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.ComplexPoles.Base; 1 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.ComplexPoles")
          })
      },
      limitations = {"continuous only (no Ts)",
                      "Ymin and Ymax act only with AntiWindup = true",
                      "xi outside 0 to 1 is refused (assert): no overdamped pair"}));
end ComplexPoles;
