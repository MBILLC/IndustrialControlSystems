within IndustrialControlSystems.Controllers.Digital;
model PID_2dof_TDO_FullyEventBased
  "Digital 2-dof PID controller with event based Time Division Output (TDO)"
  extends Interfaces.Controller;
  parameter Real Kp = 1 "Gain"
    annotation(Dialog(group = "Parameters"));
  parameter Real Ti(min=Modelica.Constants.small) = 10 "Integral time"
    annotation(Dialog(group = "Parameters"));
  parameter Real Td = 0 "Derivative time"
    annotation(Dialog(group = "Parameters"));
  parameter Real N(min=Modelica.Constants.small) = 5 "Derivative filter ratio"
    annotation(Dialog(group = "Parameters"));
  parameter Real b = 1 "SP weight in P action"
    annotation(Dialog(group = "Parameters"));
  parameter Real c = 0 "SP weight in D action"
    annotation(Dialog(group = "Parameters"));
  parameter Real TDsteps = 100 "Time Division Output resolution"
    annotation(Dialog(group = "Parameters"));
  Real counter "Sub-sampling counter for TDO";
  Real cs "Internal control signal";
protected
  discrete Real bs(start=0, fixed=true) "Bias sampled at the last sampling instant";
  Real sp "Sampled set point";
  Real dsp "Set point increment";
  Real pv "Sampled process variable";
  Real dpv "Process variable increment";
  Real dp "Proportional action increment";
  Real di "Integral action increment";
  Real d "Filtered derivative term";
  Real dd "Derivative action increment";
  Real dcs "Control signal increment";

  Real spo "Previous set point sample";
  Real pvo "Previous process variable sample";
  Real dold "Derivative term at previous step";
  Real cso "Previous control signal";
  Real nextEventTime "Time of next TDO switching event";

equation
  // the output switches between CSmin and CSmax, also without AntiWindup
  assert(CSmin <= CSmax, "PID_2dof_TDO_FullyEventBased: CSmin = " + String(CSmin) + " must not be greater than CSmax = "
    + String(CSmax) + ": the output switches between the two");
  assert(Ti > Modelica.Constants.small, "PID_2dof_TDO_FullyEventBased: the integral time Ti = " + String(Ti)
    + " s must be greater than 0");
  assert(Td >= 0, "PID_2dof_TDO_FullyEventBased: the derivative time Td = " + String(Td) + " s must not be negative");
  assert(N > Modelica.Constants.small, "PID_2dof_TDO_FullyEventBased: the derivative filter ratio N = " + String(N)
    + " must be greater than 0");

