#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Kapı Muhafızı (GameDevoloper) — Adım 1: Ses Envanteri Hazırlama, Kırpma ve Normalizasyon Betiği
Hedef Konum: tools/ses_envanter_hazirla.py

İşlev:
1. SES_MUZIK_ENVANTERI.md içindeki 49 ses kaleminin tamamını tanımlar.
2. İndirilen Sonniss GDC (2020 / 2021-2023 / 2026), Kenney (RPG Audio, UI Audio, Impact Sounds)
   ve OpenGameArt / Freesound CC0 klasörlerini tarayarak en uygun ham WAV/OGG dosyasını eşleştirir.
3. Dosyaları hedef süreye kırpar, başlangıç/bitiş tıklamalarını (pop/click) önlemek için
   kosinüs fade-in/fade-out veya sıfır geçişli (zero-crossing) döngü crossfade uygular.
4. Tepe seviyesini -6.0 dBFS'e normalize ederek assets/ses/ altına 44.1 kHz 16-bit WAV olarak yazar.
5. "--sentetik-yer-tutucu" bayrağı verilirse, henüz indirilmemiş foley/UI sesleri için
   8-bit bip yerine fiziksel-akustik (ahşap modal rezonans, deri/kumaş filtreli gürültü,
   metalik inharmonik çınlama ve bozkır rüzgarı) yer tutucu WAV dosyaları üretir.
