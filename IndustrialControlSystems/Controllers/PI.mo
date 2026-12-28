within IndustrialControlSystems.Controllers;
model PI "Proportional + Integral controller"
  extends Interfaces.Controller;
  parameter Real Kp = 5 "Proportional gain"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real Ti = 1 "Integral time"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  Real Ti_act "Actual integral time";
  Real Kp_act "Actual proportional gain";
  Real FBout(start = FBstart) "output (and state) of the feedback block 1/(1+sTi)";
  parameter Boolean initFromFBstart = false
    "= true, initialize the reset state FBout from FBstart instead of from CS_start"
    annotation(Evaluate = true, Dialog(group = "Initialisation"));
  parameter Real FBstart = 0.0 "Initial value of output (and state) of the feedback block 1/(1+sTi), used if initFromFBstart"
    annotation(Dialog(group = "Initialisation", enable = initFromFBstart));
  Real cs "Pre-biased Control Signal";
  Real satin "input of the saturation block";
  Real FBin "input of the feedback (reset) filter: cs, or in tracking mode the value giving CS = TR on release";
  Modelica.Blocks.Interfaces.RealInput Kp_GS if useGS "Proportional gain (gain scheduling input)" annotation (Placement(transformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={0,-92}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={-20,-80})));
  Modelica.Blocks.Interfaces.RealInput Ti_GS if useGS "Integral time (gain scheduling input)" annotation (Placement(transformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={0,-92}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={42,-80})));
protected
  Modelica.Blocks.Interfaces.RealInput Ti_in "Internal protected integral time real input";
  Modelica.Blocks.Interfaces.RealInput Kp_in "Internal protected Kp gain real input";
initial equation

  if initFromFBstart then
    // Reset state given directly by the user
    if Ts > 0 then
      pre(FBout) = FBstart;
    else
      FBout = FBstart;
    end if;
  elseif Ts > 0 then
    // Discrete time initialisation
    pre(FBout) = (if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start) - bias - Kp_act*(SP - PV);
  else
    // Continuous time initialisation
    FBout = (if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start) - bias - Kp_act*(SP - PV);
  end if;

