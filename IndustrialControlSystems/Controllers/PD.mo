within IndustrialControlSystems.Controllers;
model PD "Proportional + Derivative controller"
  extends Interfaces.Controller;
  parameter Real Kp = 5 "Proportional gain"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real Td = 1 "Derivative time"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real N(min=Modelica.Constants.small) = 10 "Derivative filter ratio"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  Real Fin "Low-pass filtered error, scaled by Kp*N (state of the derivative filter)";
  Real satin "input of the saturation block";
  Real SP_s "Set point at the last sampling instant (sampled branch; = SP in continuous time)";
  Real PV_s "Process variable at the last sampling instant (sampled branch; = PV in continuous time)";
initial equation

  // Initialise the derivative filter so that the output starts at CS_start
  // (saturated if AntiWindup): Kp*(SP-PV) + Kp*N*(SP-PV) - Fin + bias = CS_start.
  // In the sampled branch this sets the state one sample before t=0, so at t=0
  // the derivative part has already decayed by one filter step.
  if Ts > 0 then
    pre(SP_s) = SP;
    pre(PV_s) = PV;
    // Discrete time initialisation
    pre(Fin) = Kp*(1 + N)*(SP - PV) + bias
               - (if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start);
  elseif Td > 0 then
    // Continuous time initialisation (without derivative, Td = 0, there is no state)
    Fin = Kp*(1 + N)*(SP - PV) + bias
          - (if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start);
  end if;

