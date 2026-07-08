#!/usr/bin/env python3
import argparse
from pathlib import Path


def iter_text_files(root: Path):
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        if any(part in {".git", "__pycache__"} for part in path.parts):
            continue
        try:
            with path.open("rb") as handle:
                if b"\x00" in handle.read():
                    continue
        except OSError:
            continue
        yield path


def replace_references(root: Path, old_name: str, new_name: str) -> int:
    if not old_name or old_name == new_name:
        return 0

    updated_files = 0
    for path in iter_text_files(root):
        try:
            text = path.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue

        new_text = text.replace(old_name, new_name)
        if new_text != text:
            path.write_text(new_text, encoding="utf-8")
            updated_files += 1

    return updated_files


def main() -> None:
    parser = argparse.ArgumentParser(description="Replace project-name references in a copied or renamed project")
    parser.add_argument("--root", required=True, help="Root directory to update")
    parser.add_argument("--old-name", required=True, help="Text to replace")
    parser.add_argument("--new-name", required=True, help="Replacement text")
    args = parser.parse_args()

    root = Path(args.root).expanduser().resolve()
    if not root.exists():
        raise SystemExit(f"Path not found: {root}")

    updated_files = replace_references(root, args.old_name, args.new_name)
    print(f"Updated {updated_files} file(s) under {root}")


if __name__ == "__main__":
    main()
