#!/usr/bin/env python3
"""Prüft site/index.html: Übersetzungen vollständig, lokale Bilder in docs/ vorhanden."""
import itertools
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LANGUAGES = ("en", "de", "tr")
ENTRY = r"\s*\w+\s*:\s*'(?:\\.|[^'\\])*'\s*,?"


def translation_keys(html, lang):
    block = re.search(r"\b%s\s*:\s*\{((?:%s)*)\s*\}" % (lang, ENTRY), html)
    if not block:
        sys.exit(f"translation object '{lang}' not found or not parseable")
    return set(re.findall(r"(\w+)\s*:\s*'(?:\\.|[^'\\])*'", block.group(1)))


def missing_translations(html):
    used = set(re.findall(r'\bdata-i="([^"]+)"', html))
    for lang in ("de", "tr"):
        for key in sorted(used - translation_keys(html, lang)):
            yield f"missing '{lang}' translation for data-i=\"{key}\""


def image_paths(html):
    shots = re.findall(r'\bdata-shot="([^"]+)"', html)
    for path in re.findall(r"""(?<![\w-])img/[\w${}./-]+\.(?:png|jpg|svg)""", html):
        if "${" not in path:
            yield path
            continue
        for lang, shot in itertools.product(LANGUAGES, shots):
            yield path.replace("${lang}", lang).replace("${shot}", shot)


def missing_images(html):
    # pages.yml kopiert docs/screenshots/* und einzelne Dateien aus docs/ nach img/
    for path in sorted(set(image_paths(html))):
        name = path[len("img/"):]
        folder = ROOT / "docs" / "screenshots" if "/" in name else ROOT / "docs"
        if not (folder / name).is_file():
            yield f"image {path} not found in {folder.relative_to(ROOT)}/"


def script_errors(html):
    # Ein Syntaxfehler legt Sprachumschalter und Demo still
    if not shutil.which("node"):
        print("node missing: script syntax not checked")
        return
    for script in re.findall(r"<script>(.*?)</script>", html, re.S):
        result = subprocess.run(["node", "--check", "-"], input=script, text=True, capture_output=True)
        if result.returncode != 0:
            error = next((line for line in result.stderr.splitlines() if "Error" in line), "syntax error")
            yield f"<script> does not parse: {error}"


def main():
    html = (ROOT / "site" / "index.html").read_text(encoding="utf-8")
    problems = [*script_errors(html), *missing_translations(html), *missing_images(html)]
    for problem in problems:
        print(problem)
    if problems:
        sys.exit(1)
    print(f"website ok: {len(set(image_paths(html)))} images, translations complete")


main()
