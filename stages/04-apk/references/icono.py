"""Ícono de launcher: un dado marfil sobre paño verde.

No bloqueante. Si PIL no está o algo falla, queda el ícono default de Flutter.
"""
import os
from PIL import Image, ImageDraw

PANO = (14, 59, 46)
PANO_CLARO = (20, 81, 61)
MARFIL = (243, 234, 216)
DORADO = (217, 167, 65)

DENS = {
    "mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192,
}
BASE = 512

img = Image.new("RGB", (BASE, BASE), PANO)
d = ImageDraw.Draw(img)

# Viñeta suave de paño.
d.ellipse([-BASE * 0.15, -BASE * 0.15, BASE * 1.15, BASE * 1.15], fill=PANO_CLARO)
d.ellipse([BASE * 0.06, BASE * 0.06, BASE * 0.94, BASE * 0.94], fill=PANO)

# El dado.
m = BASE * 0.20
d.rounded_rectangle([m, m, BASE - m, BASE - m], radius=int(BASE * 0.10), fill=MARFIL)

# Cinco puntos: los 5 dados del juego.
cx = cy = BASE / 2
off = BASE * 0.135
r = BASE * 0.043
for px, py in [(cx - off, cy - off), (cx + off, cy - off), (cx, cy),
               (cx - off, cy + off), (cx + off, cy + off)]:
    color = DORADO if (px, py) == (cx, cy) else PANO
    d.ellipse([px - r, py - r, px + r, py + r], fill=color)

root = "android/app/src/main/res"
for dens, size in DENS.items():
    outdir = os.path.join(root, f"mipmap-{dens}")
    os.makedirs(outdir, exist_ok=True)
    img.resize((size, size), Image.LANCZOS).save(
        os.path.join(outdir, "ic_launcher.png")
    )
print("iconos ok")