algorithm
  when sample(0,Ts) then

      // read the inputs
      counter :=0;
      sp  := SP;
      bs  := bias;
      pv  := PV;
      dsp := sp - spo;
      dpv := pv - pvo;

      if (not ts) and (not man) then
        // automatic mode
        dp  := Kp*(b*dsp-dpv);
        di  := Kp*Ts/Ti*(sp-pv);
        d   := (Td*pre(d)+Kp*N*Td*(c*dsp-dpv))/(if Td>0 then Td+N*Ts else 1);
        dd  := d - dold;
        dcs := dp + di + dd + bs - pre(bs);
        cs  := pre(cs) + dcs;
      elseif man then
        // manual mode
        // (Manual has an higher priority with respect to tracking)
        cs  := pre(cs) + csInc;
      else
        // tracking mode
        cs := tr;
      end if;

      // Forbid increment
      if F_inc and (not man) and cs > pre(cs) then
        cs := pre(cs);
      end if;
      // Forbid decrement
      if F_dec and (not man) and cs < pre(cs) then
        cs := pre(cs);
      end if;

      // saturation
      if cs > CSmax and AntiWindup then
      cs     := CSmax;
      satHI  := true;
      satLOW := false;
    else
      satHI := false;
    end if;
    if cs < CSmin and AntiWindup then
      cs     := CSmin;
      satLOW := true;
      satHI  := false;
    else
      satLOW := false;
    end if;

      // store the old values
      spo     := sp;
      pvo     := pv;
      cso     := cs;
      dold    := d;

      // define the output and compute the
      // time division output
      if cs<=CSmin then
        CS := CSmin;
        nextEventTime := time+Ts;
      elseif cs>=CSmax then
        CS := CSmax;
        nextEventTime := time+Ts;
      else
        CS := CSmax;
        nextEventTime := time+(cs-CSmin)/(CSmax-CSmin)*Ts;
      end if;

    end when;

    // when the time is elapsed reset the output
    when time>=nextEventTime then
      if cs>CSmin and cs<CSmax then
        CS:=CSmin;
      end if;
    end when;

       annotation (Diagram(graphics),         Icon(graphics={Text(
          extent={{-68,54},{70,6}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="PID"),                                 Text(
          extent={{-66,-6},{72,-44}},
          lineColor={0,0,0},
          fillColor={213,255,170},
          fillPattern=FillPattern.Solid,
          textString="TDO-e")}),Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Proportional + Integral + Derivative with two degree of freedom controller with Automatic, Tracking, Manual
  mode and bias signal. The controller is implemented in its incremental form algorithm.<br/>
  The control law is defined as
  <pre>
            [                      1                        sTd                      ]
  CS(s) = Kp[ (bSP(s) - PV(s)) + ----- (SP(s) - PV(S)) + -----------(cSP(s) - PV(s)) ]
            [                     sTi                     1 + sTd/N                  ]
  </pre>
  <br/><br/>
  
  <TABLE BORDER=1 CELLSPACING=0 CELLPADDING=2 >
  <TR bgcolor=#e0e0e0><TH >Name</TH><TH>Description</TH><TH>Conditional?</TH></TR>
  <tr>  <td>SP</td><td>Set Point</td><td>NO</td></tr>
  <tr>  <td>PV</td><td>Process Variable</td><td>NO</td></tr>
  <tr>  <td>CS</td><td>Control Signal</td><td>NO</td></tr>
  <tr>  <td>satHI</td><td>CS at HIGH saturation</td><td>NO</td></tr>
  <tr>  <td>satLOW</td><td>CS at LOW saturation</td><td>NO</td></tr>
  <tr>  <td>TR</td><td>Track Reference signal</td><td>YES (useTS)</td></tr>
  <tr>  <td>TS</td><td>Track Switch signal</td><td>YES (useTS)</td></tr>
  <tr>  <td>Bias</td><td>Biasing signal</td><td>YES (useBIAS)</td></tr>
  <tr>  <td>MAN</td><td>Manual Switch signal</td><td>YES (useMAN)</td></tr>
  <tr>  <td>CSinc</td><td>Control Signal increment</td><td>YES (useMAN)</td></tr>
  <tr>  <td>Finc</td><td>Forbid increment</td><td>YES (useForbid)</td></tr>
  <tr>  <td>Fdec</td><td>Forbid decrement</td><td>YES (useForbid)</td></tr>
  </table>
  <br/><br/>
  And some of them can be conditionally selected, by specifying a boolean flag.
  <br/>
  
  <h4>Time Division Output (TDO)</h4>
  The Control Signal <FONT FACE=Courier>CS</FONT> computed by the PID controller can have two values: <FONT FACE=Courier>CSmin</FONT> and <FONT FACE=Courier>CSmax</FONT>.<br>
  The result is a rectangular wave, which duty cycle is proportional to the control action computed by the controller.<br>
  The sampling time <FONT FACE=Courier>Ts</FONT> is <b>NOT</b> divided in sub intervals. The sampling time is divided in two parts, depensing on the value of the control action.<br>
  In the first part the Control Signal is at the <FONT FACE=Courier>CSmax</FONT> value, while <FONT FACE=Courier>CSmin</FONT> in the remaining one.<br>
  With such an approach very high frequency sampling is avoided.
  
  <h4>AntiWindUp mode</h4>
  If the boolean flag <FONT FACE=Courier>AntiWindup</FONT> is true the output of the block ( <FONT FACE=Courier>CS</FONT> ) saturates
  at the values specified by <FONT FACE=Courier>CSmin</FONT> and <FONT FACE=Courier>CSmax</FONT>.
  
  <h4>Tracking mode</h4>
  If the boolean flag <FONT FACE=Courier>useTS</FONT> is true, the inputs <FONT FACE=Courier>TS</FONT> and <FONT FACE=Courier>TR</FONT> are enabled.<br>
  When enabled, if the <FONT FACE=Courier>TS</FONT> signal is true the output <FONT FACE=Courier>CS</FONT> is forced to follow the track reference signal <FONT FACE=Courier>TR</FONT>.
  </p>
  
  <h4>Manual mode</h4>
  If the boolean flag <FONT FACE=Courier>useMAN</FONT> is true, the inputs <FONT FACE=Courier>MAN</FONT> and <FONT FACE=Courier>CSinc</FONT> are enabled.<br>
  When enabled, if the <FONT FACE=Courier>MAN</FONT> signal is true the output <FONT FACE=Courier>CS</FONT> can be manually controlled via the signal 
  <FONT FACE=Courier>CSinc</FONT>: at each sampling instant it is added to the control signal (a negative value decrements it).
  Manual mode has priority over tracking mode; in manual mode the forbid inputs are ignored.
  
  <h4>Forbid mode</h4>
  If the boolean flag <FONT FACE=Courier>useForbid</FONT> is true, the inputs <FONT FACE=Courier>Finc</FONT> and <FONT FACE=Courier>Fdec</FONT> are enabled.<br>
  When enabled, if the <FONT FACE=Courier>Finc</FONT> signal is true the output <FONT FACE=Courier>CS</FONT> cannot grow up, while if 
  <FONT FACE=Courier>Fdec</FONT> is true it cannot decrease.
  </p>
  </p>
  </p>
  <h4>Discretisation</h4>
  The controller is implemented directly through an algorithm, that represents the discretised version of the continuous time controller.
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
      semanticHash = "0a4254dfd27b73c7caff6a3118ea370b46a8308e8b382c406320300e73b7f3fb",
      effects = {
        __CMP_Effect(
          id = "pid-2dof-tdo-feb.incremental-law",
          provides = {"CS",
                      "satHI",
                      "satLOW"},
          domain = "Ts = 0.1 s (sampled only); Kp = 2, Ti = 5 s, Td = 1 s (and Td = 0), N = 5; open loop, PV = 0, set point 0 -> 1 -> -1.5 -> 0 (steps at 1.02, 15.02, 30.02 s)",
          claims = {
            __CMP_Claim(
              id = "pid-2dof-tdo-feb.incremental-law/within-band-of-continuous-ideal",
              referent = "closed-form",
              statement = "in automatic mode without limits the control signal (before the time-division output) stays within 0.05 + 5 % of the continuous ideal law Kp*(b*SP - PV + (SP - PV)/(s*Ti) + s*Td/(1 + s*Td/N)*(c*SP - PV)) + bias (realised by an MSL 4.1.0 TransferFunction) outside the 2 s after each set-point step, with and without the derivative path and with a bias",
              tolerance = "chkRef absTol 0.05, relTol 0.05; report sec 3.2",
              evidence = "report sec 3.2; Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased.Base; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased"),
            __CMP_Claim(
              id = "pid-2dof-tdo-feb.incremental-law/starts-at-zero",
              referent = "closed-form",
              statement = "before the first set-point step the control signal (before the time-division output) is 0 whatever CS_start: the velocity form starts from cs = 0",
              tolerance = "chkStart absTol 1e-3; report sec 3.2",
              evidence = "report sec 3.2; Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased.Base; 10 MC/DC variant(s) of Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased")
          }),
        __CMP_Effect(
          id = "pid-2dof-tdo-feb.tracking",
          provides = {"CS",
                      "satHI",
                      "satLOW"},
          domain = "useTS = true; TS true; Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "pid-2dof-tdo-feb.tracking/cs-equals-tr",
              referent = "closed-form",
              statement = "while TS is true and manual is off the control signal (before the time-division output) equals TR (limited with AntiWindup) from the second sample, also with a bias",
              tolerance = "chkTrack absTol 1e-6; report sec 3.2",
              evidence = "report sec 3.2; 4 MC/DC variant(s) of Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased")
          }),
        __CMP_Effect(
          id = "pid-2dof-tdo-feb.manual",
          provides = {"CS",
                      "satHI",
                      "satLOW"},
          domain = "useMAN = true; MAN true; CSinc = 0.01; Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "pid-2dof-tdo-feb.manual/increments-by-csinc",
              referent = "closed-form",
              statement = "while MAN is true the control signal (before the time-division output) rises by CSinc per sample, with priority over tracking and over the forbid inputs",
              tolerance = "chkMan absTol 0.02; report sec 3.2",
              evidence = "report sec 3.2; 3 MC/DC variant(s) of Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased")
          }),
        __CMP_Effect(
          id = "pid-2dof-tdo-feb.forbid",
          provides = {"CS",
                      "satHI",
                      "satLOW"},
          domain = "useForbid = true; manual off; Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "pid-2dof-tdo-feb.forbid/blocks-only-the-forbidden-direction",
              referent = "closed-form",
              statement = "Finc holds the control signal (before the time-division output) while it would rise and Fdec while it would fall; the opposite direction passes",
              tolerance = "chkFrozen absTol 1e-6; incPasses (Witness); decPasses (Witness); report sec 3.2",
              evidence = "report sec 3.2; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased")
          }),
        __CMP_Effect(
          id = "pid-2dof-tdo-feb.output-limits",
          provides = {"CS",
                      "satHI",
                      "satLOW"},
          domain = "CSmin = 0 < CSmax = 1; AntiWindup = true clamps, false does not; Ts = 0.1 s",
          claims = {
            __CMP_Claim(
              id = "pid-2dof-tdo-feb.output-limits/clamped-and-recovers",
              referent = "closed-form",
              statement = "with AntiWindup = true the control signal (before the time-division output) stays within [CSmin, CSmax], leaves CSmax within 3 s of the set-point reversal, and satHI is raised",
              tolerance = "limits (Never); recovers (Witness); satHigh (Witness); report sec 3.2",
              domain = "AntiWindup = true",
              evidence = "report sec 3.2; 2 MC/DC variant(s) of Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased"),
            __CMP_Claim(
              id = "pid-2dof-tdo-feb.output-limits/not-applied-without-antiwindup",
              referent = "closed-form",
              statement = "with AntiWindup = false the limits are not applied (the control signal (before the time-division output) goes above CSmax and below CSmin) and satHI and satLOW stay false",
              tolerance = "exceedsMax (Witness); exceedsMin (Witness); satNone (Never); report sec 3.2",
              domain = "AntiWindup = false",
              evidence = "report sec 3.2; Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased.Base; 8 MC/DC variant(s) of Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased")
          }),
        __CMP_Effect(
          id = "pid-2dof-tdo-feb.time-division-output",
          provides = {"CS"},
          domain = "Ts = 0.1 s; fully event based",
          claims = {
            __CMP_Claim(
              id = "pid-2dof-tdo-feb.time-division-output/pwm-of-the-control-signal",
              referent = "closed-form",
              statement = "CS takes only the values CSmin and CSmax, and its mean over each period equals the limited control signal",
              tolerance = "pwmLevels (Never); pwmMean absTol 0.02; report sec 3.2",
              evidence = "report sec 3.2; Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased.Base; 10 MC/DC variant(s) of Tests.Controllers.MCDC.Digital.PID_2dof_TDO_FullyEventBased")
          })
      },
      limitations = {"sampled only: Ts has to be set, the default Ts = 0 is refused (assert)",
                      "ignores CS_start: the output starts from 0 and moves by increments",
                      "verified only as an approximation band around the continuous law at Ts = 0.1 s",
                      "CSmin and CSmax are not applied unless AntiWindup = true"}));
end PID_2dof_TDO_FullyEventBased;
