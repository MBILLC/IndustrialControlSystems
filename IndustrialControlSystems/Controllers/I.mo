within IndustrialControlSystems.Controllers;
model I "Integral controller"
  extends Interfaces.Controller;
  parameter Real T(min=Modelica.Constants.small) = 1 "Integral time"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  Real T_act "Actual integral time";
  Real Iout "output of the Integral block";
  Real satin "input of the saturation block";
  Modelica.Blocks.Interfaces.RealInput T_GS if useGS "Integral time (gain scheduling input)" annotation (Placement(transformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={0,-92})));
protected
  Modelica.Blocks.Interfaces.RealInput T_in "Internal protected integral time real input";
  Real SP_s "Set point at the last sampling instant (sampled branch; = SP in continuous time)";
  Real PV_s "Process variable at the last sampling instant (sampled branch; = PV in continuous time)";
  Real bias_s "Bias at the last sampling instant (sampled branch; = bias in continuous time)";
initial equation
  // The output starts at CS_start (saturated if AntiWindup): Iout + bias = CS_start.
  if Ts > 0 then
    pre(SP_s) = SP;
    pre(PV_s) = PV;
    pre(bias_s) = bias;
    // Discrete time initialisation: the integrator recursion starts from pre(CS) - pre(bias_s),
    // so it is pre(CS) that is initialised. As in the other sampled controllers the state is
    // set one sample before t=0: CS(0) = CS_start plus one integration step.
    pre(CS) = if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start;
  else
    // Continuous time initialisation
    Iout = (if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start) - bias;
  end if;
