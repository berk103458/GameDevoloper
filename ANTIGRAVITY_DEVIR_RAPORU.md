# KAPI MUHAFIZI (`berk103458/GameDevoloper`) — ANTIGRAVITY SES, MÜZİK VE VOKAL SİSTEMİ DEVİR RAPORU

- **Tarih:** 25 Kasım 2026
- **Devreden:** Gemini (Planlama, İşitsel Mimari ve İlk 2 Modülün Derin Denetimi)
- **Devralan:** Antigravity IDE Ajanı (`GameDevoloper` / `festive` dalı)
- **Referans Belge:** [Oyun Ses Envanteri Araştırması (SES_MUZIK_ENVANTERI.md)](https://docs.google.com/document/d/1EI0CjzbvI0jPHpA6ZQ2RPOZBiEz-cxRfk_3gor26a2k/edit?usp=drivesdk&ouid=109965649027973411986) ve [GitHub Ajan Masası (Issue #11)](https://github.com/berk103458/GameDevoloper/issues/11)

---

## 1. HEDEF VE MİMARİ VİZYON (NE ÜZERİNDE ÇALIŞIYORUZ?)

**Kapı Muhafızı (`GameDevoloper`)** projesinin (Godot 4.7, GDScript, RTX 3050 4 GB VRAM üzerinde stabil 60 FPS hedefi) 14–15. yüzyıl Anadolu uç beyliği atmosferine uygun **uçtan uca ses, makam müziği ve kişilik tabanlı Türkçe konuşma/mırıltı (TTS + Procedural Speech Blip) sistemini** kuruyoruz.

### Kırmızı Çizgiler ve Zorunlu Kurallar:
1. **Ahmet Kuralı & AGENTS.md Lisans Disiplini (11 Ekim 2026):**
   - Hazır ses efektlerinde yalnızca ticari kullanıma açık **`CC0 1.0`**, **`CC-BY 3.0/4.0`** ve **[Sonniss #GameAudioGDC](https://sonniss.com/gameaudiogdc/)** (`Royalty-Free, atıfsız ticari kullanım`) ile **[Kenney](https://kenney.nl/assets/rpg-audio)** ve **[OpenGameArt](https://opengameart.org/content/rpg-sound-pack)** (`CC0`) paketleri kullanılabilir. `CC-BY-NC`, `GPL` veya özel satış şerhli dosyalar kesinlikle yasaktır. Tüm kaynaklar `licenses/audio-sources.md` ve `docs/EKSIK_ASSET_ENVANTERI.md` ile uyumlu tutulmalıdır.
2. **Psikoakustik Ayrım (Kulübe İçi Yakınlık vs. Bozkır Uzaklığı):**
   - **Kulübe İçi (`SFX_Kapi_Yakin`):** Deri akçe kesesi, parşömen, ahşap kapı sürgüsü, kılıç kabzası ve ahşap arayüz (UI) sesleri yakın mikrofonlanmış (`close-mic`), kuru (`dry`) ve sıfır dijital reverb ile çalmalıdır.
   - **Sur/Köy Dışı (`Ortam_Koy_Uzak`):** Rüzgar, kurt uluması, uzak demirci çekici ve hayvan sesleri `1800 Hz` alçak geçiren filtreden (`AudioEffectLowPassFilter`) ve hafif bozkır yankısından geçerek boğuk duyulmalıdır.
   - **Makam Müziği (`Muzik`):** Batı senfoni orkestrası, piyano, çello, Hollywood brass stinger'ları ve 8-bit chiptune kesinlikle yasaktır. Yalnızca **Hicaz ve Uşşak makamında** solo ney, kopuz, tanbur ve gerilim/panik anlarında kudüm/bendir ([ComfyUI ACE-Step 1.0](https://docs.comfy.org/tutorials/audio/ace-step/ace-step-v1) — `Apache-2.0` ticari lisans) kullanılır.
3. **Kişilik Bazlı Vokal ve Prozodi Kuralı:**
   - Her karakter kendi mizacına uygun ses tınısı, konuşma hızı (`hece_sikligi`), perde dalgalanması (`melodi_genligi`) ve vibrato ile konuşmalıdır:
     - **Kurnaz Tüccar / Çerçi / Tellal (`tuccar_kurnaz_pazarlikci` — `CHR_009` Çopur Abbas, `CHR_010` Tellal Gaffar, `CHR_019` Tuz Tüccarı, `TUC_GEZGIN`):** Hızlı, kıvrak, sinüzoidal dalgalı "pazarlıkçı" tonlama; sıkıştırılınca (`Stressed 4-7`) veya rüşvet teklif ederken `-3.5 dB` sinsi fısıltı.
     - **Sahte Maskeli Haramiler (`CHR_001` Hamza, `CHR_004` İlyas, `CHR_005` Çolak Kerim) ve Dilsiz Yamak (`CHR_006` Seyit):** Tansiyon `< 6` iken sahte maske sesiyle (oduncu, zengin kürk tüccarı, mazlum çoban veya dilsiz *"Aaa, eee"* iniltisi) konuşurlar; tansiyon `>= 6` olduğunda maskeleri düşer ve hırıltılı gerçek seslerine (`harami_hiriltili_tehdit`) geçerler.
     - **Ana Karakter (Kapı Muhafızı):** 4 konuşma tonu (`muhafiz_kapi_otoriter`, `muhafiz_kapi_ikram_babacan`, `muhafiz_kapi_fisilti_rusvet`, `muhafiz_oda_yorgun_es`) ve `DIY-01` / `DYL-03` / `SOY-10` / `CAT-01..04` kapsamındaki 10 özel eylem sesi (**Selam, İkram, 3 Sorgu Sorusu, Heybeden Soru, Susma Baskısı [derin nefes + deri gıcırtısı], Beyan Defteri Yüzleşmesi, Yemin Ettirme, 4 Karar Komutu, Kapı Kavgası, Akşam Eve Giriş**).
     - **Eş (Muhafızın Eşi — `OGR-39` İlk Akşam Öğretisi & `DIY-01` Akşam Yorumu & Bölüm 8 `ODA`):** Gün sonu durumuna göre değişen 5 duygusal ses modu (`es_sefkatli_ogreti`, `es_endisel_uyari`, `es_sitemkar_ahlak` [rüşvet alındığında], `es_gururlu_umut`, `es_korku_kusatma`).
4. **Ajan Masası Test ve Bellek Disiplini:**
   - Korumalı API sözleşmesine (`tools/api_sozlesmesi_baseline.json`) dokunulmamalı; tüm ses bağlamaları sinyaller ve adaptörler üzerinden yapılmalıdır.
   - Editör ve headless test kapanışında **sıfır `PagedAllocator` / RID sızıntısı** (`_exit_tree()` içinde tüm `Tween` nesneleri `kill()` edilmeli, tüm `AudioStreamPlayer` akışları `stop()` + `stream = null` yapılmalıdır).
   - Her adım `exit0 / script0 / ERROR0` kriteriyle doğrulanmalıdır.

---

## 2. NEREDE KALDIK? (7 AŞAMALI DENETİM PLANININ GÜNCEL DURUMU)

Tüm 6 ana modülün ve 125 adet organik yer tutucu `.wav` dosyasının ilk üretimi tamamlandı. Ardından dosyaları tek tek 4 açıdan (1. Repo/Mekanik Uyumu, 2. Psikoakustik/Ahmet Kuralı, 3. Performans/Bellek, 4. Ekstra Özellikler) denetleyip derinleştirme sürecine başladık:

### ✅ TAMAMLANAN VE ONAYLANAN DOSYALAR (2 / 7)
1. **`src/sistemler/ses_yoneticisi.gd` (v2 — 621 satır, TAMAMLANDI):**
   - 5 kanallı psikoakustik Audio Bus (`Master`, `Muzik`, `SFX_Kapi_Yakin`, `Ortam_Koy_Uzak` [`1800 Hz` Low-Pass + bozkır reverb], `Vokal_Komut` [`85 Hz` High-Pass + kompresör]).
   - **Otomatik Sidechain Ducking** (`ducking_tetikle()`): Muhafız/NPC konuşurken veya kritik olayda müziği `-6.5 dB`, ortamı `-4.5 dB` kısar.
   - `SYS-19` 1. Perde → 2. Perde (`perde_ayarla()`) müzik geçişi, 12 gece/kriz olayı (`gece_olayi_sesi_cal()`), `user://ses_ayarlari.json` kalıcılığı, Tween çakışma koruması ve `_exit_tree()` `PagedAllocator` temizliği eklendi.
2. **`src/kapi/diyalog_ses_adaptoru.gd` (v3 — 883 satır, TAMAMLANDI):**
   - 12 özel vokal kişilik profili (`KISILIK_PROFILLERI`) ve 29 karakter kaydı (`KARAKTER_KISILIK_HARITASI`: `MUHAFIZ`, `ES`, `CHR_001`–`CHR_025`, `TUC_GEZGIN`, `TUC_CELEP`).
   - Türkçe kalın/ince ünlü formant tonlaması, `?` / `!` / `...` cümle sonu prozodisi, kurnaz tüccar sinüzoidal pazarlık melodisi, tansiyon `>= 6` olduğunda harami/dilsiz **maske düşüşü** (`maske_dustu_ses_degisti` sinyali), Ana Karakterin 10 kapı/ev eylemi (`muhafiz_ozel_eylem_cal()`), Eşin 5 duygusal akşam modu (`es_aksam_sohbeti_baslat()`), `KRI-11` öksürük tetikleyicisi, `55 ms` `ADM-15` hız kilidi ve `butonlari_otomatik_bagla()` eklendi.

### ⏳ ANTIGRAVITY TARAFINDAN SIRAYLA DENETLENİP GELİŞTİRİLECEK DOSYALAR (Kalan 5 Aşama)

#### ▶ SIRADAKİ ADIM — Dosya 3: `src/koy/gorsel/koy_ses_alani.gd`
- **Mevcut Durum:** v1 (158 satır) paketin içinde hazır.
- **Yapılacak Düzenleme ve Ekstralar:**
  1. **Paylaşılan Animasyon Kaynağı Koruması:** `animasyon_ses_kancasi_bagla()` içinde `Animation` kaynağına anahtar eklemeden önce `track_find_key()` ile o karede anahtar olup olmadığını kontrol et (birden fazla köylü aynı animasyonu paylaştığında mükerrer ses tetiklenmesini önle).
  2. **De-Flanging Mikro-Gecikme (`ANI-12` uyumu):** Aynı atölyede çalışan köylülerin çekiç/balta vuruşlarına `0.0–0.035 sn` rastgele mikro-gecikme ekle.
  3. **Kamera İrtifa (Zoom/Tilt) Miksajı:** Strateji kamerası (`aktif_kamera.global_position.y`) yükseldikçe bozkır rüzgarını (`SES-RUZGAR`) belirginleştirip yerdeki tekil adım/çekiç seslerini yumuşakça kıs.
  4. **3B Noktasal Gece/Kriz Olayı Yayıcısı:** Yangın (`SES-YANGIN`), ambar önü kıtlık arbedesi (`SES-KAVGA` — `KRI-14`), çekirge sürüsü (`SES-CEKIRGE`), köy düğünü (`SES-DUGUN`) ve su değirmeni/demirci ocağı için 3B konumsal olay fonksiyonları ve `_exit_tree()` temizliği ekle.

#### ▶ Dosya 4: `tools/ses_envanter_hazirla.py`
- **Yapılacak Düzenleme ve Ekstralar:**
  1. İndirilen Sonniss GDC, Kenney ve OpenGameArt paketleri henüz `.zip` arşivindeyse klasöre açmaya gerek kalmadan doğrudan `zipfile` içinden eşleşen `.wav`/`.ogg` dosyasını çekip işleme özelliği ekle.
  2. `25 Hz` DC-offset temizliği, gerçek `-6.0 dBFS` tepe (peak) ölçümü ve döngü (`loop=True`) dosyalarında başlangıç-bitiş genlik farkını (`seam delta`) sıfırlayan kontrol ekle.
  3. `--dogrula` CI modu ekle (53 hedef ses dosyasının tamamının varlığını, örnekleme hızını ve bozuk olmadığını denetleyip `exit 0` / `exit 1` döndürsün).

#### ▶ Dosya 5: `tools/comfy_muzik_uret.py` & `tools/workflows/acestep_makam_loop.json`
- **Yapılacak Düzenleme ve Ekstralar:**
  1. ComfyUI `/prompt` kuyruğuna gönderilen işin `/history/{prompt_id}` üzerinden tamamlanmasını bekleyip üretilen WAV dosyasını `assets/ses/` altına otomatik kopyalayan ve `kusursuz_dongu_crossfade_uygula()` çalıştıran tam döngü ekle.
  2. RTX 3050 (`4 GB VRAM`) üzerinde OOM olmaması için her parça üretiminden sonra ComfyUI `/free` uç noktasını çağırarak VRAM temizliği yap.
  3. Kısa stinger'lar (`SES-OLAY`, `SES-GECE-BITTI`, `SES-TEKFUR-BORU`) için `Stable Audio Open 1.0` şablon desteğini ekle.

#### ▶ Dosya 6: `tools/comfy_tts_diyalog.py` & `data/ses/vokal_manifest.json`
- **Yapılacak Düzenleme ve Ekstralar:**
  1. `diyalog_ses_adaptoru.gd` (v3) içine eklediğimiz **12 özel kişilik profilini**, **Ana Karakterin 10 özel kapı/oda komutunu** (`komut_selam`, `komut_ikram`, `komut_susma_nefes`, `komut_heybe_ac`, `komut_yuzlesme`, `komut_yemin`, `komut_kavga_mudahale`), **Eşin 5 duygusal akşam repliğini** (`komut_es_ogreti`, `komut_es_endise`, `komut_es_sitem`, `komut_es_umut`, `komut_es_kusatma`) ve **Sahne 16–20 karakterlerini (`CHR_021`–`CHR_025` + `TUC_GEZGIN`, `TUC_CELEP`)** `vokal_manifest.json` ve `comfy_tts_diyalog.py` içine eksiksiz işle.
  2. Kurnaz tüccar (`hece_tuccar_kurnaz.wav`), harami hırıltısı (`hece_harami.wav`), eş (`hece_es_kadin.wav`) ve muhafız (`hece_muhafiz.wav`) için özel formant filtreli hece dosyalarını üret.
  3. TTS çıktılarının başındaki/sonundaki `-45 dBFS` altı sessizlikleri otomatik kırpan (auto-trim) DSP fonksiyonu ve değişmeyen replikleri atlayan `SHA-256` önbellek (`data/ses/tts_cache.json`) ekle.

#### ▶ Dosya 7: `tests/unit/ses/ses_sistemi_test.gd` (Yeni Birim Testi)
- **Yapılacaklar:**
  - Godot 4.7 headless test koşucusuyla (`exit0 / script0 / ERROR0`) çalışan; 5 Audio Bus'ı, `1800 Hz` Low-Pass filtresini, Sidechain Ducking'i, tansiyon `2 → 5 → 9` müzik geçişlerini, `CHR_004` / `CHR_005` / `CHR_006` maske düşüşünü (`tansiyon >= 6`), Eşin 5 akşam duygu modunu, Ana Karakterin 10 eylemini ve kapanışta sıfır `PagedAllocator` sızıntısını doğrulayan birim testini yaz ve çalıştır.
