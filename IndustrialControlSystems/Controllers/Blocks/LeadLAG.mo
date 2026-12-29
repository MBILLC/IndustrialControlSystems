within IndustrialControlSystems.Controllers.Blocks;
model LeadLAG "Lead lag process with tracking mode (and limiter)"
  extends IndustrialControlSystems.Controllers.Interfaces.Block;
  parameter Real mu = 1 "Gain of the system" annotation(Evaluate = true);
  parameter Real Tp(min=Modelica.Constants.small) = 1 "Pole time constant" annotation(Evaluate = true);
  parameter Real Tz = 2 "Zero time constant" annotation(Evaluate = true);
  parameter Real y_start = 0 "output initial value" annotation(Evaluate = true);
protected
  Real Y "output before saturation";
  Real uF "input filtered";
  parameter Real K1 = if Tp > Modelica.Constants.small then mu*(Tp - Tz)/Tp else 0
    "first gain (0 is a placeholder where Tp is not positive: the assert reports it)";
  parameter Real K2 = Tz/(Tp - Tz) "second gain";
initial equation
  y = y_start;
equation
  assert(Tp > Modelica.Constants.small, "Controllers.Blocks.LeadLAG: the pole time constant Tp = " + String(Tp)
    + " s must be greater than 0");
  // assert that Td <> Tp
  assert(abs(Tp - Tz)>1e-4, "Td and Tp must be different!");

  if not ts then
    if AntiWindup then
      y = min(Ymax,max(Ymin,Y));
      Y = K1*K2*u + uF;
      uF + Tp*der(uF) = K1*u;
    else
      y = Y;
      Y = K1*K2*u + uF;
      uF + Tp*der(uF) = K1*u;
    end if;
  else
    if AntiWindup then
      y = min(Ymax,max(Ymin,Y));
      Y = tr;
      uF + eps*der(uF) = y - K1*K2*u;
    else
      y = Y;
      Y = tr;
      uF + eps*der(uF) = y  - K1*K2*u;
    end if;
  end if;
  annotation (Diagram(graphics),
              Icon(graphics={
        Text(
          extent={{-34,28},{68,6}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1+sTz"),
        Line(
          points={{-22,0},{64,0}},
          color={0,0,0},
          smooth=Smooth.None),
        Text(
          extent={{-36,-8},{66,-30}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="1+sTp"),
        Text(
          extent={{-92,12},{10,-10}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="mu")}),    Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Lead lag continuous time control block.<br>
  <pre>
   Y(s)        (1 + s*Tz)
   ----  = mu ------------
   U(s)        (1 + s*Tp)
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
      semanticHash = "de7c60952347244f2ce501b74344e21292b0db416ba87a1a2d020719369ad7b8",
      effects = {
        __CMP_Effect(
          id = "blk-leadlag.law",
          provides = {"y"},
          domain = "continuous only; AntiWindup = false; useTS = false; one parameter set (2(1 + 2 s)/(1 + s))",
          claims = {
            __CMP_Claim(
              id = "blk-leadlag.law/matches-msl-reference",
              referent = "closed-form",
              statement = "without limits and tracking y equals 2(1 + 2 s)/(1 + s) of u as realised by MSL 4.1.0 Modelica.Blocks, from 0 before the first input step",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkStart absTol 1e-3; report sec 3.4",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.LeadLAG.Base")
          }),
        __CMP_Effect(
          id = "blk-leadlag.tracking",
          provides = {"y"},
          domain = "useTS = true",
          claims = {
            __CMP_Claim(
              id = "blk-leadlag.tracking/y-equals-tr",
              referent = "closed-form",
              statement = "with TS true y equals TR (limited with AntiWindup) from 1 s after TS rises",
              tolerance = "chkTrack absTol 0.01; report sec 3.4",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.LeadLAG")
          }),
        __CMP_Effect(
          id = "blk-leadlag.output-limits",
          provides = {"y"},
          domain = "Ymin = 0 < Ymax = 1",
          claims = {
            __CMP_Claim(
              id = "blk-leadlag.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true y stays within [Ymin, Ymax] and leaves Ymax within 3 s of the input reversal",
              tolerance = "limits (Never); recovers (Witness); report sec 3.4",
              domain = "AntiWindup = true",
              evidence = "report sec 3.4; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.LeadLAG"),
            __CMP_Claim(
              id = "blk-leadlag.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: y goes above Ymax and below Ymin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.4",
              domain = "AntiWindup = false",
              evidence = "report sec 3.4; Tests.Controllers.MCDC.Blocks.LeadLAG.Base; 1 MC/DC variant(s) of Tests.Controllers.MCDC.Blocks.LeadLAG")
          })
      },
      limitations = {"continuous only (no Ts)",
                      "Ymin and Ymax act only with AntiWindup = true"}));
end LeadLAG;
