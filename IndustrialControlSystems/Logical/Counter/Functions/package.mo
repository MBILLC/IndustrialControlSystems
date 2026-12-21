within IndustrialControlSystems.Logical.Counter;
package Functions "Functions"
  extends IndustrialControlSystems.Icons.FunctionsPackage;


annotation (Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package contains the pure algorithmic function <em>count</em> that implements the
  core logic of the up/down counter. The function is called at each sampling step and computes
  the new counter value and status output based on the current and previous states of the
  Set, Reset, Count-Up, and Count-Down signals.
  </p>
  </HTML>", revisions="<html>
</html>"),
    __CMP_Evidence(
      schema = "0.3",
      updated = "2026-12-21T20:32:00Z",
      semanticHash = "866f2ba4cae74f08e7b29b513d014f668cfcc025c6c1c31e8ad76e7417bc2d4e",
      effects = {
        __CMP_Effect(
          id = "count-function.step",
          provides = {"NVal",
                      "Q"},
          covers = {"count"},
          domain = "nine input combinations with Max = 9 and preset 5",
          claims = {
            __CMP_Claim(
              id = "count-function.step/transition-table",
              referent = "closed-form",
              statement = "one step gives the value and output of the counter's transition table: reset over preset over counting, +1 and -1 on the rising edge of CU and CD, wrap-around at 0 and Max, no change for both together, without S and without an edge",
              tolerance = "ok_count (exact); report sec 3.7",
              evidence = "report sec 3.7; Tests.FunctionChecks")
          })
      }));
end Functions;
