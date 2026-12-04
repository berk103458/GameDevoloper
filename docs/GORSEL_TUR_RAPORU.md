# Görsel ve Oynanış Turu Raporu (Alpha)

**Tarih:** 4 Aralık 2026  
**Tur Betiği:** `tests/oto/gorsel_tur.py` + `tests/oto/gorsel_tur_kontrol.tscn` (`1920x1080` pencereli, `OyunKoprusu.run_command("screenshot", ...)`).  
**Çıktı Klasörü (commit'li):** `tests/oto/ekran/2026-12-04/` (`Kalfa 7a8edb0d` ve `Tripo 27 GLB + 13 çiftçi GLB` sonrası)  
**İncelenen Kareler:** `01a_koy_acilis_belirme.png`, `01_koy_sabah.png`, `01b_koy_sabah_akis.png`, `02_koy_aksam.png`, `03_koy_gece.png`, `04_kapi_kuyrugu.png`, `04b_kapi_heybe_arama.png`, `05_kervan.png`, `05b_kervan_3b_sahne.png`, `06_tezgah.png`, `06b_tezgah_3b_sahne.png` ve `koylu_durumu.txt`.

> **Kalfa `7a8edb0d` + Tripo 27 GLB Sonrası Özet:**
> - **Tripo 3B eşya modelleri:** `05_kervan.png` (`demir`, `civi`, `balta`, `tirpan`, `kece`, `yay`), `06_tezgah.png` (`odun`, `tas`, `gida`, `kereste`, `kurk`, `alet`) ve `04b_kapi_heybe_arama.png` (`ekmek`, `bakir`, `hancer`, `yuzuk` = `glb`; yalnız `akce` = `yedek_kutu`) karelerinde kutu yerine gerçek 3B Tripo modelleri görünüyor.
> - **Kapı kuyruğu:** `04_kapi_kuyrugu.png` karesinde önde `Saruca Hatun`, arkada `Thessra` ve diğer figürler çoklu kuyruk hâlinde görünüyor (`gorunen_karakter_sayisi = 2`, `gor = 1.00`).
> - **Yürüme ve ayak teması:** Tüm köy karelerinde `>8 cm` ayak hatası `0` (`ayak_y = 0.000..0.076 m`); ancak `bakis_fark > 90°` hâlâ kare başına `3–4` köylüde devam ediyor (**Kalfa'ya**).

---

## Bulunan Görsel ve Arayüz Hataları

| # | Kategori | Ekran | Ne Görünüyor | Olası Dosya / Sorumlu |
|---|---|---|---|---|
| 1 | **Ekran dışına taşan arayüz / Üst üste binme** | `01_koy_sabah.png` .. `06b_tezgah_3b_sahne.png` | Üst HUD kaynak şeridi (`ScrollContainer` içindeki `HBoxContainer`) `1920px` genişliği aşıp `x=1834..3367` aralığına taşıyor. `"Taş yatağı: 20 taştan 20 kaldı Kazıya işçi ata · 0 işçi"` metni sağdaki `"Kişisel kese"` / `"Huzur 80"` panelinin altına girip kesiliyor. | `src/arayuz/hud.gd`, `src/koy/gorsel/tas_yatagi_gorseli.gd` |
| 2 | **Üst üste binme (Arayüz)** | `04_kapi_kuyrugu.png` | Sol üstte HUD hemen altında `"Sancak Eşkal Panosu"` ve `"Meşale Tut (İncele)"` metin/düğmeleri birbirine yapışık ve arka plan kutusuz duruyor, sol kapı kanadının üstüne biniyor. | `src/arayuz/kapi/eskal_panosu_penceresi.gd`, `src/arayuz/kapi/mesale_inceleme_katmani.gd` |
| 3 | **Okunabilirlik / Kontrast** | `06_tezgah.png` | Pazar kartındaki devre dışı (`disabled`) düğmeler (`"Göç yolunu eşkıyadan temizle"`, `"20 buğday -> damızlık at"`) koyu kahve doku üzerinde koyu gri/siyah yazı ile neredeyse okunmuyor. | `src/arayuz/tema.gd`, `src/arayuz/koy_hud/goc_yolu_paneli.gd` (ve `oba_ittifak_paneli.gd`) |
| 4 | **Eksik doku (Düz renk yer tutucu)** | `05b_kervan_3b_sahne.png`, `06b_tezgah_3b_sahne.png` | Köy meydanındaki ağaç (`agac`/`agac_02`), kayalar (`kaya`) ve tezgâh kenarındaki `su_bendi` / bloklar dokusuz düz mavi (`Renkler.DERIN_MAVI` / `SOGUK_MAVI`) materyalle çiziliyor. | `src/dunya/dunya3b.gd` (`NESNE_RENK`), `src/koy/gorsel/olay_yapilari.gd` |
| 5 | **Ters bakma / Yön tutarsızlığı** | `01_koy_sabah.png` .. `06b_tezgah_3b_sahne.png` (`koylu_durumu.txt`) | Köydeki 5 köylüde `bakis_fark_deg` değerleri `51.9°–180.0°` arasında değişiyor (`Nöbetçi Kaya`: sürekli `180.0°`, `Demirci Ali`: `179.9°`, `Fırıncı Ayşe`: `175.2°`). Durma anında ve yürüyüş yönünde `look_at(..., true)` ile `_hedef_aci()` arasında açı tutarsızlığı var. | **Kalfa'ya:** `src/dunya/karakter_model.gd` (`bak`, `_hedef_aci`), `src/koy/gorsel/koy_halk_hareketi.gd` |
| 6 | **Hafif havada durma / zemine gömülme** | `01_koy_sabah.png`, `04_kapi_kuyrugu.png` (`koylu_durumu.txt`) | Köydeki köylülerin en alçak ayak kemiği `ayak_y = +0.023..+0.075 m` (2.3–7.5 cm yukarıda), kapıdaki ziyaretçi `Celep Hamdullah` ise `ayak_y = -0.053 m` (5.3 cm eşik içinde). | **Kalfa'ya:** `src/dunya/karakter_model.gd` (`AyakZemini`), `src/dunya/kapi_sahnesi.gd` (`ayak_zemini_yuksekligi`) |
| 7 | **Kuyruk boşken tek kişi** | `04_kapi_kuyrugu.png` | `Celep Hamdullah` özel ziyaretçi gününde `gorunen_karakter_sayisi = 1` (arkadaki yolda bekleyen kuyruk figürleri görülmüyor; yalnız arka planda köy yolunda uzakta köylüler görünüyor). | **Kalfa'ya / Bilgi:** `src/dunya/kapi_sahnesi.gd` (`kuyruk_doldur`), `src/arayuz/kapi_ekrani.gd` |
| 8 | **Z-fighting / Birden belirme** | `01_koy_sabah.png` → `01b_koy_sabah_akis.png` | İki kare arasında tüm köylüler `gor=1.00` ile yumuşak belirmiş durumda; Z-fighting gözlenmedi. | Temiz (gözlenmedi) |
