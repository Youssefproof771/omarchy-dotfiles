#!/usr/bin/env python3
"""Rebuild denon.settings/pages.json (the palette's Settings search list).

Top-level pages come from the `// settings-page` headers in pages/*.qml.
ROUTES and ITEMS below are kept by hand: add a line when a page gains a route
or a control worth finding by name.
"""
import json, os, re, glob

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GROUPS = {"Look": 0, "Machine": 1}
ITEMS = {
    "appearance": [("Corners", ["radius", "rounding"]), ("Monospace font", ["font", "typeface"])],
    "controls": [("Sound mixer", ["audio", "volume", "mute"]), ("Brightness", ["display", "monitor"]),
                 ("Network", ["wi-fi", "ethernet"]), ("Bluetooth", ["pair", "devices"]),
                 ("Battery", ["power", "charge"])],
    "rail": [("Edge", ["left", "right", "top", "bottom"]), ("Rail movement", ["speed", "trail", "grip"])],
    "motion": [("Power saver", ["power", "preset"])],
}
ROUTES = [
    ("windows/material", "Windows › Material", ["glass", "opacity", "blur", "transparent", "glassy", "backdrop", "presets"]),
    ("windows/depth", "Windows › Depth", ["recess", "recessed", "raised", "flat", "shadow", "looks"]),
    ("windows/shape", "Windows › Shape", ["corners", "radius", "roundness", "rounding", "presets"]),
    ("motion/swipes", "Motion › Swipes", ["trackpad", "gestures", "fingers"]),
    ("motion/more", "Motion › More", ["workspace direction", "tricky tiles"]),
]

pages = []
for f in sorted(glob.glob(os.path.join(HERE, "pages", "*.qml"))):
    lines = open(f, encoding="utf-8").read().split("\n")
    if lines[0].strip() != "// settings-page":
        continue
    head = {}
    for line in lines[1:]:
        if not line.startswith("//"):
            break
        m = re.match(r"//\s?([a-zA-Z]+):\s*(.*)$", line)
        if m:
            head[m.group(1)] = m.group(2)
    pid = os.path.basename(f)[:-4]
    pages.append((GROUPS.get(head.get("group", ""), 9), int(head.get("order", 100)), pid, head))
pages.sort()

out = []
for _, _, pid, head in pages:
    entry = {"id": pid, "title": head["title"], "icon": head["icon"], "group": head["group"],
             "keywords": [k.strip() for k in head.get("keywords", "").split(",") if k.strip()]}
    if pid in ITEMS:
        entry["items"] = [{"title": t, "keywords": k} for t, k in ITEMS[pid]]
    out.append(entry)
    out.extend({"id": rid, "title": title, "keywords": kw} for rid, title, kw in ROUTES if rid.split("/")[0] == pid)

target = os.path.join(HERE, "pages.json")
tmp = target + ".tmp"
with open(tmp, "w", encoding="utf-8") as fh:
    fh.write(json.dumps({"version": 1, "pages": out}, indent=2, ensure_ascii=False) + "\n")
os.replace(tmp, target)
print(f"{len(out)} entries -> {target}")
