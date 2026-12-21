within IndustrialControlSystems.Controllers.AutoTuning;
model ATPIrelayNCdigital
  "PI controller with Auto Tuning algorithm - discrete time version -"
  extends IndustrialControlSystems.Controllers.Interfaces.Controller(final
      useAT=true);
  import Modelica.Constants.*;
  parameter Real Kp = 5 "Proportional gain (initial value)"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real Ti = 1 "Integral time (initial value)"
    annotation(Evaluate = true, Dialog(group = "Parameters"));
  parameter Real slope = 1 "Slope of the signal"
    annotation(Dialog(group = "Auto Tuning Algorithm"));
  parameter Real permOxPeriodPerc = 5
    "allowed % difference between period measurements"
    annotation(Dialog(group = "Auto Tuning Algorithm"));
  parameter Real pm = 45 "Phase Margin required"
    annotation(Dialog(group = "Auto Tuning Algorithm"));
  parameter Integer nOxMin = 3
    "minimum number of oscillations"
    annotation(Dialog(group = "Auto Tuning Algorithm"));
  discrete Real K "Current proportional gain";
  discrete Real TI "Current integral time";
  discrete Integer iMode " 0: PI, 1: AT";
protected
  discrete Boolean UP "Relay state: true = CS going up";
  discrete Real lastToggleUp "Time of last upward relay toggle";
  discrete Real period "Measured oscillation period [s]";
  discrete Real wox "Oscillation frequency [rad/s]";
  discrete Real Pox "Process gain at oscillation freq.";
  discrete Real rPVmax "Recorded max PV in last half-cycle";
  discrete Real rPVmin "Recorded min PV in last half-cycle";
  discrete Real rCSmax "Recorded max CS in last half-cycle";
  discrete Real rCSmin "Recorded min CS in last half-cycle";
  discrete Real e "Control error (SP - PV)";
  discrete Real CSp "Proportional part of control signal";
  discrete Real CSi "Integral part of control signal";
  discrete Integer nOx "Number of oscillations counted";
  discrete Real cs(start=0, fixed=true) "Internal control signal";
algorithm
  // the sampling time must be greater than zero
  assert(Ts>0,"This is a discrete time controller, Ts MUST be >0");

  // Initial set of parameters (before auto tuning)
  when initial() then
       iMode := 0;
       K     := Kp;
       TI    := Ti;
  end when;

  // Events that starts the Auto Tuning phase
  when at_req == true then
       iMode := 1;
  end when;

  // State machine that represent the behaviour of the controller
  // when iMode == 0 it acts as a standard PI controller,
  // when iMode == 1 the tuning phase is activated
  when sample(0,Ts) then

    // error signal
    e  := SP-PV;

    // Normal PI mode
    if iMode==0 then          // PI
        CSp := K*e;
        CSi := pre(CSi) + K*Ts/TI*e;
        cs  := if ts then tr else CSp + CSi + bias;
        if AntiWindup and cs>CSmax then
           cs:=CSmax;
        end if;
        if AntiWindup and cs<CSmin then
           cs:=CSmin;
        end if;
        // bumpless transfer: also in tracking mode, CSi is reset so that CSp + CSi + bias = CS (= TR)
        CSi := cs - CSp - bias;
    end if;
    // AutoTuning PHASE
    if iMode==1 then          // AT
        // 1st step, initialise test
        if pre(iMode)==0 then
           wox          := 0;
           Pox          := 0;
           rPVmax       := PV;
           rPVmin       := PV;
           rCSmax       := cs;
           rCSmin       := cs;
           lastToggleUp := time;
           nOx          := 0;
        end if;

        // Manage relay
        if UP==false and PV<=SP then
           UP    := true;
        end if;
        if UP==true and PV>SP then
           UP    := false;
        end if;
        if UP==true then
           cs := cs + slope*Ts;
        else
           cs := cs - slope*Ts;
        end if;

        // record relay id max and min for PV and CS
        if PV>rPVmax then
           rPVmax := PV;
        end if;
        if PV<rPVmin then
           rPVmin := PV;
        end if;
        if cs>rCSmax then
           rCSmax := cs;
        end if;
        if cs<rCSmin then
           rCSmin := cs;
        end if;

        // toggled up, compute ox data and tune if perm
        if UP==true and pre(UP)==false then
           // count and measure the period and number of oscillations
           period       := time-lastToggleUp;
           lastToggleUp := time;

           // if the number of induced oscillations is higher than the minimum
           // required number, then compute the controller parameters
           if period>0 and nOx>=nOxMin
              and abs(period-pre(period)) < permOxPeriodPerc/100*period then
              iMode  := 0;
              wox    := 2*Modelica.Constants.pi/period;
              Pox    := Modelica.Constants.pi^2*(rPVmax-rPVmin)/8/(rCSmax-rCSmin);
              TI     := tan(pm/180*Modelica.Constants.pi)/wox;
              K      := tan(pm/180*Modelica.Constants.pi)/(Pox*sqrt(1+(tan(pm/180*Modelica.Constants.pi))^2));
              // bumpless return to PI: at the next sample CSp + CSi + bias = CS
              // if the error does not change (new K and TI)
              CSi    := cs - bias - K*e - K*Ts/TI*e;
           end if;
           rPVmax       := PV;
           rPVmin       := PV;
           rCSmax       := cs;
           rCSmin       := cs;
           nOx          := nOx+1;
        end if;
   end if;

   // Output assignment (the internal cs is assigned first, then copied to the output)
   CS := cs;
