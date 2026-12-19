within Tests.BugFixes;
model ATPIrelayNCdigitalBumpless "ATPIrelayNCdigital: no bump in CS at the start and end of the autotuning, with bias"
  extends Modelica.Icons.Example;
  parameter Real biasValue = 0.3 "Constant bias";
  parameter Real maxStep = 0.05 "Largest allowed change of CS between two checks 0.1 s apart";
  IndustrialControlSystems.Controllers.AutoTuning.ATPIrelayNCdigital dut(Ts=0.1, useBIAS=true,
    Kp=0.2, Ti=2, slope=0.02, pm=45, SP=0.5, BIAS=biasValue, PV=plant.y,
    ATreq=time > 60 and time < 60.1) "Controller under test; autotuning requested at t = 60 s";
  Modelica.Blocks.Continuous.TransferFunction plant(b={1}, a={1, 3, 3, 1},
    initType=Modelica.Blocks.Types.Init.SteadyState, u=dut.CS) "Plant 1/(s+1)^3";
  discrete Real csPrev(start=0, fixed=true) "CS at the previous check instant";
  discrete Real maxJump(start=0, fixed=true) "Largest change of CS between two check instants after t = 30 s";
  Tests.Utilities.Witness tuned(u=time > 61 and abs(dut.K - 0.2) > 1e-3)
    "The autotuning runs, ends and changes the gain";
  Boolean passed = tuned.passed and maxJump <= maxStep
    "true if the tuning ran and CS never jumped by more than maxStep";
equation
  when sample(30.05, 0.1) then
    maxJump = if time > 30.1 then max(pre(maxJump), abs(dut.CS - pre(csPrev))) else 0;
    csPrev = dut.CS;
  end when;
  when terminal() then
    assert(maxJump <= maxStep, "ATPIrelayNCdigital: CS jumped by " + String(maxJump)
      + " (allowed " + String(maxStep) + ")", AssertionLevel.warning);
  end when;
  annotation (
    experiment(StopTime=200, Interval=0.05, Tolerance=1e-6),
    Documentation(info="<html>
<p>Closed loop of <a href=\"modelica://IndustrialControlSystems.Controllers.AutoTuning.ATPIrelayNCdigital\">ATPIrelayNCdigital</a>
with the plant <code>1/(s+1)^3</code>, set point 0.5 and a constant bias of 0.3. The autotuning is requested
at <code>t = 60 s</code>. Between the controller samples (every 0.1 s, offset 0.05 s) the change of CS is
recorded from <code>t = 30 s</code>; it must stay below 0.05 (the relay ramp is 0.002 per sample), also
at the start and the end of the tuning. Up to version 2.0.0, CS jumped by about <code>K*(SP - PV) + bias</code>
at the end of the tuning, and the oscillation test divided by the measured period, which is 0 at the first relay step.</p>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"at-digital.relay-tuning/bumpless-return-to-pi"}));
end ATPIrelayNCdigitalBumpless;
