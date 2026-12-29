within IndustrialControlSystems.Controllers;
model PID
  "Proportional + Integral + Derivative two degree of freedom controller"
  extends Interfaces.Controller;
  parameter Real Kp = 5 "Proportional gain"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real Ti = 1 "Integral time"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real Tt = max(1e3*eps,sqrt(Ti*Td))
    "Reset time for the integrator (it should be larger than Td and smaller than Ti)"
    annotation(Evaluate = true);
  parameter Real Td = 1 "Derivative time"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real N(min=Modelica.Constants.small) = 10 "Derivative filter ratio"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real b = 1
    "Set point weighting for the proportional action"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real c = 1
    "Set point weighting for the derivative action"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  Real Paction "proportional action";
  Real Iaction "integral action";
  Real Daction "derivative action";
  Real Fder "filtered weigthed error";
  Real satin "saturation input";
  Real satDiff "difference between saturation input and output signals";
  Real cs "Control Signal before the biasing";
  Real Itrack "integral state target in tracking mode (bumpless transfer)";
  Real SP_s "Set point at the last sampling instant (sampled branch; = SP in continuous time)";
  Real PV_s "Process variable at the last sampling instant (sampled branch; = PV in continuous time)";
initial equation

  // The output starts at CS_start (saturated if AntiWindup):
  // - the derivative filter starts in steady state, Fder = Kp*N*(c*SP - PV), so the
  //   derivative action is zero at t=0 and there is no kick for a constant error;
  // - the integral state is Iaction = CS_start - bias - Kp*(b*SP - PV).
  // Paction is written out because in the sampled branch it is only defined at the samples.
  // In the sampled branch the states are set one sample before t=0, as in PD and I.
  if Ts > 0 then
    pre(SP_s) = SP;
    pre(PV_s) = PV;
    // Discrete time initialisation
    pre(Iaction) = (if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start) - bias - Kp*(b*SP - PV);
    pre(Fder)    = if Td > 0 then Kp*N*(c*SP - PV) else 0;
  else
    // Continuous time initialisation
    Iaction = (if AntiWindup then max(CSmin,min(CSmax,CS_start)) else CS_start) - bias - Kp*(b*SP - PV);
    Fder    = if Td > 0 then Kp*N*(c*SP - PV) else 0;
  end if;

