"""Collects every line a player can see into build/text.csv (key, source, en), ready for a translator.
The game already passes all of it through tr(), with the English as the key. A finished CSV goes in as a Godot translation.
Right-to-left text needs a new bitmap font and a mirrored notebook first: see docs/architecture.md."""
import csv, json, re
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]; found = {}
def add(text, where):
    text = text.replace('\\"', '"').strip()
    if re.search(r"[A-Za-z]{2}", text) and not re.fullmatch(r"[a-z0-9_:/.%]+", text): found.setdefault(text, where)
for path in sorted((ROOT / "scripts/story").rglob("*.gd")):
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if line.lstrip().startswith("#"): continue
        for text in re.findall(r'"((?:[^"\\]|\\.)*)"', line):
            if "res://" in text or "user://" in text: continue
            speaker = re.match(r"^([a-z_]*(?::[a-z]+)?)\|", text); add(text[speaker.end():] if speaker else text, f"{path.stem}:{number}" + (f" {speaker[1]}" if speaker and speaker[1] else ""))
def walk(value, where):
    if isinstance(value, dict):
        for key, item in value.items():
            if key not in ("id", "a", "b", "any", "art", "face", "voice", "when"): walk(item, f"{where}.{key}")
    elif isinstance(value, list):
        for item in value: walk(item, where)
    elif isinstance(value, str): add(re.sub(r"^[a-z_]*(?::[a-z]+)?\|", "", value), where)
for name in ("people", "journal", "links", "small_talk"): walk(json.loads((ROOT / f"data/story/{name}.json").read_text(encoding="utf-8")), name)
out = ROOT / "build/text.csv"; out.parent.mkdir(exist_ok=True)
with out.open("w", newline="", encoding="utf-8") as stream: csv.writer(stream).writerows([("key", "where", "en")] + [(t, w, t) for t, w in found.items()])
print(f"{len(found)} lines, {sum(len(t.split()) for t in found)} words in {out.relative_to(ROOT)}")
