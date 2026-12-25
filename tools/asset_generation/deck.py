"""Clears the old mirror and coral from the painted dhow deck by repeating its own planks."""
from pathlib import Path
from PIL import Image
path = Path(__file__).resolve().parents[2] / "assets/investigation/dhow.png"
im = Image.open(path).convert("RGBA")
im.paste(im.crop((120, 64, 152, 101)), (54, 64))
im.paste(im.crop((150, 78, 188, 109)), (278, 78))
im.save(path)
