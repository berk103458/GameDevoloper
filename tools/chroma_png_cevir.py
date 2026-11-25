#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
#00FF00 yeşil arka planlı görselleri temiz RGBA PNG'ye çevirir ve hedef boyuta ölçekler.
Kullanım:
  python tools/chroma_png_cevir.py --girdi a.jpg --cikti assets/ui/kapi/a.png --boyut 512 640 --chroma
  python tools/chroma_png_cevir.py --girdi b.jpg --cikti assets/art/env/bolge/b.png --boyut 1920 1080
"""

from __future__ import annotations

import argparse
from pathlib import Path
from typing import Tuple

try:
    from PIL import Image
except ImportError as exc:
    raise SystemExit("Pillow (PIL) gerekli: pip install pillow") from exc


def chroma_anahtar_uygula(img: Image.Image) -> Image.Image:
    rgba = img.convert("RGBA")
    px = rgba.load()
    w, h = rgba.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            # Saf/yakın yeşil (#00FF00) arka plan tespiti ve yumuşak kenar despill
            yesil_fark = g - max(r, b)
            if g > 110 and yesil_fark > 35:
                if yesil_fark > 85:
                    px[x, y] = (0, 0, 0, 0)
                else:
                    yeni_a = int(max(0, min(255, 255 * (1.0 - (yesil_fark - 35) / 50.0))))
                    yeni_g = min(g, max(r, b))
                    px[x, y] = (r, yeni_g, b, yeni_a)
    return rgba


def donustur(girdi: Path, cikti: Path, boyut: Tuple[int, int], chroma: bool) -> None:
    cikti.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(girdi) as img:
        if chroma:
            son = chroma_anahtar_uygula(img)
            son = son.resize(boyut, Image.Resampling.LANCZOS)
        else:
            son = img.convert("RGB").resize(boyut, Image.Resampling.LANCZOS)
        son.save(cikti, format="PNG")
    print(f"[OK] {cikti} ({boyut[0]}x{boyut[1]}, chroma={chroma})")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--girdi", type=Path, required=True)
    ap.add_argument("--cikti", type=Path, required=True)
    ap.add_argument("--boyut", type=int, nargs=2, required=True)
    ap.add_argument("--chroma", action="store_true")
    args = ap.parse_args()
    donustur(args.girdi, args.cikti, (args.boyut[0], args.boyut[1]), args.chroma)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
