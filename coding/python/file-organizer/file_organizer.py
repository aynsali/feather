"""File organizer 🗂️ — sort a messy folder by file type.

Safe by design: it only looks inside ONE folder you name (default: a
practice folder called "messy" next to this script, inside ~/Code), and
by default it only PRINTS what it would do. Nothing moves until you run
it with --do-it. It never touches anything outside that folder.

Run:  python3 file_organizer.py            # preview only
      python3 file_organizer.py --do-it    # really move the files
Try:  add a new category, like "music": {".mp3", ".wav"}.
"""
import sys
from pathlib import Path

CATEGORIES = {
    "pictures": {".png", ".jpg", ".jpeg", ".gif"},
    "words": {".txt", ".md"},
    "code": {".py", ".html", ".css", ".ino"},
}


def category_for(path: Path) -> str:
    for name, endings in CATEGORIES.items():
        if path.suffix.lower() in endings:
            return name
    return "other"


def plan(folder: Path) -> list[tuple[Path, Path]]:
    """(from, to) pairs for every loose file in folder. Folders stay put."""
    moves = []
    for item in sorted(folder.iterdir()):
        if item.is_file():
            moves.append((item, folder / category_for(item) / item.name))
    return moves


def main() -> None:
    folder = Path(__file__).parent / "messy"
    do_it = "--do-it" in sys.argv
    if not folder.is_dir():
        folder.mkdir()
        (folder / "cat.txt").write_text("a practice file\n")
        (folder / "dog.txt").write_text("another practice file\n")
        print(f"Made a practice folder: {folder} (with 2 files to sort)")
    moves = plan(folder)
    if not moves:
        print("Nothing to sort — already tidy! ✨")
        return
    for source, target in moves:
        print(f"{'Moving' if do_it else 'Would move'}: {source.name} -> {target.parent.name}/")
        if do_it:
            target.parent.mkdir(exist_ok=True)
            source.rename(target)
    if not do_it:
        print("\nThat was only a preview. Run with --do-it to really move them.")


if __name__ == "__main__":
    main()
