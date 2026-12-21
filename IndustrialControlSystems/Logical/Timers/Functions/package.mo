within IndustrialControlSystems.Logical.Timers;
package Functions "Functions"
extends IndustrialControlSystems.Icons.FunctionsPackage;


  annotation (Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package contains the pure algorithmic functions that implement the internal logic of the
  timer blocks. Available functions are:
  </p>
  <ul>
  <li><em>positiveEdge</em> &mdash; detects a 0-to-1 transition of the Set signal and records
  the start time.</li>
  <li><em>risingEdge</em> &mdash; detects a rising edge and maintains a Run flag until Reset.</li>
  <li><em>fallingEdge</em> &mdash; detects a 1-to-0 transition and maintains a Run flag until
  Reset.</li>
  <li><em>hold</em> &mdash; latches the Set signal high across transitions until Reset clears
  it.</li>
  <li><em>tim</em> &mdash; on-delay timer output: true while Set is active and elapsed time is
  within the programmed duration.</li>
  <li><em>odt</em> &mdash; off-delay timer output: true when Set is active and the elapsed time
  exceeds the programmed duration.</li>
  <li><em>odts</em> &mdash; off-delay timer output used with edge-triggered variants: true when
  elapsed time exceeds the programmed duration and Run is active.</li>
  </ul>
  </HTML>", revisions="<html>
</html>"),
    __CMP_Evidence(
      schema = "0.3",
      updated = "2026-12-21T20:32:00Z",
      semanticHash = "d95774d27acc926639c78c991440a6b607dc6870ec205a5824b1bd528dd54e7a",
      effects = {
        __CMP_Effect(
          id = "timer-function.hold",
          provides = {"Y"},
          covers = {"hold"},
          domain = "the input combinations of Tests.FunctionChecks (3 to 6 per function)",
          claims = {
            __CMP_Claim(
              id = "timer-function.hold/truth-table",
              referent = "closed-form",
              statement = "Y is true from S until R, and false without either",
              tolerance = "ok_hold (exact); report sec 3.7",
              evidence = "report sec 3.7; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "timer-function.edge",
          provides = {"st_time",
                      "Run"},
          covers = {"positiveEdge",
                    "risingEdge",
                    "fallingEdge"},
          domain = "the input combinations of Tests.FunctionChecks (3 to 6 per function)",
          claims = {
            __CMP_Claim(
              id = "timer-function.edge/transition-table",
              referent = "closed-form",
              statement = "the start time becomes t at the function's edge of S without R and is kept otherwise; Run (risingEdge, fallingEdge) is true from that edge until R",
              tolerance = "ok_positiveEdge 1e-10*(1 + |expected|); ok_risingEdge 1e-10*(1 + |expected|); ok_fallingEdge 1e-10*(1 + |expected|); report sec 3.7",
              evidence = "report sec 3.7; Tests.FunctionChecks")
          }),
        __CMP_Effect(
          id = "timer-function.decision",
          provides = {"Q",
                      "run"},
          covers = {"tim",
                    "odt",
                    "odts"},
          domain = "the input combinations of Tests.FunctionChecks (3 to 6 per function)",
          claims = {
            __CMP_Claim(
              id = "timer-function.decision/transition-table",
              referent = "closed-form",
              statement = "tim: Q while S, not R and t - start <= duration; odt: Q while S, not R and t >= start + duration; odts: the same with the run flag instead of S",
              tolerance = "ok_tim (exact); ok_odt (exact); ok_odts (exact); report sec 3.7",
              evidence = "report sec 3.7; Tests.FunctionChecks")
          })
      },
      limitations = {"not every input combination is called: risingEdge and fallingEdge with 3 each, tim and odt with 3 each"}));
end Functions;
