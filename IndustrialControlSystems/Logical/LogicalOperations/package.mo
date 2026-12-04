within IndustrialControlSystems.Logical;
package LogicalOperations "This package contains a list of typical boolean operations: NOT, AND, OR, ... and logic blocks as Flip Flop."
  extends Modelica.Icons.Package;


  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package contains sampled-data models of basic and customisable Boolean logic elements.
  All blocks accept a configurable number of inputs and a sampling time parameter <em>Ts</em>;
  setting <em>Ts</em> &le; 0 makes the gates operate in continuous time (the flip-flop is always
  sampled). Available blocks include:
  </p>
  <ul>
  <li><b>And</b> &mdash; n-input logical AND gate.</li>
  <li><b>Or</b> &mdash; n-input logical OR gate.</li>
  <li><b>Nand</b>, <b>Nor</b> &mdash; negated n-input AND and OR gates.</li>
  <li><b>Not</b> &mdash; element-wise logical NOT.</li>
  <li><b>Xor</b> &mdash; n-input logical XOR gate (chained pairwise): true if an odd number of
  inputs is true.</li>
  <li><b>Xnor</b> &mdash; negated n-input XOR gate.</li>
  <li><b>FlipFlopSR</b> &mdash; SR (Set-Reset) flip-flop with complementary outputs Q and
  not-Q.</li>
  </ul>
  </HTML>", revisions="<html>
</html>"));
end LogicalOperations;
