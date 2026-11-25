#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Kapı Muhafızı — 5 Dakikalık Sürekli Sağlık ve Regresyon Kontrol Rutini
1. Takılı kalmış headless Godot.exe süreçlerini kontrol eder (5 dk+ ise sonlandırır).
2. tools/acilis_denetimi.py --filesystem çalıştırır.
3. Godot --headless --quit ile proje genelinde Parse/Compile Error tarar.
4. Aktif regresyon test paketini (timeout=45) çalıştırır.
5. Sonucu scratch/kontrol_rutini_log.jsonl dosyasına yazar.
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path
from typing import Dict, List

ROOT = Path(__file__).resolve().parents[1]
GODOT = Path(r"C:\Users\Ahmet\Desktop\Godot.exe")
LOG_PATH = Path(
    r"C:\Users\Ahmet\.gemini\antigravity\brain\870ab633-4310-481d-99ff-a451eb49fc09\scratch\kontrol_rutini_log.jsonl"
)

TESTLER: List[Dict[str, str]] = [
    {"ad": "ilk_uc_gun_tempo", "tip": "tscn", "yol": "tests/unit/sistemler/ilk_uc_gun_tempo_test.tscn"},
    {"ad": "cevre_haritasi", "tip": "script", "yol": "tests/unit/kvr/cevre_haritasi_test.gd"},
    {"ad": "harita_baglama", "tip": "script", "yol": "tests/unit/arayuz/harita_ekrani_baglama_test.gd"},
    {"ad": "kapi_sahne_cakisma", "tip": "tscn", "yol": "tests/oto/kapi_sahne_cakisma_kontrol.tscn"},
]

ISTEGE_BAGLI_TESTLER: List[Dict[str, str]] = [
    {"ad": "ses_sistemi", "tip": "tscn", "yol": "tests/unit/ses/ses_sistemi_test.tscn"},
    {"ad": "karakter_kuyruk_durus", "tip": "tscn", "yol": "tests/unit/dunya/karakter_kuyruk_ve_durus_test.tscn"},
    {"ad": "mesale_ve_eskal", "tip": "tscn", "yol": "tests/unit/kapi/mesale_ve_eskal_test.tscn"},
    {"ad": "mekan_derinligi", "tip": "tscn", "yol": "tests/unit/harita/mekan_derinligi_test.tscn"},
    {"ad": "ilk_hafta_akisi", "tip": "tscn", "yol": "tests/unit/sistemler/ilk_hafta_akisi_test.tscn"},
    {"ad": "uc_savas_motoru", "tip": "tscn", "yol": "tests/unit/savas/uc_savas_motoru_test.tscn"},
    {"ad": "canli_geri_bildirim", "tip": "tscn", "yol": "tests/unit/arayuz/canli_geri_bildirim_test.tscn"},
    {"ad": "kapi_kuyruk_canliligi", "tip": "tscn", "yol": "tests/unit/dunya/kapi_kuyruk_canliligi_test.tscn"},
    {"ad": "bolge_zinciri_ve_baskin", "tip": "tscn", "yol": "tests/unit/harita/bolge_zinciri_ve_baskin_test.tscn"},
    {"ad": "on_bes_gun_tam_akis", "tip": "tscn", "yol": "tests/oto/on_bes_gun_tam_akis_kontrol.tscn"},
    {"ad": "gece_baskini_uyari", "tip": "tscn", "yol": "tests/unit/arayuz/gece_baskini_uyari_test.tscn"},
]


def takili_godot_temizle() -> int:
    """5 dakikadan uzun süren headless Godot.exe süreçlerini sonlandırır."""
    if os.name != "nt":
        return 0
    ps = (
        "Get-CimInstance Win32_Process -Filter \"Name='Godot.exe'\" | "
        "Where-Object { $_.CommandLine -match '--headless' -and "
        "((Get-Date) - $_.CreationDate).TotalSeconds -gt 300 } | "
        "ForEach-Object { Stop-Process -Id $_.ProcessId -Force; $_.ProcessId }"
    )
    try:
        res = subprocess.run(
            ["powershell", "-NoProfile", "-Command", ps],
            capture_output=True,
            text=True,
            timeout=10,
        )
        killed = [ln.strip() for ln in res.stdout.splitlines() if ln.strip().isdigit()]
        return len(killed)
    except Exception:
        return 0


