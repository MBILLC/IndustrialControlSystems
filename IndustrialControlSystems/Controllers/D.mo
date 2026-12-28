within IndustrialControlSystems.Controllers;
model D "Real derivative controller"
  extends Interfaces.Controller;
  parameter Real Td = 1 "Derivative time"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real N(min=Modelica.Constants.small) = 10 "Limitation of the derivative action"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  Real Fin "Filtered input";
  Real satin "input of the saturation block";
  Real SP_s "Set point at the last sampling instant (sampled branch; = SP in continuous time)";
  Real PV_s "Process variable at the last sampling instant (sampled branch; = PV in continuous time)";
initial equation

  // Initialise the filter state so that the output starts at CS_start (saturated if
  // AntiWindup): N*(SP-PV) + bias - N*Fin = CS_start. In the sampled branch this sets
  // the state one sample before t=0, as in PD.
  if Ts > 0 then
    pre(SP_s) = SP;
    pre(PV_s) = PV;
    // Discrete time initialisation
    pre(Fin) = (SP - PV) - ((if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start) - bias)/N;
  else
    // Continuous time initialisation
    Fin = (SP - PV) - ((if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start) - bias)/N;
  end if;

equation
  assert(Td >= 0, "Controllers.D: the derivative time Td = " + String(Td) + " s must not be negative");
  assert(N > Modelica.Constants.small, "Controllers.D: the derivative filter ratio N = " + String(N)
    + " must be greater than 0");

  if Ts > 0 then
    // Discrete time controller
    when sample(0,Ts) then
      SP_s = SP;
      PV_s = PV;
      CS    = if AntiWindup then max(CSmin,min(CSmax,satin)) else satin;
      satin = if ts then tr else N*(SP - PV) + pre(bias) - N*Fin;
      Fin = IndustrialControlSystems.LinearSystems.Discrete.Functions.f1Pole(
        alfa,
        SP - PV,
        pre(SP_s) - pre(PV_s),
        pre(Fin),
        Ts,
        1,
        Td/N);
    end when;
  else
    // Continuous time controller
    SP_s = SP;
    PV_s = PV;
    CS    = if AntiWindup then max(CSmin,min(CSmax,satin)) else satin;
    satin = if ts then tr else N*(SP - PV) + bias - N*Fin;
    Fin   = (SP - PV) - Td/N*der(Fin);
  end if;

  annotation (Icon(graphics={Text(
          extent={{-40,28},{40,-42}},
          lineColor={0,0,255},
          textString="D")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Real derivative controller with Automatic, Tracking mode and bias signal.<br/>
  The control law is defined as
  <pre>
              sTd
  CS(s) = ------------ (SP(s) - PV(S))
           1 + sTd/N
  </pre>
  The output starts at <code>CS_start</code> (saturated to [CSmin, CSmax] if AntiWindup = true) and decays
  to the bias for a constant error: the state of the derivative filter is initialised accordingly. In the
  sampled version (Ts &gt; 0) the state is set one sample before t = 0, so the output has already decayed by
  one filter step at t = 0.
  <br/><br/>
  <b>Scheme</b><br/><br/>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Controllers/Derivative.png\">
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
  
  In the Automatic mode, the control output is computed with the derivative control law, while in the tracking mode<br>
  it is defined by the input TR.<br/><br/>
  To note that in the tracking mode the output signal CS is equal to TR.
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
      semanticHash = "134b75391a206d3092549c2f0364d5e7aab9c91393e65141f67850eb3fa91b3c",
      effects = {
        __CMP_Effect(
          id = "d-controller.initialisation",
          provides = {"CS"},
          domain = "CS_start inside [CSmin, CSmax] when AntiWindup = true; Ts = 0 or Ts > 0",
          claims = {
            __CMP_Claim(
              id = "d-controller.initialisation/cs-start",
              referent = "closed-form",
              statement = "before the first set-point step CS equals CS_start (0 in the MC/DC tests), continuous and sampled, with and without the options",
              tolerance = "chkStart absTol 1e-3; report sec 3.1",
              domain = "CS_start = 0; Td = 1 s, N = 5",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.D.Base; 17 MC/DC variant(s) of Tests.Controllers.MCDC.D"),
            __CMP_Claim(
              id = "d-controller.initialisation/nonzero-cs-start",
              referent = "closed-form",
              statement = "with CS_start = 0.3 and a bias of 0.2 the D controller starts at CS_start and decays to the bias with the filter time constant Td/N = 0.1 s (continuous); sampled with AntiWindup it starts at 0.25 and reaches 0.2 by t = 1 s",
              tolerance = "chkDc absTol 1e-3; chkDdAW absTol 1e-3; report sec 3.1",
              domain = "CS_start = 0.3; bias 0.2",
              evidence = "report sec 3.1; Tests.Controllers.TestInit_CSstart")
          }),
        __CMP_Effect(
          id = "d-controller.continuous-law",
          provides = {"CS"},
          domain = "Ts = 0; AntiWindup = false; useTS = false; linear in SP - PV and in the gains; Td = 1 s, N = 5",
          claims = {
            __CMP_Claim(
              id = "d-controller.continuous-law/ideal-transfer-function",
              referent = "closed-form",
              statement = "with Ts = 0, no limits and no tracking CS equals s*Td/(1 + s*Td/N)*(SP - PV) + bias, realised in the test by a MSL 4.1.0 Modelica.Blocks.Continuous.TransferFunction, at 1 s check instants over the sequence open loop, PV = 0, set point 0 -> 1 -> -1.5 -> 0 (steps at 1.02, 15.02, 30.02 s)",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.D.Base; 2 MC/DC variant(s) of Tests.Controllers.MCDC.D")
          }),
        __CMP_Effect(
          id = "d-controller.sampled-law",
          provides = {"CS"},
          domain = "Ts = 0.05 s with method BE (default), FE and TU; AntiWindup = false; useTS = false; Td = 1 s, N = 5",
          claims = {
            __CMP_Claim(
              id = "d-controller.sampled-law/within-band-of-continuous-ideal",
              referent = "closed-form",
              statement = "with Ts = 0.05 s (Backward Euler, Forward Euler, Tustin) CS stays within 0.05 + 5 % of the continuous ideal law outside the 2 s after each set-point step: an approximation band, not exactness at the samples",
              tolerance = "chkRef absTol 0.05, relTol 0.05; report sec 3.1",
              evidence = "report sec 3.1; 5 MC/DC variant(s) of Tests.Controllers.MCDC.D")
          }),
        __CMP_Effect(
          id = "d-controller.output-limits",
          provides = {"CS"},
          domain = "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, AntiWindup = false does not",
          claims = {
            __CMP_Claim(
              id = "d-controller.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true CS stays within [CSmin, CSmax] and leaves CSmax within 3 s of the set-point reversal (no wind-up), continuous and sampled",
              tolerance = "limits (Never); recovers (Witness); report sec 3.1",
              domain = "AntiWindup = true; CSmin = 0, CSmax = 1; Ts = 0 and Ts = 0.05 s",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.D"),
            __CMP_Claim(
              id = "d-controller.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: CS goes above CSmax and below CSmin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.1",
              domain = "AntiWindup = false",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.D.Base; 11 MC/DC variant(s) of Tests.Controllers.MCDC.D")
          }),
        __CMP_Effect(
          id = "d-controller.tracking",
          provides = {"CS"},
          domain = "useTS = true; TS true; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "d-controller.tracking/cs-equals-tr",
              referent = "closed-form",
              statement = "while TS is true CS equals TR (limited to [CSmin, CSmax] with AntiWindup), from 1 s after TS rises, with TR inside and above the limits, also with a bias",
              tolerance = "chkTrack absTol 0.01; report sec 3.1",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.D")
          }),
        __CMP_Effect(
          id = "d-controller.saturation-flags",
          provides = {"satHI",
                      "satLOW"},
          domain = "useSAT = true",
          claims = {
            __CMP_Claim(
              id = "d-controller.saturation-flags/only-with-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = true satHI and satLOW are raised when CS reaches CSmax and CSmin and never together; with AntiWindup = false they stay false",
              tolerance = "satNone (Never); satBoth (Never); satHigh (Witness); satLow (Witness); report sec 3.1",
              evidence = "report sec 3.1; 4 MC/DC variant(s) of Tests.Controllers.MCDC.D")
          })
      },
      limitations = {"CSmin and CSmax are not applied unless AntiWindup = true (default false)",
                      "the sampled branch (Ts > 0) reads SP and PV by sample-and-hold, without an anti-alias filter",
                      "the sampled branch is verified only as an approximation band around the continuous law at Ts = 0.05 s, not as a device-exact algorithm",
                      "useGS has no effect: this class has no gain-scheduling inputs",
                      "no integral state: on release from tracking CS steps from TR to the control law"}));
end D;
