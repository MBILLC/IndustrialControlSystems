"""Analysis code for the IndustrialControlSystems credibility report.

All computation for the IndustrialControlSystems_Credibility_Part*.ipynb notebooks lives here, so that each notebook
reads as a report: one call per code cell, no logic inline. The general machinery (styling,
verdicts, the scoreboard, report parts, Modelon Impact runs, figures) is credible_process.report;
this module holds only the library's physics: one verify_*/validate_*/calibrate_* function per
report section, each registered in SECTION_OF.
"""
from credible_process import report as _kit
_kit.configure(globals())        # credible-process.yaml above this file; binds this module
from credible_process.report import *   # noqa: E402,F401,F403

import numpy as np               # noqa: E402,F401

# Model constants: one per class the report runs (purge_fmu_cache() invalidates exactly these).
# EXAMPLE = "IndustrialControlSystems.Examples.SomeModel"

# Which report section each public function belongs to: the scoreboard says where a verdict came
# from, and csp modelica report-lint checks it against the notebook headings.
SECTION_OF = {
    "verify_example": ("3.1", "Example verification against a closed form"),
}


def verify_example():
    """3.1 -- the pattern of every verification section: measured vs referent, a tolerance fixed
    BEFORE the run, one table, its verdicts on the scoreboard.

    A real section runs the model on Impact (run() reads StopTime from the model's experiment()
    annotation; the evidence run is 100x tighter than its Tolerance) and compares with a referent
    that is not the model: a closed form, a cross-model, or measured data. For example:

        r = run(EXAMPLE, ncp=500, filt=["time", "y"], name="3.1 step response")
        y_end = float(r["y"][-1])
        return check_table([("final value", y_end, k*u)], "3.1 - step response", 1e-6)
    """
    tau = 0.5
    y_63 = 1.0 - np.exp(-1.0)              # a first-order lag at t = tau, closed form
    return check_table([("first-order lag at t = tau [-]", y_63, 0.6321205588285577)],
                       "3.1 - example: the closed form against itself (replace with a model run)",
                       1e-12, note=f"tau = {tau} s. Replace this section with a real verification.")