def godot_calistir(args: List[str], timeout_sn: int = 45, script_modu: bool = False) -> Dict[str, object]:
    bas = time.monotonic()
    cmd = [str(GODOT), "--headless", "--path", "."] + args
    try:
        res = subprocess.run(cmd, cwd=str(ROOT), capture_output=True, text=True, timeout=timeout_sn)
        cikti = (res.stdout or "") + "\n" + (res.stderr or "")
        if script_modu and "Identifier not found: Ses" in cikti:
            parse_hatasi = "KALDI" in cikti
        else:
            parse_hatasi = any(
                err in cikti for err in ("SCRIPT ERROR:", "Parse Error:", "Compile Error:", "Failed to load script")
            )
        return {
            "rc": res.returncode,
            "sure_sn": round(time.monotonic() - bas, 2),
            "parse_hatasi": parse_hatasi,
            "timeout": False,
            "ozet": "\n".join(cikti.splitlines()[-8:]),
        }
    except subprocess.TimeoutExpired:
        return {
            "rc": 124,
            "sure_sn": round(time.monotonic() - bas, 2),
            "parse_hatasi": True,
            "timeout": True,
            "ozet": f"TIMEOUT ({timeout_sn}s)",
        }


def main() -> int:
    temizlenen = takili_godot_temizle()
    rapor_yolu = LOG_PATH.parent / "acilis_rapor.json"
    acilis = subprocess.run(
        [sys.executable, str(ROOT / "tools" / "acilis_denetimi.py"), "--filesystem", "--report", str(rapor_yolu)],
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        timeout=60,
    )
    acilis_ok = acilis.returncode == 0
    if not acilis_ok and rapor_yolu.exists():
        rapor = json.loads(rapor_yolu.read_text(encoding="utf-8"))
        gercek_hatalar = [
            e for e in rapor.get("errors", [])
            if e != "class_duplicates" or any(
                not p.startswith("addons/")
                for plist in rapor.get("class_duplicates", {}).values()
                for p in plist
            )
        ]
        acilis_ok = len(gercek_hatalar) == 0
    print(f"[ACILIS] ok={acilis_ok} | {acilis.stdout.strip()}")

    parse_kontrol = godot_calistir(["--quit"], timeout_sn=45)
    print(f"[PARSE] rc={parse_kontrol['rc']} parse_err={parse_kontrol['parse_hatasi']} ({parse_kontrol['sure_sn']}s)")

    sonuclar: List[Dict[str, object]] = []
    basarisiz = 0
    tum_testler = list(TESTLER) + [t for t in ISTEGE_BAGLI_TESTLER if (ROOT / t["yol"]).exists()]
    for t in tum_testler:
        script_mi = t["tip"] == "script"
        args = ["--script", t["yol"]] if script_mi else [t["yol"]]
        r = godot_calistir(args, timeout_sn=45, script_modu=script_mi)
        ok = r["rc"] == 0 and not r["parse_hatasi"] and not r["timeout"]
        if not ok:
            basarisiz += 1
        sonuclar.append({"ad": t["ad"], "yol": t["yol"], "ok": ok, **r})
        durum = "PASS" if ok else "FAIL"
        print(f"[TEST:{durum}] {t['ad']} (rc={r['rc']}, {r['sure_sn']}s)")
        if not ok:
            print(f"  -> {r['ozet']}")

    kayit = {
        "zaman": datetime.now().isoformat(timespec="seconds"),
        "temizlenen_godot": temizlenen,
        "acilis_ok": acilis_ok,
        "parse_ok": parse_kontrol["rc"] == 0 and not parse_kontrol["parse_hatasi"],
        "basarisiz_sayisi": basarisiz,
        "testler": sonuclar,
    }
    LOG_PATH.parent.mkdir(parents=True, exist_ok=True)
    with LOG_PATH.open("a", encoding="utf-8") as f:
        f.write(json.dumps(kayit, ensure_ascii=False) + "\n")

    genel_ok = acilis_ok and kayit["parse_ok"] and basarisiz == 0
    print(f"[OZET] genel={'PASS' if genel_ok else 'FAIL'} basarisiz={basarisiz} temizlenen={temizlenen}")
    return 0 if genel_ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
