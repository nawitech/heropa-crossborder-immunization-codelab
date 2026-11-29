#!/usr/bin/env python3
"""Turns heropa-intro.md into HTML to paste into a Heropa course.

The Heropa course carries two sections, Overview and Get set up. Everything
after that is done in the Editor, where the guide shows course-manual.md one
step at a time, so the manual is not converted here.

Heropa's editor keeps inline styles and drops classes and stylesheets, so
every style is written on the element itself. The output goes to heropa-html,
as one whole page and as one file for each section.

Run it from the repository root after every change to heropa-intro.md.

    python3 tools/manual-to-html.py

It needs the markdown-it-py package, which Ubuntu ships as
python3-markdown-it.
"""

import base64
import html
import pathlib
import re
import shutil
import sys

from markdown_it import MarkdownIt

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = ROOT / "heropa-intro.md"
OUT = ROOT / "heropa-html"

TABLE = "border-collapse: collapse; width: 100%; margin-bottom: 16px;"
TH = "border: 1px solid #4b3a8c; padding: 8px; text-align: left; background: #4b3a8c; color: #ffffff;"
TD = "border: 1px solid #333; padding: 8px;"
PRE = "background: #f6f8fa; border: 1px solid #ddd; padding: 12px; overflow-x: auto; white-space: pre;"
# Heropa's own stylesheet lets text inside code wrap, which joins the lines of
# a block into one. Saying it again on the code element keeps the line breaks.
CODE = "white-space: pre; font-family: monospace;"
IMG = "max-width: 100%; height: auto; border: 1px solid #ddd;"
NOTE = "border-left: 4px solid #4a90d9; background: #eef5fc; padding: 8px 12px;"
DONE = "border-left: 4px solid #2e7d32; background: #e8f5e9; padding: 8px 12px;"

# A paragraph that opens with a bold sentence is a callout. These openings get
# the green style. Any other gets the blue one.
GREEN = ("Your lab is ready, and the steps are in the Editor.",)


def plain(fragment):
    """The text of an HTML fragment, without tags or entities."""
    return html.unescape(re.sub(r"<[^>]+>", "", fragment)).strip()


def convert(markdown):
    page = MarkdownIt("commonmark", {"html": False}).enable("table").render(markdown)

    # Headings are bold already, and Heropa numbers nothing by itself, so the
    # text stays as written.
    titles = set()
    for match in re.finditer(r"<h[1-6]>(.*?)</h[1-6]>", page):
        title = plain(match.group(1))
        titles.add(title)
        titles.add(re.sub(r"^\d+\.\s+", "", title))

    # A paragraph that is one bold line and nothing else is a small heading.
    page = re.sub(r"<p><strong>((?:(?!</strong>).)*)</strong></p>", r"<h4>\1</h4>", page)

    # A paragraph that opens with a bold sentence is a callout.
    def callout(match):
        style = DONE if plain(match.group(1)) in GREEN else NOTE
        return f'<p style="{style}"><strong>{match.group(1)}</strong> '

    page = re.sub(r"<p><strong>((?:(?!</strong>).)*\.)</strong> ", callout, page)

    # Bold marks things to click. The name of another section is a reference,
    # which goes in italics.
    def reference(match):
        if plain(match.group(1)) in titles:
            return f"<em>{match.group(1)}</em>"
        return match.group(0)

    page = re.sub(r"<strong>((?:(?!</strong>).)*)</strong>", reference, page)

    page = page.replace("<table>", f'<table style="{TABLE}">')
    page = re.sub(r"<th(?: style=\"[^\"]*\")?>", f'<th style="{TH}">', page)
    page = re.sub(r"<td(?: style=\"[^\"]*\")?>", f'<td style="{TD}">', page)
    page = re.sub(r"<pre><code(?: class=\"[^\"]*\")?>", f'<pre style="{PRE}"><code style="{CODE}">', page)

    # The diagram and the logo are files that sit in guide-images. Heropa has no
    # place to host them, so each one is written into the page as a data address.
    def picture(match):
        name = pathlib.Path(match.group(1)).name
        data = base64.b64encode((ROOT / "guide-images" / name).read_bytes()).decode()
        kind = "svg+xml" if name.endswith(".svg") else "png"
        return f'<img src="data:image/{kind};base64,{data}" {match.group(2)}'

    page = re.sub(r'<img src="images/([^"]+)" ([^>]*?)(?= ?/?>)', picture, page)
    page = re.sub(r"<img ([^>]*?) ?/?>", rf'<img \1 style="{IMG}" />', page)
    return page


# Heading colours from the Open Health Stack identity: the top level is the
# deep purple, the second level the logo purple, the third its teal.
HEADINGS = {"h1": "#4b3a8c", "h2": "#625cab", "h3": "#43799b", "h4": "#413b75"}


def paint(page):
    """Writes the heading colours on the elements. Done last, because the
    section split looks for a bare <h2>."""
    for tag, colour in HEADINGS.items():
        page = page.replace(f"<{tag}>", f'<{tag} style="color: {colour};">')
    return page


def slug(title):
    return re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")


def main():
    page = convert(SOURCE.read_text(encoding="utf-8"))

    if OUT.exists():
        shutil.rmtree(OUT)
    (OUT / "sections").mkdir(parents=True)
    (OUT / "lab-guide.html").write_text(paint(page), encoding="utf-8")

    # One file for each part that starts at a second level heading. The part
    # before the first one holds the logo, the title and the opening
    # paragraphs. It joins the first section, so the course starts with an
    # Overview that carries the introduction.
    parts = [part for part in re.split(r"(?=<h2>)", page) if part.strip()]
    if len(parts) > 1 and not parts[0].lstrip().startswith("<h2>"):
        parts[1] = parts[0].rstrip() + "\n" + parts[1]
        parts = parts[1:]
    for number, part in enumerate(parts):
        heading = re.search(r"<h2>(.*?)</h2>", part)
        title = re.sub(r"^\d+\.\s+", "", plain(heading.group(1)))
        name = f"{number:02d}-{slug(title)}.html"
        (OUT / "sections" / name).write_text(paint(part.strip()) + "\n", encoding="utf-8")
        print(f"  sections/{name}")

    print(f"Wrote {OUT.relative_to(ROOT)}/lab-guide.html and {len(parts)} sections")


if __name__ == "__main__":
    sys.exit(main())