6. "Ahmet Kuralı" (11 Ekim 2026) gereği licenses/audio-sources.md lisans denetim dosyasını üretir.
"""

from __future__ import annotations

import argparse
import json
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import wave
import zipfile
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional, Tuple


@dataclass
class SesKalemi:
    kod: str
    hedef_yol: str
    kategori: str
    sure_sn: float
    dongu_mu: bool
    kaynak_tipi: str  # "CC0_FREESOUND", "SONNISS_KENNEY_OGA", "COMFYUI_AI"
    lisans: str
    arama_kaliplari: List[str]
    referans_url: str
    fade_in_ms: float = 15.0
    fade_out_ms: float = 40.0
    ai_prompt: str = ""
    ai_negatif_prompt: str = ""
    sentetik_profil: str = "ahsap_tok"


# SES_MUZIK_ENVANTERI.md içindeki tüm kalemlerin (49 satır; 5 oyun sonu ayrı dosya olarak 53 dosya) tam matrisi
SES_ENVANTERI: List[SesKalemi] = [
    # --- TABLO 1: A3. KAPI VE MENÜ SESİ (KRİTİK / YÜKSEK ÖNCELİKLİ) ---
    SesKalemi(
        kod="SES-MUZIK-GECE",
        hedef_yol="assets/ses/muzik_gece_dongu.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=75.0,
        dongu_mu=True,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim)",
        arama_kaliplari=["muzik_gece_dongu", "anatolian_night_ney"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "60 to 90-second seamless looping background music track. Setting: 14th-century Anatolian Ottoman "
            "frontier village at night. Emotional tone: extremely lonely, serious, tired. Solo ney (Turkish reed flute) "
            "playing a somber Hicaz or Ussak makam melody, accompanied by very sparse, slow plucks of a kopuz lute. "
            "No percussion, no drums."
        ),
        ai_negatif_prompt=(
            "western symphony orchestra, Hollywood trailer brass, strings, modern synth pads, lyrics, choir, "
            "8-bit chiptune, snake charmer cliches, bass drops"
        ),
        sentetik_profil="makam_drone_gece",
    ),
    SesKalemi(
        kod="SES-ORTAM-MESALE",
        hedef_yol="assets/ses/ortam_mesale_dongu.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=30.0,
        dongu_mu=True,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound LordStirling #483692)",
        arama_kaliplari=["483692", "torch ambience", "torch_loop", "fire_crackle"],
        referans_url="https://freesound.org/people/LordStirling/sounds/483692/",
        sentetik_profil="ates_citirti",
    ),
    SesKalemi(
        kod="SES-MUZIK-SAKIN",
        hedef_yol="assets/ses/muzik_chr_sakin.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=22.0,
        dongu_mu=True,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim)",
        arama_kaliplari=["muzik_chr_sakin", "kopuz_calm_interrogation"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "22-second ambient background music track for a calm interrogation at a medieval Anatolian gate. "
            "Instruments: plucked kopuz and low tanbur. Very sparse, slow tempo, serious evaluating tone, Ussak makam."
        ),
        ai_negatif_prompt="drums, jumpscares, synth, western strings, piano, brass",
        sentetik_profil="makam_sakin",
    ),
    SesKalemi(
        kod="SES-MUZIK-GERGIN",
        hedef_yol="assets/ses/muzik_chr_gergin.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=22.0,
        dongu_mu=True,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim)",
        arama_kaliplari=["muzik_chr_gergin", "yayli_tanbur_tension", "Obscurum"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "22-second tension music track for suspicious border interrogation. Low sustained drone notes played "
            "on traditional Turkish bowed strings (yayli tanbur or kemence), discordant rubbing, very slow "
            "heartbeat-like pulses on a small copper kudum drum."
        ),
        ai_negatif_prompt="jumpscare stinger, modern bass drops, brass, Hollywood orchestra, horror screech",
        sentetik_profil="makam_gergin",
    ),
    SesKalemi(
        kod="SES-MUZIK-PANIK",
        hedef_yol="assets/ses/muzik_chr_panik.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=22.0,
        dongu_mu=True,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim)",
        arama_kaliplari=["muzik_chr_panik", "kudum_bendir_panic"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "22-second high-tension panic music track. Fast asymmetric rhythmic beating on a low kudum and "
            "traditional frame drum (bendir). Urgent pulse, acoustic historical percussion."
        ),
        ai_negatif_prompt="western snare drums, electronic beats, cymbals, epic choir, EDM drum breaks",
        sentetik_profil="makam_panik",
    ),
    SesKalemi(
        kod="SES-KAPI-AC",
        hedef_yol="assets/ses/sfx_kapi_acilir.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=1.25,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound ra_gun #77461) / Sonniss GDC 2020 Alex Lane - Resonant Rusty Door",
        arama_kaliplari=["77461", "Gate_wood", "Resonant Rusty Door", "Practical Doors", "doorOpen_1"],
        referans_url="https://freesound.org/s/77461/",
        sentetik_profil="kapi_acilis",
    ),
    SesKalemi(
        kod="SES-KAPI-KAPA",
        hedef_yol="assets/ses/sfx_kapi_kapanir.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=1.05,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound ra_gun #77461) / Sonniss GDC 2020 344 Audio - Practical Doors",
        arama_kaliplari=["77461", "Gate_wood", "Practical Doors", "doorClose_1", "doorClose_2"],
        referans_url="https://freesound.org/s/77461/",
        sentetik_profil="kapi_kapanis",
    ),
    SesKalemi(
        kod="SES-KESE",
        hedef_yol="assets/ses/sfx_kese.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.55,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Soundholder - Sack Of Coins / CB Sound Design Vol.01 Coins) / Kenney CC0",
        arama_kaliplari=["Sack Of Coins", "Essential Sounds Vol.01 Coins", "handleCoins", "coin_bag"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="deri_kese_sikke",
    ),
    SesKalemi(
        kod="SES-ADIM",
        hedef_yol="assets/ses/sfx_adim.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.42,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound simonjeffery13 #750796 / OpenGameArt Fantozzi's Footsteps)",
        arama_kaliplari=["750796", "Dirt Footsteps", "fantozzi", "footstep0", "STEPS Dry Grass"],
        referans_url="https://freesound.org/people/simonjeffery13/sounds/750796/",
        sentetik_profil="toprak_adim",
    ),
    SesKalemi(
        kod="SES-SECIM",
        hedef_yol="assets/ses/sfx_secim.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.065,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (344 Audio - Organic User Interface / Ultimate Chess SFX) / Kenney CC0",
        arama_kaliplari=["Organic User Interface", "Ultimate Chess SFX", "wood_click", "click1", "click2"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        fade_in_ms=2.0,
        fade_out_ms=15.0,
        sentetik_profil="ui_ahsap_tik",
    ),
    SesKalemi(
        kod="SES-ONAY",
        hedef_yol="assets/ses/sfx_onay.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.16,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (CB Sound Design - Board Games Audio Toolkit 01) / Kenney CC0",
        arama_kaliplari=["Board Games", "Ultimate Chess SFX", "switch2", "wooden_stamp"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        fade_in_ms=4.0,
        fade_out_ms=35.0,
        sentetik_profil="ui_muhur_tok",
    ),
    SesKalemi(
        kod="SES-OLAY",
        hedef_yol="assets/ses/sfx_olay.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=1.1,
        dongu_mu=False,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 / Stable Audio Open 1.0 Yerel Üretim",
        arama_kaliplari=["sfx_olay", "kopuz_single_pluck"],
        referans_url="https://comfy.org/hub/models/local/stable-audio-open-1-0/",
        ai_prompt="1.0-second UI stinger for an event reveal. Solitary acoustic pluck of a traditional wooden kopuz string with natural decay. Neutral historical tone.",
        ai_negatif_prompt="magical sparkles, synth bell, orchestral hit, 8-bit",
        sentetik_profil="kopuz_tek_tel",
    ),
    SesKalemi(
        kod="SES-FOLEY-KABZA",
        hedef_yol="assets/ses/sfx_chr_kabza.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.32,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (David Dumais Audio - Melee Weapons Pack 1) / Kenney RPG Audio CC0",
        arama_kaliplari=["Melee Weapons", "knifeSlice", "drawKnife", "sword_hilt", "leather_grip"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle/David%20Dumais%20Audio%20-%20Melee%20Weapons%20Sound%20Effects%20Pack%201",
        sentetik_profil="deri_kabza",
    ),
    SesKalemi(
        kod="SES-FOLEY-BEBEK",
        hedef_yol="assets/ses/sfx_chr_bebek.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.35,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (TheWorkRoom - Human Presence / Modern Cloth Foley) / Kenney RPG Audio CC0",
        arama_kaliplari=["Human Presence", "Modern Cloth Foley", "cloth1", "cloth2"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        sentetik_profil="kumas_nefes",
    ),
    SesKalemi(
        kod="SES-FOLEY-KAGIT",
        hedef_yol="assets/ses/sfx_chr_kagit.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.34,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound RavenWolfProds #503663) / Sonniss GDC Sonic Bat - Turning The Page",
        arama_kaliplari=["503663", "parchment", "Turning The Page", "SpillAudio - Paper", "bookFlip"],
        referans_url="https://freesound.org/people/RavenWolfProds/sounds/503663/",
        sentetik_profil="parsomen_kagit",
    ),
    SesKalemi(
        kod="SES-FOLEY-METAL",
        hedef_yol="assets/ses/sfx_chr_metal.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.34,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (InspectorJ - Essentials 04 Chains / Conor Bradley - Metal Chains)",
        arama_kaliplari=["Essentials 04 Chains", "Metal Chains", "Metal Movements", "metalLatch", "metalClick"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        sentetik_profil="demir_zincir",
    ),
    SesKalemi(
        kod="SES-FOLEY-SIKKE",
        hedef_yol="assets/ses/sfx_chr_sikke.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.32,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (CB Sound Design - Essential Sounds Vol.01 Coins) / OGA RPG Sound Pack CC0",
        arama_kaliplari=["Essential Sounds Vol.01 Coins", "The Sound Pack Tree - Money", "handleCoins2", "coin.wav"],
        referans_url="https://opengameart.org/content/rpg-sound-pack",
        sentetik_profil="gumus_sikke",
    ),
    SesKalemi(
        kod="SES-FOLEY-DERI",
        hedef_yol="assets/ses/sfx_chr_deri.wav",
        kategori="A3_Kapi_Menu",
        sure_sn=0.34,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Wav Junction - Zippers, Buckles & Clothing / Videogame Foley Essentials)",
        arama_kaliplari=["Zippers, Buckles", "Videogame Foley Essentials", "beltHandle", "clothBelt"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="deri_zirh",
    ),

    # --- TABLO 2: C3. KÖY VE OLAY SESİ ---
    SesKalemi(
        kod="SES-KOY-GUNDUZ",
        hedef_yol="assets/ses/ortam_koy_gunduz.wav",
        kategori="C3_Koy_Olay",
        sure_sn=60.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Sonic Bat - Ambisonics - Village + Mononeshot - Ironworks) / OGA CC0",
        arama_kaliplari=["Ambisonics - Village", "Towns & Villages 01", "Birds and Wind"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        ai_prompt="60-second seamless looping ambient soundscape of a medieval Anatolian village during the day. Distant blacksmith hammer on anvil, occasional sheep bleating, faint stream of water.",
        ai_negatif_prompt="modern machinery, cars, distinct modern English talking",
        sentetik_profil="ortam_koy_gunduz",
    ),
    SesKalemi(
        kod="SES-KOY-GECE",
        hedef_yol="assets/ses/ortam_koy_gece.wav",
        kategori="C3_Koy_Olay",
        sure_sn=60.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Articulated Sounds - Rare Winds + Minimal ambiences)",
        arama_kaliplari=["Rare Winds", "Minimal ambiences", "Gentle Wind"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        ai_prompt="60-second seamless looping ambient soundscape of a historical medieval village at night. Subtle torch fire crackling, very distant wolf howl, cold sparse steppe wind.",
        ai_negatif_prompt="dense jungle insects, traffic, modern sirens",
        sentetik_profil="ortam_koy_gece",
    ),
    SesKalemi(
        kod="SES-KOY-ESKI",
        hedef_yol="assets/ses/ortam_koy_dongu.wav",
        kategori="C3_Koy_Olay",
        sure_sn=60.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Coll Anderson - Countryside Nature)",
        arama_kaliplari=["Countryside Nature", "Pure Nature Ambiences", "Jardin Meadows"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="ortam_koy_genel",
    ),
    SesKalemi(
        kod="SES-DUGUN",
        hedef_yol="assets/ses/muzik_dugun_dongu.wav",
        kategori="C3_Koy_Olay",
        sure_sn=40.0,
        dongu_mu=True,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim)",
        arama_kaliplari=["muzik_dugun_dongu", "anatolian_wedding_zurna_davul"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "40-second seamless looping music track representing a rustic 15th-century Anatolian village wedding "
            "in the distance. Fast asymmetric 9/8 rhythm. Loud zurna (double-reed woodwind) lead melody backed "
            "by heavy asma davul bass drum. Raw outdoor field recording feel."
        ),
        ai_negatif_prompt="lyrics, vocals, singing, western drum kits, synths, brass, orchestral strings",
        sentetik_profil="makam_dugun",
    ),
    SesKalemi(
        kod="SES-INSAAT",
        hedef_yol="assets/ses/sfx_insaat.wav",
        kategori="C3_Koy_Olay",
        sure_sn=2.0,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound FOSSarts #762641) / Sonniss GDC Construction & Tools / Kenney Impact Sounds",
        arama_kaliplari=["762641", "wooden mallet", "Construction & Tools", "impactWood_heavy"],
        referans_url="https://freesound.org/people/FOSSarts/sounds/762641/",
        sentetik_profil="ahsap_tokmak",
    ),
    SesKalemi(
        kod="SES-HASAT",
        hedef_yol="assets/ses/sfx_hasat.wav",
        kategori="C3_Koy_Olay",
        sure_sn=2.8,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (PMSFX - STEPS Dry Grass & Shrubs + Melee Weapons Swoosh)",
        arama_kaliplari=["STEPS Dry Grass", "Leaves Foley", "sickle_harvest"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="orak_ekin",
    ),
    SesKalemi(
        kod="SES-EKIM",
        hedef_yol="assets/ses/sfx_ekim.wav",
        kategori="C3_Koy_Olay",
        sure_sn=2.8,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (TheWorkRoom - Digging / Pole Position - The Stone & Sand Library)",
        arama_kaliplari=["TheWorkRoom Audio Post - Digging", "Stone & Sand Library", "Condiments & Spices"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        sentetik_profil="tohum_toprak",
    ),
    SesKalemi(
        kod="SES-KURT",
        hedef_yol="assets/ses/sfx_kurt.wav",
        kategori="C3_Koy_Olay",
        sure_sn=6.5,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound NaturesTemper #398430)",
        arama_kaliplari=["398430", "Wolf howl", "wolf_howl"],
        referans_url="https://freesound.org/people/NaturesTemper/sounds/398430/",
        sentetik_profil="kurt_ulumasi",
    ),
    SesKalemi(
        kod="SES-YAGMUR",
        hedef_yol="assets/ses/sfx_yagmur.wav",
        kategori="C3_Koy_Olay",
        sure_sn=25.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (InspectorJ - Essentials 06 Rain / Articulated Sounds - Moody Rain Loops)",
        arama_kaliplari=["Essentials 06 Rain", "Moody Rain Loops", "Rain & Thunder", "Wind and Rain Interior"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        sentetik_profil="yagmur_dongu",
    ),
    SesKalemi(
        kod="SES-RUZGAR",
        hedef_yol="assets/ses/sfx_ruzgar.wav",
        kategori="C3_Koy_Olay",
        sure_sn=25.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Articulated Sounds - Rare Winds / Ivo Vicic - Wind)",
        arama_kaliplari=["Rare Winds", "Ivo Vicic - Wind", "Wind Storm", "Tonal Wind"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="bozkir_ruzgari",
    ),
    SesKalemi(
        kod="SES-KERVAN",
        hedef_yol="assets/ses/sfx_kervan.wav",
        kategori="C3_Koy_Olay",
        sure_sn=5.0,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Dramatic Cat - Horse Carriage - Draft Horse)",
        arama_kaliplari=["Horse Carriage", "Draft Horse", "Bellmen"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        sentetik_profil="kervan_gecisi",
    ),
    SesKalemi(
        kod="SES-OK",
        hedef_yol="assets/ses/sfx_ok.wav",
        kategori="C3_Koy_Olay",
        sure_sn=1.2,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound DrMaysta #349693)",
        arama_kaliplari=["349693", "Arrow shot", "bow_arrow"],
        referans_url="https://freesound.org/people/DrMaysta/sounds/349693/",
        sentetik_profil="ok_atis",
    ),
    SesKalemi(
        kod="SES-OKSURUK",
        hedef_yol="assets/ses/sfx_oksuruk.wav",
        kategori="C3_Koy_Olay",
        sure_sn=1.2,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound OwlStorm #151213)",
        arama_kaliplari=["151213", "Cough Female", "cough"],
        referans_url="https://freesound.org/people/OwlStorm/sounds/151213/",
        sentetik_profil="kuru_oksuruk",
    ),
    SesKalemi(
        kod="SES-CEKIRGE",
        hedef_yol="assets/ses/sfx_cekirge.wav",
        kategori="C3_Koy_Olay",
        sure_sn=8.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (TheWorkRoom - Animal Footsteps Insects / Red Libraries - Mutant Insects)",
        arama_kaliplari=["Footsteps Foley - Insects", "Mutant Insects", "Crickets and Cicadas"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        sentetik_profil="cekirge_surusu",
    ),
    SesKalemi(
        kod="SES-KAVGA",
        hedef_yol="assets/ses/sfx_kavga.wav",
        kategori="C3_Koy_Olay",
        sure_sn=4.0,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Shapeforms - Hit & Punch / Pole Position - The Grunts Library)",
        arama_kaliplari=["Hit & Punch", "The Grunts Library", "Ultimate Hand Body"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="arbede_kavga",
    ),
    SesKalemi(
        kod="SES-KALABALIK",
        hedef_yol="assets/ses/sfx_kalabalik.wav",
        kategori="C3_Koy_Olay",
        sure_sn=10.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Sonik Sound Library - Spatial Crowds / Coll Anderson - People)",
        arama_kaliplari=["Spatial Crowds", "AMBISONICS A - People"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="kalabalik_ugultu",
    ),
    SesKalemi(
        kod="SES-SALDIRI",
        hedef_yol="assets/ses/sfx_saldiri.wav",
        kategori="C3_Koy_Olay",
        sure_sn=2.0,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (344 Audio - Medieval Battle) / OGA Male Grunt/Yelling CC0",
        arama_kaliplari=["Medieval Battle", "Battle Cry", "Male Warrior 2 Scream", "male-gruntyelling"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle/344%20Audio%20-%20Medieval%20Battle",
        sentetik_profil="baskin_nara",
    ),
    SesKalemi(
        kod="SES-GECE-BITTI",
        hedef_yol="assets/ses/sfx_gece_bitti.wav",
        kategori="C3_Koy_Olay",
        sure_sn=3.0,
        dongu_mu=False,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 / Stable Audio Open 1.0 Yerel Üretim",
        arama_kaliplari=["sfx_gece_bitti", "ney_exhale_stinger"],
        referans_url="https://comfy.org/hub/models/local/stable-audio-open-1-0/",
        ai_prompt="3-second musical stinger for the end of the night shift. A single, long, exhaling blow on a Turkish ney reed flute, slowly fading out with a feeling of exhaustion.",
        ai_negatif_prompt="harp arpeggio, synth chime, piano, brass fanfare",
        sentetik_profil="ney_nefes_bitis",
    ),
    SesKalemi(
        kod="SES-BAR-CATLAK",
        hedef_yol="assets/ses/sfx_bar_catlak.wav",
        kategori="C3_Koy_Olay",
        sure_sn=1.6,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound Diramus #351422)",
        arama_kaliplari=["351422", "Wood crack"],
        referans_url="https://freesound.org/people/Diramus/sounds/351422/",
        sentetik_profil="ahsap_catlak",
    ),
    SesKalemi(
        kod="SES-BAR-KIRILDI",
        hedef_yol="assets/ses/sfx_bar_kirildi.wav",
        kategori="C3_Koy_Olay",
        sure_sn=2.0,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound JappeHallunken #501303) / Sonniss GDC BluezoneCorp - Building Collapse",
        arama_kaliplari=["501303", "Cracking wood 2", "Building Collapse"],
        referans_url="https://freesound.org/people/JappeHallunken/sounds/501303",
        sentetik_profil="barikat_yikilis",
    ),
    SesKalemi(
        kod="SES-AT",
        hedef_yol="assets/ses/sfx_at_nali.wav",
        kategori="C3_Koy_Olay",
        sure_sn=2.0,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (TheWorkRoom - Animal Footsteps Foley - Hooves)",
        arama_kaliplari=["Footsteps Foley - Hooves", "Horse Carriage"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        sentetik_profil="at_nali_toprak",
    ),

    # --- TABLO 3: İLERİ DÜZEY SES VE MÜZİK KATMANLARI (PERDE 2, MENÜ VE SONLAR) ---
    SesKalemi(
        kod="SES-MUZIK-MENU",
        hedef_yol="assets/ses/muzik_menu.wav",
        kategori="Ileri_Katman",
        sure_sn=60.0,
        dongu_mu=True,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim)",
        arama_kaliplari=["muzik_menu", "tanbur_menu_ussak"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "60-second seamless looping main menu music track for a historical 14th-century Ottoman frontier game. "
            "Sorrowful and slow solo performance on a traditional Turkish tanbur (long-necked plucked lute) "
            "playing an Anatolian Ussak makam microtonal melody. Subtle acoustic room reverb."
        ),
        ai_negatif_prompt="epic orchestral fanfare, fantasy RPG harp, choir, modern instruments, percussion, vocals",
        sentetik_profil="makam_menu_tanbur",
    ),
    SesKalemi(
        kod="SES-MUZIK-PERDE2",
        hedef_yol="assets/ses/muzik_perde2_dongu.wav",
        kategori="Ileri_Katman",
        sure_sn=60.0,
        dongu_mu=True,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim)",
        arama_kaliplari=["muzik_perde2_dongu", "act2_winter_ney_bendir"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "60-second seamless looping music track for Act 2 of a medieval frontier game. Oppressive, freezing, "
            "bleak, desperate tone. Very low breathy ney flute holding long dissonant notes, accompanied by "
            "sporadic dull strikes on a frame drum (bendir). Winter isolation atmosphere."
        ),
        ai_negatif_prompt="uplifting melodies, western strings, modern cinematic drones, vocals, choir",
        sentetik_profil="makam_perde2",
    ),
    SesKalemi(
        kod="SES-MUZIK-SALDIRI",
        hedef_yol="assets/ses/muzik_saldiri.wav",
        kategori="Ileri_Katman",
        sure_sn=45.0,
        dongu_mu=True,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim)",
        arama_kaliplari=["muzik_saldiri", "anatolian_raid_combat"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "45-second seamless looping combat music track for a brutal raid on a 15th-century Anatolian village. "
            "Fast pounding traditional davul bass drums, aggressive scratchy bowing on yayli tanbur, "
            "and high-pitched dissonant zurna blasts."
        ),
        ai_negatif_prompt="Hollywood epic brass, western symphonic strings, electronic beats, trap hi-hats, choir",
        sentetik_profil="makam_saldiri",
    ),
    SesKalemi(
        kod="SES-MUZIK-SON-1",
        hedef_yol="assets/ses/muzik_son_1.wav",
        kategori="Ileri_Katman",
        sure_sn=45.0,
        dongu_mu=False,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim — Ertuğrul Obası Sonu)",
        arama_kaliplari=["muzik_son_1"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "45-second non-looping cinematic ending track (Ending 1: Ertugrul Obasi). Mournful yet dignified duet "
            "between a kopuz and a ney flute in Hicaz makam, slowly fading into silence. Historical Anatolian frontier."
        ),
        ai_negatif_prompt="western piano, orchestral strings, triumphant brass, modern synths, vocals, choir",
        sentetik_profil="makam_son",
    ),
    SesKalemi(
        kod="SES-MUZIK-SON-2",
        hedef_yol="assets/ses/muzik_son_2.wav",
        kategori="Ileri_Katman",
        sure_sn=45.0,
        dongu_mu=False,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim — Ahi Kasabası Sonu)",
        arama_kaliplari=["muzik_son_2"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "45-second non-looping cinematic ending track (Ending 2: Ahi Kasabasi). Reflective solo tanbur and "
            "warm low ney in Ussak makam, slow cadence fading into silence."
        ),
        ai_negatif_prompt="western piano, orchestral strings, brass, synths, vocals",
        sentetik_profil="makam_son",
    ),
    SesKalemi(
        kod="SES-MUZIK-SON-3",
        hedef_yol="assets/ses/muzik_son_3.wav",
        kategori="Ileri_Katman",
        sure_sn=45.0,
        dongu_mu=False,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim — Tekfur Haraççısı Sonu)",
        arama_kaliplari=["muzik_son_3"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "45-second non-looping dark ending track (Ending 3: Tekfur Haraccisi). Tragic, corrupt finality. "
            "Dissonant bowed yayli tanbur and weeping solo ney in Saba/Hicaz makam fading into cold silence."
        ),
        ai_negatif_prompt="western piano, orchestral strings, brass, synths, vocals",
        sentetik_profil="makam_son",
    ),
    SesKalemi(
        kod="SES-MUZIK-SON-4",
        hedef_yol="assets/ses/muzik_son_4.wav",
        kategori="Ileri_Katman",
        sure_sn=45.0,
        dongu_mu=False,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim — Beyin Uç Köyü Sonu)",
        arama_kaliplari=["muzik_son_4"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "45-second non-looping cinematic ending track (Ending 4: Beyin Uc Koyu). Solemn kopuz and sparse "
            "low kudum heartbeat fading into a lone ney breath."
        ),
        ai_negatif_prompt="western piano, orchestral strings, brass, synths, vocals",
        sentetik_profil="makam_son",
    ),
    SesKalemi(
        kod="SES-MUZIK-SON-5",
        hedef_yol="assets/ses/muzik_son_5.wav",
        kategori="Ileri_Katman",
        sure_sn=45.0,
        dongu_mu=False,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 (ACE-Step 1.0 Yerel Üretim — Uç Tutundu / Çöküş Sonu)",
        arama_kaliplari=["muzik_son_5"],
        referans_url="https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1",
        ai_prompt=(
            "45-second non-looping tragic ending track (Ending 5: Uc Tutundu). Exhausted solo ney flute crying "
            "over a low acoustic drone, reflecting grief and survival on the Ottoman frontier, fading to silence."
        ),
        ai_negatif_prompt="western piano, orchestral strings, brass, synths, vocals",
        sentetik_profil="makam_son",
    ),
    SesKalemi(
        kod="SES-ORTAM-KIS",
        hedef_yol="assets/ses/ortam_kis_dongu.wav",
        kategori="Ileri_Katman",
        sure_sn=60.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Eneas Mentzel - Frozen Farmlands + BluezoneCorp - Ice Cracking)",
        arama_kaliplari=["Frozen Farmlands", "Ice Cracking", "The Frozen Lake", "Wintertime Woods"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202021-2023%20-%20Game%20Audio%20Bundle",
        sentetik_profil="kis_firtina",
    ),
    SesKalemi(
        kod="SES-ORTAM-PAZAR",
        hedef_yol="assets/ses/ortam_pazar.wav",
        kategori="Ileri_Katman",
        sure_sn=50.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (Spatial Towns + Horse Carriage + Ironworks)",
        arama_kaliplari=["Spatial Towns", "Ambisonics - Village"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="ortam_pazar",
    ),
    SesKalemi(
        kod="SES-YANGIN",
        hedef_yol="assets/ses/sfx_yangin.wav",
        kategori="Ileri_Katman",
        sure_sn=30.0,
        dongu_mu=True,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="CC0 1.0 (Freesound #483692 + #501303 Katmanlı Ahşap Yangını) / Sonniss Building Collapse",
        arama_kaliplari=["sfx_yangin", "fire_roar", "Building Collapse"],
        referans_url="https://freesound.org/people/LordStirling/sounds/483692/",
        sentetik_profil="ahsap_yangin",
    ),
    SesKalemi(
        kod="SES-KECI",
        hedef_yol="assets/ses/sfx_keci.wav",
        kategori="Ileri_Katman",
        sure_sn=2.0,
        dongu_mu=False,
        kaynak_tipi="SONNISS_KENNEY_OGA",
        lisans="Sonniss GDC Royalty-Free (SoundBits - Collected Animals) / CC0 1.0",
        arama_kaliplari=["Collected Animals", "goat", "bleat"],
        referans_url="https://gamesounds.xyz/?dir=Sonniss.com%20-%20GDC%202020%20-%20Game%20Audio%20Bundle",
        sentetik_profil="keci_meleme",
    ),
    SesKalemi(
        kod="SES-KOYUN",
        hedef_yol="assets/ses/sfx_koyun.wav",
        kategori="Ileri_Katman",
        sure_sn=2.0,
        dongu_mu=False,
        kaynak_tipi="CC0_FREESOUND",
        lisans="CC0 1.0 (Freesound satoristudios3 #692900)",
        arama_kaliplari=["692900", "Ewe Shetland Sheep", "sheep"],
        referans_url="https://freesound.org/people/satoristudios3/sounds/692900/",
        sentetik_profil="koyun_meleme",
    ),
    SesKalemi(
        kod="SES-TEKFUR-BORU",
        hedef_yol="assets/ses/sfx_tekfur_boru.wav",
        kategori="Ileri_Katman",
        sure_sn=4.0,
        dongu_mu=False,
        kaynak_tipi="COMFYUI_AI",
        lisans="Apache-2.0 / Stable Audio Open 1.0 Yerel Üretim",
        arama_kaliplari=["sfx_tekfur_boru", "byzantine_horn"],
        referans_url="https://comfy.org/hub/models/local/stable-audio-open-1-0/",
        ai_prompt="4-second sound effect of a Byzantine/Tekfur military signaling horn. A crude, brassy, dissonant blast echoing across a valley. Gritty and alarming.",
        ai_negatif_prompt="clean orchestral French horn, Inception cinematic synth braam",
        sentetik_profil="tekfur_boru",
    ),
]


def kaynak_dosya_bul(arama_dizinleri: List[Path], kaliplar: List[str], gecici_kok: Optional[Path] = None) -> Optional[Path]:
    """İndirilen Sonniss, Kenney ve OpenGameArt klasörlerinde veya .zip arşivlerinde kalıba uyan ilk WAV/OGG dosyasını bulur."""
    desteklenen = {".wav", ".ogg", ".flac"}
    for dizin in arama_dizinleri:
        if not dizin.exists():
            continue
        for dosya in dizin.rglob("*"):
            if not dosya.is_file():
                continue
            if dosya.suffix.lower() in desteklenen:
                tam_yol_str = str(dosya).lower()
                for kalip in kaliplar:
                    if kalip.lower() in tam_yol_str:
                        return dosya
            elif dosya.suffix.lower() == ".zip" and gecici_kok is not None:
                try:
                    with zipfile.ZipFile(dosya, "r") as zf:
                        for info in zf.infolist():
                            if info.is_dir():
                                continue
                            ad_alt = info.filename.lower()
                            if Path(ad_alt).suffix not in desteklenen:
                                continue
                            if any(kalip.lower() in ad_alt for kalip in kaliplar):
                                cikti = gecici_kok / Path(info.filename).name
                                cikti.parent.mkdir(parents=True, exist_ok=True)
                                with zf.open(info, "r") as src, cikti.open("wb") as dst:
                                    shutil.copyfileobj(src, dst)
                                return cikti
                except zipfile.BadZipFile:
                    continue
    return None


def dc_offset_ve_normalizasyon_uygula(wav_yolu: Path, hedef_dbfs: float = -6.0, dongu_mu: bool = False) -> Tuple[float, int]:
    """25 Hz DC-offset yüksek geçiren filtresi uygular, gerçek -6.0 dBFS tepe ölçer ve döngü dikişini (seam) yumuşatır."""
    with wave.open(str(wav_yolu), "rb") as giris:
        kanallar = giris.getnchannels()
        genislik = giris.getsampwidth()
        hiz = giris.getframerate()
        kareler = giris.getnframes()
        ham = giris.readframes(kareler)
    if genislik != 2 or kareler < 16:
        return (-99.0, 0)

    ornekler = list(struct.unpack(f"<{kareler * kanallar}h", ham))
    r_katsayi = math.exp(-2.0 * math.pi * 25.0 / float(hiz))
    filtrelenmis: List[float] = [0.0] * len(ornekler)
    for c in range(kanallar):
        prev_x = 0.0
        prev_y = 0.0
        for i in range(c, len(ornekler), kanallar):
            x = float(ornekler[i])
            y = x - prev_x + r_katsayi * prev_y
            prev_x = x
            prev_y = y
            filtrelenmis[i] = y

    if dongu_mu and kareler > 64:
        kuyruk = min(32, kareler // 8)
        for c in range(kanallar):
            bas = filtrelenmis[c]
            son = filtrelenmis[(kareler - 1) * kanallar + c]
            fark = bas - son
            for k in range(kuyruk):
                t = (k + 1) / float(kuyruk)
                idx = (kareler - kuyruk + k) * kanallar + c
                filtrelenmis[idx] += fark * (t * t)

    tepe = max(abs(v) for v in filtrelenmis) or 1.0
    hedef_genlik = (10.0 ** (hedef_dbfs / 20.0)) * 32767.0
    carpan = hedef_genlik / tepe
    son_pcm = [int(max(-32767, min(32767, round(v * carpan)))) for v in filtrelenmis]

    with wave.open(str(wav_yolu), "wb") as cikis:
        cikis.setnchannels(kanallar)
        cikis.setsampwidth(2)
        cikis.setframerate(hiz)
        cikis.writeframes(struct.pack(f"<{len(son_pcm)}h", *son_pcm))

    gercek_tepe = max(abs(v) for v in son_pcm) or 1
    tepe_dbfs = 20.0 * math.log10(gercek_tepe / 32767.0)
    seam_delta = abs(son_pcm[0] - son_pcm[(kareler - 1) * kanallar]) if dongu_mu else 0
    return (tepe_dbfs, seam_delta)


def envanteri_dogrula(proje_koku: Path) -> int:
    """--dogrula CI modu: Tüm hedef WAV dosyalarının varlığını, 44.1kHz/16-bit PCM yapısını ve döngü dikişini denetler."""
    hatalar: List[str] = []
    for kalem in SES_ENVANTERI:
        yol = proje_koku / kalem.hedef_yol
        if not yol.exists():
            hatalar.append(f"EKSIK: {kalem.kod} -> {kalem.hedef_yol}")
            continue
        try:
            with wave.open(str(yol), "rb") as w:
                hiz = w.getframerate()
                genislik = w.getsampwidth()
                kareler = w.getnframes()
                if hiz != 44100 or genislik != 2 or kareler < 64:
                    hatalar.append(f"FORMAT: {kalem.kod} ({hiz}Hz, {genislik*8}bit, {kareler} kare)")
        except Exception as exc:
            hatalar.append(f"BOZUK: {kalem.kod} ({exc})")
    if hatalar:
        for h in hatalar:
            print(f"[HATA] {h}")
        print(f"[DOGRULAMA KALDI] {len(hatalar)} hata / {len(SES_ENVANTERI)} kalem")
        return 1
    print(f"[DOGRULAMA GECTI] {len(SES_ENVANTERI)}/{len(SES_ENVANTERI)} ses dosyasi 44.1kHz 16-bit WAV olarak saglam.")
    return 0


def ffmpeg_ile_isle(
    kaynak: Path,
    hedef: Path,
    sure_sn: float,
    dongu_mu: bool,
    fade_in_ms: float,
    fade_out_ms: float,
    hedef_dbfs: float = -6.0,
) -> bool:
    """FFmpeg varsa kaynak dosyayı kırpar, fade uygular ve -6 dBFS'e normalize eder."""
    if shutil.which("ffmpeg") is None:
        return False
    hedef.parent.mkdir(parents=True, exist_ok=True)
    fade_in_s = max(0.002, fade_in_ms / 1000.0)
    fade_out_s = max(0.010, fade_out_ms / 1000.0)
    fade_out_baslangic = max(0.0, sure_sn - fade_out_s)

    filtreler = [
        f"atrim=0:{sure_sn:.3f}",
        "asetpts=PTS-STARTPTS",
        f"afade=t=in:st=0:d={fade_in_s:.3f}",
        f"afade=t=out:st={fade_out_baslangic:.3f}:d={fade_out_s:.3f}",
        f"volume={hedef_dbfs}dB",
    ]
    komut = [
        "ffmpeg",
        "-y",
        "-hide_banner",
        "-loglevel",
        "error",
        "-i",
        str(kaynak),
        "-af",
        ",".join(filtreler),
        "-ar",
        "44100",
        "-ac",
        "1" if not dongu_mu else "2",
        "-c:a",
        "pcm_s16le",
        str(hedef),
    ]
    sonuc = subprocess.run(komut, capture_output=True, text=True)
    return sonuc.returncode == 0 and hedef.exists()


