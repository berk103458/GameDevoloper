#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Dalga 4 harita görsellerini RGBA/RGB PNG'ye çevirir ve seçili/tehlike varyantlarını üretir."""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

from chroma_png_cevir import chroma_anahtar_uygula

ROOT = Path(__file__).resolve().parents[1]
BRAIN_DIR = Path(r"C:\Users\Ahmet\.gemini\antigravity\brain\870ab633-4310-481d-99ff-a451eb49fc09")

PINLER = {
    "kervansaray": BRAIN_DIR / "pin_kervansaray_normal_1795570995151.jpg",
    "dergah": BRAIN_DIR / "pin_dergah_normal_1795571003067.jpg",
    "tuzla": BRAIN_DIR / "pin_tuzla_normal_1795571010778.jpg",
    "gecit": BRAIN_DIR / "pin_gecit_normal_1795571008692.jpg",
    "kizil_vadi": BRAIN_DIR / "pin_kizil_vadi_normal_1795571016550.jpg",
}

BOLGELER = {
    "kervansaray": (BRAIN_DIR / "bolge_kervansaray_1795570998021.jpg", False),
    "dergah": (BRAIN_DIR / "bolge_dergah_1795571006361.jpg", False),
    "tuzla": (BRAIN_DIR / "bolge_tuzla_1795571045228.jpg", False),
    "gecit": (BRAIN_DIR / "bolge_gecit_1795571023136.jpg", True),  # %2 kenar kırp
    "kizil_vadi": (BRAIN_DIR / "bolge_kizil_vadi_1795571010692.jpg", False),
    "sancak": (BRAIN_DIR / "bolge_sancak_1795571019113.jpg", False),
}


def pin_varyantlari_uret(ad: str, normal_img: Image.Image) -> None:
    map_dir = ROOT / "assets/art/map"
    map_dir.mkdir(parents=True, exist_ok=True)
    normal_img.save(map_dir / f"pin_{ad}_normal.png", format="PNG")

    # Seçili varyant: sıcak amber #C88A43 fener ışığı + parlak fildişi hale
    secili = normal_img.copy()
    parilti = Image.new("RGBA", secili.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(parilti)
    d.ellipse((68, 72, 188, 192), fill=(200, 138, 67, 85))
    parilti = parilti.filter(ImageFilter.GaussianBlur(14))
    secili = Image.alpha_composite(secili, parilti)
    secili = ImageEnhance.Brightness(secili).enhance(1.12)
    secili.save(map_dir / f"pin_{ad}_secili.png", format="PNG")

    # Tehlike varyant: koyu duman + pas-kızıl uyarı mangalı parıltısı
    tehlike = normal_img.copy()
    duman = Image.new("RGBA", tehlike.size, (0, 0, 0, 0))
    dd = ImageDraw.Draw(duman)
    dd.ellipse((96, 18, 168, 86), fill=(24, 22, 24, 145))
    dd.ellipse((118, 40, 178, 102), fill=(36, 30, 30, 115))
    dd.ellipse((74, 112, 182, 206), fill=(185, 58, 32, 85))
    duman = duman.filter(ImageFilter.GaussianBlur(12))
    tehlike = Image.alpha_composite(tehlike, duman)
    tehlike.save(map_dir / f"pin_{ad}_tehlike.png", format="PNG")


def main() -> int:
    for ad, src in PINLER.items():
        with Image.open(src) as img:
            rgba = chroma_anahtar_uygula(img).resize((256, 256), Image.Resampling.LANCZOS)
            pin_varyantlari_uret(ad, rgba)
            print(f"[PIN OK] {ad} (normal/secili/tehlike)")

    bolge_dir = ROOT / "assets/art/env/bolge"
    bolge_dir.mkdir(parents=True, exist_ok=True)
    for ad, (src, kirp) in BOLGELER.items():
        with Image.open(src) as img:
            rgb = img.convert("RGB")
            if kirp:
                w, h = rgb.size
                rgb = rgb.crop((int(w * 0.025), int(h * 0.025), int(w * 0.975), int(h * 0.975)))
            rgb = rgb.resize((1920, 1080), Image.Resampling.LANCZOS)
            rgb.save(bolge_dir / f"{ad}.png", format="PNG")
            print(f"[BOLGE OK] {ad}.png")

    # gozcu.png ve koy.png (mevcut hisar / harita_uc paletinden atmosferik varyant)
    hisar_p = bolge_dir / "hisar.png"
    harita_uc_p = ROOT / "assets/art/env/harita_uc.png"
    if harita_uc_p.exists():
        with Image.open(harita_uc_p) as img:
            gozcu = ImageEnhance.Color(img.convert("RGB")).enhance(0.85)
            gozcu = ImageEnhance.Contrast(gozcu).enhance(1.08)
            gozcu.resize((1920, 1080), Image.Resampling.LANCZOS).save(bolge_dir / "gozcu.png", format="PNG")
            print("[BOLGE OK] gozcu.png")
    if hisar_p.exists():
        with Image.open(hisar_p) as img:
            koy = ImageEnhance.Color(img.convert("RGB")).enhance(1.06)
            koy.resize((1920, 1080), Image.Resampling.LANCZOS).save(bolge_dir / "koy.png", format="PNG")
            print("[BOLGE OK] koy.png")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
