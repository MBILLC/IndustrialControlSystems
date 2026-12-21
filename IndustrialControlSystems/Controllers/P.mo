within IndustrialControlSystems.Controllers;
model P "Proportional controller"
  extends Interfaces.Controller;
  parameter Real Kp = 5 "Proportional gain"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  Real Kp_act "Actual proportional gain";
  Real Pout "output of the proportional block";
  Real satin "input of the saturation block";
  Modelica.Blocks.Interfaces.RealInput Kp_GS if useGS "Proportional gain (gain scheduling input)" annotation (Placement(transformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={0,-92})));
protected
  Modelica.Blocks.Interfaces.RealInput Kp_in "Internal protected Kp gain real input";
equation
  connect(Kp_in,Kp_GS);
  if not useGS then
    Kp_in = Kp;
  end if;
  Kp_act = Kp_in;
  if Ts > 0 then
    // Discrete time controller
    when sample(0,Ts) then
      CS    = if AntiWindup then max(CSmin,min(CSmax,satin)) else satin;
      satin = if ts then tr else Pout;
      Pout  = Kp_act*(SP-PV) + pre(bias);
    end when;
  else
    // Continuous time controller
    CS    = if AntiWindup then max(CSmin,min(CSmax,satin)) else satin;
    satin = if ts then tr else Pout;
    Pout  = Kp_act*(SP-PV) + bias;
  end if;
  annotation (Icon(graphics={Text(
          extent={{-30,28},{50,-42}},
          lineColor={0,0,255},
          textString="P")}), Diagram(graphics),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Proportional controller with Automatic, Tracking mode and bias signal.<br/>
  The control law is defined as
  <pre>
  CS(s) = Kp*(SP(s) - PV(s)) + Bias(s)
  </pre>
  <br/><br/>
  <b>Scheme</b><br/><br/>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Controllers/Proportional.png\">
  
  <br/><br/>
  <TABLE BORDER=1 CELLSPACING=0 CELLPADDING=2 >
  <TR bgcolor=#e0e0e0><TH >Name</TH><TH>Description</TH><TH>Conditional?</TH></TR>
  <tr>  <td>SP</td><td>Set Point</td><td>NO</td></tr>
  <tr>  <td>PV</td><td>Process Variable</td><td>NO</td></tr>
  <tr>  <td>CS</td><td>Control Signal</td><td>NO</td></tr>
  <tr>  <td>TR</td><td>Track Reference signal</td><td>YES (useTS)</td></tr>
  <tr>  <td>TS</td><td>Track Switch signal</td><td>YES (useTS)</td></tr>
  <tr>  <td>Bias</td><td>Biasing signal</td><td>YES (useBIAS)</td></tr>
  <tr>  <td>ATreq</td><td>AutoTuning request</td><td>YES (*)</td></tr>
  </table>
  (*) AutoTuning Not available here, please see the package<br>
  <a href=\"Modelica://IndustrialControlSystems.Controllers.AutoTuning\">AutoTuning</a>
  <br/><br/>
  The controller can have various operating conditions:
  <ul>
  <li>Automatic,</li>
  <li>and Tracking</li>
  </ul><br/>
  
  In the Automatic mode, the control output is computed with the proportional control law, while in the tracking mode<br>
  it is defined by the input TR. 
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
      semanticHash = "9ea55fc7690cd92fa21047bb1f6244ae998f16b1209e85d4dbc6c200f3f883c1",
      effects = {
        __CMP_Effect(
          id = "p-controller.continuous-law",
          provides = {"CS"},
          domain = "Ts = 0; AntiWindup = false; useTS = false; linear in SP - PV and in the gains; Kp = 2",
          claims = {
            __CMP_Claim(
              id = "p-controller.continuous-law/ideal-transfer-function",
              referent = "closed-form",
              statement = "with Ts = 0, no limits and no tracking CS equals Kp*(SP - PV) + bias, realised in the test by a MSL 4.1.0 Modelica.Blocks.Continuous.TransferFunction, at 1 s check instants over the sequence open loop, PV = 0, set point 0 -> 1 -> -1.5 -> 0 (steps at 1.02, 15.02, 30.02 s)",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkStart absTol 1e-3; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.P.Base; 2 MC/DC variant(s) of Tests.Controllers.MCDC.P")
          }),
        __CMP_Effect(
          id = "p-controller.sampled-law",
          provides = {"CS"},
          domain = "Ts = 0.05 s with method BE (default), FE and TU; AntiWindup = false; useTS = false; Kp = 2",
          claims = {
            __CMP_Claim(
              id = "p-controller.sampled-law/within-band-of-continuous-ideal",
              referent = "closed-form",
              statement = "with Ts = 0.05 s (Backward Euler, Forward Euler, Tustin) CS stays within 0.05 + 5 % of the continuous ideal law outside the 2 s after each set-point step: an approximation band, not exactness at the samples",
              tolerance = "chkRef absTol 0.05, relTol 0.05; chkStart absTol 1e-3; report sec 3.1",
              evidence = "report sec 3.1; 3 MC/DC variant(s) of Tests.Controllers.MCDC.P")
          }),
        __CMP_Effect(
          id = "p-controller.output-limits",
          provides = {"CS"},
          domain = "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, AntiWindup = false does not",
          claims = {
            __CMP_Claim(
              id = "p-controller.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true CS stays within [CSmin, CSmax] and leaves CSmax within 3 s of the set-point reversal (no wind-up), continuous and sampled",
              tolerance = "limits (Never); recovers (Witness); report sec 3.1",
              domain = "AntiWindup = true; CSmin = 0, CSmax = 1; Ts = 0 and Ts = 0.05 s",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.P"),
            __CMP_Claim(
              id = "p-controller.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: CS goes above CSmax and below CSmin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.1",
              domain = "AntiWindup = false",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.P.Base; 11 MC/DC variant(s) of Tests.Controllers.MCDC.P")
          }),
        __CMP_Effect(
          id = "p-controller.tracking",
          provides = {"CS"},
          domain = "useTS = true; TS true; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "p-controller.tracking/cs-equals-tr",
              referent = "closed-form",
              statement = "while TS is true CS equals TR (limited to [CSmin, CSmax] with AntiWindup), from 1 s after TS rises, with TR inside and above the limits, also with a bias",
              tolerance = "chkTrack absTol 0.01; report sec 3.1",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.P")
          }),
        __CMP_Effect(
          id = "p-controller.saturation-flags",
          provides = {"satHI",
                      "satLOW"},
          domain = "useSAT = true",
          claims = {
            __CMP_Claim(
              id = "p-controller.saturation-flags/only-with-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = true satHI and satLOW are raised when CS reaches CSmax and CSmin and never together; with AntiWindup = false they stay false",
              tolerance = "satNone (Never); satBoth (Never); satHigh (Witness); satLow (Witness); report sec 3.1",
              evidence = "report sec 3.1; 4 MC/DC variant(s) of Tests.Controllers.MCDC.P")
          }),
        __CMP_Effect(
          id = "p-controller.gain-scheduling",
          provides = {"CS"},
          domain = "useGS = true; scheduled Kp_GS = 4; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "p-controller.gain-scheduling/scheduled-gains-used",
              referent = "closed-form",
              statement = "with useGS = true the scheduled gains replace the parameters in both branches: CS equals the ideal law with the scheduled values (continuous within 1e-3, sampled within the 0.05 + 5 % band), and the closed-form start-up values of TestGainScheduling hold",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkStart absTol 1e-3; chkRef absTol 0.05, relTol 0.05; chkPc absTol 1e-6; chkPd absTol 1e-6; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.TestGainScheduling; 2 MC/DC variant(s) of Tests.Controllers.MCDC.P")
          })
      },
      limitations = {"CSmin and CSmax are not applied unless AntiWindup = true (default false)",
                      "the sampled branch (Ts > 0) reads SP and PV by sample-and-hold, without an anti-alias filter",
                      "the sampled branch is verified only as an approximation band around the continuous law at Ts = 0.05 s, not as a device-exact algorithm",
                      "no CS_start: the initial output is Kp*(SP - PV) + bias; use the bias to start at an operating point",
                      "no integral state: on release from tracking CS steps from TR to the control law"}));
end P;
