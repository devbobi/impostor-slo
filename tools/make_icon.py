"""Generira ikono 'Družabne igre' — vesele jagode na veselem gradientu."""
import math
import os
from PIL import Image, ImageDraw

S = 1024
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "icon")
os.makedirs(OUT, exist_ok=True)

# Vesel, topel gradient (rumena -> roza), da rdeče jagode izstopajo.
C_TOP = (255, 209, 102)
C_BOT = (255, 94, 138)

RDECA = (232, 42, 66)
RDECA_TEMNA = (200, 26, 52)
ZELENA = (60, 180, 88)
ZELENA_TEMNA = (42, 150, 70)
SEME = (255, 226, 120)


def vgradient(size, c1, c2):
    img = Image.new("RGB", (size, size))
    d = ImageDraw.Draw(img)
    for y in range(size):
        t = y / (size - 1)
        d.line([(0, y), (size, y)], fill=(
            int(c1[0] + (c2[0] - c1[0]) * t),
            int(c1[1] + (c2[1] - c1[1]) * t),
            int(c1[2] + (c2[2] - c1[2]) * t),
        ))
    return img


def strawberry(size, with_face=True):
    """Nariše veselo jagodo na prosojno platno velikosti size."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = size
    cx = s * 0.5

    # --- telo (silhueta) na masko ---
    mask = Image.new("L", (size, size), 0)
    md = ImageDraw.Draw(mask)
    r = s * 0.30
    y_ramen = s * 0.44
    lx, rx = cx - r * 0.72, cx + r * 0.72
    bottom = (cx, s * 0.92)
    md.ellipse([lx - r, y_ramen - r, lx + r, y_ramen + r], fill=255)
    md.ellipse([rx - r, y_ramen - r, rx + r, y_ramen + r], fill=255)
    md.polygon([(lx - r, y_ramen), (rx + r, y_ramen), bottom], fill=255)
    md.ellipse([bottom[0] - s * 0.06, bottom[1] - s * 0.06,
                bottom[0] + s * 0.06, bottom[1] + s * 0.06], fill=255)

    # zapolni telo rdeče
    telo = Image.new("RGBA", (size, size), (*RDECA, 255))
    img = Image.composite(telo, img, mask)
    d = ImageDraw.Draw(img)

    # rahla senca na dnu (temnejša rdeča)
    senca = Image.new("L", (size, size), 0)
    sd = ImageDraw.Draw(senca)
    sd.ellipse([cx - r, s * 0.6, cx + r, s * 0.98], fill=90)
    senca = Image.composite(senca, Image.new("L", (size, size), 0), mask)
    temna = Image.new("RGBA", (size, size), (*RDECA_TEMNA, 255))
    img.paste(temna, (0, 0), senca)
    d = ImageDraw.Draw(img)

    # semena (majhne rumene kapljice v mrežasti razporeditvi)
    px = mask.load()
    for row in range(6):
        yy = y_ramen - r * 0.4 + row * (s * 0.095)
        zamik = (s * 0.05) if row % 2 else 0
        for col in range(-3, 4):
            xx = cx + col * (s * 0.085) + zamik
            if 0 <= int(xx) < size and 0 <= int(yy) < size and px[int(xx), int(yy)] > 0:
                d.ellipse([xx - s * 0.014, yy - s * 0.022,
                           xx + s * 0.014, yy + s * 0.022], fill=SEME)

    # --- listi (zeleni) na vrhu ---
    top = (cx, s * 0.40)
    for kot, dolz in [(-70, 0.16), (-35, 0.19), (0, 0.20), (35, 0.19), (70, 0.16)]:
        a = math.radians(kot - 90)
        konica = (top[0] + math.cos(a) * s * dolz,
                  top[1] + math.sin(a) * s * dolz)
        b = math.radians(kot - 90 + 22)
        c = math.radians(kot - 90 - 22)
        w = s * 0.075
        p1 = (top[0] + math.cos(b) * w, top[1] + math.sin(b) * w)
        p2 = (top[0] + math.cos(c) * w, top[1] + math.sin(c) * w)
        d.polygon([p1, konica, p2], fill=ZELENA)
    d.ellipse([cx - s * 0.05, top[1] - s * 0.05,
               cx + s * 0.05, top[1] + s * 0.05], fill=ZELENA_TEMNA)
    # pecelj
    d.rectangle([cx - s * 0.018, s * 0.30, cx + s * 0.018, s * 0.40],
                fill=ZELENA_TEMNA)

    if with_face:
        oy = s * 0.60
        eo = s * 0.085  # razmik oči
        er = s * 0.045
        for ex in (cx - eo, cx + eo):
            d.ellipse([ex - er, oy - er, ex + er, oy + er], fill=(255, 255, 255, 255))
            d.ellipse([ex - er * 0.5, oy - er * 0.4,
                       ex + er * 0.5, oy + er * 0.6], fill=(30, 20, 25, 255))
        # ličke
        for ex in (cx - eo * 1.7, cx + eo * 1.7):
            d.ellipse([ex - s * 0.03, oy + s * 0.03,
                       ex + s * 0.03, oy + s * 0.07], fill=(255, 130, 150, 160))
        # nasmeh
        d.arc([cx - s * 0.06, oy + s * 0.02, cx + s * 0.06, oy + s * 0.11],
              start=15, end=165, fill=(60, 20, 30, 255), width=max(3, int(s * 0.012)))

    return img


def sestavi(size, s1, s2):
    """Postavi dve jagodi (velika spredaj, manjša zadaj)."""
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    # manjša zadaj (levo zgoraj)
    mala = strawberry(int(size * 0.62), with_face=True)
    layer.alpha_composite(mala, (int(size * 0.04), int(size * 0.16)))
    # velika spredaj (desno spodaj)
    velika = strawberry(int(size * 0.74), with_face=True)
    layer.alpha_composite(velika, (int(size * 0.30), int(size * 0.24)))
    return layer


bg = vgradient(S, C_TOP, C_BOT)

# polna ikona
full = bg.convert("RGBA")
full.alpha_composite(sestavi(S, 0.74, 0.62))
full.convert("RGB").save(os.path.join(OUT, "icon.png"))

# ozadje za adaptive
bg.save(os.path.join(OUT, "icon_background.png"))

# ospredje za adaptive (jagode, nekoliko manjše zaradi varne cone)
fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
jagode = sestavi(int(S * 0.86), 0.74, 0.62)
fg.alpha_composite(jagode, (int(S * 0.07), int(S * 0.07)))
fg.save(os.path.join(OUT, "icon_foreground.png"))

print("OK ->", os.path.abspath(OUT))
