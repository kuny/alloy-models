#!/usr/bin/env python3
"""Check the rules in CONVENTIONS.ja.md that can be verified automatically.

Checks:
  §3.1 File names use snake_case.
  §3.2 Module names match the relative file paths.
  §4   sig, fact, and assert names use PascalCase. pred and fun names use
       camelCase. Command labels use snake_case.
  Makefile: models/*.als files are explicitly listed in .PHONY and as targets.
       Each target corresponds to an existing file.

Rules that require judgment, such as whether names are singular or meaningful,
are outside the scope of this check.
Usage: python3 check_conventions.py [repository path]
Exit status: 1 if there are violations, 0 otherwise.
"""
import re
import sys
from pathlib import Path

SNAKE = re.compile(r"^[a-z][a-z0-9_]*$")
PASCAL = re.compile(r"^[A-Z][A-Za-z0-9]*$")
CAMEL = re.compile(r"^[a-z][A-Za-z0-9]*$")

DECL = re.compile(
    r"^\s*(?:abstract\s+|one\s+|lone\s+|some\s+|var\s+)*"
    r"(sig|fact|assert|pred|fun|enum)\s+([A-Za-z_][A-Za-z0-9_]*)",
    re.M,
)
MODULE = re.compile(r"^\s*module\s+([A-Za-z0-9_/]+)", re.M)
LABEL = re.compile(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*:\s*(?:run|check)\b", re.M)


def check_model(path: Path, root: Path, problems: list[str]) -> None:
    rel = path.relative_to(root)
    stem = path.stem
    if not SNAKE.match(stem):
        problems.append(f"{rel}: file name must use snake_case (§3.1)")
    text = path.read_text(encoding="utf-8")
    # コメント行を除く（// と -- と /* */ の簡易除去）
    body = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    body = "\n".join(
        line for line in body.splitlines()
        if not line.lstrip().startswith(("//", "--"))
    )
    m = MODULE.search(body)
    expected = str(rel.with_suffix("")).split("/", 1)[-1]  # models/ を除く
    if m is None:
        problems.append(f"{rel}: missing module declaration (§3.2)")
    elif m.group(1) != expected:
        problems.append(
            f"{rel}: module {m.group(1)} does not match the expected name {expected} (§3.2)"
        )
    for kind, name in DECL.findall(body):
        if kind in ("sig", "fact", "assert", "enum"):
            if not PASCAL.match(name):
                problems.append(f"{rel}: {kind} {name} must use PascalCase (§4)")
        else:
            if not CAMEL.match(name):
                problems.append(f"{rel}: {kind} {name} must use camelCase (§4)")
    for label in LABEL.findall(body):
        if not SNAKE.match(label):
            problems.append(f"{rel}: command label {label} must use snake_case (§14)")


def check_makefile(root: Path, models: list[Path], problems: list[str]) -> None:
    mk = root / "Makefile"
    if not mk.exists():
        return
    text = mk.read_text(encoding="utf-8")
    targets = re.findall(r"^([A-Za-z0-9_./-]+\.als)\s*:", text, re.M)
    for t in targets:
        if not (root / t).exists():
            problems.append(f"Makefile: target {t} has no corresponding file")
    for model in models:
        rel = str(model.relative_to(root))
        if rel not in targets:
            problems.append(f"Makefile: missing explicit target for {rel}")
        if rel not in text.split(".PHONY", 1)[-1].split("\n\n", 1)[0]:
            problems.append(f"Makefile: {rel} is missing from .PHONY")


def main() -> int:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    models = sorted((root / "models").rglob("*.als"))
    problems: list[str] = []
    for model in models:
        check_model(model, root, problems)
    check_makefile(root, models, problems)
    if problems:
        for p in problems:
            print(f"NG {p}")
        print(f"Violations found: {len(problems)}")
        return 1
    print(f"OK Models checked: {len(models)}, no violations")
    return 0


if __name__ == "__main__":
    sys.exit(main())
