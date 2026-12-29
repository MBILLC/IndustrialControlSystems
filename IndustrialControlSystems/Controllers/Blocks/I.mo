within IndustrialControlSystems.Controllers.Blocks;
model I "Integrator with tracking mode (and limiter)"
  extends IndustrialControlSystems.Controllers.Interfaces.Block;
  parameter Real T(min=Modelica.Constants.small) = 1 "Integral time" annotation(Evaluate = true);
  parameter Real y_start = 0 "State initial value" annotation(Evaluate = true);
protected
  Real Y "Internal integrator state (anti-windup)";
initial equation
  y = y_start;
equation
  assert(T > Modelica.Constants.small, "Controllers.Blocks.I: the integral time T = " + String(T)
    + " s must be greater than 0");

  if AntiWindup then
    if not ts then
      der(Y) = 1/T*u + 1/eps*(y - Y);
      y = max(Ymin,min(Ymax,Y));
    else
      der(Y) = 1/eps*(y - Y);
      y = max(Ymin,min(Ymax,tr));
    end if;

  else
    Y = 0;
    if not ts then
      T*der(y) = u;
    else
      eps*der(y) = (-y + tr);
    end if;
  end if;
  annotation (Icon(graphics={
        Text(
          extent={{-30,40},{36,6}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1"),
        Text(
          extent={{-30,-4},{36,-38}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="sT"),
        Line(
          points={{-44,0},{50,0}},
          color={0,0,0},
          smooth=Smooth.None)}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Integrator continuous time control block.<br>
  <pre>
   Y(s)      1
   ----  = ------
   U(s)      sT
  </pre>
  
  <h4>AntiWindUp mode</h4>
  If the boolean flag <FONT FACE=Courier>AntiWindup</FONT> is true the output of the block ( <FONT FACE=Courier>y</FONT> ) saturates
  at the levels specified by <FONT FACE=Courier>Ymin</FONT> and <FONT FACE=Courier>Ymax</FONT>.
  
  <h4>Tracking mode</h4>
  If the boolean flag <FONT FACE=Courier>useTS</FONT>, the inputs <FONT FACE=Courier>TS</FONT> and <FONT FACE=Courier>TR</FONT> are enabled.<br>
  When enabled, if the <FONT FACE=Courier>TS</FONT> signal is true the output <FONT FACE=Courier>y</FONT> is forced to follow the track reference signal <FONT FACE=Courier>TR</FONT>.
  <br><br>
  While the tracking mode is enabled (<FONT FACE=Courier>TS = true</FONT>), the integrator follows the Track Reference signal (<FONT FACE=Courier>TR</FONT>).<br>
  In such a way bumpless transitions are guaranteed.  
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
      semanticHash = "f5f52cedff224bb22de22878d5dd33db37ce72a81dab77325f9c70012aa2b769",
      effects = {
        __CMP_Effect(
          id = "blk-i.law",
          provides = {"y"},
          domain = "continuous only; AntiWindup = false; useTS = false; one parameter set (1/(5 s))",
          claims = {
            __CMP_Claim(
              id = "blk-i.law/matches-msl-reference",
              referent = "closed-form",
              statement = "without limits and tracking y equals 1/(5 s) of u as realised by MSL 4.1.0 Modelica.Blocks, from 0 before the first input step",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkStart absTol 1e-3; report sec 3.4",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.I.Base")
          }),
        __CMP_Effect(
          id = "blk-i.tracking",
          provides = {"y"},
          domain = "useTS = true",
          claims = {
            __CMP_Claim(
              id = "blk-i.tracking/y-equals-tr",
              referent = "closed-form",
              statement = "with TS true y equals TR (limited with AntiWindup) from 1 s after TS rises",
              tolerance = "chkTrack absTol 0.01; report sec 3.4",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.I")
          }),
        __CMP_Effect(
          id = "blk-i.output-limits",
          provides = {"y"},
          domain = "Ymin = 0 < Ymax = 1",
          claims = {
            __CMP_Claim(
              id = "blk-i.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true y stays within [Ymin, Ymax] and leaves Ymax within 3 s of the input reversal",
              tolerance = "limits (Never); recovers (Witness); report sec 3.4",
              domain = "AntiWindup = true",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.I"),
            __CMP_Claim(
              id = "blk-i.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: y goes above Ymax and below Ymin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.4",
              domain = "AntiWindup = false",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.I.Base; 1 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.I")
          })
      },
      limitations = {"continuous only (no Ts)",
                      "Ymin and Ymax act only with AntiWindup = true"}));
end I;
