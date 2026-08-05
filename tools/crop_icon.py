"""Zazna in tesno obreže kvadratno ikono iz slike z zamegljenim ozadjem.
Ikona ima ostre detajle -> stolpci/vrstice z veliko robov pripadajo ikoni."""
import os
from PIL import Image, ImageFilter

VIR = os.path.expanduser(
    r"~\Downloads\Gemini_Generated_Image_jyurpajyurpajyur.png")
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "icon")
os.makedirs(OUT, exist_ok=True)

img = Image.open(VIR).convert("RGB")
W, H = img.size

robovi = img.convert("L").filter(ImageFilter.FIND_EDGES)
px = robovi.load()

# štej samo MOČNE robove (ostri detajli ikone), ne šibkih iz zamegljenega ozadja
PRAG_PIKSEL = 130
ROB = 5  # prezri umeten rob, ki ga naredi FIND_EDGES po obodu
stolpci = [0] * W
vrstice = [0] * H
for y in range(ROB, H - ROB):
    for x in range(ROB, W - ROB):
        if px[x, y] > PRAG_PIKSEL:
            stolpci[x] += 1
            vrstice[y] += 1


def obseg(proj, prag_delez=0.10):
    naj = max(proj)
    prag = max(2, naj * prag_delez)
    idx = [i for i, v in enumerate(proj) if v > prag]
    return idx[0], idx[-1]


al, ar = obseg(stolpci)
at, ab = obseg(vrstice)
print("Umetnina:", (al, at, ar, ab))

# Panel ikone (rounded square) — fiksne koordinate za to sliko.
L, T, STRAN = 402, 92, 560
izsek = img.crop((L, T, L + STRAN, T + STRAN)).resize((1024, 1024), Image.LANCZOS)

# Polna ikona + ozadje za adaptive = izsek; ospredje = prosojno
# (Android masko naredi sam, kar počisti robove).
izsek.save(os.path.join(OUT, "icon.png"))
izsek.save(os.path.join(OUT, "icon_background.png"))
Image.new("RGBA", (1024, 1024), (0, 0, 0, 0)).save(
    os.path.join(OUT, "icon_foreground.png"))
print("Ikone shranjene v", os.path.abspath(OUT))
