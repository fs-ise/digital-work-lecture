"""Collect the slides marked as "must learn" into slides/00_learn_markers.qmd.

A slide is marked by the `.must_learn` class on its heading, e.g. `## Title {.must_learn}`.
Slides are grouped by deck (subtitle and title from the deck's front matter).

Run from the repository root:

    python scripts/extract_marked_slides.py
"""

import re
from pathlib import Path

import yaml

SLIDES_DIR = Path("slides")
OUTPUT_FILE = SLIDES_DIR / "00_learn_markers.qmd"
SKIP = {"00-orga.qmd", OUTPUT_FILE.name}
REPO_URL = "https://github.com/fs-ise/digital-work-lecture"

HEADER = f"""---
aliases:
- ../output/00_learn_markers.html
pagetitle: Learn Markers
footer: '[♻️]({REPO_URL}/issues/new?template=Blank+issue){{target="_blank"}} [🛠️]({REPO_URL}/edit/main/{OUTPUT_FILE.as_posix()}){{target="_blank"}}'
---
"""

SLIDE_START = re.compile(r"^(## |---\s*$)")
MUST_LEARN = re.compile(r"^## .*\{[^}]*\.must_learn\b[^}]*\}\s*$")


def split_front_matter(text: str) -> tuple[dict, str]:
    if not text.startswith("---\n"):
        return {}, text
    front, body = text[4:].split("\n---\n", 1)
    return yaml.safe_load(front) or {}, body


def split_slides(body: str) -> list[str]:
    """Split a revealjs body at slide boundaries, ignoring code blocks and HTML comments."""
    slides, current = [], []
    in_code = in_comment = False
    for line in body.split("\n"):
        if not in_comment and re.match(r"^\s*(```|~~~)", line):
            in_code = not in_code
        if not in_code and not in_comment and SLIDE_START.match(line) and current:
            slides.append("\n".join(current))
            current = []
        current.append(line)
        if not in_code:
            if "<!--" in line and "-->" not in line.split("<!--")[-1]:
                in_comment = True
            elif in_comment and "-->" in line:
                in_comment = False
    if current:
        slides.append("\n".join(current))
    return slides


def deck_label(front: dict, path: Path) -> str:
    title = front.get("title") or front.get("pagetitle") or path.stem
    return f"{front['subtitle']}: {title}" if front.get("subtitle") else str(title)


def slugify(label: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", label.lower()).strip("-")


def collect() -> dict[str, list[str]]:
    marked: dict[str, list[str]] = {}
    for path in sorted(SLIDES_DIR.glob("*.qmd")):
        if path.name in SKIP:
            continue
        front, body = split_front_matter(path.read_text(encoding="utf-8"))
        slides = [s.strip("\n") for s in split_slides(body) if MUST_LEARN.match(s.lstrip("\n").split("\n", 1)[0])]
        if slides:
            marked[deck_label(front, path)] = slides
    return marked


def write(marked: dict[str, list[str]]) -> None:
    parts = [HEADER, "## Table of Contents", ""]
    parts += [f"- [{label}](#/{slugify(label)})" for label in marked]
    for label, slides in marked.items():
        parts += ["", f"# {label} {{#{slugify(label)}}}", ""]
        parts += ["\n\n".join(slides)]
    OUTPUT_FILE.write_text("\n".join(parts) + "\n", encoding="utf-8")


if __name__ == "__main__":
    marked = collect()
    write(marked)
    print(f"Extracted {sum(len(s) for s in marked.values())} slides from {len(marked)} decks into {OUTPUT_FILE}")
