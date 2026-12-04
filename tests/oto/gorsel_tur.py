#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Kapı Muhafızı — Pencereli Görsel ve Oynanış Turu Çalıştırıcısı
Godot'yu pencereli açar, ekran görüntülerini tests/oto/ekran/<tarih>/ altına alır
ve Kalfa öncesi/sonrası telemetri karşılaştırması yapar.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GODOT = Path(r"C:\Users\Ahmet\Desktop\Godot.exe")


def tur_calistir(klasor: Path, timeout_sn: int = 180) -> int:
    klasor.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env["TUR_KLASOR"] = str(klasor.relative_to(ROOT)).replace("\\", "/")
    cmd = [
        str(GODOT),
        "--path",
        ".",
        "--audio-driver",
        "Dummy",
        "tests/oto/gorsel_tur_kontrol.tscn",
    ]
    res = subprocess.run(cmd, cwd=str(ROOT), env=env, capture_output=True, text=True, timeout=timeout_sn)
    if res.stdout:
        print(res.stdout)
    if res.stderr:
        print(res.stderr, file=sys.stderr)
    return res.returncode


def karsilastir(once_dir: Path, sonra_dir: Path) -> int:
    once_json = json.loads((once_dir / "koylu_durumu.json").read_text(encoding="utf-8"))
    sonra_json = json.loads((sonra_dir / "koylu_durumu.json").read_text(encoding="utf-8"))
    once_map = {k["kare"]: k for k in once_json.get("kareler", [])}
    sonra_map = {k["kare"]: k for k in sonra_json.get("kareler", [])}
    satirlar = [
        f"Önce: {once_dir}",
        f"Sonra: {sonra_dir}",
        "",
        "| Kare | Önce Sayı | Sonra Sayı | Önce Ters Bakış (>90°) | Sonra Ters Bakış (>90°) | Önce Ayak Hata | Sonra Ayak Hata | Önce Taşma | Sonra Taşma |",
        "|---|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for ad in sorted(set(once_map) | set(sonra_map)):
        o = once_map.get(ad, {})
        s = sonra_map.get(ad, {})
        o_k = o.get("koyluler", [])
        s_k = s.get("koyluler", [])
        o_ters = sum(1 for x in o_k if float(x.get("bakis_fark_deg", 0.0)) > 90.0)
        s_ters = sum(1 for x in s_k if float(x.get("bakis_fark_deg", 0.0)) > 90.0)
        o_ayak = sum(1 for x in o_k if x.get("ayak_y") is not None and abs(float(x["ayak_y"])) > 0.08)
        s_ayak = sum(1 for x in s_k if x.get("ayak_y") is not None and abs(float(x["ayak_y"])) > 0.08)
        o_tasma = len(o.get("arayuz_tasmalari", []))
        s_tasma = len(s.get("arayuz_tasmalari", []))
        satirlar.append(
            f"| {ad} | {len(o_k)} | {len(s_k)} | {o_ters} | {s_ters} | {o_ayak} | {s_ayak} | {o_tasma} | {s_tasma} |"
        )
    print("\n".join(satirlar))
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--etiket", default="", help="Alt klasör etiketi (örn: ilk, sonra; boşsa doğrudan tarih klasörü)")
    parser.add_argument("--tarih", default=date.today().isoformat(), help="Tarih klasörü (YYYY-AA-GG)")
    parser.add_argument("--karsilastir", nargs=2, metavar=("ONCE", "SONRA"), help="İki koşu klasörünü karşılaştır")
    args = parser.parse_args()
    if args.karsilastir:
        return karsilastir(Path(args.karsilastir[0]), Path(args.karsilastir[1]))
    cikti = ROOT / "tests" / "oto" / "ekran" / args.tarih
    if args.etiket:
        cikti = cikti / args.etiket
    return tur_calistir(cikti)


if __name__ == "__main__":
    raise SystemExit(main())
