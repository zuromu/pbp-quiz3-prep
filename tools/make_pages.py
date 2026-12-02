"""Builds the code pages and download zips for the site.

Run from the repo root after changing any mock code:
    python3 tools/make_pages.py
"""

import subprocess
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LANG = {".dart": "dart", ".py": "python", ".yaml": "yaml", ".txt": "text", ".md": "markdown"}

# (page path, page front matter, notes file or None, [(heading, folder, show filter)])
PAGES = [
    (
        "mock1/files.md",
        'title: "Mock 1: files"\nparent: Mock quizzes\nnav_order: 3',
        None,
        [("Flutter starter", "mock1/plant_tracker"), ("Backend", "mock1/backend")],
    ),
    (
        "mock2/files.md",
        'title: "Mock 2: files"\nparent: Mock quizzes\nnav_order: 4',
        None,
        [("Flutter starter", "mock2/workshop_hub"), ("Backend", "mock2/backend")],
    ),
    (
        "solutions/mock-1.md",
        'title: "Mock 1 solution"\nparent: Solutions\nnav_order: 1',
        "solutions/_notes/mock1.md",
        [("Solution code", "solutions/mock1/plant_tracker")],
    ),
    (
        "solutions/mock-2.md",
        'title: "Mock 2 solution"\nparent: Solutions\nnav_order: 2',
        "solutions/_notes/mock2.md",
        [("Solution code", "solutions/mock2/workshop_hub")],
    ),
]

ZIPS = {
    "downloads/mock1.zip": ["mock1/SOAL.md", "mock1/backend", "mock1/plant_tracker"],
    "downloads/mock2.zip": ["mock2/SOAL.md", "mock2/backend", "mock2/workshop_hub"],
    "downloads/solutions.zip": ["solutions/mock1/plant_tracker", "solutions/mock2/workshop_hub"],
}


def repo_files(folder):
    """Files git would commit (tracked or new, .gitignore respected)."""
    out = subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", folder],
        cwd=ROOT, capture_output=True, text=True, check=True,
    ).stdout.split()
    return sorted(f for f in out if (ROOT / f).is_file())


def shown(path):
    """Only the files a student writes or reads, not the generated platform folders."""
    p = Path(path)
    if p.suffix == ".py" or p.name in ("requirements.txt", "pubspec.yaml"):
        return True
    return p.suffix == ".dart" and any(part in ("lib", "test") for part in p.parts)


def code_section(heading, folder):
    lines = [f"## {heading}", ""]
    for f in filter(shown, repo_files(folder)):
        rel = f[len(folder) + 1:]
        text = (ROOT / f).read_text().rstrip()
        lines += [f"### `{rel}`", "", f"```{LANG.get(Path(f).suffix, 'text')}", text, "```", ""]
    return lines


def build_page(path, front, notes, sections):
    body = []
    if notes:
        body += [(ROOT / notes).read_text().rstrip(), ""]
    for heading, folder in sections:
        body += code_section(heading, folder)
    page = ["---", front, "---", "", "{% raw %}", *body, "{% endraw %}", ""]
    (ROOT / path).write_text("\n".join(page))
    print("wrote", path)


def build_zip(path, items):
    (ROOT / path).parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(ROOT / path, "w", zipfile.ZIP_DEFLATED) as z:
        for item in items:
            for f in repo_files(item):
                z.write(ROOT / f, f)
    print("wrote", path, (ROOT / path).stat().st_size // 1024, "KB")


if __name__ == "__main__":
    for page in PAGES:
        build_page(*page)
    for path, items in ZIPS.items():
        build_zip(path, items)
