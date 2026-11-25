#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""5 yeni uç mekanı için Selçuklu bordürlü 160x160 RGBA 2D bölge armaları üretir."""

from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
CIKTI = ROOT / "assets" / "ui" / "harita"

# gece_kapisi paleti
LACIVERT = (16, 23, 28, 240)
KAHVE = (48, 37, 31, 255)
KAYRAK = (88, 97, 106, 255)
ALTIN = (200, 138, 67, 255)
PARSOMEN = (230, 221, 198, 255)
KIZIL = (168, 58, 46, 255)


def yildiz_noktalari(cx: float, cy: float, r_dis: float, r_ic: float, kol: int = 8):
    pts = []
    for i in range(kol * 2):
        aci = math.radians(i * (180.0 / kol) - 90.0)
        r = r_dis if i % 2 == 0 else r_ic
        pts.append((cx + math.cos(aci) * r, cy + math.sin(aci) * r))
    return pts


def ciz_kervansaray(d: ImageDraw.ImageDraw):
    # Kemerli taç kapı ve kervan hilali
    d.rectangle([50, 74, 110, 116], fill=KAHVE, outline=ALTIN, width=3)
    d.pieslice([62, 54, 98, 94], 180, 360, fill=ALTIN)
    d.rectangle([68, 78, 92, 116], fill=LACIVERT, outline=PARSOMEN, width=2)
    d.arc([64, 34, 96, 56], 20, 200, fill=PARSOMEN, width=3)


def ciz_dergah(d: ImageDraw.ImageDraw):
    # Şifa kâsesi + yükselen kandil alevi
    d.polygon([(54, 86), (106, 86), (94, 112), (66, 112)], fill=KAHVE, outline=ALTIN, width=3)
    d.polygon([(80, 42), (94, 68), (80, 82), (66, 68)], fill=ALTIN, outline=PARSOMEN, width=2)
    d.line([(68, 116), (92, 116)], fill=PARSOMEN, width=3)


def ciz_tuzla(d: ImageDraw.ImageDraw):
    # Kristal tuz piramitleri ve göl dalgası
    d.polygon([(46, 102), (68, 62), (90, 102)], fill=PARSOMEN, outline=ALTIN, width=2)
    d.polygon([(76, 102), (96, 70), (114, 102)], fill=KAYRAK, outline=PARSOMEN, width=2)
    d.arc([44, 104, 80, 118], 0, 180, fill=ALTIN, width=3)
    d.arc([80, 104, 116, 118], 0, 180, fill=ALTIN, width=3)


def ciz_gecit(d: ImageDraw.ImageDraw):
    # İki taş kemer ve nehir akışı
    d.rectangle([42, 70, 118, 84], fill=KAHVE, outline=ALTIN, width=3)
    d.pieslice([48, 76, 78, 112], 180, 360, fill=LACIVERT)
    d.pieslice([82, 76, 112, 112], 180, 360, fill=LACIVERT)
    d.line([(44, 112), (116, 112)], fill=PARSOMEN, width=3)


def ciz_kizil_vadi(d: ImageDraw.ImageDraw):
    # Çapraz iki kılıç ve vadi yarığı
    d.polygon([(42, 106), (62, 54), (78, 106)], fill=KAHVE, outline=KIZIL, width=2)
    d.polygon([(82, 106), (98, 54), (118, 106)], fill=KAHVE, outline=KIZIL, width=2)
    d.line([(54, 112), (106, 48)], fill=PARSOMEN, width=4)
    d.line([(106, 112), (54, 48)], fill=ALTIN, width=4)


CIZICILER = {
    "kervansaray": ciz_kervansaray,
    "dergah": ciz_dergah,
    "tuzla": ciz_tuzla,
    "gecit": ciz_gecit,
    "kizil_vadi": ciz_kizil_vadi,
}


def uret() -> int:
    CIKTI.mkdir(parents=True, exist_ok=True)
    for ad, fn in CIZICILER.items():
        img = Image.new("RGBA", (160, 160), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        # Selçuklu 8 köşeli yıldız dış bordür
        d.polygon(yildiz_noktalari(80, 80, 76, 62, 8), fill=LACIVERT, outline=ALTIN, width=4)
        d.ellipse([22, 22, 138, 138], fill=LACIVERT, outline=KAYRAK, width=2)
        fn(d)
        yol = CIKTI / f"arma_{ad}.png"
        img.save(yol, "PNG")
        print("Uretildi:", yol.relative_to(ROOT).as_posix())
    return 0


if __name__ == "__main__":
    raise SystemExit(uret())