equation
  connect(T_in,T_GS);
  if not useGS then
    T_in = T;
  end if;
  T_act = T_in;
  assert(T_act > Modelica.Constants.small, "Controllers.I: the integral time T = " + String(T_act)
    + " s must be greater than 0 (with useGS = true: the input T_GS)");
  if Ts > 0 then
    // Discrete time controller
    when sample(0,Ts) then
      SP_s = SP;
      PV_s = PV;
      bias_s = bias;
      CS    = if AntiWindup then max(CSmin,min(CSmax,(if ts then tr else satin))) else satin;
      satin = Iout + bias_s;
      // in tracking mode the state follows TR - bias, so that CS = TR and the release is bumpless
      Iout = if ts then tr - bias_s else
        IndustrialControlSystems.LinearSystems.Discrete.Functions.fIntegrator(
        alfa,
        SP - PV,
        pre(SP_s) - pre(PV_s),
        pre(CS) - pre(bias_s),
        Ts,
        1/T_act);
    end when;
  else
    // Continuous time controller
    SP_s = SP;
    PV_s = PV;
    bias_s = bias;
    CS    = if AntiWindup then max(CSmin,min(CSmax,(if ts then tr else satin))) else satin;
    satin = Iout + bias;
    if not ts then
      // Anti-windup pull-back: compare the (possibly saturated) output without bias
      // with the integrator state. Without saturation CS - bias = Iout and the term is zero.
      der(Iout)   = 1/T_act*(SP - PV) + 1/eps*((CS - bias) - Iout);
    else
      // in tracking mode the state follows TR - bias, so that CS = TR and the release is bumpless
      eps*der(Iout) = -Iout + tr - bias;
    end if;

  end if;

  annotation (Icon(graphics={Text(
          extent={{-38,26},{42,-44}},
          lineColor={0,0,255},
          textString="I")}), Diagram(graphics),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Integral controller with Automatic, Tracking mode and bias signal.<br/>
  The control law is defined as
  <pre>
            1
  CS(s) = ----- (SP(s) - PV(S))
           sTi
  </pre>
  The output starts at <code>CS_start</code> (saturated to [CSmin, CSmax] if AntiWindup = true): the integrator
  state is initialised to <code>CS_start - Bias</code>. In the sampled version (Ts &gt; 0) the state is set one
  sample before t = 0, so at t = 0 the output has already moved by one integration step.
  <br/><br/>
  <b>Scheme</b><br/><br/>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Controllers/Integrator.png\">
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
  
  In the Automatic mode, the control output is computed with the integral control law, while in the tracking mode<br>
  it is defined by the input TR.<br/><br/>
  To note that in the tracking mode the output signal CS is equal to
  <pre>
              1
  CS(s) = -------- TR(S)
           1+s*eps
  </pre> 
  where eps is a small time constant (with AntiWindup = true, CS = TR saturated). The bias is not added:
  the integrator state follows TR - Bias, so that the output equals TR and the return to the automatic mode
  is bumpless. Thanks to such a scheme, the integrator does not diverge while the tracking mode<br>
  is enabled.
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
      semanticHash = "7e1d3950314cf94f14e6f1b2228ca43fa89030e3356df10596f7f4e8b7fb7f09",
      effects = {
        __CMP_Effect(
          id = "i-controller.initialisation",
          provides = {"CS"},
          domain = "CS_start inside [CSmin, CSmax] when AntiWindup = true; Ts = 0 or Ts > 0",
          claims = {
            __CMP_Claim(
              id = "i-controller.initialisation/cs-start",
              referent = "closed-form",
              statement = "before the first set-point step CS equals CS_start (0 in the MC/DC tests), continuous and sampled, with and without the options",
              tolerance = "chkStart absTol 1e-3; report sec 3.1",
              domain = "CS_start = 0; T = 5 s",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.I.Base; 19 MC/DC variant(s) of Tests.Controllers.MCDC.I"),
            __CMP_Claim(
              id = "i-controller.initialisation/nonzero-cs-start",
              referent = "closed-form",
              statement = "with CS_start = 0.3 and a bias of 0.2 the integral controller starts at CS_start and ramps as 0.3 + 0.1 t (continuous with AntiWindup) and by 0.01 per sample (sampled)",
              tolerance = "chkIcAW absTol 1e-4; chkId absTol 1e-4; report sec 3.1",
              domain = "CS_start = 0.3; bias 0.2",
              evidence = "report sec 3.1; Tests.Controllers.TestInit_CSstart")
          }),
        __CMP_Effect(
          id = "i-controller.continuous-law",
          provides = {"CS"},
          domain = "Ts = 0; AntiWindup = false; useTS = false; linear in SP - PV and in the gains; T = 5 s",
          claims = {
            __CMP_Claim(
              id = "i-controller.continuous-law/ideal-transfer-function",
              referent = "closed-form",
              statement = "with Ts = 0, no limits and no tracking CS equals (1/(s*T))*(SP - PV) + bias, realised in the test by a MSL 4.1.0 Modelica.Blocks.Continuous.TransferFunction, at 1 s check instants over the sequence open loop, PV = 0, set point 0 -> 1 -> -1.5 -> 0 (steps at 1.02, 15.02, 30.02 s)",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.I.Base; 2 MC/DC variant(s) of Tests.Controllers.MCDC.I")
          }),
        __CMP_Effect(
          id = "i-controller.sampled-law",
          provides = {"CS"},
          domain = "Ts = 0.05 s with method BE (default), FE and TU; AntiWindup = false; useTS = false; T = 5 s",
          claims = {
            __CMP_Claim(
              id = "i-controller.sampled-law/within-band-of-continuous-ideal",
              referent = "closed-form",
              statement = "with Ts = 0.05 s (Backward Euler, Forward Euler, Tustin) CS stays within 0.05 + 5 % of the continuous ideal law outside the 2 s after each set-point step: an approximation band, not exactness at the samples",
              tolerance = "chkRef absTol 0.05, relTol 0.05; report sec 3.1",
              evidence = "report sec 3.1; 5 MC/DC variant(s) of Tests.Controllers.MCDC.I")
          }),
        __CMP_Effect(
          id = "i-controller.output-limits",
          provides = {"CS"},
          domain = "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, AntiWindup = false does not",
          claims = {
            __CMP_Claim(
              id = "i-controller.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true CS stays within [CSmin, CSmax] and leaves CSmax within 3 s of the set-point reversal (no wind-up), continuous and sampled",
              tolerance = "limits (Never); recovers (Witness); report sec 3.1",
              domain = "AntiWindup = true; CSmin = 0, CSmax = 1; Ts = 0 and Ts = 0.05 s",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.I"),
            __CMP_Claim(
              id = "i-controller.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: CS goes above CSmax and below CSmin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.1",
              domain = "AntiWindup = false",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.I.Base; 13 MC/DC variant(s) of Tests.Controllers.MCDC.I")
          }),
        __CMP_Effect(
          id = "i-controller.tracking",
          provides = {"CS"},
          domain = "useTS = true; TS true; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "i-controller.tracking/cs-equals-tr",
              referent = "closed-form",
              statement = "while TS is true CS equals TR (limited to [CSmin, CSmax] with AntiWindup), from 1 s after TS rises, with TR inside and above the limits, also with a bias",
              tolerance = "chkTrack absTol 0.01; report sec 3.1",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.I"),
            __CMP_Claim(
              id = "i-controller.tracking/bias-not-added",
              referent = "closed-form",
              statement = "in tracking mode CS equals TR = 0.3 and the bias input is not added, continuous and sampled",
              tolerance = "chkIc absTol 1e-3; chkId absTol 1e-6; report sec 3.1",
              domain = "useTS = true; useBIAS = true",
              evidence = "report sec 3.1; Tests.Controllers.TestTracking_bias"),
            __CMP_Claim(
              id = "i-controller.tracking/bumpless-release",
              referent = "closed-form",
              statement = "while TS is true CS equals TR, and on release CS continues from TR = 0.6 with the integral action e/T = 0.2 per second (bumpless), in closed loop on a process",
              tolerance = "chkTrack absTol 1e-3; chkRelease absTol 0.01; chkPV absTol 0.01; chkPVtrack absTol 0.01; report sec 3.1",
              domain = "closed loop; one release at 85 s",
              evidence = "report sec 3.1; Tests.Controllers.TestI_tracking")
          }),
        __CMP_Effect(
          id = "i-controller.saturation-flags",
          provides = {"satHI",
                      "satLOW"},
          domain = "useSAT = true",
          claims = {
            __CMP_Claim(
              id = "i-controller.saturation-flags/only-with-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = true satHI and satLOW are raised when CS reaches CSmax and CSmin and never together; with AntiWindup = false they stay false",
              tolerance = "satNone (Never); satBoth (Never); satHigh (Witness); satLow (Witness); report sec 3.1",
              evidence = "report sec 3.1; 4 MC/DC variant(s) of Tests.Controllers.MCDC.I")
          }),
        __CMP_Effect(
          id = "i-controller.gain-scheduling",
          provides = {"CS"},
          domain = "useGS = true; scheduled T_GS = 2.5 s; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "i-controller.gain-scheduling/scheduled-gains-used",
              referent = "closed-form",
              statement = "with useGS = true the scheduled gains replace the parameters in both branches: CS equals the ideal law with the scheduled values (continuous within 1e-3, sampled within the 0.05 + 5 % band), and the closed-form start-up values of TestGainScheduling hold",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkRef absTol 0.05, relTol 0.05; chkIc absTol 1e-4; chkId absTol 1e-4; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.TestGainScheduling; 2 MC/DC variant(s) of Tests.Controllers.MCDC.I")
          }),
        __CMP_Effect(
          id = "i-controller.bias",
          provides = {"CS"},
          domain = "useBIAS = true; Ts = 0 or Ts > 0",
          claims = {
            __CMP_Claim(
              id = "i-controller.bias/no-drift-at-zero-error",
              referent = "closed-form",
              statement = "with a bias and zero control error the integral controller output stays at 0: the bias does not make the integrator drift (continuous, continuous with AntiWindup, sampled)",
              tolerance = "chkIc absTol 1e-6; chkIcAW absTol 1e-6; chkId absTol 1e-6; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.TestI_biasNoDrift"),
            __CMP_Claim(
              id = "i-controller.bias/disturbance-feedforward",
              referent = "closed-form",
              statement = "in closed loop on a first-order process, a measured disturbance fed to the bias input keeps PV at the set point, while without the bias the integral action restores it after the disturbance",
              tolerance = "chkBias absTol 0.01; chkCtrl absTol 0.01; chkNoCtrl absTol 0.01; disturbed (Witness); report sec 3.1",
              domain = "closed loop with the plant of TestI_bias; one disturbance step",
              evidence = "report sec 3.1; Tests.Controllers.TestI_bias")
          })
      },
      limitations = {"CSmin and CSmax are not applied unless AntiWindup = true (default false)",
                      "the sampled branch (Ts > 0) reads SP and PV by sample-and-hold, without an anti-alias filter",
                      "the sampled branch is verified only as an approximation band around the continuous law at Ts = 0.05 s, not as a device-exact algorithm"}));
end I;
