"""Upload this checkout of IndustrialControlSystems and Tests into the report's Modelon Impact workspace.

The credibility report (ics_validation.py, through credible_process.report) runs every model in the
workspace named by impact.workspace in credible-process.yaml. When the report is executed outside the
Impact JupyterHub (here: from WSL through ~/modelon-auto, which sets MODELON_IMPACT_CLIENT_URL and
MODELON_IMPACT_CLIENT_API_KEY), that workspace does not see the working tree. This script makes it see
it: it deletes the workspace if this script created it before (its name must be OWN, start with
"overnight-" or be given with --force-name), creates it again and imports a zip of the two libraries as a project.
Every run of the report afterwards compiles from the source as it is on disk now.

    python ics_impact_sync.py            # workspace from credible-process.yaml
"""
import json
import os
import pathlib
import sys
import tempfile
import zipfile

import yaml
from modelon.impact.client import Client

ROOT = pathlib.Path(__file__).resolve().parents[2]
CFG = yaml.safe_load((ROOT / "credible-process.yaml").read_text(encoding="utf-8"))
WS = CFG["impact"]["workspace"]
OWN = "ics-credibility"          # the report's own workspace, created by this script and holding nothing else
LIBS = ("IndustrialControlSystems", "Tests")


def build_zip(path):
    meta = json.loads((ROOT / ".impact" / "project.json").read_text(encoding="utf-8"))
    meta["content"] = [c for c in meta["content"] if c.get("contentType") == "MODELICA"
                       and c.get("relpath") in LIBS]
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr(".impact/project.json", json.dumps(meta, indent=2))
        for lib in LIBS:
            for f in sorted((ROOT / lib).rglob("*")):
                rel = f.relative_to(ROOT)
                if f.is_dir() or "Results" in rel.parts or "Export" in rel.parts:
                    continue
                if rel.parts[1:2] == ("Resources",) and f.suffix in (".npz",):
                    continue          # the stored ModCheck references are not needed to simulate
                z.write(f, rel.as_posix())
    return path


def main():
    if WS != OWN and not WS.startswith("overnight-") and "--force-name" not in sys.argv:
        raise SystemExit(f"refusing to recreate workspace {WS!r}: not {OWN} or an overnight- workspace")
    c = Client(interactive=False)
    for w in c.get_workspaces():
        if w.id == WS:
            w.delete()
            print(f"deleted workspace {WS}")
    ws = c.create_workspace(WS)
    with tempfile.TemporaryDirectory() as d:
        z = build_zip(pathlib.Path(d) / "ics.zip")
        print(f"zip {z.stat().st_size/1e6:.1f} MB")
        op = ws.import_project_from_zip(str(z))
        proj = op.wait() if hasattr(op, "wait") else op
    print("workspace", ws.id, "projects", [p.name for p in ws.get_projects()])
    m = ws.get_model("Tests.FunctionChecks")
    print("model visible:", m.name if hasattr(m, "name") else m)


if __name__ == "__main__":
    main()
