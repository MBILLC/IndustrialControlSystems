within Tests;
package BugFixes "Self-checking tests of the library bugs fixed in version 2.0.1"
  extends Modelica.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>One self-checking test per library bug fixed for version 2.0.1. Each test exercises the
corrected behaviour and fails (assertion warning, <code>passed = false</code>) or stops with the
behaviour of version 2.0.0. Each model has a Boolean <code>passed</code> that is true when every
check passed.</p>
</html>"));
end BugFixes;
