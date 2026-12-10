# Notebook skeleton
"""Turn src/NN_name.txt (cells marked with lines '#% Style') into json/NN_name.json for build.wl and test.wl."""
import io, json, glob, os, sys
os.makedirs("json", exist_ok=True)
for f in sorted(glob.glob("src/*.txt")):
    cells = []; style = None; buf = []
    for line in io.open(f, encoding="utf-8").read().split("\n"):
        if line.startswith("#% "):
            if style: cells.append([style, "\n".join(buf).strip("\n")])
            style = line[3:].strip(); buf = []
        else:
            buf.append(line)
    if style: cells.append([style, "\n".join(buf).strip("\n")])
    out = "json/" + os.path.basename(f)[:-4] + ".json"
    json.dump(cells, io.open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=0)
    print(out, len(cells), "cells,", sum(1 for c in cells if c[0] == "Input"), "input")
