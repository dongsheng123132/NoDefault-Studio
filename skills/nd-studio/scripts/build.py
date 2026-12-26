"""Validate a NoDefault theme and optionally save its original bytes as a new .ndpack."""
import argparse
import json
from pathlib import Path
import unicodedata

ENAMEL = ("navy", "pine", "wine")
METAL = ("brass", "copper", "silver")


def unique(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError("duplicate field")
    return obj


def parse_style(raw, *, paper=False):
    if len(raw) > 2048:
        raise ValueError("style exceeds 2 KiB")
    style = json.loads(raw.decode(), object_pairs_hook=unique)
    keys = {"version", "title", "plate", "finish", "accent", "nightAccent"}
    if not isinstance(style, dict) or type(style.get("version")) is not int or style["version"] not in ((1, 2, 3, 4) if paper else (1, 2, 3)):
        raise ValueError("unsupported version")
    if style["version"] == 3:
        keys.update(("clockTap", "minuteGlow"))
        if (style.get("motif") != "twinGlow" or style.get("clockTap") not in ("movement","tubeTest")
                or style.get("minuteGlow") not in ("steady","ember")):
            raise ValueError("invalid clock behavior")
    if style["version"] == 4:
        keys.update(("composition", "surface", "opening"))
        for key, allowed in (("composition", ("estuary", "corona")), ("surface", ("ink", "foil")),
                             ("opening", ("rise", "set")), ("layout", ("standard",)), ("motif", ("lunar",))):
            if style.get(key) not in allowed:
                raise ValueError(key)
    if style["version"] >= 2:
        keys.update(("layout", "motion", "motif"))
        for key, allowed in (("layout", ("standard", "left", "right")),
                             ("motion", ("mechanical", "still")), ("motif", ("lunar", "twinGlow"))):
            if style.get(key) not in allowed:
                raise ValueError(key)
    if set(style) != keys:
        raise ValueError("unexpected theme fields")
    for key, limit in (("title", 24), ("plate", 12)):
        value = style[key]
        if (not isinstance(value, str) or not value.strip() or len(value) > limit
                or any(unicodedata.category(c) in ("Cc","Cf","Cs","Zl","Zp") for c in value)):
            raise ValueError(key)
    for key, choices in (("finish", (*ENAMEL, "onyx") if style["version"] >= 3 else ENAMEL), ("accent", METAL), ("nightAccent", ("moon", "amber"))):
        if not isinstance(style[key], str) or style[key] not in choices:
            raise ValueError(key)
    return style


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", nargs="?", type=Path)
    parser.add_argument("--validate", action="store_true")
    args = parser.parse_args()
    if args.validate == bool(args.output):
        parser.error("choose either --validate or a new .ndpack path")
    try:
        with args.source.open("rb") as src:
            data = src.read(2049)
        style = parse_style(data, paper=True)
        if args.output:
            if args.output.suffix != ".ndpack":
                raise ValueError("output must end in .ndpack")
            with args.output.open("xb") as dst:
                dst.write(data)
        print(json.dumps(dict(ok=True, version=style["version"])))
    except (ValueError, OSError, RecursionError) as error:
        parser.error(str(error))
