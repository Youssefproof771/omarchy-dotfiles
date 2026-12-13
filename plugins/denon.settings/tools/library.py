"""Read the installed theme library or the current theme's local media."""
import json
import os
from pathlib import Path
import re
import sys
import tomllib

HOME = Path.home()
CONFIG = HOME / ".config/omarchy"
CURRENT = HOME / ".local/state/omarchy/current"
OMARCHY = Path(os.environ.get("OMARCHY_PATH") or "/usr/share/omarchy")
SLUG = re.compile(r"[a-z0-9][a-z0-9_.-]*")
VIDEOS = {".mp4", ".m4v", ".mov", ".webm", ".mkv", ".avi"}
IMAGES = {".jpg", ".jpeg", ".png", ".gif", ".bmp", ".webp"}


def current_theme():
    try:
        name = (CURRENT / "theme.name").read_text().strip()
    except (OSError, UnicodeError):
        return ""
    return name if SLUG.fullmatch(name) else ""


def children(path):
    try:
        return sorted(path.iterdir(), key=lambda p: p.name.lower())
    except OSError:
        return []


def themes(active):
    merged = {}
    for base in (OMARCHY / "themes", CONFIG / "themes"):
        for path in children(base):
            if not SLUG.fullmatch(path.name) or not path.is_dir():
                continue
            try:
                colors = tomllib.loads((path / "colors.toml").read_text())
            except (OSError, ValueError):
                continue
            palette = merged.setdefault(path.name, {})
            for key in ("background", "foreground", "accent", "red", "yellow", "green", "blue"):
                value = colors.get(key)
                if isinstance(value, str) and re.fullmatch(r"#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?", value):
                    palette[key] = value[:7]
    for slug, palette in sorted(merged.items()):
        if "background" not in palette or "foreground" not in palette:
            continue
        accent = palette.get("accent", palette["foreground"])
        yield dict(name=slug.replace("-", " ").replace("_", " ").title(),
                   value=slug, current=slug == active, background=palette["background"],
                   foreground=palette["foreground"], accent=accent,
                   chips=[palette.get(k, accent) for k in ("red", "yellow", "green", "blue")])


def wallpapers(active):
    if not active:
        return
    try:
        current = (CURRENT / "background").resolve()
    except (RuntimeError, OSError):
        current = None
    seen = set()
    for base in (CONFIG / "backgrounds" / active, CURRENT / "theme/backgrounds"):
        for path in children(base):
            ext = path.suffix.lower()
            if ext not in IMAGES and ext not in VIDEOS:
                continue
            try:
                media = path.resolve(strict=True)
            except (RuntimeError, OSError):
                continue
            if media in seen or not media.is_file():
                continue
            seen.add(media)
            yield dict(name=path.stem, value=str(path), current=media == current,
                       video=ext in VIDEOS, url=path.as_uri())


if __name__ == "__main__":
    listing = {"theme": themes, "wallpaper": wallpapers}[sys.argv[1]]
    print(json.dumps(list(listing(current_theme()))))
