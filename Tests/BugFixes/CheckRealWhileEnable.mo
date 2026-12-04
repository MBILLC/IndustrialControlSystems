within Tests.BugFixes;
model CheckRealWhileEnable "Tests.Utilities.CheckRealWhile: enabled and disabled checks"
  extends Modelica.Icons.Example;
  Tests.Utilities.CheckRealWhile enabledOk(actual=sin(time), expected=sin(time), active=time > 0.5,
    absTol=1e-9, tStart=0.05, dt=0.1) "Enabled, matching signals: passes after active checks";
  Tests.Utilities.CheckRealWhile disabledBad(enable=false, actual=1, expected=0, absTol=1e-9,
    tStart=0.05, dt=0.1) "Disabled, mismatching signals: passes without checking";
  Boolean passed = enabledOk.passed and enabledOk.nChecked == 5 and disabledBad.passed
    and disabledBad.nChecked == 0 and disabledBad.maxErr == 0
    "true if the enabled check counted its 5 active instants and the disabled one checked nothing";
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-6),
    Documentation(info="<html>
<p>Checks <a href=\"modelica://Tests.Utilities.CheckRealWhile\">CheckRealWhile</a> after it was rewritten
without a <code>when</code> inside an <code>if enable</code> (which OpenModelica 1.27.1 rejected in many models):
an enabled check with matching signals counts its active instants (0.55 ... 0.95: 5) and passes; a disabled
check with mismatching signals counts nothing, keeps <code>maxErr = 0</code> and passes.</p>
</html>"));
end CheckRealWhileEnable;
