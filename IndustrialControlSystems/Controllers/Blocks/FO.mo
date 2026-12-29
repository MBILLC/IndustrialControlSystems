within IndustrialControlSystems.Controllers.Blocks;
model FO "First Order process with tracking mode (and limiter)"
  extends IndustrialControlSystems.Controllers.Interfaces.Block;
  parameter Real mu = 1 "Gain of the system" annotation(Evaluate = true);
  parameter Real T(min=Modelica.Constants.small) = 1 "Pole time constant" annotation(Evaluate = true);
  parameter Real y_start = 0 "output initial value" annotation(Evaluate = true);
protected
  Real Y "output before saturation";
initial equation
  Y = y_start;
equation
  assert(T > Modelica.Constants.small, "Controllers.Blocks.FO: the time constant T = " + String(T)
    + " s must be greater than 0");

  if not ts then
    if AntiWindup then
      y = min(Ymax,max(Ymin,Y));
      // T*der(Y) = mu*u - y;
      der(Y) = 1/T*(mu*u - Y) + 1/eps*(y-Y);
    else
      y = Y;
      T*der(Y) = mu*u - Y;
    end if;
  else
    if AntiWindup then
      y = min(Ymax,max(Ymin,Y));
      Y + eps*der(Y) = tr;
    else
      y = Y;
      Y + eps*der(Y) = tr;
    end if;
  end if;
  annotation (Diagram(graphics),
              Icon(graphics={
        Text(
          extent={{-34,40},{32,6}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="mu"),
        Line(
          points={{-48,0},{46,0}},
          color={0,0,0},
          smooth=Smooth.None),
        Text(
          extent={{-42,-2},{36,-42}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1+sT")}),   Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  First Order continuous time control block.<br>
  <pre>
   Y(s)         mu
   ----  = ------------
   U(s)      (1+s*T)
  </pre>
  
  
  <h4>AntiWindUp mode</h4>
  If the boolean flag <FONT FACE=Courier>AntiWindup</FONT> is true the output of the block ( <FONT FACE=Courier>y</FONT> ) saturates
  at the levels specified by <FONT FACE=Courier>Ymin</FONT> and <FONT FACE=Courier>Ymax</FONT>.
  
  <h4>Tracking mode</h4>
  If the boolean flag <FONT FACE=Courier>useTS</FONT>, the inputs <FONT FACE=Courier>TS</FONT> and <FONT FACE=Courier>TR</FONT> are enabled.<br>
  When enabled, if the <FONT FACE=Courier>TS</FONT> signal is true the output <FONT FACE=Courier>y</FONT> is forced to follow the track reference signal <FONT FACE=Courier>TR</FONT>.
  <br><br>
  While the tracking mode is enabled (<FONT FACE=Courier>TS = true</FONT>), the state variable follows the Track Reference signal (<FONT FACE=Courier>TR</FONT>).<br>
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
      semanticHash = "1e91ece389f30361dfd234e0ff945b834aab834fec6ab20304703e745448ea64",
      effects = {
        __CMP_Effect(
          id = "blk-fo.law",
          provides = {"y"},
          domain = "continuous only; AntiWindup = false; useTS = false; one parameter set (2/(1 + 2 s))",
          claims = {
            __CMP_Claim(
              id = "blk-fo.law/matches-msl-reference",
              referent = "cross-model",
              statement = "without limits and tracking y equals 2/(1 + 2 s) of u as realised by MSL 4.1.0 Modelica.Blocks, from 0 before the first input step",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkStart absTol 1e-3; report sec 3.4",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.FO.Base")
          }),
        __CMP_Effect(
          id = "blk-fo.tracking",
          provides = {"y"},
          domain = "useTS = true",
          claims = {
            __CMP_Claim(
              id = "blk-fo.tracking/y-equals-tr",
              referent = "closed-form",
              statement = "with TS true y equals TR (limited with AntiWindup) from 1 s after TS rises",
              tolerance = "chkTrack absTol 0.01; report sec 3.4",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.FO")
          }),
        __CMP_Effect(
          id = "blk-fo.output-limits",
          provides = {"y"},
          domain = "Ymin = 0 < Ymax = 1",
          claims = {
            __CMP_Claim(
              id = "blk-fo.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true y stays within [Ymin, Ymax] and leaves Ymax within 3 s of the input reversal",
              tolerance = "limits (Never); recovers (Witness); report sec 3.4",
              domain = "AntiWindup = true",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.FO"),
            __CMP_Claim(
              id = "blk-fo.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: y goes above Ymax and below Ymin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.4",
              domain = "AntiWindup = false",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.FO.Base; 1 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.FO")
          })
      },
      limitations = {"continuous only (no Ts)",
                      "Ymin and Ymax act only with AntiWindup = true"}));
end FO;