end when;

  annotation (Icon(graphics={
        Text(
          extent={{-42,50},{42,28}},
          lineColor={0,0,0},
          textString="AUTO"),
        Text(
          extent={{-42,12},{44,-24}},
          lineColor={0,0,0},
          textString="PI"),
        Text(
          extent={{-76,-40},{80,-66}},
          lineColor={0,0,0},
          textString="digital")}),       Diagram(graphics),
      Documentation(revisions="<html>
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
</dl></html>", info="<HTML>
  <h4>Description</h4>
  <p>
  Proportional + Integral controller with AutoTuning, Automatic, Tracking mode and bias signal.<br/>
  The control law is defined as
  <pre>
              1+sTi 
  CS(s) = Kp ------- (SP(s) - PV(S))
               sTi
  </pre>
  <br/><br/>
  <b>Scheme</b><br/><br/>
  <img src=\"modelica://IndustrialControlSystems/Resources/Images/Controllers/PropInt.png\">
  <br/><br/>
  <TABLE BORDER=1 CELLSPACING=0 CELLPADDING=2 >
  <TR bgcolor=#e0e0e0><TH >Name</TH><TH>Description</TH><TH>Conditional?</TH></TR>
  <tr>  <td>SP</td><td>Set Point</td><td>NO</td></tr>
  <tr>  <td>PV</td><td>Process Variable</td><td>NO</td></tr>
  <tr>  <td>CS</td><td>Control Signal</td><td>NO</td></tr>
  <tr>  <td>TR</td><td>Track Reference signal</td><td>YES (useTS)</td></tr>
  <tr>  <td>TS</td><td>Track Switch signal</td><td>YES (useTS)</td></tr>
  <tr>  <td>Bias</td><td>Biasing signal</td><td>YES (useBIAS)</td></tr>
  <tr>  <td>ATreq</td><td>AutoTuning request</td><td>YES (useAT)</td></tr>
  </table><br/><br/>
  The controller can have various operating conditions:
  <ul>
  <li>Automatic,</li>
  <li>Auto Tuning,</li>
  <li>and Tracking</li>
  </ul><br/>
  
  In the Automatic mode, the control output is computed with the proportional+integral control law, while in the tracking mode<br>
  it is defined by the input TR.<br/><br/>
  </p>
  <h4>Auto Tuning</h4>
  <p>
  This section presents the fully digital Modelica realisation of the considered autotuning methodology.

  The block inputs are the set point (SP) and the process variable (PV), plus a boolean one, a pulse on which
  initiates the autotuning procedure; the output is clearly the control signal (CS).
  The initial values for K and Ti, as well as the required phase margin pm, are provided as parameters.
  
  The autotuning procedure is composed of the following steps:
  <ul>
  <li>start with the controller in PI mode;</li>
  <li>when the AT pulse is received,</li>
        <ul>
        <li>initialise the relay plus integrator control,</li>
        <li>connect it to the process,</li>
        <li>and wait for a permanent oscillation;</li>
        </ul>
        in the quite simple procedure presented here, an oscillation is considered permanent when the 
        difference between its period and that of the previous one is less than a percent defined as parameter,
        while - for the sake of safety in the face of possible outliers - a certain number of oscillations, 
        defined as a parameter too, is counted unconditionally before proceeding;</li>
  <li>when a permanent oscillation is detected, compute its frequency (wox), and by means of the following equation
  determine the corresponding process frequency response magnitude (the phase is -90 degrees);
  <br><pre>
  Pox    := pi^2*(rPVmax-rPVmin)/8/(rCSmax-rCSmin)
  </pre>
  </li>
  <li>apply equations
  <br><pre>
  TI     := tan(pm/180*pi)/wox
  K      := tan(pm/180*pi)/(Pox*sqrt(1+(tan(pm/180*pi))^2))
  </pre>
  to tune the regulator, and finally switch back to PI mode.</li>
  </ul>
  The relay starts from the last control signal. On the return to PI mode the integral part is set to
  <code>CSi := CS - bias - K*e - K*Ts/TI*e</code>, with the new <code>K</code> and <code>TI</code>, so that the next PI output
  <code>K*e + CSi + K*Ts/TI*e + bias</code> equals the last relay output if the error does not change (bumpless). Up to
  version 2.0.0 the bias and the proportional part were not subtracted, so the control signal jumped by about
  <code>K*e + bias</code> at the end of the tuning.<br><br>
  It is worth noticing that any industrial realisation would be more articulated than those illustrated in the following.
  For example, some logic would need introducing to abort the procedure in the case of unexpected and/or possibly harmful 
  system behaviours, a confirmation should be requested to the operator in order to accept or decline the proposed
  parameters prior to updating the PI, and so forth. Such features are however omitted here since they are lengthy to
  discuss in the necessary detail, and substantially inessential for the purpose of this work.
  <br>
  <h4>References</h4>
  For more information please refers to the following
  <a href=\"modelica://IndustrialControlSystems/Resources/References/EffHybPITuning.pdf\">paper</a>:<br><br>
  <b>Efficient hybrid simulation of autotuning PI controllers</b><br>
  Alberto Leva (Politecnico di Milano), Marco Bonvini<br>
  8th Modelica Conference, Dresden, Germany<br>
  march 20-22, 2011<br>
  </p>
    </HTML>"),
    __CMP_Evidence(
      schema = "0.1",
      updated = "2026-12-21T20:32:00Z",
      semanticHash = "e430b17301e74af4115dc9c5b6f7875b7287c2b254c980b2f1af7518cde2d7ed",
      effects = {
        __CMP_Effect(
          id = "at-digital.relay-tuning",
          provides = {"CS",
                      "K",
                      "TI"},
          domain = "plant 1/(s+1)^3; Ts = 0.1 s; pm = 45 deg; relay slope 0.02; ATreq at 60 s; one operating point",
          claims = {
            __CMP_Claim(
              id = "at-digital.relay-tuning/within-20pct-of-exact-crossover-design",
              referent = "closed-form",
              statement = "the relay-plus-integrator test ends and the tuned K and TI are within 20 % of the values the tuning formulas give at the exact -90 deg point of the plant (w = tan 30 deg, |P| = 0.65): the band covers the describing-function estimate of that point",
              tolerance = "tuned (Witness); chkK relTol 0.2; chkTI relTol 0.2; report sec 3.3",
              evidence = "report sec 3.3; Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital.Base; 5 MC/DC variant(s) of Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital"),
            __CMP_Claim(
              id = "at-digital.relay-tuning/bumpless-return-to-pi",
              referent = "closed-form",
              statement = "with a set point of 0.5 and a constant bias of 0.3 the tuning ends and CS never jumps by 0.05 or more between two controller samples, also at the start and at the end of the test",
              tolerance = "passed of ATPIrelayNCdigitalBumpless; report sec 3.3",
              domain = "plant 1/(s+1)^3; bias 0.3; set point 0.5; one tuning",
              evidence = "report sec 3.3; Tests.BugFixes.ATPIrelayNCdigitalBumpless")
          }),
        __CMP_Effect(
          id = "at-digital.pi-mode",
          provides = {"CS"},
          domain = "PI mode after the tuning; CSmin = 0, CSmax = 1; Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "at-digital.pi-mode/tracking-cs-equals-tr",
              referent = "closed-form",
              statement = "in PI mode with TS true CS equals TR (limited with AntiWindup)",
              tolerance = "chkTrack absTol 0.01; report sec 3.3",
              domain = "useTS = true",
              evidence = "report sec 3.3; 3 MC/DC variant(s) of Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital"),
            __CMP_Claim(
              id = "at-digital.pi-mode/bias-added",
              referent = "closed-form",
              statement = "a bias step of 0.2 appears in CS",
              tolerance = "biasStep (Witness); report sec 3.3",
              domain = "useBIAS = true",
              evidence = "report sec 3.3; 2 MC/DC variant(s) of Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital"),
            __CMP_Claim(
              id = "at-digital.pi-mode/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true CS stays within [CSmin, CSmax] in PI mode under a load that needs CS = 1.6, and leaves CSmax soon after the load returns",
              tolerance = "limits (Never); recovers (Witness); report sec 3.3",
              domain = "AntiWindup = true",
              evidence = "report sec 3.3; 2 MC/DC variant(s) of Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital"),
            __CMP_Claim(
              id = "at-digital.pi-mode/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the same load drives CS above CSmax",
              tolerance = "exceedsMax (Witness); report sec 3.3",
              domain = "AntiWindup = false",
              evidence = "report sec 3.3; Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital.Base; 3 MC/DC variant(s) of Tests.Controllers.MCDC.AutoTuning.ATPIrelayNCdigital")
          })
      },
      limitations = {"Ts must be > 0 (asserted) and ATreq must be driven: the test starts on its rising edge",
                      "during the relay test CS ramps at +-slope without limits",
                      "no abort: if PV never crosses SP or the period never settles the tuner stays in relay mode",
                      "ignores CS_start; Kp and Ti are only the initial tuning",
                      "verified on one plant, 1/(s+1)^3, at pm = 45 deg; the 20 % band is the method's describing-function approximation, not a device-exact tuning"}));
end ATPIrelayNCdigital;