equation
  assert(Ti>0, "Integral time must be positive");
  assert(Tt>0, "Reset time must be positive");
  assert(Td>=0,"derivative time must be >= 0");
  assert(N > Modelica.Constants.small, "Controllers.PID: the derivative filter ratio N = " + String(N)
    + " must be greater than 0");

  if Ts > 0 then
    // Discrete time controller
    when sample(0,Ts) then
      SP_s = SP;
      PV_s = PV;
      // proportional action
      Paction = Kp*(b*SP - PV);
      // integral action
      if not ts then
        Iaction =
          IndustrialControlSystems.LinearSystems.Discrete.Functions.fIntegrator(
          alfa,
          Kp/Ti*(SP - PV) + 1/Tt*satDiff,
          Kp/Ti*(pre(SP_s) - pre(PV_s)) + 1/Tt*pre(satDiff),
          pre(Iaction),
          Ts,
          1);
      else
        Iaction =
          IndustrialControlSystems.LinearSystems.Discrete.Functions.f1Pole(
          alfa,
          Itrack,
          pre(Itrack),
          pre(Iaction),
          Ts,
          1,
          eps);
      end if;
      // derivative action
      Daction = Kp*N*(c*SP - PV) - Fder;
      Fder = if Td > 0 then
        IndustrialControlSystems.LinearSystems.Discrete.Functions.f1Pole(
        alfa,
        c*SP - PV,
        c*pre(SP_s) - pre(PV_s),
        pre(Fder),
        Ts,
        Kp*N,
        Td/N) else 0;

      // bumpless transfer: in tracking mode the integral state follows TR - bias - P - D,
      // so that the automatic output equals TR when tracking ends
      Itrack = (if AntiWindup then max(CSmin,min(CSmax,tr)) else tr) - pre(bias) - Paction - (if Td>0 then Daction else 0);

      // sum of the three actions
      satin = Iaction + Paction + (if Td>0 then Daction else 0);

      // Anti-windup
      cs = if AntiWindup then max(CSmin,min(CSmax,(if ts then tr else satin))) else (if ts then tr else satin);

      // Signal for preventing antiwindup (integrator reset signal)
      satDiff = cs - satin;

      // biasing the output
      // no bias in tracking mode, so that CS = TR
      CS = if AntiWindup then max(CSmin,min(CSmax,cs + (if ts then 0 else pre(bias)))) else cs + (if ts then 0 else pre(bias));

    end when;
  else
    // Continuous time controller
    SP_s = SP;
    PV_s = PV;

    // proportional action
    Paction = Kp*(b*SP - PV);

    // integral action
    if not ts then
      der(Iaction) = Kp/Ti*(SP - PV) + 1/Tt*satDiff;
    else
      Iaction + eps*der(Iaction) = Itrack;
    end if;

    // derivative action
    Daction = Kp*N*(c*SP - PV) - Fder;
    Fder    = if Td >0 then (-Td/N*der(Fder) + Kp*N*(c*SP - PV)) else 0;

    // bumpless transfer: in tracking mode the integral state follows TR - bias - P - D,
    // so that the automatic output equals TR when tracking ends
    Itrack = (if AntiWindup then max(CSmin,min(CSmax,tr)) else tr) - bias - Paction - (if Td>0 then Daction else 0);

    // sum of the three actions
    satin = Iaction + Paction + (if Td>0 then Daction else 0);

    // Anti-windup
    cs = if AntiWindup then max(CSmin,min(CSmax,(if ts then tr else satin))) else (if ts then tr else satin);

    // Signal for preventing antiwindup (integrator reset signal)
    satDiff = cs - satin;

    // biasing the output
    // no bias in tracking mode, so that CS = TR
    CS = if AntiWindup then max(CSmin,min(CSmax,cs + (if ts then 0 else bias))) else cs + (if ts then 0 else bias);

  end if;
  annotation (Diagram(graphics), Icon(graphics={
                             Text(
          extent={{-40,26},{50,-50}},
          lineColor={0,0,255},
          textString="PID")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Proportional + Integral + Derivative with two degree of freedom controller with Automatic, Tracking mode and bias signal.<br/>
  The control law is defined as
  <pre>
            [                      1                        sTd                      ]
  CS(s) = Kp[ (bSP(s) - PV(s)) + ----- (SP(s) - PV(S)) + -----------(cSP(s) - PV(s)) ]
            [                     sTi                     1 + sTd/N                  ]
  </pre>
  The output starts at <code>CS_start</code> (saturated to [CSmin, CSmax] if AntiWindup = true). The derivative
  filter starts in steady state, so the derivative action is zero at t = 0 and a constant initial error gives no
  derivative kick; the integral state is initialised to <code>CS_start - Bias - Kp*(b*SP - PV)</code>.
  In the sampled version (Ts &gt; 0) the states are set one sample before t = 0, so at t = 0 the output has
  already moved by one integration step.
  <br/><br/>
  <b>Scheme</b><br/><br/>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Controllers/PID.png\">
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
  
  In the Automatic mode, the control output is computed with the PID control law, while in the tracking mode<br>
  it is defined by the input TR: CS = TR (saturated if AntiWindup = true), the bias is not added.<br/><br/>
  To note that in the tracking mode the output of the integral block is forced to follow
  <pre>
              1
  I(s) = ---------- ( TR(s) - Bias(s) - P(s) - D(s) )
           1+s*eps
  </pre> 
  where eps is a small time constant, TR is saturated if AntiWindup = true, and P and D are the proportional and
  derivative actions. Thanks to such a scheme, the integrator does not diverge while the tracking mode
  is enabled, and the transfer back to the automatic mode is bumpless: the automatic control law gives CS = TR
  when the tracking mode ends (after it has lasted a few eps).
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
      semanticHash = "5421263f18c6f3c972b54c591ac60e2c04a6d03dd082d62060e0885dd1fa3354",
      effects = {
        __CMP_Effect(
          id = "pid-controller.initialisation",
          provides = {"CS"},
          domain = "CS_start inside [CSmin, CSmax] when AntiWindup = true; Ts = 0 or Ts > 0",
          claims = {
            __CMP_Claim(
              id = "pid-controller.initialisation/cs-start",
              referent = "closed-form",
              statement = "before the first set-point step CS equals CS_start (0 in the MC/DC tests), continuous and sampled, with and without the options",
              tolerance = "chkStart absTol 1e-3; report sec 3.1",
              domain = "CS_start = 0; Kp = 2, Ti = 5 s, Td = 1 s (and Td = 0), N = 5, b = c = 1",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PID.Base; 19 MC/DC variant(s) of Tests.Controllers.MCDC.PID")
          }),
        __CMP_Effect(
          id = "pid-controller.continuous-law",
          provides = {"CS"},
          domain = "Ts = 0; AntiWindup = false; useTS = false; linear in SP - PV and in the gains; Kp = 2, Ti = 5 s, Td = 1 s (and Td = 0), N = 5, b = c = 1",
          claims = {
            __CMP_Claim(
              id = "pid-controller.continuous-law/ideal-transfer-function",
              referent = "closed-form",
              statement = "with Ts = 0, no limits and no tracking CS equals Kp*(b*SP - PV + (SP - PV)/(s*Ti) + s*Td/(1 + s*Td/N)*(c*SP - PV)) + bias, realised in the test by a MSL 4.1.0 Modelica.Blocks.Continuous.TransferFunction, at 1 s check instants over the sequence open loop, PV = 0, set point 0 -> 1 -> -1.5 -> 0 (steps at 1.02, 15.02, 30.02 s)",
              tolerance = "chkRef absTol 1e-3, relTol 1e-3; report sec 3.1",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PID.Base; 3 MC/DC variant(s) of Tests.Controllers.MCDC.PID")
          }),
        __CMP_Effect(
          id = "pid-controller.sampled-law",
          provides = {"CS"},
          domain = "Ts = 0.05 s with method BE (default), FE and TU; AntiWindup = false; useTS = false; Kp = 2, Ti = 5 s, Td = 1 s (and Td = 0), N = 5, b = c = 1",
          claims = {
            __CMP_Claim(
              id = "pid-controller.sampled-law/within-band-of-continuous-ideal",
              referent = "closed-form",
              statement = "with Ts = 0.05 s (Backward Euler, Forward Euler, Tustin) CS stays within 0.05 + 5 % of the continuous ideal law outside the 2 s after each set-point step: an approximation band, not exactness at the samples",
              tolerance = "chkRef absTol 0.05, relTol 0.05; report sec 3.1",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.PID")
          }),
        __CMP_Effect(
          id = "pid-controller.output-limits",
          provides = {"CS"},
          domain = "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, AntiWindup = false does not; Tt = sqrt(Ti*Td) set explicitly in the test",
          claims = {
            __CMP_Claim(
              id = "pid-controller.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true CS stays within [CSmin, CSmax] and leaves CSmax within 3 s of the set-point reversal (no wind-up), continuous and sampled",
              tolerance = "limits (Never); recovers (Witness); report sec 3.1",
              domain = "AntiWindup = true; CSmin = 0, CSmax = 1; Ts = 0 and Ts = 0.05 s; Tt = sqrt(Ti*Td)",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.PID"),
            __CMP_Claim(
              id = "pid-controller.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied: CS goes above CSmax and below CSmin",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); report sec 3.1",
              domain = "AntiWindup = false",
              evidence = "report sec 3.1; Tests.Controllers.MCDC.PID.Base; 13 MC/DC variant(s) of Tests.Controllers.MCDC.PID")
          }),
        __CMP_Effect(
          id = "pid-controller.tracking",
          provides = {"CS"},
          domain = "useTS = true; TS true; Ts = 0 or Ts = 0.05 s",
          claims = {
            __CMP_Claim(
              id = "pid-controller.tracking/cs-equals-tr",
              referent = "closed-form",
              statement = "while TS is true CS equals TR (limited to [CSmin, CSmax] with AntiWindup), from 1 s after TS rises, with TR inside and above the limits, also with a bias",
              tolerance = "chkTrack absTol 0.01; report sec 3.1",
              evidence = "report sec 3.1; 6 MC/DC variant(s) of Tests.Controllers.MCDC.PID"),
            __CMP_Claim(
              id = "pid-controller.tracking/bias-not-added",
              referent = "closed-form",
              statement = "in tracking mode CS equals TR = 0.3 and the bias input is not added, continuous and sampled",
              tolerance = "chkPIDc absTol 1e-6; chkPIDd absTol 1e-6; report sec 3.1",
              domain = "useTS = true; useBIAS = true",
              evidence = "report sec 3.1; Tests.Controllers.TestTracking_bias")
          }),
        __CMP_Effect(
          id = "pid-controller.saturation-flags",
          provides = {"satHI",
                      "satLOW"},
          domain = "useSAT = true",
          claims = {
            __CMP_Claim(
              id = "pid-controller.saturation-flags/only-with-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = true satHI and satLOW are raised when CS reaches CSmax and CSmin and never together; with AntiWindup = false they stay false",
              tolerance = "satNone (Never); satBoth (Never); satHigh (Witness); satLow (Witness); report sec 3.1",
              evidence = "report sec 3.1; 4 MC/DC variant(s) of Tests.Controllers.MCDC.PID")
          })
      },
      limitations = {"CSmin and CSmax are not applied unless AntiWindup = true (default false)",
                      "the sampled branch (Ts > 0) reads SP and PV by sample-and-hold, without an anti-alias filter",
                      "the sampled branch is verified only as an approximation band around the continuous law at Ts = 0.05 s, not as a device-exact algorithm",
                      "useGS has no effect: this class has no gain-scheduling inputs",
                      "default back-calculation time Tt = max(1e3*eps, sqrt(Ti*Td)) is at least 100 s with eps = 0.1, so the default PID still winds up: set Tt explicitly (only Tt = sqrt(Ti*Td) is verified)",
                      "c = 1 (default) puts the derivative on the error: a set-point step gives a kick of Kp*N*c*dSP; use c = 0 for derivative on measurement"}));
end PID;
