"""Validates store listing text lengths. Run: python tool/check_listings.py"""
import sys
from pathlib import Path

LIMITS = {
    "title.txt": 30,
    "short_description.txt": 80,
    "full_description.txt": 4000,
    "ios_keywords.txt": 100,
}
ROOT = Path(__file__).resolve().parent.parent / "store" / "listing"


def main() -> int:
    errors = []
    for locale in sorted(p for p in ROOT.iterdir() if p.is_dir()):
        for name, limit in LIMITS.items():
            file = locale / name
            if not file.exists():
                errors.append(f"{locale.name}/{name}: missing")
                continue
            length = len(file.read_text(encoding="utf-8").strip())
            if length > limit:
                errors.append(f"{locale.name}/{name}: {length} > {limit}")
    for e in errors:
        print(e)
    print("OK" if not errors else f"{len(errors)} problem(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
