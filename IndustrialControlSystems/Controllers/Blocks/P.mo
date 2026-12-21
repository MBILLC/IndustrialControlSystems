within IndustrialControlSystems.Controllers.Blocks;
model P "Proportional block with tracking mode (and limiter)"
  extends IndustrialControlSystems.Controllers.Interfaces.Block;
  parameter Real Kp = 5 "Proportional gain" annotation(Evaluate = true);
equation
  if not ts then
      y = if AntiWindup then max(Ymin,min(Ymax,Kp*u)) else Kp*u;
    else
      y = if AntiWindup then max(Ymin,min(Ymax,tr)) else tr;
  end if;
  annotation (Icon(graphics={Text(
          extent={{-28,28},{42,-26}},
          lineColor={0,0,0},
          textString="Kp")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Proportional continuous time control block.<br>
  <pre>
   Y(s)      
   ----  = Kp
   U(s)      
  </pre>
  
  <h4>AntiWindUp mode</h4>
  If the boolean flag <FONT FACE=Courier>AntiWindup</FONT> is true the output of the block ( <FONT FACE=Courier>y</FONT> ) saturates
  at the levels specified by <FONT FACE=Courier>Ymin</FONT> and <FONT FACE=Courier>Ymax</FONT>.
  
  <h4>Tracking mode</h4>
  If the boolean flag <FONT FACE=Courier>useTS</FONT>, the inputs <FONT FACE=Courier>TS</FONT> and <FONT FACE=Courier>TR</FONT> are enabled.<br>
  When enabled, if the <FONT FACE=Courier>TS</FONT> signal is true the output <FONT FACE=Courier>y</FONT> is forced to follow the track reference signal <FONT FACE=Courier>TR</FONT>.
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
      updated = "2026-12-21T20:32:00Z",
      semanticHash = "8c1de488b8ae105a9882dfb8dbf6b4a9d170575a658547b61dc975cc32383a9a",
      effects = {
        __CMP_Effect(
          id = "blk-p.law",
          provides = {"y"},
          domain = "continuous only; AntiWindup = false; useTS = false; one parameter set (2 (gain))",
          claims = {
            __CMP_Claim(
              id = "blk-p.law/matches-msl-reference",
              referent = "closed-form",
              statement = "without limits and tracking y equals 2 (gain) of u as realised by MSL 4.1.0 Modelica.Blocks, from 0 before the first input step",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkStart absTol 1e-3; report sec 3.4",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.P.Base")
          }),
        __CMP_Effect(
          id = "blk-p.tracking",
          provides = {"y"},
          domain = "useTS = true",
          claims = {
            __CMP_Claim(
              id = "blk-p.tracking/y-equals-tr",
              referent = "closed-form",
              statement = "with TS true y equals TR (limited with AntiWindup) from 1 s after TS rises",
              tolerance = "chkTrack absTol 0.01; report sec 3.4",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.P")
          }),
        __CMP_Effect(
          id = "blk-p.output-limits",
          provides = {"y"},
          domain = "Ymin = 0 < Ymax = 1",
          claims = {
            __CMP_Claim(
              id = "blk-p.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true y stays within [Ymin, Ymax] and leaves Ymax within 3 s of the input reversal",
              tolerance = "limits (Never); recovers (Witness); report sec 3.4",
              domain = "AntiWindup = true",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.P"),
            __CMP_Claim(
              id = "blk-p.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: y goes above Ymax and below Ymin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.4",
              domain = "AntiWindup = false",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.P.Base; 1 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.P")
          })
      },
      limitations = {"continuous only (no Ts)",
                      "Ymin and Ymax act only with AntiWindup = true"}));
end P;