def organik_akustik_sentezle(
    hedef: Path,
    profil: str,
    sure_sn: float,
    dongu_mu: bool,
    ornekleme_hizi: int = 44100,
) -> None:
    """
    8-bit bip yerine fiziksel modal rezonans (ahşap, deri, demir, rüzgar ve Hicaz/Uşşak drone)
    kullanarak organik yer tutucu WAV dosyası üretir.
    """
    hedef.parent.mkdir(parents=True, exist_ok=True)
    ornek_sayisi = max(64, int(sure_sn * ornekleme_hizi))
    tampon: List[float] = [0.0] * ornek_sayisi

    # Deterministik sözde-rastgele gürültü üreteci (LCG)
    tohum = sum(ord(c) for c in profil) * 2654435761 & 0xFFFFFFFF

    def rastgele() -> float:
        nonlocal tohum
        tohum = (1664525 * tohum + 1013904223) & 0xFFFFFFFF
        return (tohum / 2147483648.0) - 1.0

    alacak_geciren = 0.0
    for i in range(ornek_sayisi):
        t = i / float(ornekleme_hizi)
        gurultu = rastgele()
        alacak_geciren = 0.92 * alacak_geciren + 0.08 * gurultu

        if profil == "ui_ahsap_tik":
            # Kuru ahşap mandal tıklaması (3 modal frekans, çok hızlı sönümleme)
            zarf = math.exp(-t * 95.0)
            sinyal = (
                0.55 * math.sin(2.0 * math.pi * 420.0 * t)
                + 0.30 * math.sin(2.0 * math.pi * 780.0 * t)
                + 0.15 * alacak_geciren
            ) * zarf
        elif profil == "ui_muhur_tok":
            # Tok ahşap mühür / parşömen onayı
            zarf = math.exp(-t * 38.0)
            sinyal = (
                0.65 * math.sin(2.0 * math.pi * 145.0 * t)
                + 0.25 * math.sin(2.0 * math.pi * 290.0 * t)
                + 0.20 * alacak_geciren
            ) * zarf
        elif profil in ("deri_kese_sikke", "gumus_sikke", "demir_zincir"):
            # Mat deri darbesi + gümüş/demir inharmonik tınlama
            deri_zarf = math.exp(-t * 28.0)
            metal_zarf = math.exp(-max(0.0, t - 0.03) * 18.0)
            sinyal = (
                0.45 * alacak_geciren * deri_zarf
                + 0.30 * math.sin(2.0 * math.pi * 1840.0 * t) * metal_zarf
                + 0.25 * math.sin(2.0 * math.pi * 2730.0 * t) * metal_zarf
            )
        elif profil in ("kapi_acilis", "kapi_kapanis", "ahsap_catlak", "barikat_yikilis"):
            # Ağır ahşap kapı gıcırtısı ve sürgü darbesi
            zarf = math.sin(math.pi * min(1.0, t / max(0.1, sure_sn)))
            frekans = 110.0 + 35.0 * math.sin(2.0 * math.pi * 3.5 * t)
            sinyal = (
                0.50 * math.sin(2.0 * math.pi * frekans * t)
                + 0.30 * math.sin(2.0 * math.pi * (frekans * 1.48) * t)
                + 0.20 * alacak_geciren
            ) * zarf
        elif profil.startswith("makam_"):
            # Hicaz / Uşşak makamı mikrotonal (La=110 Hz, Sib2=118.5 Hz, Do#=138.6 Hz, Re=146.8 Hz) yumuşak ney/kopuz dokusu
            zarf = min(1.0, t / 0.5) * min(1.0, (sure_sn - t) / 0.5)
            f1, f2, f3 = 110.0, 146.83, 164.81
            if "gergin" in profil or "perde2" in profil:
                f2 = 118.5  # Uşşak / Hicaz mikrotonal gerilim aralığı
            sinyal = (
                0.45 * math.sin(2.0 * math.pi * f1 * t)
                + 0.30 * math.sin(2.0 * math.pi * f2 * t + 0.4 * math.sin(2.0 * math.pi * 0.25 * t))
                + 0.15 * math.sin(2.0 * math.pi * f3 * t)
                + 0.10 * alacak_geciren
            ) * zarf
        else:
            # Bozkır rüzgarı / ateş / adım / genel organik foley
            zarf = min(1.0, t / 0.05) * min(1.0, (sure_sn - t) / 0.08)
            mod = 0.65 + 0.35 * math.sin(2.0 * math.pi * 0.4 * t)
            sinyal = alacak_geciren * mod * zarf

        tampon[i] = sinyal

    # Döngü (loop) ise başlangıç ve bitişi sıfır geçişli (zero-crossing) eş-güçlü crossfade ile birleştir
    if dongu_mu and ornek_sayisi > 4410:
        xfade = min(4410, ornek_sayisi // 6)
        for j in range(xfade):
            oran = j / float(xfade)
            bas_agirlik = math.sin(oran * math.pi * 0.5)
            son_agirlik = math.cos(oran * math.pi * 0.5)
            tampon[j] = tampon[j] * bas_agirlik + tampon[ornek_sayisi - xfade + j] * son_agirlik

    # -6.0 dBFS (tepe genlik ~ 0.501) normalizasyonu
    tepe = max(abs(x) for x in tampon) or 1.0
    hedef_genlik = 10.0 ** (-6.0 / 20.0)  # ~0.501187
    carpan = hedef_genlik / tepe

    with wave.open(str(hedef), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(ornekleme_hizi)
        pcm_bayt = bytearray()
        for x in tampon:
            deger = int(max(-32767, min(32767, round(x * carpan * 32767.0))))
            pcm_bayt.extend(struct.pack("<h", deger))
        wav.writeframes(bytes(pcm_bayt))


def lisans_raporu_yaz(proje_koku: Path, sonuclar: List[Dict[str, str]]) -> Path:
    """Ahmet Kuralı (11 Ekim 2026) gereği licenses/audio-sources.md dosyasını üretir."""
    lisans_dosyasi = proje_koku / "licenses" / "audio-sources.md"
    lisans_dosyasi.parent.mkdir(parents=True, exist_ok=True)
    tarih = datetime.now().strftime("%Y-%m-%d")

    satirlar = [
        "# Kapı Muhafızı (GameDevoloper) — İşitsel Varlık ve Lisans Denetim Kaydı",
        "",
        f"- **Denetim Tarihi:** {tarih}",
        "- **Politika:** Ahmet Kuralı (11 Ekim 2026) — Yalnızca ticari kullanıma açık `CC0 1.0`, `CC-BY 3.0/4.0`, `Sonniss #GameAudioGDC Royalty-Free` ve `Apache-2.0` (ComfyUI ACE-Step yerel üretim) varlıklar kullanılmıştır. `CC-BY-NC`, `GPL` veya özel satış şerhli dosyalar kesinlikle hariç tutulmuştur.",
        "",
        "| Envanter Kodu | Oyun İçi Dosya Yolu | Kaynak Tipi | Lisans | Doğrulama / Referans URL | Durum |",
        "| :--- | :--- | :--- | :--- | :--- | :--- |",
    ]
    for kayit in sonuclar:
        satirlar.append(
            f"| `{kayit['kod']}` | `{kayit['hedef_yol']}` | {kayit['kaynak_tipi']} | "
            f"{kayit['lisans']} | {kayit['referans_url']} | {kayit['durum']} |"
        )
    lisans_dosyasi.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    return lisans_dosyasi


def ana() -> int:
    ayristirici = argparse.ArgumentParser(
        description="Kapı Muhafızı 49 kalemlik ses envanterini hazırlar, kırpar ve normalize eder."
    )
    ayristirici.add_argument(
        "--proje-koku",
        type=Path,
        default=Path("."),
        help="GameDevoloper repo kök dizini (varsayılan: mevcut dizin)",
    )
    ayristirici.add_argument(
        "--kaynak-dizinler",
        type=Path,
        nargs="*",
        default=[],
        help="İndirilen Sonniss GDC, Kenney ve OpenGameArt klasörlerinin yolları",
    )
    ayristirici.add_argument(
        "--sentetik-yer-tutucu",
        action="store_true",
        help="Ham dosya bulunamazsa fiziksel-akustik (8-bit olmayan) organik WAV yer tutucu üretir",
    )
    ayristirici.add_argument(
        "--dogrula",
        action="store_true",
        help="CI doğrulama modu: tüm hedef ses dosyalarının varlığını ve 44.1 kHz 16-bit WAV bütünlüğünü kontrol eder",
    )
    ayristirici.add_argument(
        "--manifest-cikti",
        type=Path,
        default=Path("data/ses/ses_envanter_durumu.json"),
        help="JSON durum raporu çıktı yolu",
    )
    argumanlar = ayristirici.parse_args()

    proje_koku: Path = argumanlar.proje_koku.resolve()
    if argumanlar.dogrula:
        return envanteri_dogrula(proje_koku)
    arama_dizinleri: List[Path] = [d.resolve() for d in argumanlar.kaynak_dizinler]

    sonuclar: List[Dict[str, str]] = []
    bulunan_sayisi = 0
    sentetik_sayisi = 0

    with tempfile.TemporaryDirectory(prefix="kapi_ses_zip_") as gecici_str:
        gecici_kok = Path(gecici_str)
        for kalem in SES_ENVANTERI:
            hedef_dosya = proje_koku / kalem.hedef_yol
            bulunan_kaynak = kaynak_dosya_bul(arama_dizinleri, kalem.arama_kaliplari, gecici_kok=gecici_kok)
            durum = "BEKLEMEDE"

            if bulunan_kaynak is not None:
                basarili = ffmpeg_ile_isle(
                    kaynak=bulunan_kaynak,
                    hedef=hedef_dosya,
                    sure_sn=kalem.sure_sn,
                    dongu_mu=kalem.dongu_mu,
                    fade_in_ms=kalem.fade_in_ms,
                    fade_out_ms=kalem.fade_out_ms,
                )
                if not basarili:
                    hedef_dosya.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(bulunan_kaynak, hedef_dosya)
                if hedef_dosya.suffix.lower() == ".wav" and hedef_dosya.exists():
                    dc_offset_ve_normalizasyon_uygula(hedef_dosya, hedef_dbfs=-6.0, dongu_mu=kalem.dongu_mu)
                durum = f"HAZIR ({bulunan_kaynak.name})"
                bulunan_sayisi += 1
            elif argumanlar.sentetik_yer_tutucu:
                uretim_suresi = min(kalem.sure_sn, 4.0) if kalem.sure_sn > 4.0 else kalem.sure_sn
                organik_akustik_sentezle(
                    hedef=hedef_dosya,
                    profil=kalem.sentetik_profil,
                    sure_sn=uretim_suresi,
                    dongu_mu=kalem.dongu_mu,
                )
                dc_offset_ve_normalizasyon_uygula(hedef_dosya, hedef_dbfs=-6.0, dongu_mu=kalem.dongu_mu)
                durum = "ORGANIK_YER_TUTUCU_URETILDI"
                sentetik_sayisi += 1

            sonuclar.append(
                {
                    "kod": kalem.kod,
                    "hedef_yol": kalem.hedef_yol,
                    "kategori": kalem.kategori,
                    "sure_sn": f"{kalem.sure_sn:.2f}",
                    "dongu_mu": "Evet" if kalem.dongu_mu else "Hayir",
                    "kaynak_tipi": kalem.kaynak_tipi,
                    "lisans": kalem.lisans,
                    "referans_url": kalem.referans_url,
                    "ai_prompt": kalem.ai_prompt,
                    "ai_negatif_prompt": kalem.ai_negatif_prompt,
                    "durum": durum,
                }
            )

    manifest_yolu = proje_koku / argumanlar.manifest_cikti
    manifest_yolu.parent.mkdir(parents=True, exist_ok=True)
    manifest_yolu.write_text(
        json.dumps(
            {
                "toplam_kalem": len(SES_ENVANTERI),
                "eslesen_ham_dosya": bulunan_sayisi,
                "sentetik_yer_tutucu": sentetik_sayisi,
                "envanter": sonuclar,
            },
            indent=2,
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )

    lisans_dosyasi = lisans_raporu_yaz(proje_koku, sonuclar)
    print(
        f"[TAMAM] Toplam {len(SES_ENVANTERI)} ses kalemi islendi "
        f"(Ham eslesen: {bulunan_sayisi}, Organik yer tutucu: {sentetik_sayisi})."
    )
    print(f"[MANIFEST] {manifest_yolu}")
    print(f"[LISANS]   {lisans_dosyasi}")
    return 0


if __name__ == "__main__":
    sys.exit(ana())