equation

  connect(Kp_in,Kp_GS);
  connect(Ti_in,Ti_GS);
  if not useGS then
    Kp_in = Kp;
    Ti_in = Ti;
  end if;
  Kp_act = Kp_in;
  Ti_act = Ti_in;
  assert(Ti_act > 0, "Controllers.PI: the integral time Ti = " + String(Ti_act)
    + " s must be greater than 0 (with useGS = true: the input Ti_GS)");

  if Ts > 0 then
    // Discrete time controller
    when sample(0,Ts) then
      satin =  pre(FBout) + Kp_act*(SP-PV);
      cs    =  if ts then tr else (if AntiWindup then max(CSmin,min(CSmax,satin)) else satin);
      // bumpless transfer: in tracking mode the reset state follows TR - bias - P action,
      // so that the automatic output equals TR when tracking ends
      FBin  =  if ts then (if AntiWindup then max(CSmin,min(CSmax,tr)) else tr) - pre(bias) - Kp_act*(SP-PV) else cs;
      FBout = IndustrialControlSystems.LinearSystems.Discrete.Functions.f1Pole(
        alfa,
        FBin,
        pre(FBin),
        pre(FBout),
        Ts,
        1,
        if not ts then Ti_act else eps);
      CS    =  if AntiWindup then max(CSmin,min(CSmax,cs + (if ts then 0 else pre(bias)))) else cs + (if ts then 0 else pre(bias));
    end when;
  else
    // Continuous time controller
    satin = if ts then tr else FBout + Kp_act*(SP-PV);
    //cs    = if AntiWindup then max(CSmin,min(CSmax,satin)) + bias else satin + bias;
    cs    = if AntiWindup then max(CSmin,min(CSmax,satin)) else satin;
    // bumpless transfer: in tracking mode the reset state follows TR - bias - P action,
    // so that the automatic output equals TR when tracking ends
    FBin  = if ts then (if AntiWindup then max(CSmin,min(CSmax,tr)) else tr) - bias - Kp_act*(SP-PV) else cs;
    FBout = FBin + (if not ts then -Ti_act*der(FBout) else -eps*der(FBout));
    // as in the sampled branch: no bias in tracking mode, so that CS = TR
    CS    = if AntiWindup then max(CSmin,min(CSmax,cs + (if ts then 0 else bias))) else cs + (if ts then 0 else bias);
  end if;

  annotation (Icon(graphics={Text(
          extent={{-34,30},{46,-40}},
          lineColor={0,0,255},
          textString="PI")}),Documentation(info="<html>
  
  <h4>Description</h4>
  <p>
  Proportional + Integral controller with Automatic, Tracking mode and bias signal.<br>
  The control law is defined as
  </p><pre>              1+sTi 
  CS(s) = Kp ------- (SP(s) - PV(S))
               sTi
  </pre>
  <br><br>
  <p><strong>Scheme</strong></p><br><br>
  <p><img src=\"modelica://IndustrialControlSystems/Resources/Images/Controllers/PropInt.png\">
  </p><br><br>
  <table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
  <tbody><tr bgcolor=\"#e0e0e0\"><th>Name</th><th>Description</th><th>Conditional?</th></tr>
  <tr>  <td>SP</td><td>Set Point</td><td>NO</td></tr>
  <tr>  <td>PV</td><td>Process Variable</td><td>NO</td></tr>
  <tr>  <td>CS</td><td>Control Signal</td><td>NO</td></tr>
  <tr>  <td>TR</td><td>Track Reference signal</td><td>YES (useTS)</td></tr>
  <tr>  <td>TS</td><td>Track Switch signal</td><td>YES (useTS)</td></tr>
  <tr>  <td>Bias</td><td>Biasing signal</td><td>YES (useBIAS)</td></tr>
  <tr>  <td>ATreq</td><td>AutoTuning request</td><td>YES (*)</td></tr>
  </tbody></table><p>
  (*) AutoTuning Not available here, please see the package</p><br>
  <p><a href=\"Modelica://IndustrialControlSystems.Controllers.AutoTuning\">AutoTuning</a>
  </p><br><br><p>
  The controller can have various operating conditions:
  </p><ul>
  <li>Automatic,</li>
  <li>and Tracking</li>
  </ul><br><p>
  
  In the Automatic mode, the control output is computed with the proportional+integral control law, while in the tracking mode</p><br><p>
  it is defined by the input TR.</p><br><br><p>
  To note that in the tracking mode the output signal CS is equal to TR (the bias is not added,
  in both the continuous and the sampled version), and the first order filter 
  </p><pre>     1
  -------- TR(S)
   1+s*Ti
  </pre><p>
  is replaced by
  </p><pre>     1
  -------- TR(S)
   1+s*eps
  </pre><p>
  where eps is a small time constant. With such a scheme, the integrator does not diverge while the tracking mode</p><br><p>
  is enabled.</p><br><br><p>
  <strong>Bumpless transfer.</strong> In the tracking mode the input of the reset filter is not TR but
  <code>TR - Bias - Kp*(SP - PV)</code> (TR saturated if AntiWindup = true), i.e. the value of the reset state
  for which the automatic control law gives CS = TR. When the tracking mode ends, the output therefore continues
  from TR without a step (after the tracking mode has lasted a few eps).
  </p><p>
  <strong>Initialisation.</strong> By default the reset state FBout is initialised so that the output starts at
  CS_start: <code>FBout = CS_start - Bias - Kp*(SP - PV)</code>, with CS_start saturated to [CSmin, CSmax] if
  AntiWindup = true. With <code>initFromFBstart = true</code> the reset state is set directly to
  <code>FBstart</code> instead, and the initial output follows from the control law.
  </p><p><br></p>
  </html>",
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
      semanticHash = "522466df851fa08016a5d3a316327e822ec3259e16820b8db64739c27de540f5",
      effects = {
        __CMP_Effect(
          id = "pi-controller.initialisation",
          provides = {"CS"},
          domain = "CS_start inside [CSmin, CSmax] when AntiWindup = true; Ts = 0 or Ts > 0",
          claims = {
            __CMP_Claim(
              id = "pi-controller.initialisation/cs-start",
              referent = "closed-form",
              statement = "before the first set-point step CS equals CS_start (0 in the MC/DC tests; FBstart = 0.4 with initFromFBstart), continuous and sampled, with and without the options",
              tolerance = "chkStart absTol 1e-3; report sec 3.1",
              domain = "CS_start = 0 or FBstart = 0.4; Kp = 2, Ti = 5 s",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PI.Base; 21 MC/DC variant(s) of Tests.Controllers.MCDC.PI"),
            __CMP_Claim(
              id = "pi-controller.initialisation/nonzero-cs-start",
              referent = "closed-form",
              statement = "with CS_start = 0.3 the PI controller starts at CS_start and ramps as 0.3 + 0.5 t (continuous, AntiWindup) and reaches 0.7545 after the first sample (sampled, Backward Euler)",
              tolerance = "chkPIcAW absTol 1e-4; chkPIdAW absTol 1e-4; report sec 3.1",
              domain = "CS_start = 0.3",
              evidence = "report sec 3.1; Tests.Controllers.TestInit_CSstart")
          }),
        __CMP_Effect(
          id = "pi-controller.continuous-law",
          provides = {"CS"},
          domain = "Ts = 0; AntiWindup = false; useTS = false; linear in SP - PV and in the gains; Kp = 2, Ti = 5 s",
          claims = {
            __CMP_Claim(
              id = "pi-controller.continuous-law/ideal-transfer-function",
              referent = "closed-form",
              statement = "with Ts = 0, no limits and no tracking CS equals Kp*(1 + 1/(s*Ti))*(SP - PV) + bias, realised in the test by a MSL 4.1.0 Modelica.Blocks.Continuous.TransferFunction, at 1 s check instants over the sequence open loop, PV = 0, set point 0 -> 1 -> -1.5 -> 0 (steps at 1.02, 15.02, 30.02 s)",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PI.Base; 3 MC/DC variant(s) of Tests.Controllers.MCDC.PI")
          }),
        __CMP_Effect(
          id = "pi-controller.sampled-law",
          provides = {"CS"},
          domain = "Ts = 0.05 s with method BE (default), FE and TU; AntiWindup = false; useTS = false; Kp = 2, Ti = 5 s",
          claims = {
            __CMP_Claim(
              id = "pi-controller.sampled-law/within-band-of-continuous-ideal",
              referent = "closed-form",
              statement = "with Ts = 0.05 s (Backward Euler, Forward Euler, Tustin) CS stays within 0.05 + 5 % of the continuous ideal law outside the 2 s after each set-point step: an approximation band, not exactness at the samples",
              tolerance = "chkRef absTol 0.05, relTol 0.05; report sec 3.1",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.PI")
          }),
        __CMP_Effect(
          id = "pi-controller.output-limits",
          provides = {"CS"},
          domain = "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, AntiWindup = false does not",
          claims = {
            __CMP_Claim(
              id = "pi-controller.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true CS stays within [CSmin, CSmax] and leaves CSmax within 3 s of the set-point reversal (no wind-up), continuous and sampled",
              tolerance = "limits (Never); recovers (Witness); report sec 3.1",
              domain = "AntiWindup = true; CSmin = 0, CSmax = 1; Ts = 0 and Ts = 0.05 s",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.PI"),
            __CMP_Claim(
              id = "pi-controller.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: CS goes above CSmax and below CSmin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.1",
              domain = "AntiWindup = false",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PI.Base; 15 MC/DC variant(s) of Tests.Controllers.MCDC.PI")
          }),
        __CMP_Effect(
          id = "pi-controller.tracking",
          provides = {"CS"},
          domain = "useTS = true; TS true; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "pi-controller.tracking/cs-equals-tr",
              referent = "closed-form",
              statement = "while TS is true CS equals TR (limited to [CSmin, CSmax] with AntiWindup), from 1 s after TS rises, with TR inside and above the limits, also with a bias",
              tolerance = "chkTrack absTol 0.01; report sec 3.1",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.PI"),
            __CMP_Claim(
              id = "pi-controller.tracking/bias-not-added",
              referent = "closed-form",
              statement = "in tracking mode CS equals TR = 0.3 and the bias input is not added, continuous and sampled",
              tolerance = "chkPIc absTol 1e-6; chkPId absTol 1e-6; report sec 3.1",
              domain = "useTS = true; useBIAS = true",
              evidence = "report sec 3.1; Tests.Controllers.TestTracking_bias")
          }),
        __CMP_Effect(
          id = "pi-controller.saturation-flags",
          provides = {"satHI",
                      "satLOW"},
          domain = "useSAT = true",
          claims = {
            __CMP_Claim(
              id = "pi-controller.saturation-flags/only-with-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = true satHI and satLOW are raised when CS reaches CSmax and CSmin and never together; with AntiWindup = false they stay false",
              tolerance = "satNone (Never); satBoth (Never); satHigh (Witness); satLow (Witness); report sec 3.1",
              evidence = "report sec 3.1; 4 MC/DC variant(s) of Tests.Controllers.MCDC.PI")
          }),
        __CMP_Effect(
          id = "pi-controller.gain-scheduling",
          provides = {"CS"},
          domain = "useGS = true; scheduled Kp_GS = 4, Ti_GS = 2.5 s; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "pi-controller.gain-scheduling/scheduled-gains-used",
              referent = "closed-form",
              statement = "with useGS = true the scheduled gains replace the parameters in both branches: CS equals the ideal law with the scheduled values (continuous within 1e-3, sampled within the 0.05 + 5 % band), and the closed-form start-up values of TestGainScheduling hold",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; chkRef absTol 0.05, relTol 0.05; chkPIc absTol 1e-4; chkPId absTol 1e-4; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.TestGainScheduling; 2 MC/DC variant(s) of Tests.Controllers.MCDC.PI")
          })
      },
      limitations = {"CSmin and CSmax are not applied unless AntiWindup = true (default false)",
                      "the sampled branch (Ts > 0) reads SP and PV by sample-and-hold, without an anti-alias filter",
                      "the sampled branch is verified only as an approximation band around the continuous law at Ts = 0.05 s, not as a device-exact algorithm"}));
end PI;
