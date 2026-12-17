#!/usr/bin/env python3
"""CONVENTIONS.ja.md の機械判定できる部分を検査する。

対象:
  §3.1 ファイル名は snake_case
  §3.2 モジュール名はファイル名（相対パス）と一致
  §4   命名規則: sig/fact/assert は PascalCase、pred/fun は camelCase、
       コマンドラベルは snake_case
  Makefile: models/*.als が .PHONY とターゲットに明示列挙されているか、
       ターゲット名が実在ファイルと一致するか

判定できないもの（単数形、意味の妥当性など）は対象外。
使い方: python3 check_conventions.py [リポジトリのパス]
終了コード: 違反があれば 1、なければ 0。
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
        problems.append(f"{rel}: ファイル名が snake_case でない (§3.1)")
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
        problems.append(f"{rel}: module 宣言がない (§3.2)")
    elif m.group(1) != expected:
        problems.append(
            f"{rel}: module {m.group(1)} がファイル名 {expected} と一致しない (§3.2)"
        )
    for kind, name in DECL.findall(body):
        if kind in ("sig", "fact", "assert", "enum"):
            if not PASCAL.match(name):
                problems.append(f"{rel}: {kind} {name} が PascalCase でない (§4)")
        else:
            if not CAMEL.match(name):
                problems.append(f"{rel}: {kind} {name} が camelCase でない (§4)")
    for label in LABEL.findall(body):
        if not SNAKE.match(label):
            problems.append(f"{rel}: コマンドラベル {label} が snake_case でない (§14)")


def check_makefile(root: Path, models: list[Path], problems: list[str]) -> None:
    mk = root / "Makefile"
    if not mk.exists():
        return
    text = mk.read_text(encoding="utf-8")
    targets = re.findall(r"^([A-Za-z0-9_./-]+\.als)\s*:", text, re.M)
    for t in targets:
        if not (root / t).exists():
            problems.append(f"Makefile: ターゲット {t} に対応するファイルがない")
    for model in models:
        rel = str(model.relative_to(root))
        if rel not in targets:
            problems.append(f"Makefile: {rel} のターゲットが明示列挙されていない")
        if rel not in text.split(".PHONY", 1)[-1].split("\n\n", 1)[0]:
            problems.append(f"Makefile: {rel} が .PHONY に宣言されていない")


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
        print(f"{len(problems)} 件の違反")
        return 1
    print(f"OK {len(models)} モデル、違反なし")
    return 0


if __name__ == "__main__":
    sys.exit(main())
