within IndustrialControlSystems.MathOperations;
package IntegerType "Integer mathematical operations"
  extends Modelica.Icons.Package;


  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This sub-package contains mathematical operation blocks and supporting components for
  integer-valued signals. The blocks <b>Add</b>, <b>Sub</b>, <b>Mult</b>, <b>Div</b> (integer
  division, <code>div</code>), <b>Mod</b> (<code>mod</code>) and <b>Pow</b> (power, rounded to the nearest
  integer) have two integer inputs; <b>Expression</b> applies a user-defined integer function to an input vector.
  The package also contains:
  </p>
  <ul>
    <li><b>Interfaces</b> — partial base models that define the port contracts for integer
        operation blocks: <code>IntSimpleOperation</code> (two scalar inputs) and
        <code>IntNinOperation</code> (variable-length input vector).</li>
    <li><b>Functions</b> — partial and concrete function definitions for integer computations,
        including the base interface <code>GeneralFunction</code> that accepts an integer
        vector and returns a single integer scalar.</li>
  </ul>
  <p>
  All integer operations use <code>Integer</code> connectors from the Modelica Standard
  Library and support a configurable sampling time parameter <code>Ts</code> (sampled if <code>Ts</code> &gt; 0, continuous time otherwise).
  </p>
  </HTML>", revisions="<html>
</html>"));
end IntegerType;
