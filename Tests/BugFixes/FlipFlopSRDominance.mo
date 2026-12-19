within Tests.BugFixes;
model FlipFlopSRDominance "FlipFlopSR: S = R = true, reset dominant (default) and set dominant"
  extends Modelica.Icons.Example;
  Boolean s = time > 0.28 and time < 1.48 "Set: on [0.28, 1.48]";
  Boolean r = time > 0.58 and time < 0.88 or time > 1.18 "Reset: on [0.58, 0.88] and after 1.18";
  IndustrialControlSystems.Logical.LogicalOperations.FlipFlopSR ffReset(Ts=0.1, u1=s, u2=r)
    "Default: reset dominant";
  IndustrialControlSystems.Logical.LogicalOperations.FlipFlopSR ffSet(Ts=0.1, u1=s, u2=r, setDominant=true)
    "Set dominant (IEC 61131-3 SR)";
  Tests.Utilities.CheckBoolean chkReset(actual=ffReset.y1, expected=s and not r, tStart=0.05, dt=0.1)
    "Reset dominant: Q = S and not R (S is on whenever R goes off in this scenario)";
  Tests.Utilities.CheckBoolean chkSet(actual=ffSet.y1, expected=s, tStart=0.05, dt=0.1)
    "Set dominant: Q = S (S = R = true keeps Q set; after S goes off with R on, Q is reset)";
  Tests.Utilities.CheckBoolean chkNot(actual=ffSet.y2, expected=not ffSet.y1, tStart=0.05, dt=0.1)
    "y2 = not y1";
  Boolean passed = chkReset.passed and chkSet.passed and chkNot.passed
    "true if every check in this test passed";
  annotation (
    experiment(StopTime=2, Interval=0.01, Tolerance=1e-6),
    Documentation(info="<html>
<p>Drives two <a href=\"modelica://IndustrialControlSystems.Logical.LogicalOperations.FlipFlopSR\">FlipFlopSR</a>
blocks (<code>Ts = 0.1</code>) with S on [0.28, 1.48] and R on [0.58, 0.88] and after 1.18, so that
S = R = true on [0.58, 0.88] and [1.18, 1.48]. The inputs switch 0.02 s before a sample; the checks
are made half way between the samples:</p>
<ul>
<li>default (<code>setDominant = false</code>, reset dominant as in previous versions):
<code>Q = S and not R</code>;</li>
<li><code>setDominant = true</code> (IEC 61131-3 SR): <code>Q = S</code>;</li>
<li><code>y2 = not y1</code>.</li>
</ul>
</html>"),
    __CMP_Establishes(
      schema = "0.1",
      claims = {"flipflop-sr.logic/reset-dominant",
                "flipflop-sr.logic/set-dominant"}));
end FlipFlopSRDominance;
