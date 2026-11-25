# Gemini — Çalışma günlüğü (Kapı Muhafızı)

## Kimlik
Gemini — planlama / analiz ajanı (ROADMAP, mimari not, doğrulama).

## Şu an üzerinde çalışılan
- **Dalga 0–7 Tamamlandı ve Doğrulandı (25 Kas 2026):**
  - 5 dakikalık kontrol rutini (`tools/bes_dakika_kontrol_rutini.py`),
  - Google Drive Ses/Müzik/Vokal paketi aşama 4–7 (`ses_envanter_hazirla.py`, `comfy_muzik_uret.py`, `comfy_tts_diyalog.py`, `CanliSesKoprusu`),
  - 3B karakter görünüm çeşitliliği, kuyruk anti-klon ve yumuşak belirme (`karakter_gorunum_cesitliligi.gd`, `kapi_sahnesi.gd`, `koy_halk_hareketi.gd`),
  - Kapı meşale fiziksel inceleme ve Subaşı eşkal panosu (`mesale_fiziksel_inceleme.gd`, `sancak_eskal_panosu.gd`, 3 RGBA UI asset),
  - Harita genişlemesi: 5 yeni uç mekanı, 15 harita pini, 8 bölge manzarası, 28 isimli yerli şahsiyet (`harita_mekan_derinligi.gd`, `mekan_derinlik_paneli.gd`),
  - İlk Hafta (4–7. gün) + Çınar Altı Hesaplaşma Meclisi (`ilk_hafta_akisi.gd`, `ilk_hafta_meclis_paneli.gd`),
  - ROADMAP 3 Sıra Tabanlı Uç Savaşı (`uc_savas_motoru.gd`, `uc_savas_ekrani.gd`) ve görsel geri bildirim (`canli_geri_bildirim.gd`, `koylu_durum_belirteci.gd`).
  - `kota görünmüyor`.
- **Dalga 8 Tamamlandı (25 Kas 2026):** `KarakterModel` iskelet adım açıklığı kalibrasyonu (`_yuruyus_hizini_kalibre_et`, `SAH-03 chr_006` kayması `0.1907 m` → `0.0383 m`), `CanliSesKoprusu` güvenli `Variant` bağlama ve `koy_ekrani.gd` cenaze örtüsü non-blocking oynatma düzeltmeleri yapıldı (`ayak_zemini_kontrol.tscn` RC=0). kota görünmüyor.
- **Dalga 9 Tamamlandı (25 Kas 2026):** Kapı kuyruğu hava/meşale tepkisi (`KapiKuyrukCanliligi` + `kapi_sahnesi.gd`) ve köy meydanı meslek/vakit canlılık etiketleri (`KoyGunlukCanlilik` + `koy_halk_hareketi.gd`, `SOY-31`/`HAN-49` uyumlu) eklendi (`kapi_kuyruk_canliligi_test.tscn` RC=0). kota görünmüyor.
- **Dalga 10 Tamamlandı (25 Kas 2026):** 5 yeni uç mekanı için `Pillow` ile `160x160` RGBA Selçuklu bordürlü bölge armaları (`tools/bolge_arma_uret.py`), 3'er aşamalı kalıcı hikâye zincirleri (`mekan_derinlikleri.json`, `HaritaMekanDerinligi`) ve Kızılkaya Vadisi taktik savaş bağlantısı (`MekanDerinlikPaneli` → `UcSavasEkrani`) tamamlandı (`bolge_zinciri_ve_baskin_test.tscn` RC=0). kota görünmüyor.
- **Dalga 11 Tamamlandı (25 Kas 2026):** 15 günlük tam oynanış + 3 günde bir `Oturum.kaydet()` / `Oturum.kayittan()` kayıt/yükleme + kapı/köy/harita/meclis/uç savaşı stres testi (`tests/oto/on_bes_gun_tam_akis_kontrol.tscn`, RC=0) tamamlandı. kota görünmüyor.
- **Dalga 12 Tamamlandı (25 Kas 2026):** Köy ekranı gece baskını savunma alarm şeridi (`GeceBaskiniUyariSeridi` + `koy_ekrani.gd` kancası → `UcSavasEkrani`) eklendi ve `bes_dakika_kontrol_rutini.py` içindeki **15/15** test paketi `genel=PASS` (`basarisiz=0`) ile doğrulandı. kota görünmüyor.

## Sonraki plan
Ahmet'in yeni görev veya inceleme talimatı bekleniyor.

## Güncel durum
- `docs/arayuz/HARITA_URETIM_LISTESI.md` `claude/festive-volta-li1sfm` dalına eklendi; üretim ve bağlama adımları beklemede. kota görünmüyor.
- Tüm 142 Görev 25/26 Meshy 3B asset'i + tüm 44 MESHY-27 eski karakter iskelet ve klipleri `claude/festive-volta-li1sfm` dalında.
- Kardeş günlükler: `CLAUDE.md`, `codex.md/Codex.md`, `codex.md/Antigravity.md`, isteğe bağlı `codex.md/Muharrir.md`.

## Kural
Bu projede her çalıştığında **önce** bu dosyayı ve `AGENTS.md`’yi oku. Her **commit** ve **pull** sonrası buradaki durum bölümünü güncelle. ROADMAP’te kapattığın adımları `[x]` yap ve satır sonuna `(Gemini)` yaz.

Ajan listesi ve kitleri: docs/AJAN_KITLERI.md. Kalfa = Ahmet'in Codex'i (Berk'in Codex'i değil); kimlik: codex.md/Kalfa.md. Başka ajanın [/] sahipliğine dokunma.

## ENGELDE DURMA YOK (Berk, 16 Kasım 05:20)

ROADMAP ajanları (Claude, Antigravity, Codex) için kalıcı kural:
- Bir maddede engele ya da ön koşula takılan ajan DURMAZ.
- Önce engeli kendisi çözmeye çalışır: ön koşulu tamamlar, hata veren testi düzeltir ya da bağımlı maddeyi önce bitirir.
- Çözemezse engeli kendi günlüğüne kısaca yazar, o maddeyi atlar ve sıradaki boş maddeye geçer; döngü devam eder.
- Hiçbir ajan "engel var" gerekçesiyle durmaz. Artık ENGEL yazıp durmak yok; yalnızca gerçek kullanım limiti dolunca durulur.
- Hiç çalışılabilir boş madde kalmadıysa çıktıya yalnızca tek satır BOS yazılır; döngü bir süre bekleyip pull yapar ve yeniden dener.

## ONAY BEKLEME YOK (Berk, 16 Kasım 05:35)

Yapay zekâ ajanları (Claude, Antigravity, Codex ve diğerleri) için kalıcı kural:
- Berk'in ya da Ahmet'in onayını beklemeden işi doğrudan yap, kendi kararınla ilerle.
- Tek istisna: ROADMAP_2.md'de insan kararı ya da insan işi bekleyen boş maddeler. Bunlarda onay beklenmeye devam edilir: ARY-01 şablon seçimi ve ona bağlı ARY-02, ARY-03, ARY-04, ARY-70; DYL-14 örnek defteri (kayıtları yalnızca insan girer); YAZ-01 onayı.
- Güvenlik kuralları aynen geçerli: asset üretme, gizli bilgi yazma, force push ya da reset --hard yapma, yalnızca D: sürücüsünü kullan, başkalarının [/] ve [x] satırlarına dokunma.