equation
  assert(Td >= 0, "Controllers.PD: the derivative time Td = " + String(Td) + " s must not be negative");
  assert(N > Modelica.Constants.small, "Controllers.PD: the derivative filter ratio N = " + String(N)
    + " must be greater than 0");

  if Ts > 0 then
    // Discrete time controller
    when sample(0,Ts) then
      SP_s = SP;
      PV_s = PV;
      CS    = if AntiWindup then max(CSmin,min(CSmax,satin)) else satin;
      // proportional action + real derivative action Kp*N*(e - lowpass(e))
      satin = if ts then tr else Kp*(SP - PV) + Kp*N*(SP - PV) - Fin + pre(bias);
      Fin = IndustrialControlSystems.LinearSystems.Discrete.Functions.f1Pole(
        alfa,
        SP - PV,
        pre(SP_s) - pre(PV_s),
        pre(Fin),
        Ts,
        Kp*N,
        Td/N);
    end when;
  else
    // Continuous time controller
    SP_s = SP;
    PV_s = PV;
    CS    = if AntiWindup then max(CSmin,min(CSmax,satin)) else satin;
    // proportional action + real derivative action Kp*N*(e - lowpass(e))
    satin = if ts then tr else Kp*(SP - PV) + Kp*N*(SP - PV) - Fin + bias;
    if Td > 0 then
      Fin + Td/N*der(Fin) = Kp*N*(SP - PV);
    else
      // no derivative action: CS = Kp*(SP - PV) + bias, as in P
      Fin = Kp*N*(SP - PV);
    end if;
  end if;

  annotation (Icon(graphics={Text(
          extent={{-40,28},{40,-42}},
          lineColor={0,0,255},
          textString="PD")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Proportional + real derivative controller with Automatic, Tracking mode and bias signal.<br/>
  The control law is defined as
  <pre>
            [                      sTd                      ]
  CS(s) = Kp[ (SP(s) - PV(s)) + ----------- (SP(s) - PV(S)) ] + Bias
            [                   1 + sTd/N                   ]
  </pre>
  The output starts at <code>CS_start</code> (saturated to [CSmin, CSmax] if AntiWindup = true):
  the state of the derivative filter is initialised accordingly. In the sampled version
  (Ts &gt; 0) the state is set one sample before t = 0, so the derivative part has already
  decayed by one filter step at t = 0.
  <br/><br/>
  In continuous time (Ts = 0) with <code>Td = 0</code> there is no derivative part and no state: the block is
  the proportional controller <a href=\"modelica://IndustrialControlSystems.Controllers.P\">P</a> with the same Kp, and
  <code>CS_start</code> has no effect.
  <br/><br/>
  An assertion stops the simulation if N is not greater than 0 or Td is negative.
  <br/><br/>
  <b>Scheme</b><br/><br/>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Controllers/PropDerivative.png\">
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
  
  In the Automatic mode, the control output is computed with the proportional + derivative control law, while in the tracking mode<br>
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
      semanticHash = "5fb278aef92dcec9b4c519adb61524f69e12894293e2a70d23fbc52bfdbbae46",
      effects = {
        __CMP_Effect(
          id = "pd-controller.initialisation",
          provides = {"CS"},
          domain = "CS_start inside [CSmin, CSmax] when AntiWindup = true; Ts = 0 or Ts > 0",
          claims = {
            __CMP_Claim(
              id = "pd-controller.initialisation/cs-start",
              referent = "closed-form",
              statement = "before the first set-point step CS equals CS_start (0 in the MC/DC tests), continuous and sampled, with and without the options",
              tolerance = "chkStart absTol 1e-3; report sec 3.1",
              domain = "CS_start = 0; Kp = 2, Td = 1 s, N = 5",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PD.Base; 17 MC/DC variant(s) of Tests.Controllers.MCDC.PD")
          }),
        __CMP_Effect(
          id = "pd-controller.continuous-law",
          provides = {"CS"},
          domain = "Ts = 0; AntiWindup = false; useTS = false; linear in SP - PV and in the gains; Kp = 2, Td = 1 s, N = 5",
          claims = {
            __CMP_Claim(
              id = "pd-controller.continuous-law/ideal-transfer-function",
              referent = "closed-form",
              statement = "with Ts = 0, no limits and no tracking CS equals Kp*(1 + s*Td/(1 + s*Td/N))*(SP - PV) + bias, realised in the test by a MSL 4.1.0 Modelica.Blocks.Continuous.TransferFunction, at 1 s check instants over the sequence open loop, PV = 0, set point 0 -> 1 -> -1.5 -> 0 (steps at 1.02, 15.02, 30.02 s)",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PD.Base; 2 MC/DC variant(s) of Tests.Controllers.MCDC.PD")
          }),
        __CMP_Effect(
          id = "pd-controller.sampled-law",
          provides = {"CS"},
          domain = "Ts = 0.05 s with method BE (default), FE and TU; AntiWindup = false; useTS = false; Kp = 2, Td = 1 s, N = 5",
          claims = {
            __CMP_Claim(
              id = "pd-controller.sampled-law/within-band-of-continuous-ideal",
              referent = "closed-form",
              statement = "with Ts = 0.05 s (Backward Euler, Forward Euler, Tustin) CS stays within 0.05 + 5 % of the continuous ideal law outside the 2 s after each set-point step: an approximation band, not exactness at the samples",
              tolerance = "chkRef absTol 0.05, relTol 0.05; report sec 3.1",
              evidence = "report sec 3.1; 5 MC/DC variant(s) of Tests.Controllers.MCDC.PD")
          }),
        __CMP_Effect(
          id = "pd-controller.output-limits",
          provides = {"CS"},
          domain = "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, AntiWindup = false does not",
          claims = {
            __CMP_Claim(
              id = "pd-controller.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true CS stays within [CSmin, CSmax] and leaves CSmax within 3 s of the set-point reversal (no wind-up), continuous and sampled",
              tolerance = "limits (Never); recovers (Witness); report sec 3.1",
              domain = "AntiWindup = true; CSmin = 0, CSmax = 1; Ts = 0 and Ts = 0.05 s",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.PD"),
            __CMP_Claim(
              id = "pd-controller.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: CS goes above CSmax and below CSmin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.1",
              domain = "AntiWindup = false",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PD.Base; 11 MC/DC variant(s) of Tests.Controllers.MCDC.PD")
          }),
        __CMP_Effect(
          id = "pd-controller.tracking",
          provides = {"CS"},
          domain = "useTS = true; TS true; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "pd-controller.tracking/cs-equals-tr",
              referent = "closed-form",
              statement = "while TS is true CS equals TR (limited to [CSmin, CSmax] with AntiWindup), from 1 s after TS rises, with TR inside and above the limits, also with a bias",
              tolerance = "chkTrack absTol 0.01; report sec 3.1",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.PD")
          }),
        __CMP_Effect(
          id = "pd-controller.saturation-flags",
          provides = {"satHI",
                      "satLOW"},
          domain = "useSAT = true",
          claims = {
            __CMP_Claim(
              id = "pd-controller.saturation-flags/only-with-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = true satHI and satLOW are raised when CS reaches CSmax and CSmin and never together; with AntiWindup = false they stay false",
              tolerance = "satNone (Never); satBoth (Never); satHigh (Witness); satLow (Witness); report sec 3.1",
              evidence = "report sec 3.1; 4 MC/DC variant(s) of Tests.Controllers.MCDC.PD")
          })
      },
      limitations = {"CSmin and CSmax are not applied unless AntiWindup = true (default false)",
                      "the sampled branch (Ts > 0) reads SP and PV by sample-and-hold, without an anti-alias filter",
                      "the sampled branch is verified only as an approximation band around the continuous law at Ts = 0.05 s, not as a device-exact algorithm",
                      "useGS has no effect: this class has no gain-scheduling inputs",
                      "no integral state: on release from tracking CS steps from TR to the control law",
                      "continuous with Td = 0: a proportional controller without state, CS_start has no effect; shown by the regression test Tests.BugFixes.PDNoDerivative, not by a claim"}));
end PD;
