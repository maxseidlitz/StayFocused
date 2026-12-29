#!/usr/bin/env python3
"""Zeilenabdeckung von Sources/Core aus dem JSON von `swift test --enable-code-coverage`."""
import json
import pathlib
import sys


def main(path):
    data = json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    covered = total = 0
    for entry in data["data"][0]["files"]:
        if "/Sources/Core/" not in entry["filename"]:
            continue
        lines = entry["summary"]["lines"]
        covered += lines["covered"]
        total += lines["count"]
        print(f"{lines['percent']:6.1f} %  {pathlib.Path(entry['filename']).name}")
    print(f"{100 * covered / max(total, 1):6.1f} %  Sources/Core gesamt")


main(sys.argv[1])
