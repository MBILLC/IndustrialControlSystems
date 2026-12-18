#!/usr/bin/env python3
"""List the example/validation models in a Modelica library that instantiate a class.

The Examples and Validation packages of MSL and Buildings are the canonical wiring
templates. Before configuring a component, find how the library's own authors used it.

Usage:
  find_examples.py <library-root>... <class> [--all] [--max N] [--mods]

  <library-root>  one or more directories that each hold a top-level package, e.g.
                  .../ModelicaStandardLibrary/Modelica  or  .../modelica-buildings/Buildings,
                  or a library and its separate test library (.../IndustrialControlSystems .../Tests)
  <class>         full path (Buildings.Fluid.Movers.SpeedControlled_y) or a
                  trailing part (Movers.SpeedControlled_y, SpeedControlled_y)
  --all           also search non-example models (default: only files under a
                  package named Examples, Validation, Tutorial, Tests or Applications)
  --mods          print the modifier text of each instantiation (first 400 chars)
  --max N         stop after N hits (default 40)

Output, one block per hit: the model path, its experiment annotation
(StopTime / Tolerance / Interval / Algorithm) and, with --mods, the modifiers.
Pure text search: it does not resolve imports of short names or inheritance, so a
miss is not proof of absence. Matches `Pkg.Class inst(`, `Pkg.Class inst "description"`,
`Pkg.Class inst annotation(...)` and `Pkg.Class inst` forms,
and the short name `Class inst` after an `import` or inside the class's own package
(e.g. `PI R(...)` in a model `within IndustrialControlSystems.Controllers.Examples`).
"""
import argparse, pathlib, re, sys

EX_DIRS = {"Examples", "Validation", "Tutorial", "Tests", "Applications"}


def model_path(lib_root: pathlib.Path, f: pathlib.Path) -> str:
    rel = f.relative_to(lib_root.parent).with_suffix("")
    parts = list(rel.parts)
    if parts[-1] == "package":
        parts = parts[:-1]
    return ".".join(parts)


def experiment(txt: str) -> str:
    m = re.search(r"experiment\s*\(([^)]*)\)", txt, re.S)
    if not m:
        return ""
    return " ".join(m.group(1).split())


def grab_mods(txt: str, start: int) -> str:
    """Return the balanced (...) after position start, if any."""
    i = txt.find("(", start)
    if i < 0 or txt[start:i].strip().count("\n") > 1:
        return ""
    gap = txt[start:i]
    if '"' in gap or ";" in gap or "annotation" in gap:
        return ""  # the parenthesis belongs to a description string or an annotation
    depth = 0
    for j in range(i, min(len(txt), i + 20000)):
        c = txt[j]
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return " ".join(txt[i : j + 1].split())
    return ""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("roots", nargs="+")
    ap.add_argument("cls")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--mods", action="store_true")
    ap.add_argument("--max", type=int, default=40)
    a = ap.parse_args()

    roots = [pathlib.Path(r).resolve() for r in a.roots]
    for root in roots:
        if not root.is_dir():
            print(f"not a directory: {root}", file=sys.stderr)
            return 2
    short = a.cls.split(".")[-1]
    pkg = a.cls.split(".")[-2] if "." in a.cls else ""
    tail = a.cls
    # match the given tail, optionally prefixed by more package names
    pat = re.compile(
        r"(?<![\w.])(?:[A-Z]\w*\.)*" + re.escape(tail) + r"\s+(?:\w+\s*\.\s*)?(\w+)\s*(?:\[[^\]]*\])?\s*(?:[(;\n\"]|annotation\b)"
    )
    pat_short = re.compile(r"(?<![\w.])" + re.escape(short) + r"\s+(\w+)\s*(?:\[[^\]]*\])?\s*(?:[(;\n\"]|annotation\b)")
    hits = 0
    files = [(root, f) for root in roots for f in sorted(root.rglob("*.mo"))]
    for root, f in files:
        if not a.all and not (EX_DIRS & set(f.relative_to(root.parent).parts)):
            continue
        try:
            txt = f.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        clean = re.sub(r'"(?:[^"\\]|\\.)*"', lambda m: '"' + re.sub(r"[^\n]", " ", m.group(0)[1:-1]) + '"', txt)
        found = list(pat.finditer(clean))
        if not found and "." in a.cls:
            within = re.search(r"^\s*within\s+([\w.]*)\s*;", txt, re.M)
            in_pkg = bool(pkg) and within is not None and pkg in within.group(1).split(".")
            if in_pkg or re.search(r"import\s+[\w.]*" + re.escape(short) + r"\b", clean):
                found = list(pat_short.finditer(clean))
        found = [m for m in found if m.group(1) not in {"extends", "constrainedby"}]
        if not found:
            continue
        hits += 1
        print(f"{model_path(root, f)}  [{len(found)} instance(s)]")
        exp = experiment(txt)
        if exp:
            print(f"    experiment: {exp}")
        if a.mods:
            for m in found[:3]:
                mods = grab_mods(txt, m.end(1))
                print(f"    {m.group(1)}{mods[:400]}")
        if hits >= a.max:
            print(f"... stopped at --max {a.max}")
            break
    if hits == 0:
        print("no instantiations found (text search; try a shorter class tail or --all)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
