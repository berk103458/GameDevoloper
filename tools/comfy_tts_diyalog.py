#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Kapı Muhafızı (GameDevoloper) — Adım 3: ComfyUI Türkçe TTS Komut, Karakter Tepkisi ve Hece Mırıltısı Üreticisi
Hedef Konum: tools/comfy_tts_diyalog.py

İşlev:
1. data/ses/vokal_manifest.json dosyasını okur.
2. Muhafızın 7 temel komutunu ("Kimsin", "Nesin", "Kendini tanıt", "Kabul", "Ret", "Rüşvet", "Kışla")
   ve CHR_001..CHR_020 karakterlerinin 3 tansiyon durumuna (Idle 0-3, Stressed 4-7, Panic 8-10) ait
   Türkçe repliklerini yerel ComfyUI Chatterbox Multilingual TTS / Fish Audio S2 Pro düğümüne gönderir.
3. Ayrıca daktilo (typewriter) diyalog akışı için 5 karakter sınıfına (asker, esnaf, ciftci, kadin, ihtiyar)
   özel, insan ses yolu (glottal pulse + F1/F2 formant rezonans filtresi) modellemesiyle doğal
   konuşma mırıltısı hecelerini (assets/ses/vokal/hece_*.wav) doğrudan sentezler.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import struct
import sys
import urllib.error
import urllib.request
import wave
from pathlib import Path
from typing import Any, Dict, List, Optional


def sessizlik_kirp_wav(wav_yolu: Path, esik_dbfs: float = -45.0) -> None:
    """TTS veya sentez çıktısının başındaki/sonundaki -45 dBFS altı sessizlikleri otomatik kırpar."""
    if not wav_yolu.exists():
        return
    with wave.open(str(wav_yolu), "rb") as giris:
        kanallar = giris.getnchannels()
        genislik = giris.getsampwidth()
        hiz = giris.getframerate()
        kareler = giris.getnframes()
        ham = giris.readframes(kareler)
    if genislik != 2 or kareler < 64:
        return
    ornekler = list(struct.unpack(f"<{kareler * kanallar}h", ham))
    esik = int((10.0 ** (esik_dbfs / 20.0)) * 32767.0)
    bas = 0
    son = kareler - 1
    while bas < son:
        if any(abs(ornekler[bas * kanallar + c]) > esik for c in range(kanallar)):
            break
        bas += 1
    while son > bas:
        if any(abs(ornekler[son * kanallar + c]) > esik for c in range(kanallar)):
            break
        son -= 1
    bas = max(0, bas - int(0.01 * hiz))
    son = min(kareler - 1, son + int(0.015 * hiz))
    if bas == 0 and son == kareler - 1:
        return
    kirpilmis = ornekler[bas * kanallar : (son + 1) * kanallar]
    with wave.open(str(wav_yolu), "wb") as cikis:
        cikis.setnchannels(kanallar)
        cikis.setsampwidth(2)
        cikis.setframerate(hiz)
        cikis.writeframes(struct.pack(f"<{len(kirpilmis)}h", *kirpilmis))


