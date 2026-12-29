within Tests.BugFixes;
model PDNoDerivative "PD with Td = 0 in continuous time: it translates and equals P with the same Kp"
  extends Modelica.Icons.Example;
  parameter Real Kp = 2 "Gain of the PD and P controllers";
  Real sp = if time < 2.02 then 0.4 else if time < 6.02 then 1 else -0.5 "Set point: steps at 2.02 s and 6.02 s";
  Real pv = 0.2*sin(time) "Process variable";
  Real b = 0.1 + 0.02*time "Bias";
  Real tr = 0.7 - 0.05*time "Track reference";
  Boolean ts = time > 3.52 and time < 4.52 "Track switch";
  IndustrialControlSystems.Controllers.PD pd(Kp=Kp, Td=0, SP=sp, PV=pv) "Every option off";
  IndustrialControlSystems.Controllers.P p(Kp=Kp, SP=sp, PV=pv) "Reference of pd";
  IndustrialControlSystems.Controllers.PD pdStart(Kp=Kp, Td=0, CS_start=0.3, SP=sp, PV=pv)
    "CS_start is not used: without derivative there is no state to initialise";
  IndustrialControlSystems.Controllers.PD pdOpt(Kp=Kp, Td=0, AntiWindup=true, useBIAS=true, useTS=true,
    SP=sp, PV=pv, BIAS=b, TR=tr, TS=ts) "Limits, bias and tracking on";
  IndustrialControlSystems.Controllers.P pOpt(Kp=Kp, AntiWindup=true, useBIAS=true, useTS=true,
    SP=sp, PV=pv, BIAS=b, TR=tr, TS=ts) "Reference of pdOpt";
  Tests.Utilities.CheckReal chk(actual=pd.CS, expected=p.CS, absTol=1e-9, tStart=0, dt=0.05) "PD = P";
  Tests.Utilities.CheckReal chkLaw(actual=pd.CS, expected=Kp*(sp - pv), absTol=1e-9, tStart=0, dt=0.05) "PD = Kp*(SP - PV)";
  Tests.Utilities.CheckReal chkStart(actual=pdStart.CS, expected=p.CS, absTol=1e-9, tStart=0, dt=0.05)
    "PD = P also with CS_start = 0.3";
  Tests.Utilities.CheckReal chkOpt(actual=pdOpt.CS, expected=pOpt.CS, absTol=1e-9, tStart=0, dt=0.05)
    "PD = P with limits, bias and tracking";
  Boolean passed = chk.passed and chkLaw.passed and chkStart.passed and chkOpt.passed
    "true if every check in this test passed";
  annotation (
    experiment(StopTime=10, Interval=0.01, Tolerance=1e-6),
    Documentation(info="<html>
<p>A continuous <a href=\"modelica://IndustrialControlSystems.Controllers.PD\">PD</a> with <code>Td = 0</code> is compared with
<a href=\"modelica://IndustrialControlSystems.Controllers.P\">P</a> at the same <code>Kp</code>, every 0.05 s from t = 0: with every
option off, with <code>CS_start = 0.3</code> (which has no effect without a derivative part), and with limits, bias and tracking on.
The set point has steps at 2.02 s and 6.02 s, the process variable is a sine.</p>
<p>Up to version 2.0.5 the model did not translate: with <code>Td = 0</code> the filter equation had no derivative, but an initial
equation still set the filter output.</p>
</html>", revisions="<html>
<p>Copyright © 2026 Model Based Innovation LLC. All rights reserved.</p>
</html>"));
end PDNoDerivative;
