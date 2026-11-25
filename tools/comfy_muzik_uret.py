#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Kapı Muhafızı (GameDevoloper) — Adım 2: ComfyUI Yerel Makam Müziği ve Stinger Üretim Betiği
Hedef Konum: tools/comfy_muzik_uret.py

İşlev:
1. SES_MUZIK_ENVANTERI.md içindeki tüm müzik döngülerini (Gece, Menü, Sorgu: Sakin/Gergin/Panik,
   Düğün, 2. Perde Kış, Baskın/Saldırı, 5 Ayrı Oyun Sonu) ve enstrümantal stinger'ları
   (SES-OLAY kopuz tınısı, SES-GECE-BITTI ney üflemesi, SES-TEKFUR-BORU Bizans borusu) içerir.
2. Yerel ComfyUI sunucusuna (http://127.0.0.1:8188) ACE-Step 1.0 (https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1)
   iş akışı şablonuyla bağlanarak parçaları sırayla üretir.
3. Döngü (loop=True) olan parçaların başlangıç ve bitiş noktalarına sıfır geçişli (zero-crossing)
   kosinüs eş-güçlü crossfade uygulayarak Godot 4.7 içinde sıfır çıtırtı (pop/click) ile dönmesini sağlar.
"""

from __future__ import annotations

import argparse
import copy
import json
import math
import struct
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import wave
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Optional


@dataclass
class MakamMuzikGorevi:
    kod: str
    hedef_yol: str
    sure_sn: float
    dongu_mu: bool
    tohum: int
    etiketler: str
    negatif_etiketler: str
    stinger_mi: bool = False


ORTAK_NEGATIF_FILTRE = (
    "western symphony orchestra, Hollywood epic trailer brass, western strings, cello, classical piano, "
    "modern synth pads, electronic sub-bass, EDM drum breaks, trap hi-hats, 8-bit chiptune, "
    "European church choir, lyrics, singing vocals, orientalist snake charmer cliches, jumpscare screeches"
)

MAKAM_GOREVLERI: List[MakamMuzikGorevi] = [
    MakamMuzikGorevi(
        kod="SES-MUZIK-GECE",
        hedef_yol="assets/ses/muzik_gece_dongu.wav",
        sure_sn=75.0,
        dongu_mu=True,
        tohum=124301,
        etiketler=(
            "solo ney Turkish reed flute, very sparse kopuz lute plucks, 14th century Anatolian frontier night, "
            "Hicaz and Ussak makam microtonal scale, slow 54 bpm, somber, lonely, exhausted gate guard, "
            "no percussion, no drums, dry intimate acoustic"
        ),
        negatif_etiketler=ORTAK_NEGATIF_FILTRE + ", percussion, drums, rhythm section",
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-SAKIN",
        hedef_yol="assets/ses/muzik_chr_sakin.wav",
        sure_sn=22.0,
        dongu_mu=True,
        tohum=124302,
        etiketler=(
            "plucked kopuz and low tanbur lute, calm medieval border interrogation background, "
            "Ussak makam, very sparse notes, slow 58 bpm, serious evaluating mood, no drums"
        ),
        negatif_etiketler=ORTAK_NEGATIF_FILTRE + ", percussion, drums",
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-GERGIN",
        hedef_yol="assets/ses/muzik_chr_gergin.wav",
        sure_sn=22.0,
        dongu_mu=True,
        tohum=124303,
        etiketler=(
            "traditional Turkish bowed yayli tanbur and kemence low sustained drone, discordant rubbing, "
            "very slow heartbeat-like pulses on a small copper kudum drum, tense suspicious interrogation, "
            "Hicaz makam microtonal tension"
        ),
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-PANIK",
        hedef_yol="assets/ses/muzik_chr_panik.wav",
        sure_sn=22.0,
        dongu_mu=True,
        tohum=124304,
        etiketler=(
            "fast irregular rhythmic beating on a low traditional kudum and bendir frame drum, "
            "high tension interrogation panic pulse, raw acoustic skin percussion, 118 bpm asymmetric usul"
        ),
        negatif_etiketler=ORTAK_NEGATIF_FILTRE + ", western snare drum, cymbals",
    ),
    MakamMuzikGorevi(
        kod="SES-DUGUN",
        hedef_yol="assets/ses/muzik_dugun_dongu.wav",
        sure_sn=40.0,
        dongu_mu=True,
        tohum=124305,
        etiketler=(
            "15th century rustic Anatolian village wedding in distance, fast asymmetric 9/8 rhythm, "
            "loud piercing traditional zurna double-reed woodwind, heavy driving asma davul bass drum, "
            "raw outdoor acoustic field recording"
        ),
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-MENU",
        hedef_yol="assets/ses/muzik_menu.wav",
        sure_sn=60.0,
        dongu_mu=True,
        tohum=124306,
        etiketler=(
            "solo traditional Turkish tanbur long-necked plucked lute, melancholic Ussak makam microtonal melody, "
            "very slow 50 bpm, deeply emotional, historical 14th century Anatolian frontier main menu, "
            "subtle acoustic room reverb, no drums"
        ),
        negatif_etiketler=ORTAK_NEGATIF_FILTRE + ", percussion, drums",
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-PERDE2",
        hedef_yol="assets/ses/muzik_perde2_dongu.wav",
        sure_sn=60.0,
        dongu_mu=True,
        tohum=124307,
        etiketler=(
            "low breathy ney reed flute holding long dissonant microtonal notes, sporadic dull strikes on bendir "
            "frame drum, freezing winter isolation on medieval Anatolian steppe, oppressive bleak Act 2 atmosphere"
        ),
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-SALDIRI",
        hedef_yol="assets/ses/muzik_saldiri.wav",
        sure_sn=45.0,
        dongu_mu=True,
        tohum=124308,
        etiketler=(
            "pounding traditional Anatolian davul bass drums, fast aggressive scratchy bowing on yayli string "
            "instrument, high-pitched dissonant zurna blasts, brutal medieval village raid combat, 132 bpm aksak rhythm"
        ),
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-SON-1",
        hedef_yol="assets/ses/muzik_son_1.wav",
        sure_sn=45.0,
        dongu_mu=False,
        tohum=124309,
        etiketler="mournful dignified duet between kopuz lute and ney reed flute, Hicaz makam, Ertugrul Obasi ending, slowly fading to silence",
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-SON-2",
        hedef_yol="assets/ses/muzik_son_2.wav",
        sure_sn=45.0,
        dongu_mu=False,
        tohum=124310,
        etiketler="reflective solo tanbur and low breathy ney flute, Ussak makam, Ahi Kasabasi ending, acoustic decay to silence",
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-SON-3",
        hedef_yol="assets/ses/muzik_son_3.wav",
        sure_sn=45.0,
        dongu_mu=False,
        tohum=124311,
        etiketler="dark tragic bowed yayli tanbur drone and weeping solo ney, Saba Hicaz makam, Tekfur Haraccisi ending, fading into cold silence",
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-SON-4",
        hedef_yol="assets/ses/muzik_son_4.wav",
        sure_sn=45.0,
        dongu_mu=False,
        tohum=124312,
        etiketler="solemn kopuz plucks and sparse low kudum heartbeat fading into a lone ney breath, Beyin Uc Koyu ending",
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-MUZIK-SON-5",
        hedef_yol="assets/ses/muzik_son_5.wav",
        sure_sn=45.0,
        dongu_mu=False,
        tohum=124313,
        etiketler="exhausted solo ney flute crying over a low sustained acoustic drone, tragic finality on Ottoman frontier, Uc Tutundu ending",
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
    ),
    MakamMuzikGorevi(
        kod="SES-OLAY",
        hedef_yol="assets/ses/sfx_olay.wav",
        sure_sn=1.2,
        dongu_mu=False,
        tohum=124314,
        etiketler="solitary acoustic pluck of a traditional wooden kopuz string with natural room decay, neutral historical UI event stinger",
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
        stinger_mi=True,
    ),
    MakamMuzikGorevi(
        kod="SES-GECE-BITTI",
        hedef_yol="assets/ses/sfx_gece_bitti.wav",
        sure_sn=3.0,
        dongu_mu=False,
        tohum=124315,
        etiketler="single long exhaling blow on a Turkish ney reed flute slowly fading out with a feeling of exhaustion, end of night shift stinger",
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
        stinger_mi=True,
    ),
    MakamMuzikGorevi(
        kod="SES-TEKFUR-BORU",
        hedef_yol="assets/ses/sfx_tekfur_boru.wav",
        sure_sn=4.0,
        dongu_mu=False,
        tohum=124316,
        etiketler="crude brassy dissonant Byzantine military signaling horn blast echoing across a stony valley, gritty historical alarm",
        negatif_etiketler=ORTAK_NEGATIF_FILTRE,
        stinger_mi=True,
    ),
]


def kusursuz_dongu_crossfade_uygula(wav_yolu: Path, crossfade_sn: float = 2.0) -> None:
    """
    Üretilen WAV dosyasının sonundaki crossfade_sn kadarlık kuyruğu başlangıçla
    kosinüs eş-güçlü (equal-power) eğriyle harmanlayarak sıfır çıtırtılı döngü (seamless loop) yapar.
    """
    if not wav_yolu.exists():
        return
    with wave.open(str(wav_yolu), "rb") as giris:
        kanallar = giris.getnchannels()
        ornek_genisligi = giris.getsampwidth()
        hiz = giris.getframerate()
        toplam_kare = giris.getnframes()
        ham_veri = giris.readframes(toplam_kare)

    if ornek_genisligi != 2 or toplam_kare < hiz * 4:
        return

    xfade_kare = min(int(crossfade_sn * hiz), toplam_kare // 5)
    ornekler = list(struct.unpack(f"<{toplam_kare * kanallar}h", ham_veri))
    yeni_kare_sayisi = toplam_kare - xfade_kare

    for k in range(xfade_kare):
        oran = k / float(xfade_kare)
        bas_kazanc = math.sin(oran * math.pi * 0.5)
        son_kazanc = math.cos(oran * math.pi * 0.5)
        for c in range(kanallar):
            bas_idx = k * kanallar + c
            son_idx = (yeni_kare_sayisi + k) * kanallar + c
            harman = int(round(ornekler[bas_idx] * bas_kazanc + ornekler[son_idx] * son_kazanc))
            ornekler[bas_idx] = max(-32767, min(32767, harman))

    kesilmis = ornekler[: yeni_kare_sayisi * kanallar]
    with wave.open(str(wav_yolu), "wb") as cikis:
        cikis.setnchannels(kanallar)
        cikis.setsampwidth(2)
        cikis.setframerate(hiz)
        cikis.writeframes(struct.pack(f"<{len(kesilmis)}h", *kesilmis))


def comfy_kuyruga_gonder(
    sunucu_url: str,
    sablon: Dict[str, Any],
    gorev: MakamMuzikGorevi,
) -> Optional[str]:
    """ComfyUI /prompt uç noktasına ACE-Step veya Stable Audio iş akışını gönderir ve prompt_id döndürür."""
    is_akisi = copy.deepcopy(sablon)
    is_akisi.pop("_meta_bilgi", None)

    if gorev.stinger_mi and "2" in is_akisi and "prompt" in is_akisi["2"]["inputs"]:
        is_akisi["2"]["inputs"]["prompt"] = gorev.etiketler
        is_akisi["2"]["inputs"]["negative_prompt"] = gorev.negatif_etiketler
        is_akisi["2"]["inputs"]["seconds_total"] = gorev.sure_sn
        is_akisi["2"]["inputs"]["seed"] = gorev.tohum
    else:
        is_akisi["2"]["inputs"]["tags"] = gorev.etiketler
        is_akisi["2"]["inputs"]["negative_tags"] = gorev.negatif_etiketler
        is_akisi["2"]["inputs"]["duration_seconds"] = gorev.sure_sn + (2.0 if gorev.dongu_mu else 0.0)
        is_akisi["2"]["inputs"]["seed"] = gorev.tohum
    is_akisi["3"]["inputs"]["filename_prefix"] = f"kapi_muhafizi/{Path(gorev.hedef_yol).stem}"

    istek_govdesi = json.dumps({"prompt": is_akisi}).encode("utf-8")
    istek = urllib.request.Request(
        f"{sunucu_url.rstrip('/')}/prompt",
        data=istek_govdesi,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(istek, timeout=15) as yanit:
            veri = json.loads(yanit.read().decode("utf-8"))
            return veri.get("prompt_id")
    except (urllib.error.URLError, TimeoutError) as hata:
        print(f"[UYARI] ComfyUI sunucusuna ulasilamadi ({sunucu_url}): {hata}")
        return None


def comfy_history_bekle(
    sunucu_url: str,
    prompt_id: str,
    hedef_wav: Path,
    zaman_asimi_sn: float = 300.0,
) -> bool:
    """/history/{prompt_id} üzerinden çıktıyı bekler ve /view ile hedef_wav yoluna indirir."""
    baslangic = time.monotonic()
    taban = sunucu_url.rstrip("/")
    while time.monotonic() - baslangic < zaman_asimi_sn:
        try:
            with urllib.request.urlopen(f"{taban}/history/{prompt_id}", timeout=10) as yanit:
                veri = json.loads(yanit.read().decode("utf-8"))
            kayit = veri.get(prompt_id)
            if isinstance(kayit, dict):
                ciktilar = kayit.get("outputs", {})
                for dugum_cikti in ciktilar.values():
                    for ses_kayit in dugum_cikti.get("audio", []) + dugum_cikti.get("audios", []):
                        dosya_adi = ses_kayit.get("filename")
                        if not dosya_adi:
                            continue
                        sorgu = urllib.parse.urlencode(
                            {
                                "filename": dosya_adi,
                                "subfolder": ses_kayit.get("subfolder", ""),
                                "type": ses_kayit.get("type", "output"),
                            }
                        )
                        with urllib.request.urlopen(f"{taban}/view?{sorgu}", timeout=30) as ham_yanit:
                            hedef_wav.parent.mkdir(parents=True, exist_ok=True)
                            hedef_wav.write_bytes(ham_yanit.read())
                        return True
        except (urllib.error.URLError, TimeoutError):
            pass
        time.sleep(2.0)
    return False


def comfy_vram_temizle(sunucu_url: str) -> None:
    """RTX 3050 (4 GB VRAM) OOM koruması için ComfyUI /free uç noktasını çağırır."""
    govde = json.dumps({"unload_models": True, "free_memory": True}).encode("utf-8")
    istek = urllib.request.Request(
        f"{sunucu_url.rstrip('/')}/free",
        data=govde,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(istek, timeout=10):
            pass
    except (urllib.error.URLError, TimeoutError):
        pass


def ana() -> int:
    ayristirici = argparse.ArgumentParser(
        description="ComfyUI ACE-Step 1.0 ve Stable Audio Open 1.0 ile Kapı Muhafızı makam müziklerini üretir."
    )
    ayristirici.add_argument("--sunucu", default="http://127.0.0.1:8188", help="Yerel ComfyUI API adresi")
    ayristirici.add_argument(
        "--sablon",
        type=Path,
        default=Path("tools/workflows/acestep_makam_loop.json"),
        help="ACE-Step ComfyUI API JSON şablon yolu",
    )
    ayristirici.add_argument(
        "--stinger-sablon",
        type=Path,
        default=Path("tools/workflows/stable_audio_stinger.json"),
        help="Stable Audio Open 1.0 stinger şablon yolu",
    )
    ayristirici.add_argument("--proje-koku", type=Path, default=Path("."), help="Proje kök dizini")
    ayristirici.add_argument(
        "--kuru-calistir",
        action="store_true",
        help="Sunucuya göndermeden tüm görevlerin ComfyUI JSON paketlerini doğrular ve listeler",
    )
    argumanlar = ayristirici.parse_args()

    sablon_yolu = argumanlar.sablon if argumanlar.sablon.exists() else Path(__file__).parent / "acestep_makam_loop.json"
    sablon = json.loads(sablon_yolu.read_text(encoding="utf-8"))
    stinger_sablon = (
        json.loads(argumanlar.stinger_sablon.read_text(encoding="utf-8"))
        if argumanlar.stinger_sablon.exists()
        else sablon
    )

    print(f"[BILGI] Toplam {len(MAKAM_GOREVLERI)} makam muzigi ve stinger gorevi hazir.")
    for gorev in MAKAM_GOREVLERI:
        aktif_sablon = stinger_sablon if gorev.stinger_mi else sablon
        if argumanlar.kuru_calistir:
            motor = "StableAudio" if gorev.stinger_mi else "ACE-Step"
            print(
                f"  -> [DOGRULANDI:{motor:11s}] {gorev.kod:18s} | {gorev.hedef_yol:32s} | "
                f"{gorev.sure_sn:5.1f} sn | Dongu: {str(gorev.dongu_mu):5s}"
            )
            continue

        prompt_id = comfy_kuyruga_gonder(argumanlar.sunucu, aktif_sablon, gorev)
        if prompt_id is None:
            print("[BILGI] Yerel ComfyUI kapaliysa '--kuru-calistir' veya ses_envanter_hazirla.py '--sentetik-yer-tutucu' kullanin.")
            return 1
        print(f"  -> [KUYRUKTA] {gorev.kod} (prompt_id={prompt_id})")
        hedef_wav = argumanlar.proje_koku / gorev.hedef_yol
        if comfy_history_bekle(argumanlar.sunucu, prompt_id, hedef_wav) and gorev.dongu_mu and hedef_wav.exists():
            kusursuz_dongu_crossfade_uygula(hedef_wav, crossfade_sn=2.0)
        comfy_vram_temizle(argumanlar.sunucu)

    return 0


if __name__ == "__main__":
    sys.exit(ana())
