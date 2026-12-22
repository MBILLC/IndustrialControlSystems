within IndustrialControlSystems.Logical.LogicalOperations;
package Functions "Package that contains the set of functions used by the logical operations"
  extends IndustrialControlSystems.Icons.FunctionsPackage;

annotation (Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package contains pure algorithmic functions that implement the elementary Boolean
  operations used by the logical operation blocks. Available functions are:
  </p>
  <ul>
  <li><em>And</em> &mdash; logical AND over an array of Boolean inputs.</li>
  <li><em>Or</em> &mdash; logical OR over an array of Boolean inputs.</li>
  <li><em>Not</em> &mdash; element-wise logical NOT over an array of Boolean inputs.</li>
  <li><em>Xor</em> &mdash; logical XOR over an array of Boolean inputs (chained pairwise).</li>
  <li><em>SR</em> &mdash; Set-Reset latch logic.</li>
  </ul>
  </HTML>"),
    __CMP_Evidence(
      schema = "0.3",
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "5f88567913c6fe84294c4c09edabe130a5a8baccbbaaeaf88f5dfbd8a38c1bd6",
      effects = {
        __CMP_Effect(
          id = "gate-function.not",
          provides = {"y"},
          covers = {"Not"},
          domain = "3 inputs, both values",
          claims = {
            __CMP_Claim(
              id = "gate-function.not/truth-table",
              referent = "closed-form",
              statement = "y is the negation of each input",
              tolerance = "ok_Not (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "gate-function.and",
          provides = {"y"},
          covers = {"And"},
          domain = "2 and 3 inputs, one to two combinations each",
          claims = {
            __CMP_Claim(
              id = "gate-function.and/truth-table",
              referent = "closed-form",
              statement = "y is the AND of all inputs",
              tolerance = "ok_And (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "gate-function.or",
          provides = {"y"},
          covers = {"Or"},
          domain = "2 and 3 inputs, one to two combinations each",
          claims = {
            __CMP_Claim(
              id = "gate-function.or/truth-table",
              referent = "closed-form",
              statement = "y is the OR of all inputs",
              tolerance = "ok_Or (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "gate-function.xor",
          provides = {"y"},
          covers = {"Xor"},
          domain = "2 and 3 inputs, two to three combinations each",
          claims = {
            __CMP_Claim(
              id = "gate-function.xor/truth-table",
              referent = "closed-form",
              statement = "y is true for an odd number of true inputs",
              tolerance = "ok_Xor (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "gate-function.sr",
          provides = {"q"},
          covers = {"SR"},
          domain = "five of the eight combinations; setDominant = false",
          claims = {
            __CMP_Claim(
              id = "gate-function.sr/truth-table",
              referent = "closed-form",
              statement = "q is set by s, reset by r with priority over s, and keeps its value otherwise",
              tolerance = "ok_SR (exact); report sec 3.8",
              evidence = "report sec 3.8; Tests.FunctionChecks")
          })
      },
      limitations = {"SR with setDominant = true is checked through its block FlipFlopSR"}));
end Functions;