def glottal_formant_hece_uret(
    hedef_yol: Path,
    temel_frekans_hz: float,
    f1_hz: float,
    f2_hz: float,
    sure_sn: float = 0.085,
    ornekleme_hizi: int = 44100,
) -> None:
    """
    8-bit kare dalga yerine Rosenberg glottal darbe + iki kutuplu formant rezonatörü (F1/F2)
    kullanarak organik insan vokal mırıltı hecesi üretir.
    """
    hedef_yol.parent.mkdir(parents=True, exist_ok=True)
    n = max(64, int(sure_sn * ornekleme_hizi))
    cikis: List[float] = [0.0] * n

    def rezonator_katsayilari(merkez_hz: float, bant_hz: float) -> tuple[float, float, float]:
        r = math.exp(-math.pi * bant_hz / ornekleme_hizi)
        c1 = 2.0 * r * math.cos(2.0 * math.pi * merkez_hz / ornekleme_hizi)
        c2 = -(r * r)
        a0 = 1.0 - r
        return a0, c1, c2

    a1, b1_1, b1_2 = rezonator_katsayilari(f1_hz, 90.0)
    a2, b2_1, b2_2 = rezonator_katsayilari(f2_hz, 130.0)

    y1_1 = y1_2 = 0.0
    y2_1 = y2_2 = 0.0
    faz = 0.0

    for i in range(n):
        zarf = math.sin(math.pi * (i / float(n))) ** 1.35
        anlik_f0 = temel_frekans_hz * (1.0 + 0.04 * math.cos(math.pi * (i / float(n))))
        faz = (faz + anlik_f0 / ornekleme_hizi) % 1.0

        if faz < 0.45:
            glottal = 0.5 * (1.0 - math.cos(math.pi * faz / 0.45))
        elif faz < 0.65:
            glottal = math.cos(0.5 * math.pi * (faz - 0.45) / 0.20)
        else:
            glottal = 0.0
        giris = (glottal - 0.35) * zarf

        y1 = a1 * giris + b1_1 * y1_1 + b1_2 * y1_2
        y1_2, y1_1 = y1_1, y1

        y2 = a2 * giris + b2_1 * y2_1 + b2_2 * y2_2
        y2_2, y2_1 = y2_1, y2

        cikis[i] = 0.68 * y1 + 0.32 * y2

    tepe = max(abs(x) for x in cikis) or 1.0
    hedef_genlik = 10.0 ** (-6.0 / 20.0)
    carpan = hedef_genlik / tepe

    with wave.open(str(hedef_yol), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(ornekleme_hizi)
        pcm = bytearray()
        for x in cikis:
            ornek = int(max(-32767, min(32767, round(x * carpan * 32767.0))))
            pcm.extend(struct.pack("<h", ornek))
        wav.writeframes(bytes(pcm))


def cok_heceli_vokal_yer_tutucu_uret(
    hedef_yol: Path,
    metin: str,
    temel_frekans_hz: float,
    f1_hz: float,
    f2_hz: float,
    tansiyon_carpani: float = 1.0,
) -> None:
    """
    Yerel ComfyUI TTS sunucusu kapalıyken muhafız komutları ve karakter tepkileri için
    kelime/hece ritmine duyarlı formant zinciri WAV dosyası üretir.
    """
    kelimeler = [k for k in metin.split() if k.strip()]
    hece_sayisi = max(3, min(14, sum(max(1, len(k) // 3) for k in kelimeler)))
    ornekleme_hizi = 44100
    toplam_ornek: List[int] = []

    gecici_dosya = hedef_yol.with_suffix(".tmp.wav")
    for idx in range(hece_sayisi):
        vurgu = 1.08 if idx == 0 else (0.94 if idx == hece_sayisi - 1 else 1.0)
        f0 = temel_frekans_hz * tansiyon_carpani * vurgu
        f1 = f1_hz * (0.95 + 0.1 * ((idx * 37) % 3) / 2.0)
        f2 = f2_hz * (0.92 + 0.14 * ((idx * 53) % 3) / 2.0)
        glottal_formant_hece_uret(gecici_dosya, f0, f1, f2, sure_sn=0.095, ornekleme_hizi=ornekleme_hizi)
        with wave.open(str(gecici_dosya), "rb") as w:
            veriler = w.readframes(w.getnframes())
            toplam_ornek.extend(struct.unpack(f"<{len(veriler)//2}h", veriler))
        toplam_ornek.extend([0] * int(0.022 * ornekleme_hizi))

    if gecici_dosya.exists():
        gecici_dosya.unlink()

    hedef_yol.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(hedef_yol), "wb") as cikis:
        cikis.setnchannels(1)
        cikis.setsampwidth(2)
        cikis.setframerate(ornekleme_hizi)
        cikis.writeframes(struct.pack(f"<{len(toplam_ornek)}h", *toplam_ornek))


def comfy_chatterbox_tts_gonder(
    sunucu_url: str,
    metin: str,
    cikti_on_eki: str,
    abarti: float = 0.45,
) -> Optional[str]:
    """ComfyUI Chatterbox Multilingual TTS düğümüne Türkçe seslendirme isteği gönderir."""
    is_akisi = {
        "1": {
            "class_type": "ChatterboxMultilingualTTS",
            "inputs": {
                "text": metin,
                "language": "tr",
                "exaggeration": abarti,
                "cfg_weight": 0.5,
                "temperature": 0.75,
            },
        },
        "2": {
            "class_type": "SaveAudioWAV",
            "inputs": {
                "audio": ["1", 0],
                "filename_prefix": f"kapi_muhafizi_vokal/{cikti_on_eki}",
            },
        },
    }
    govde = json.dumps({"prompt": is_akisi}).encode("utf-8")
    istek = urllib.request.Request(
        f"{sunucu_url.rstrip('/')}/prompt",
        data=govde,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(istek, timeout=10) as yanit:
            veri = json.loads(yanit.read().decode("utf-8"))
            return veri.get("prompt_id")
    except (urllib.error.URLError, TimeoutError):
        return None


def ana() -> int:
    ayristirici = argparse.ArgumentParser(
        description="Kapı Muhafızı Türkçe komut, karakter tepkisi ve konuşma mırıltısı seslerini üretir."
    )
    ayristirici.add_argument("--proje-koku", type=Path, default=Path("."), help="Proje kök dizini")
    ayristirici.add_argument(
        "--manifest",
        type=Path,
        default=Path("data/ses/vokal_manifest.json"),
        help="Vokal manifest JSON yolu",
    )
    ayristirici.add_argument("--sunucu", default="http://127.0.0.1:8188", help="Yerel ComfyUI sunucu adresi")
    ayristirici.add_argument(
        "--yer-tutucu-uret",
        action="store_true",
        help="ComfyUI kapalıysa tüm komut ve karakter tepkileri için glottal-formant WAV dosyalarını üretir",
    )
    argumanlar = ayristirici.parse_args()

    proje_koku = argumanlar.proje_koku.resolve()
    if argumanlar.manifest.exists():
        manifest_yolu = argumanlar.manifest.resolve()
    elif (proje_koku / argumanlar.manifest).exists():
        manifest_yolu = (proje_koku / argumanlar.manifest).resolve()
    else:
        manifest_yolu = Path(__file__).parent / "vokal_manifest.json"

    manifest: Dict[str, Any] = json.loads(manifest_yolu.read_text(encoding="utf-8"))
    profiller: Dict[str, Any] = manifest["prosedurel_mirilti_profilleri"]

    hece_sayisi = 0
    for sinif_adi, ayar in profiller.items():
        hedef_hece = proje_koku / ayar["hedef_dosya"]
        glottal_formant_hece_uret(
            hedef_yol=hedef_hece,
            temel_frekans_hz=float(ayar["temel_frekans_hz"]),
            f1_hz=float(ayar["formant_f1_hz"]),
            f2_hz=float(ayar["formant_f2_hz"]),
        )
        hece_sayisi += 1

    komut_sayisi = 0
    tum_komutlar = (
        manifest["muhafiz_komutlari"]["sorgu_sorulari"]
        + manifest["muhafiz_komutlari"]["karar_komutlari"]
        + manifest["muhafiz_komutlari"].get("ozel_eylemler", [])
        + manifest.get("es_aksam_modlari", [])
    )
    cache_yolu = proje_koku / "data/ses/tts_cache.json"
    tts_cache: Dict[str, str] = (
        json.loads(cache_yolu.read_text(encoding="utf-8")) if cache_yolu.exists() else {}
    )
    for komut in tum_komutlar:
        hedef = proje_koku / komut["hedef_dosya"]
        imza = hashlib.sha256(
            f"{komut['komut_id']}|{komut['metin']}|{komut.get('temel_frekans_hz', 112.0)}".encode("utf-8")
        ).hexdigest()
        if hedef.exists() and tts_cache.get(komut["hedef_dosya"]) == imza:
            komut_sayisi += 1
            continue
        prompt_id = None if argumanlar.yer_tutucu_uret else comfy_chatterbox_tts_gonder(
            argumanlar.sunucu, komut["metin"], Path(komut["hedef_dosya"]).stem
        )
        if prompt_id is None and argumanlar.yer_tutucu_uret:
            es_mi = str(komut.get("komut_id", "")).startswith("komut_es_")
            cok_heceli_vokal_yer_tutucu_uret(
                hedef_yol=hedef,
                metin=komut["metin"],
                temel_frekans_hz=float(komut.get("temel_frekans_hz", 212.0 if es_mi else 112.0)),
                f1_hz=620.0 if es_mi else 480.0,
                f2_hz=1720.0 if es_mi else 1150.0,
            )
            sessizlik_kirp_wav(hedef)
            tts_cache[komut["hedef_dosya"]] = imza
        komut_sayisi += 1

    tepki_sayisi = 0
    tansiyon_carpanlari = {"idle_0_3": 1.0, "stressed_4_7": 1.12, "panic_8_10": 1.26}
    for krk in manifest["karakter_ses_listesi"]:
        arketip = profiller.get(krk["ses_arketipi"], profiller["ciftci"])
        for durum_kodu, tepki in krk["tepkiler"].items():
            hedef = proje_koku / tepki["dosya"]
            imza = hashlib.sha256(
                f"{krk['chr_id']}|{durum_kodu}|{tepki['metin']}|{krk['ses_arketipi']}".encode("utf-8")
            ).hexdigest()
            if hedef.exists() and tts_cache.get(tepki["dosya"]) == imza:
                tepki_sayisi += 1
                continue
            abarti = 0.35 if durum_kodu == "idle_0_3" else (0.55 if durum_kodu == "stressed_4_7" else 0.80)
            prompt_id = None if argumanlar.yer_tutucu_uret else comfy_chatterbox_tts_gonder(
                argumanlar.sunucu, tepki["metin"], Path(tepki["dosya"]).stem, abarti=abarti
            )
            if prompt_id is None and argumanlar.yer_tutucu_uret:
                cok_heceli_vokal_yer_tutucu_uret(
                    hedef_yol=hedef,
                    metin=tepki["metin"],
                    temel_frekans_hz=float(arketip["temel_frekans_hz"]),
                    f1_hz=float(arketip["formant_f1_hz"]),
                    f2_hz=float(arketip["formant_f2_hz"]),
                    tansiyon_carpani=tansiyon_carpanlari.get(durum_kodu, 1.0),
                )
                sessizlik_kirp_wav(hedef)
                tts_cache[tepki["dosya"]] = imza
            tepki_sayisi += 1

    cache_yolu.parent.mkdir(parents=True, exist_ok=True)
    cache_yolu.write_text(json.dumps(tts_cache, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(
        f"[TAMAM] {hece_sayisi} sinif mirilti hecesi, {komut_sayisi} muhafiz komutu ve "
        f"{tepki_sayisi} karakter tansiyon tepkisi islendi."
    )
    return 0


if __name__ == "__main__":
    sys.exit(ana())
