## 2026-12-04 — Tripo 27 Eşya + 13 Çiftçi GLB Bağlantısı ve Kalfa Sonrası Görsel Tur (Alpha)

- **Tripo eşya GLB'leri (27 adet):** `assets/model/esya/` içindeki 8 betimleyici dosya adı (`arpa_cuvali`→`arpa`, `bakir_tas`→`bakir`, `gumus_yuzuk`→`yuzuk`, `ilac_sisesi`→`ilac`, `kuru_ekmek`→`ekmek`, `ok_demeti`→`ok`, `tohum_kesesi`→`tohum`, `tuz_kesesi`→`tuz`) oyun kimlikleriyle eşleştirildi; `data/tripo_esya_ayarlari.json` içine `demir`, `civi`, `tirpan`, `balta`, `yay`, `kece`, `alet`, `cuha_topu` eklendi ve `tripo_tezgah_yerlesimi.gd` tezgâh/kervan listeleri güncellendi. Tüm `27` `.glb` ve Godot `.glb.import` dosyası bağlandı; `akce`, `saman`, `deri`, `baharat` ve GLB'si olmayan ambar hammaddeleri kutu yedeğinde (`yedek_kutu`) kaldı.
- **Tripo çiftçi hareketleri (1 iskelet + 12 klip):** `ciftci.glb` → `ciftci_iskelet.glb` adlandırıldı; `7` köy/genel klip (`bekle`, `capa`, `ek`, `hasat`, `tasi`, `otur`, `kapi_bekle`) ve `5` kapı klibi (`heybe_uzat`, `aranma`, `rusvet_uzat`, `bas_onde_don`, `ofkeli_don`) `.glb.import` ile bağlandı ve `tools/tripo_dogrula.py` (`esya=27 hareket_tripo=12 hata=0`) ile doğrulandı. `ciftci_yuru.glb` klasörde yok.
- **Kalfa (`7a8edb0d`) sonrası pencereli görsel tur (`tests/oto/ekran/2026-12-04/`):** `11` kare (`01a_koy_acilis_belirme.png`..`06b_tezgah_3b_sahne.png`) ve `koylu_durumu.txt` üretildi. Kervan (`05_kervan.png`), Pazar (`06_tezgah.png`) ve Heybe arama (`04b_kapi_heybe_arama.png`) karelerinde 3B Tripo modellerinin kutu yerine çıktığı, kapı kuyruğunun (`04_kapi_kuyrugu.png`) çoklu figürle göründüğü ve köyde `>8 cm` ayak hatası kalmadığı görüldü; köydeki `bakis_fark > 90°` yön sapması `docs/ANIMASYON_DENETIMI.md` ve `docs/GORSEL_TUR_RAPORU.md` dosyalarına işlendi. `kota görünmüyor`.

## 2026-12-04 — Köylü hareketi ve görünürlüğü (Kalfa)

1. **Yön dönüşünü birleştir.** Yürüyüş ve varışta modelin ayak kemiklerinden bulunan ön eksen izlenir. Köylü hedefe kısa bir dönüşle yönelir. Hareket geçişi birim testi ve köy hareketi sahnesi geçti. Kapı görüşü testi taban sürümünde de aynı eksik inceleme düğümünde durdu.
2. **Köy ve kapı figürlerini solarak değiştir.** Köylüler ve kapı kuyruğu kademeli görünür. Ayrılan ve değiştirilen modeller solma tamamlandığında silinir. Hareket birim testi, köy hareketi ve altı rotalı karakter ömrü sahnesi geçti. Tipi kuyruğu testi taban sürümünde de 37. satırdaki gelen kimliği kontrolünde durdu.
3. **Koşu kliplerini ve yürüyüş yedeğini bağla.** Usta, nalbur, silah tüccarı ve Sorhan’ın karısı koşu klibini kullanır. Koşu klibi bulunmadığında yürüyüş klibi hızlanır. Hareket birim testi ve sinsi gece sahnesi geçti. Dört gerçek koşu klibi ile eksik klipte hızlanan yürüyüş ayrıca ölçüldü.
4. **Köylü rotası parçalarını kesintisiz ilerlet.** Ara duraklar bekleme pozuna geçmeden aşılır. Yatay tolerans ara noktalarda 6 cm, son durakta 3 cm. Yol kesilirse rota yeniden hesaplanır. Hareket ve köy rotası birim testleri, köy hareketi, zemin navigasyonu ve muhafız devriyesi sahneleri geçti.
5. **Klip temposunu kökün yatay hızına uyarla.** Eğim ve kalabalık adımı yavaşlattığında animasyon temposu gerçekleşen yatay harekete uyar. Çocuk modelinin kısa adımlı yürüyüş klibi ayrı kalibre edildi. Hareket birim testi ve köy hareketi sahnesi geçti. CHR_006 en çok 5,4 cm kaydı, 15 cm sınırının altında. Ayak sahnesi çiftçide taban sürümünde de görülen 9/10 temas sayısında durdu. SAH-21 testi düz ve eğimli yolda aynı klip temposunu bekliyor.
6. **Uyumlu iskeletlerde ortak hareketleri aç.** Kişisel klip önce aranır. Uyumlu iskeletler ortak orak, oturma, nöbet ve diğer hareketlere erişir. Alpha’nın ekleyeceği dosyalar yoksa mevcut duruş sürer. Hareket birim testi, muhafız devriyesi, zanaat tezgâhı, ortak klip ve kapı geçişi ölçümü ile oyun açılışı geçti. Köy yönetimi birim testi ve GdPlanningAI editör importu taban sürümünde de hata verdi.

Güncel dalda Alpha’nın Tripo klasörü ve Gemini’nin görünüm çeşitliliğiyle birleştirildi. Kapı sırasındaki hava animasyonu aktif dönüşü kesmez. Yeniden doğrulamada hareket birim testi, köy rotası, tam ayak zemini, karakter ömrü, kapı kadrajı, muhafız devriyesi, zanaat ve oyun açılışı geçti. Dalın başvurduğu yerel Godot AI eklentisi doğrulama kopyasına kuruldu.

## 2026-12-04 — Görsel Tur, Animasyon Denetimi ve Tripo Asset Hattı (Alpha)

- **A) Görsel ve oynanış testi:** `tests/oto/gorsel_tur.py`, `gorsel_tur_kontrol.tscn/.gd` ile pencereli Godot (`OyunKoprusu.run_command("screenshot", ...)`) üzerinden köy sabah/akşam/gece, kapı kuyruğu/heybe arama, kervan ve tezgâh ekran görüntüleri alındı (`tests/oto/ekran/2026-12-04/ilk` ve `sonra`, gitignore'da); kare başı köylü sayısı, çalan klip ve yön farkı (`koylu_durumu.txt`) kaydedildi ve 8 kategorili hata inceleme raporu `docs/GORSEL_TUR_RAPORU.md` dosyasına yazıldı.
  - **Öne çıkan bulgular:** Üst HUD yatay taşması (`hud.gd` / `tas_yatagi_gorseli.gd`), kapı sol-üst eşkal/meşale düğme sıkışıklığı, devre dışı koyu düğme kontrastı, mavi yer tutucu ağaç/kaya/bentler (`dunya3b.gd`/`olay_yapilari.gd`); **Kalfa'ya kalanlar:** köy köylülerinde `102°–180°` yön sapması (`karakter_model.gd`, `koy_halk_hareketi.gd`), ayak yükseklik sapması (`+0.023..+0.075 m` köy, `-0.053 m` kapı) ve tüccar ziyaretinde tekli görünen kapı kuyruğu (`kapi_sahnesi.gd`).
- **B) Bozuk animasyon denetimi:** `tests/oto/animasyon_onizleme.tscn/.gd` ile 68 `*_yuru.glb` ve 383 `*.res` klibi (450 standart + 1 ek klip `muhafiz_temkinli_bekle.res`) pencereli ortamda oynatılıp çok kareli temas sayfaları incelendi; 263 kusurlu klip `docs/ANIMASYON_DENETIMI.md` tablosuna yazıldı (`aydogdu` omurga/baş bükülmesi, `asker` baş eğilmesi, `haberci`/`ciftci` omuz/kol bozulması, `chr_011` çuval örtüşmesi, yaygın `panik` kayma/fırlama).
- **C) Tripo asset hattı:** `data/tripo_esya_ayarlari.json`, `src/dunya/tripo_ice_aktar.gd`, `tripo_esya_adaptoru.gd`, `tripo_animasyon_dogrulayici.gd`, `tripo_tezgah_yerlesimi.gd` ve `tools/tripo_dogrula.py` kuruldu; köy/panel tezgâhlarına, kervana ve kapı arama masasına ince adaptörlerle bağlandı (GLB yoksa kutu/ikon yedeği). `tripo_hatti_test.tscn`, `test_tripo_dogrula.py`, `tripo_dogrula.py`, `kapi_sahne_cakisma_kontrol.tscn` ve `bes_dakika_kontrol_rutini.py` (15/15 PASS) doğrulandı.
- Asset gerekmedi (`docs/EKSIK_ASSET_ENVANTERI.md` güncellendi); `C:\Users\ds\Documents\GitHub\GameDevoloper` yolu bu makinede erişilebilir değil; kota görünmüyor.

## 2026-11-22 — 3–5. gün ve kayıt denetimi (Kalfa)

3–5. gece raporları gerçek kapı ve köy düğmeleriyle tamamlandı. F5 etkin yuvaya yazıyor. Eş hafızası kaydı ve yeni süreçte yükleme düzeltildi. Beş söylenti olayının TR/EN sonuç metinleri eklendi. Altı Terrain3D dokusu mipmap aldı. Ayrıntı ve açık görsel kontroller [Codex denetim raporunda](docs/CODEX_DENETIM_RAPORU.md).

## 2026-11-15 — SEV-04 tek istek (Codex, Berk)

Gerçek kabulden sonra çiftçinin tek isteği mevcut köylü kartına bağlandı: hazır ambar, yerleşme sonrası 1–3 gün ve 2 buğday bedeli JSON'da. Süre dolunca tek satır değişir; çocuk, ölüm/ayrılış/veda ve eksik kaynak kapatır. Kadro kaydı ve eski kayıt koruması ikinci istek açmaz; kapı kararı, görev listesi, borç veya hediye takvimi eklenmez. Ret mevcut husumet kaydına nötr iz bırakır. Yeni oyun testi 42/0, SEV-01/02/03 regresyonları 17/35/25 kontrol ve 0 hata; birim, import, parse ve metin doğrulaması geçti. SEV-04 `[/] (Codex)` ve Usta doğrulamasını bekliyor. Uzak Usta a09f2545 SEV-03 `[x]` onayı korundu. Görsel insan doğrulaması yapılmadı. Asset gerekmedi; kota görünmüyor.

## 2026-11-15 — SEV-03 kişisel izin oyun bağı (Codex, Berk)

CHR_017 kabul + çözülmüş sır kurdeleyi köyde iş binası/ağıl kenarındaki etiketli kutuya bağlar; iş binası yoksa mevcut ev yanına gider. İz üretim veya otomatik işçi yazmaz; ölüm/ayrılışta kalkar. Kartta kelime, opsiyonel kadro alanıyla oturum kaydı, eski kayıtta izsiz açılış bağlıdır. ODA-03 aynı rafta rüşvete ekşi, kabul tablosundan gelen gönüllü lokmaya sıcak etiket gösterir; Clue iki yerde tutulmaz. Hedefli oyun testi 25, SEV-01 17, SEV-02 35 kontrol / 0 hata; birim, import, parse ve metin kontrolü geçti. SEV03-IZ kutusu oyunda, gerçek glTF eksik; asset gerekmedi. SEV-03 `[/] (Codex)` kaldı, Usta doğrulamasını bekliyor. SEV-02 Usta 958258d8 ile `[x]`; korundu. Kota görünmüyor.

## 2026-11-15 — DYL-03 kapı bağlantısı (Codex, Berk)

KapiEkrani sohbetinde "El bas, yemin et." gerçek ziyaret eylemine bağlandı. İnanç/şekil ve dört tutum JSON tablosundan gelir; şekil seçimi, yanlış şekil hakareti, saygın güven bedeli, CHR/bekleme tansiyonu, ziyaret kilidi ve sır sonrası satır değişimi oyundadır. Kalıcı söz kaydı ve mevcut DYL-08 kuyruğundan gelen yalan yemin haberi grup itibarını ve mevcut muhafız terazisini yalnız bir kez etkiler. DYL03-YEMIN kutu+etiketi oyunda, gerçek nesne eksik. Mevcut birim testi, 44 kontrollü oyun testi ve gerçek kapı ekranı testi geçti; metin doğrulaması PASS. DYL-03 ve CAT-04 `[/] (Codex)` kaldı, Usta doğrulamasını bekliyor; CAT-01/02 onaylı `[x]` korunuyor. Kota görünmüyor.

## 2026-11-15 — CAT-02 (Codex, Berk)

Kapı retindeki kavga artık dört gerçek düğmeyle seçim bekler. Aynı oturum kavga motoru asker becerisi/SorguZari, kişisel kasa, beş açık söz sınırı ve çift tık kilidini uygular. Erteleme mevcut söz kaydına ve KararDonusu kuyruğuna bağlıdır; adlı/figür kişi 2–4 gün sonra kayıt yüklenince de döner, tutulmayan söz grup itibarını bir kez düşürür. Ölüm mevcut kalıcı ölüm makbuzuyla gece cenazesine gider. Gerçek oturum testi 54 kontrol, dört düğmeli ekran testi ve CAT-01 testleri geçti. CAT02-KAVGA sarsıntı + metin yer tutucusu oyunda; gerçek animasyon eksik, envanter güncellendi. CSV ve Godot'un ürettiği TR/EN tabloları aynı pakette. CAT-04'e dokunulmadı. Kota görünmüyor.

## 2026-11-15 — CAT-01 (Codex, Berk)

Kapı ret kararı mevcut KapiKavgasi motoruna bağlandı. Tipler JSON eşlemelerinden gerçek kuyruğa atanır; yatak/kusur/CHR kilidi ret nedenini, köy kaydı asker sayısını verir. Askersiz tehdit tanık varsa Dedikodu'ya yazılır; son nöbetçinin görevden alınması/sürgünü aktif isteği kaçışa veya tehdide çevirir. Gerçek kapı ekranı arbede metnini gösterir. Mevcut birim testi, 143 kontrollü gerçek Oturum testi ve gerçek ekran testi geçti. Import 0, betik/parse hatası yok; mevcut editor kapanış ve katalog metin uyarıları sürüyor. Asset gerekmedi. CAT-02 alınmadı.

## 2026-11-15 — ANL-EPI-01 (Kalfa)

Gerçek sonuç ekranında mevcut kaydırma alanı içinde altı kişisel kart, karar bayraklarının seçtiği metinler ve kayıt eşitliği hedefli headless testte doğrulandı. Geçersiz moral üyeliği için köyün huzur göstergesi kullanıldı. Editor importta mevcut MD5 ve RID kapanış uyarıları görüldü, hedefli son ekranı koşusunda betik hatası yoktu. Asset gerekmedi. Kota görünmüyor.

## 2026-11-15 — SAH-80 (Kalfa)

Gerçek CHR_012 kamera kadrajı ve oynayan konuşma klibi altında 4 altın satır değişmedi. Yusuf’un 15 kayıtlı oynanışı da hedefli headless testte geçti. Söz motoru beklemede. Asset gerekmedi.

## 2026-11-15 — SAH-79 (Kalfa)

Yalnız kayıtlı karakter_muayene adımı çalıştırıldı. Başsız koşu 30 modeli ve bitiş işaretini doğruladı. Tam sanity çalıştırılmadı. Asset gerekmedi.

## 2026-11-15 — SAH-78 (Kalfa)

Başsız doğrudan koşu rapor üretti. Aynı sahne oyun ağacına gömülü eklendiğinde panel ve alt düğüm sayısı sıfır kaldı, süreç açık kaldı. Asset gerekmedi.

## 2026-11-15 — SAH-77 (Kalfa)

Canlı CHR_002 headless raporunda ayak değeri, torba kesişimi ve bekleyen gerginlik klibi üç ayrı başlık altında doğrulandı. Mevcut JSON alanları korunarak rapor genişletildi. Asset gerekmedi.

## 2026-11-15 — SAH-76 (Kalfa)

MODELLER=CHR ile tek headless koşuda CHR_001–030 için tam 30 benzersiz kayıt doğrulandı. Ayrı eksik model örneği kapsüle düştü ve yedek olarak raporlandı. Asset gerekmedi.

## 2026-11-15 — SAH-75 (Kalfa)

Envanterdeki CHR_002 gergin klibi oyunun karakter API’siyle çağrıldığında yürüyüşten m_bekle klibine hatasız döndü. Hedefli ayak zemini sahnesi geçti. Asset gerekmedi.

## 2026-11-15 — SAH-74 (Kalfa)

Hedefli headless muayene 46 modeli tamamladı. Ölçülen 140 model–klip eşleşmesi ARY-05 envanterinde ayrı bekleyen satırlara işlendi. Yeni asset gerekmedi ve eklenmedi.

## 2026-11-15 — SAH-73 (Kalfa)

CHR_002 ile hedefli headless muayenede ayak ölçümü ve eşya kesişimi raporlandı. Sahne ile betikte TST-08 adımı bulunmadı. Asset gerekmedi.

## 2026-11-15 — SAH-72 (Kalfa)

Kapı eşiğinde dört temas örneği normal ve düşük gölge profillerinde aynı kaldı (0,000000 m fark). Hedefli ayak zemini sahnesi geçti. Asset gerekmedi.

## 2026-11-15 — SAH-71 (Kalfa)

Köy ışık tavanı tablodan okunuyor. Mevcut ortam ve yapı ışıkları sayıldıktan sonra eldeki meşalelere kalan pay ayrılıyor. Normal dört muhafız ışığı sınırı korunuyor. Yerel sınırı geçici yükselten headless testte 17 meşale, toplam 16 etkin ışık ve soketinde ışıksız kalan 4 meşale ölçüldü. Muhafız donanımı testi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-70 (Kalfa)

Gece izni kalktığında eldeki meşalenin enerjisi ve görünürlüğü kapanıyor. Gündüze geçişte altı gerçek donanımın enerjisi 0 ölçüldü. Öncesinde gece devriyesi ve meşale başına tek ışık kontrolleri de geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-69 (Kalfa)

Mevcut 11 m ateş ışığı menzili sahne tablosuna taşındı. Akşam ve gece beş gerçek köylünün baş konumu menzil içinde ve yüz yönü ateşe dönük ölçüldü. Headless ölçüm ışık enerjisi, menzil ve yönü denetler. Ateş başı sahnesi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-68 (Kalfa)

Mevcut BUG-10 grafik adaptörü düşükte dinamik gölgeleri kapatıyor. Normal profile dönüşte her ışığın başlangıç gölge durumu geri geliyor. İki gerçek kapı ışığı düşük profilde görünür ve enerjisi pozitif kaldı. Kapı gölge headless testi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-67 (Kalfa)

Sahne tablosundaki kapı ve köy bölümleri mevcut ışık değerlerine bağlandı. Gerçek kapıdan köy gecesine ve yeni kapıya geçişte meşale enerjisi 1,90 olarak kaldı. Köy gecesi ortamı kendi 0,40 değerini kullandı. Kapı gölge profili headless testi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-66 (Kalfa)

Altı gerçek muhafız meşalesinin alt ağacı ölçüldü. Her el soketinde aynı tek OmniLight3D var. Mevcut ışık bütçesi ve 209 gece yürüyüş karesi aynı headless sahnede geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-65 (Kalfa)

Gerçek kapı sahnesi 4096 atlası 2048 sınırına indirdi. İki meşalenin gölge sönümü 16 m, kapı kapanınca atlas 4096 değerine döndü. Kapı gölge profili headless testi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-64 (Kalfa)

Gerçek demirhane ve fırının iki duman kaynağı gözlendi. Mevcut yıkım ve sahne yenilemesi sonrası duman kaynağı 0, kulübe ve tarla sayısı 2 kaldı. Atölye parçacıkları headless sahnesi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-63 (Kalfa)

209 gerçek baştan sona yürüyüş karesinde aynı el meşalesi ve ona bağlı ışık açık kaldı. Gündüz meşale ve ışık kapandı, kalkan geri geldi. Muhafız donanımı headless testi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-62 (Kalfa)

NBT yuvasındaki kişi akşam ve gece kendi eşiğine yönelir, ateş halkasına girmez ve devriye bekleme süresi dolduğunda direğinde kalır. İki fazda ateşten uzaklık 22,157 m. Ateş başı headless sahnesi, ayrı duraklar ve kayıt eşitliği geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-61 (Kalfa)

Gerçek köy sahnesinde üç hazır yapı kaldı ve nüfus sıfıra indirildi. Gündüz ve gece tezgâh, ateş ve rota kuyruğu sayıları 0. Zanaat tezgâhı headless sahnesi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-40 (Kalfa)

Gerçek yetişkin, çocuk ve yaşlı tek ANI-13 sunucu bölgesinde aynı rotayı yürüdü. Tabloda çocuk için 0,80 ve yaşlı için 0,70 katsayısı seçildi. Ölçülen hızlar 1,60, 1,28 ve 1,12 m/s. Kalabalık varış, eşik, sıkışma ve bütçe kontrolleri aynı headless koşuda geçti. Eski yaş UI testi değirmen kurulumunda ayrı bir hata verdi, yaş ve navigasyon kabulü ayrı köy sahnesinde çalıştı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-39 (Kalfa)

Rota planlaması sahne tablosundaki 2 ms bütçeyi her plan arasında kontrol ediyor. Bütçe bittiğinde yeni arama sonraki kareye kalıyor ve mevcut hareketi olan kök eski rotasını sürdürüyor. Tek A* sorgusu bölünemediği için ilk iş tamamlanır. Kontrollü on istek testinde 9 istek ertelendi, bir bütçe aşımı kaydedildi ve devam eden tween korundu. Kalabalık varış, muhafız devriyesi ve köy hareketi headless geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-38 (Kalfa)

Gerçek ANI-02 devriyesi, normal rotası ateş başındaki altı köylünün arasından geçecekken mevcut kalabalık rotasıyla kapıya yürüdü. Dolu hücrelerden geçiş ve kök kesişimi 0, asgari kök aralığı 1,99974 m. Muhafız devriyesi headless testi geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-37 (Kalfa)

Mevcut köy hareket döngüsü ilerlemeyen kökü iki saniyede yürüyüşten çıkarıyor. Kapalı eşik testinde 1,99 saniyede yürüyüş sürdü ve 2,00 saniyede kök taşınmadan durdu. Aynı headless koşuda sekiz muhafız sıfır kesişimle vardı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-36 (Kalfa)

ANI-13 adımı dolu eşik hücresine ikinci kökü almıyor. Headless kabulde ikinci kök aynı yerde kaldı ve ilk kök ayrılınca geçti. Sekiz muhafızın varış regresyonu 8,36 saniye ve sıfır kesişimle geçti. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-35 kapı çizgisi (Kalfa)

Mevcut kapı kuyruğunda dört gerçek model izlendi. Baştaki kapıya ilerlerken kalan üçü kendi yerlerine vardı. Dört saniye boyunca sıra değişimi 0. Sıra atlama ve nesne kimliği kontrolleri de headless koşuda geçti. Asset gerekmedi. Sırada SAH-36. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-15 — SAH-34 kapı çevresinde ayrı varış hücreleri (Kalfa)

Sekiz muhafız mevcut ANI-13 ağı üzerinden sekiz ayrı hücreye 8,36 saniyede vardı. Kapı sahibinin yaklaşma hücresi geçişe ayrıldı. Kesişim 0, en küçük kök aralığı 0,60004 m. Kalabalık varış, zemin navigasyonu ve muhafız devriyesi headless testleri geçti. Asset gerekmedi. Sırada SAH-35, Görev 24 Kalfa maddeleri de sırada. ds çalışma ve ayna yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-34 sahipliği (Kalfa)

- ANI-13 ve SAH-07 hazır. Gerçek köy rotalarında tek kapıya gelen sekiz muhafızın hedef hücreleri ve fiziksel ayrımı ölçülecek. Kota görünmüyor.

## 2026-11-10 — SAH-33 tek ANI-13 yol ağı (Kalfa)

- Gerçek köy sahnesi ve NavigationServer3D aynı tek bölgeyi gösterdi. Kapı, bağlı patika ve hazır tarla arasında 110 yol noktasının bölge kimliği aynı. 27 sunucu sorgusu, yedek rota 0. Doluluk değişip ağ yeniden hesaplanınca bölge kimliği korundu.
- Navigasyon sahnesi ve birimi, tarla iş noktaları ve muhafız devriyesi geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor. Asset gerekmedi. Sonraki adım SAH-34. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-33 sahipliği (Kalfa)

- ANI-13 hazır. Kapı, patika ve tarla rotasının aynı gerçek navigasyon bölgesine ait olduğu doğrulanacak. Kota görünmüyor.

## 2026-11-10 — SAH-32 aynı karede hız değişimi (Kalfa)

- Gerçek LOWPO oynatıcısına dur, yürü ve koş istekleri kare ilerlemeden verildi. Test kopyalarındaki ölçüm izleri 38 karede yürüyüş ağırlığı 0,000000 ve doğrudan duruş→koşu izine fark 0,000000 gösterdi. Mevcut oynatıcı ilk ve son klibi karıştırıyor.
- Canlı karışım, hız bandı, hareket geçişi ve gece kaçışı hedefleri geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor. Asset gerekmedi. Sonraki adım SAH-33. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-32 sahipliği (Kalfa)

- SAH-18 hazır. Dur, yürü ve koş istekleri aynı karede verilecek. Gerçek ağırlık izi doğrudan duruş→koşu ile karşılaştırılacak. Kota görünmüyor.

## 2026-11-10 — SAH-31 animasyon karışımı ve kayıt (Kalfa)

- Gerçek yürüyüş sırasında `GuvenliKayit` ile diske yazılan JSON’da karışım ağırlığı, katman ve hız bandı alanları yok. Test kopyası v2 şeması ve görsel alan işaretleriyle yüklenince KAY-03 göçü v3 oturumu kurdu. Eski dosya değişmedi, yeniden kayda işaretler taşınmadı.
- Yeni köy sahnesinde aktör duruşta kuruldu, gerçek rota onu `yuru` bandına ve kaynak yürüyüş klibine geçirdi. 0,15 saniyede kök ilerlemesi 0,26432 m. Köy hareketi, KAY-04 ve hareket geçişi hedefleri geçti. Ek başarısız göç menüsü davranışı geçti ve exit 0 verdi, kapanışta kaynak/RID sızıntısı bildirildi. Headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki adım SAH-32. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-31 sahipliği (Kalfa)

- KAY-03 ve SAH-17 hazır. Gerçek kayıt dosyası, v2 göçü ve yeniden kurulan köyde hareket bandı test edilecek. Kota görünmüyor.

## 2026-11-10 — SAH-30 ayrı kar tepkisi (Kalfa)

- ANI-09 kar büzülmesi mevcut yürüyüş oynatıcısından bağımsız bir iskelet katmanına taşındı. Omuz kuşağına ekleniyor ve varsa konuşma katmanından sonra uygulanıyor. Kışın mevcut hız çarpanı kullanılıyor. Kar bitince katman kapanıyor.
- Gerçek LOWPO modelde duruş düzelticisinin etkisi 0, yürüyüş klibi `yuru`. Aynı iskelet karesinde omuz farkı 0,16000 rad ve bacak farkı 0. Hava sahnesi, iklim birimi, köy konuşması ve ayak zemini geçti. Köy konuşmasının ilk sabit kare hızlı koşusunda bir kapanış kaynak bildirimi çıktı. Tekrar koşu temiz geçti. Headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki adım SAH-31. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-30 sahipliği (Kalfa)

- ANI-09 ve SAH-26 hazır. Kar tepkisinin yürüyüş klibine etkisi gerçek LOWPO omuz ve bacak pozlarından ölçülecek. Kota görünmüyor.

## 2026-11-10 — SAH-29 tezgâhta yürüyüşün kesilmesi (Kalfa)

- Aktif tezgâh rotası varışta hareket tween’ini ve yürüyüş karışımını bitiriyor. Örs mevcut `dov` çekiç klibini, fırın mevcut bekleme ve prosedürel kürek hareketini kullanıyor.
- İlk örs karesinde yürüyüş ağırlığı değişiklik öncesi 1, şimdi 0. İlk karede ve 0,45 saniye sonra çekiç klibi `dov`. İki tezgâhta kök farkı 0,000000 m. Tezgâh sahnesi ve birimi, köy konuşması, navigasyon ve canlı karışım hedefleri geçti. Headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki adım SAH-30. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-29 sahipliği (Kalfa)

- ANI-08 ve SAH-26 hazır. Varışın doğal akışında kök konumu, gerçek çekiç klibi ve ilk iş karesindeki yürüyüş ağırlığı ölçülecek. Kota görünmüyor.

## 2026-11-10 — SAH-28 geçişte bekleme ofseti (Kalfa)

- Gerçek köyde iki köylünün ANI-12 ofseti 0,618 ve 1,136 saniye. Yürüyüşe girişte ve duruşta 42’şer kare izlendi. Her iki model iki geçişte de ara bekleme pozu üretti. Kimlik ofseti ve varyantı korundu, iskelet ve klip saatleri geriye gitmedi.
- Mevcut bekleme sahne testi bu ölçümle genişletildi. Köy ilk görüşünün `ogretici` alanı başlangıç örneğine alındı. Bekleme sahnesi, bekleme birimi, hareket geçişi ve canlı klip karışımı hedefleri geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki adım SAH-29. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-28 sahipliği (Kalfa)

- ANI-12 ve SAH-18 hazır. İki gerçek köylüde yürüme ve duruş karışımı boyunca kimlik ofseti, poz saati ve klip zamanı ölçülecek. Kota görünmüyor.

## 2026-11-10 — SAH-27 eksik hareket klibinde bekleme (Kalfa)

- Gerçek yürüyüş veya koşu klibi bulunamadığında BUG-09 beklemesi aynı karede başlıyor. Modelin kendi içe alınmış yürüyüş klibi, tablo takma adı olmayan yürüyüşlerde geçerli kaynak olarak kullanılıyor. Koşu eksiği güvenli beklemeye düşüyor.
- İki test kopyasında birer klip çıkarıldı. İlk karede konuşma/bekleme/yürüyüş ağırlıkları ikisinde de `0/1/0`. Canlı karışım, hareket geçişi, hız bandı, gece kaçışı ve köy konuşma hedefleri geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki adım SAH-28. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-27 sahipliği (Kalfa)

- BUG-09 ve SAH-25 hazır. Yürüme veya koşma klibi test kopyasından çıkarılınca gerçek oynatıcıdaki bekleme ağırlığı ölçülecek. Kota görünmüyor.

## 2026-11-10 — SAH-26 köyde yürürken konuşma (Kalfa)

- Köylü kartı mevcut Parley replik sinyalini çalışan ve yürüyen karakterin görsel katmanına bağlıyor. Mevcut konuşma klibinin omurga ve üst gövde dönüşleri süreli karışımla uygulanıyor. Kök ve bacaklar yürüyüşten geliyor. Katman iş rotası sırasında uygulanıyor. Muhafız repliği ve konuşma kapanışı katmanı durduruyor. Konuşma klibi eksikleri önceki envanterde, mevcut yürüyüş devam ediyor. Söz beklemede.
- Gerçek köylü kartı ve CHR-002 tarla rotasında 41 iskelet örneği. Kol farkı 0,43304 rad, bacak farkı 0,00098 rad, aynı yürüyüşle kök ilerlemesi 0,6021 m. Köy konuşması, kapı duruşu, köy hareketi ve zanaat tezgâhı hedefleri geçti. Tezgâh testinin köy girişindeki `ogretici` alanı başlangıç örneğine alındı. Bağımsız Parley testinde davranış hatası 0, kapanışta 10 kaynak bildirimi var. Aynı kapanış çıktısı önceki kodla doğrulandı. Headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki adım SAH-27. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-26 sahipliği (Kalfa)

- SAH-23 ve ANI-08 hazır. Köyün mevcut replik sinyalini, iş rotasında yürüyen karakterin üst gövde klibine bağlayıp tarla ve kapı pozunu doğrulayacağım. Kota görünmüyor.

## 2026-11-10 — SAH-25 canlı karışım ağırlıkları (Kalfa)

- LOWPO yürüyüş ve duruş kliplerinin yalnız test kopyalarındaki iki ölçüm bileşeni, gerçek oynatıcının ağırlığını okudu. Ara karede yürüyüş 0,485714 ve duruş 0,514286. İki klip 34 kare beraber etkili, toplamın 1’den azami sapması 0,000000. Saf uç pozların ölçümü 1/0 ve 0/1.
- Canlı poz, hareket geçişi ve canlı hız bandı hedefleri geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor. Asset gerekmedi. Sonraki adım SAH-26. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-25 sahipliği (Kalfa)

- SAH-18 hazır. Gerçek yürüyüş ve duruş karışımında motorun iki ağırlığı ayrı ölçülecek. Kota görünmüyor.

## 2026-11-10 — SAH-24 zorluktan bağımsız karışım (Kalfa)

- DEN-65 tablosundaki `kolay`, `olagan` ve `siki` ile üç gerçek açılış oturumu kuruldu. Her köy sahnesinde LOWPO kemiklerinin saf yürüyüşe yerleştiği kare 10. Üçü de yürüyüş için 0,080 saniyelik tablo ayarını kullanıyor. Genel 0,25 saniye değerinin zorluktan bağımsızlığı birim testinde doğrulandı.
- Canlı geçiş, hareket geçişi, zorluk sonuçları ve kapı duruşu hedefleri geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor. Asset gerekmedi. Sonraki adım SAH-25. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-24 sahipliği (Kalfa)

- SAH-18 ve DEN-65 hazır. Üç gerçek açılış zorluğunda aynı oynatıcı karışımının yerleştiği kare ölçülecek. Kota görünmüyor.

## 2026-11-10 — SAH-23 kapı sorgusunda duruş (Kalfa)

- Mevcut kapı yaklaşma ve dönme akışından sonra CHR-001 ile 5 saniye ölçüldü. Gerçek konuşma klibi 600 kare, yürüyüş 0 kare, azami kök farkı 0,000000 m. Canlı test eklendi. Söz motoru beklemede.
- Kapı sorgusu duruşu, CHR sorgu birimi, karakter ömrü ve canlı hız bantları geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor. Asset gerekmedi. Sonraki adım SAH-24. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-23 sahipliği (Kalfa)

- SAH-17 hazır. Mevcut kapı yaklaşması sonrası gerçek CHR konuşma klibinde kök hareketi ve yürüyüş kareleri ölçülecek. Söz beklemede. Kota görünmüyor.

## 2026-11-10 — SAH-22 yorgun yürüyüş (Kalfa)

- Köy rotası, YSM-01 ile aynı `NobetYorgunlugu.aktif` kaydını okuyup yorgun yürüyüşü mevcut 0,70 katsayısıyla yavaşlatıyor. Kaçış bağlamı SAH-19 koşu eşiğini, her rota açlık ve hava çarpanlarını kullanıyor.
- Gerçek gece nöbetinden sonra aynı rotanın 0,25 saniyelik hareketinde dinlenmiş 1,3609 m/s, yorgun 0,9526 m/s. İkisi de `yuru` bandında ve `Armature|walking_man|baselayer` klibinde. Yürüyüş klibi kontrollü olarak çıkarılınca BUG-09 gerçek `bekle` klibine döndü. 46 yerel modelin yürüyüş klibi tarandı, yeni eksik bulunmadı ve asset gerekmedi.
- Bant, canlı yorgunluk, UZM-14, YSM, hareket geçişi ve gece kaçışı hedefleri geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor. Sonraki adım SAH-23. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-22 sahipliği (Kalfa)

- YSM-01 ve BUG-09 hazır. Mevcut yorgunluk kaydını rota hızına bağlayıp aynı klip ve eksik yürüyüşte bekleme davranışını doğrulayacağım. Kota görünmüyor.

## 2026-11-10 — SAH-21 eğimde yürüyüş (Kalfa)

- ANI-13 yolunda eğim, ayak düzeltmesinin kullandığı gerçek yüzeyden iki rota noktası arasında okunuyor. Mevcut eğim çarpanı yalnız yatay kök hızını düşürüyor. Bant, klip ve tempo hız isteğinden belirleniyor. Normal köy ızgarası düz kalıyor.
- Aynı rotada test arazisi 1:4 eğimde. Düz ölçüm 1,5612 m/s, eğimli 1,1482 m/s. Bant ve klip `yuru`, iki tempo da 3,9506. İki yol hedefe vardı. Navi, hareket geçişi, ayak zemini, gece kaçışı ve devriye hedefleri geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki adım SAH-22. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-21 sahipliği (Kalfa)

- SAH-17 ve ANI-13 hazır. Düz köy arazisini değiştirmeden, testte eğimli zemin örneğiyle gerçek rotadaki kök hızı ve klip temposu ölçülecek. Kota görünmüyor.

## 2026-11-10 — SAH-20 duruşun ilk karesi (Kalfa)

- Mevcut SAH-04 ayak düzeltmesiyle gerçek eğimde doğal çiftçi bitişi ve LOWPO demircinin dur eşiği altındaki isteği ölçüldü. Aynı karede ikisi de dur bandında. Anlık taban farkı çiftçide −0,06 mm, demircide 0. İlk işlenen karede iki modelde de kök kayması ve taban farkı 0,00000 m. Beş saniyelik duruş ölçümleri de geçti.
- Uygulama mevcut entegrasyonla koşulu karşıladı. Gerçek kapı arazisindeki ayak testine kalıcı ilk kare kontrolü eklendi. Ayak zemini, canlı karışım, canlı hız bantları ve hareket geçişi birimi geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki adım SAH-21. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-20 sahipliği (Kalfa)

- SAH-04 ve SAH-18 hazır. Doğal bitiş ile hız bandı duruşunun ilk karesinde kök konumunu ve ayak tabanını birlikte ölçeceğim. Kota görünmüyor.

## 2026-11-10 — SAH-19 mevcut gece kaçışı ve devriye (Kalfa)

- ANI-10 tehdit yeniden planlaması, yakın nöbetçiden uzaklaşan mevcut güvenli rotada `kacis` bağlamını veriyor. Koşu alt eşiği sahne tablosundan geliyor. Açlık ve hava çarpanları uygulanıyor. Muhafız uzaklaşınca yürüyüş geri geliyor. Rota niyeti geçici, kayıt şemasına yazılmıyor.
- Gerçek LOWPO koşu klibi gece kaçışında görüldü. Olağan kuytu rutini yürüdü ve muhafızın kapı/kışla/sur devriyesinde koşu seçimi 0. İki sahne testinin kayıt referansı köy girişinin sonrasına taşındı. Önceki fark yalnız OGR ilk görüşünün `ogretici` alanıydı. Köy açıldıktan sonra kayıt karşılaştırması iki sahnede de eşit.
- Gerçek oynatıcı `kovalama` bağlamını hedefli testte kabul ediyor. Kaynakta bağlanabilecek canlı kovalama tetikleyicisi bulunmadı. ROADMAP maddesi bu kanıt gelene kadar açık. ZAR-03 ve Söz beklemede. Altı hedef geçti. Tekrar headless importta betik ve MD5 hatası 0, üç bilinen kapanış çıktısı sürüyor.
- Asset gerekmedi. Sonraki bağımsız adım SAH-20. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-19 sahipliği (Kalfa)

- SAH-18 festive’de. Mevcut devriye ve gece kaçış yolunu canlı oynatıcı üzerinden inceleyeceğim. Ek devriye testinde değişiklik öncesinden gelen kayıt karşılaştırması da araştırılacak. Kota görünmüyor.

## 2026-11-10 — SAH-18 gerçek yürüyüş karışımı (Kalfa)

- `sahne.json` yürüyüş giriş süresi 0,08 saniye. Klip temposu ayrı verildiği için hız karışımın süresini değiştirmiyor. Genel 0,25 saniye değeriyle çiftçinin kayması 26,8 cm oldu. Yürüyüşe ayrı ayarla üç modelde azami kayma 10,4 cm, 15 cm eşiği ve adım boyu aşımı 0.
- Gerçek LOWPO kemiklerinde ilk kare duruşa 0,000303 rad, saf yürüyüşe 0,241045 rad uzakta. Karışım ortasında yürüyüş farkı 0,133115 rad, tamamlanınca 0,000994 rad. Poz, bant, hareket geçişi, ayak zemini, ve eşya teması hedefleri geçti. Ek muhafız devriyesi kontrolü kayıt karşılaştırmasında kaldı. Aynı hata değişiklik öncesi karakter koduyla da oluştu ve SAH-19 doğrulamasına ayrıldı. Tekrar headless importta betik ve MD5 hatası 0. Üç bilinen kapanış çıktısı sürüyor. Tam sanity çalıştırılmadı.
- Asset gerekmedi. Sonraki adım SAH-19. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 2026-11-10 — SAH-18 sahipliği (Kalfa)

- SAH-17 festive’de. Tablo süresini gerçek karakter oynatıcısına bağlayıp ilk yürüyüş karesinin duruşa yakınlığını kemiklerden ölçeceğim. Kota görünmüyor.

## 2026-11-10 — SAH-17 canlı hız bantları (Kalfa)

- `sahne.json` eşikleri gerçek `KarakterModel` oynatıcısında dur, yürü ve koş seçiyor. Hazır LOWPO koşusu mevcut UAL `Jog_Fwd_Loop` klibinden geliyor. Yüksek hızda koşu klibi için kaçış veya kovalama bağlamı gerekiyor. Tablo klibi bulunmayan modellerin mevcut güvenli klip yolu korunuyor.
- Altı hedef geçti. Canlı bantlar `dur/yuru/kos`, klipler `bekle/yuru/kos`. Hareket geçişi birimi, hazır karakter, ayak zemini, sekiz eşya teması ve zemin navigasyonu geçti. Tekrar headless importta betik ve MD5 hatası 0. Bilinen üç kapanış çıktısı sürüyor. Tam sanity çalıştırılmadı.
- Asset gerekmedi. Sonraki adım SAH-18. ds yolları yok, önceki istisna geçerli. Kota görünmüyor.

## 10 Kasım 2026 — SAH-17 başlıyor (Kalfa)

Festive e2ada191 güncel. Mevcut sahne tablosundaki hız bantları ve klip adları gerçek KarakterModel oynatıcısında doğrulanacak. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-16 tamamlandı (Kalfa)

Muayene, eşya soketi güncellendikten sonra gerçek iskelet ve görünür mesh temasını okur. Model başına tekilleştirilmiş eşya türleri JSON esya_kesisimleri alanında ve SAH-EL-CAKISMA satırlarında yer alır. Önceki raporda bu alan yoktu.

46 modelin headless taramasında 8 model-eşya eşleşmesi ve 7 eşya türü bulundu. Yedi türün mevcut mesh yolu ve ölçü referansı ARY-05 envanterine işlendi. Normal taramada temiz CHR-005, geçici kasıtlı heybe kesişiminde tam bir heybe satırı üretti. Bu test eşyası envantere eklenmedi. Envanterin 7 Python denetimi, el eşyası gerçek hedefi ve ayak/eşya birim hedefi geçti. İlk headless import çıkış 0, betik 0, beş MD5 hatası. Son import çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Yeni asset üretimi veya indirme yok. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-16 başlıyor (Kalfa)

Festive 569c9233 güncel. Headless muayenede gerçek eşya meshlerinin kemik kesişimi tür adıyla raporlanacak ve ARY-05 envanterine doğrulanan bulgular işlenecek. kota görünmüyor.

## 10 Kasım 2026 — SAH-15 tamamlandı (Kalfa)

LOWPO yük boyutu model boyunun mevcut yetişkin referansına oranından gelir. Avuç konumu ayrı kalır. Eşya sınırları ve dik şaftın zemin hareketi aynı ölçeği kullanır.

Aynı büyük sepet, gerçek 1,15 m çocuk ve 1,80 m yetişkin modelinde bekleme ve yürüyüş boyunca ölçüldü. İlk yük oranı 1,00000, model oranı 0,63889 idi. Son koşuda 180 karede yük oranı 0,63889 ve avuç farkı 0. El eşyası, hazır karakter, ekipman, yaş rolleri ve ayak zemini hedefleri geçti. İlk headless import çıkış 0, betik 0, üç MD5 hatası. Tekrarda çıkış 0, betik ve MD5 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-15 başlıyor (Kalfa)

Festive ede43490 güncel. Mevcut çocuk ve yetişkin LOWPO modellerindeki aynı yükün gerçek boy oranı, avuç konumu ve yürüyüş boyunca ölçeği ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-14 tamamlandı (Kalfa)

Köydeki gerçek görsel seçim ve kapıdaki eşya kaynak adı ayrı geçirilir. Mevcut data/el_esyalari.json satırı aynı eşya türünü ve sağ/sol eli seçer. Yeni tutuş tablosu ve kayıt alanı gerekmedi. Hem ilk köy kurulumu hem model değişimi aynı kaynak adıyla bağlanır.

Gerçek CHR-005 kabulünde kapı ve köyde heybe RightHand kemiğindeydi. Eski kayıt senaryosunda yaş alanı çocuk olarak yüklendiğinde önce LOWPO model değişimi ve yeniden kurulum heybeyi kaybetti. Düzeltmeden sonra dört noktada da heybe RightHand, köy kaydı aynı. Navigasyon regresyonu OGR-24 ilk görüş kaydını ekipman testiyle aynı yöntemle başlangıçta okur. El eşyası, hazır karakter, CHR kapı, ekipman ve navigasyon hedefleri geçti. İlk headless import çıkış 0, betik 0, üç MD5 hatası. Tekrarda çıkış 0, betik/MD5 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-14 başlıyor (Kalfa)

Festive 9d631273 güncel. Gerçek kabulden sonra köyde aynı eşya türü ve el kemiği okunacak. Görsel model seçimi değiştiğinde mevcut eşya kaynağının korunması da sınanacak. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-13 tamamlandı (Kalfa)

Mevcut KapiSahnesi konuşma çağrısı ile CHR-005 ve heybe 3,000 saniye m_konus klibinde, klipsiz çiftçi ve odun 3,008 saniye mevcut bekleme klibinde ölçüldü. 363 ve 364 karede soket kopması ve avuç farkı 0. Konuşan model süre sonunda aynı eşya nesnesiyle beklemeye döndü. Çalışma zamanı değişikliği gerekmedi. El eşyası hedefi, CHR kapı, fırtına kuyruğu ve ayak/eşya birim hedefleri geçti. İlk headless import çıkış 0, betik 0 ve beş MD5 hatası. Tekrarda çıkış 0, betik ve MD5 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-13 başlıyor (Kalfa)

Festive 7f98708c güncel. Mevcut kapı konuşma klibi üç saniye ölçülecek. Klipsiz gerçek modelde bekleme ve aynı eşya soketi denetlenecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-12 tamamlandı (Kalfa)

İçe alınmış birleşik meshlerin AABB testi gerçek üçgen yüzey sorgusuyla doğrulanır. Kutu içinde kalan iki uç için korumalı kontrol sürer. İlkel meshler mevcut sınır kontrolünü kullanır. Dönüş aralığı ve iki elin ayrı avuçları korunur.

İlk koşuda çekiç ve sepet çiftinde çekiç kutusu bir kare gövde çizgisini kesti. Aynı karede çizginin iki ucu kutu dışındaydı ve gerçek mesh yüzeyinde temas yoktu. Son koşuda heybe/kazma ve mevcut yedi çiftin her birinde 448 kare, eşya-eşya ve eşya-gövde kesişimi 0, avuç farkı 0. Her çift için ayrı sağ ve sol el doğrulandı. Aynı koşuda SAH-09..11 ve dört ek hedef geçti. İlk headless import çıkış 0, betik 0, altı MD5 hatası. Son import çıkış 0, betik/MD5 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-12 başlıyor (Kalfa)

Festive 8c7d06ba güncel. İki gerçek sokette heybe ve araç birlikte bağlanacak. Parça sınırlarıyla birbirine ve gövde kemiklerine kesişim ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-11 tamamlandı (Kalfa)

Eşyanın mevcut mesh sınırları gerçek ayak zeminiyle ölçülür. Asılı eşya açıkken mevcut sarkma yönüyle durur. Zemine veya kemiğe girerse avuç çevresinde uygun bir yön seçilir. Asa ve değnekte dik şaft avuç boyunca gereken kadar kayar. Avuç soketi sabit kalır. Ayak ofseti sonradan değişirse zemin sınırı yeniden uygulanır.

Gerçek zararsız ret klibinde ilk çuval ölçümü −21,91 cm ve ilk asa ölçümü −42,95 cm idi. Son koşuda her eşya 277 kare, gömülen kare 0, avuç farkı 0. Çuvalın en altı 1,68 mm, asanın en altı 0 ve dik eksen skoru 1,00000. SAH-09 ve SAH-10 aynı koşuda geçti. Ekipman, kapı kuyruğu ve ayak/eşya birim hedefleri geçti. Son headless import çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-11 başlıyor (Kalfa)

Festive 58fca31d güncel. Gerçek diz çökme klibinde çuval ve asanın görünür parçaları mevcut zemine karşı ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-10 tamamlandı (Kalfa)

AyakZemini görsel iskeleti poz sinyalinden sonra yukarı veya aşağı taşıyabiliyordu. Artık bu dünya uzayı farkı bağlı el eşyasına aynı güncellemede iletilir. Kök ve mevcut avuç hesabı korunur.

Gerçek kapı yolunda CHR-001 odunla 20 topuk basışı ve iki hızlanma gösterdi. Yürüyüş 1,35 m/s ile başladı ve 2,5 m/s hıza çıktı. İlk doğru iskelet uzayı ölçümünde 2,46 cm fark vardı. Son koşuda azami fark 0,00000 m, mevcut eşik 2 cm. SAH-09, ayak zemini, ekipman ve hazır karakter hedefleri geçti. İlk headless import motor erişim ihlaliyle kapandı. Tekrarda ilk çıkış 0, altı MD5 hatası ve betik hatası 0. Son import çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-10 başlıyor (Kalfa)

Festive a58796b5 güncel. Mevcut el eşyasının yürüyüş ve kök hız değişimi sırasında canlı avuç noktasına göre gecikmesi ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-09 tamamlandı (Kalfa)

El eşyası mevcut avuç konumunu kullanır. Son iskelet pozundaki göğüs ve uyluk kemik doğrularına karşı gerçek mesh parçalarının yerel sınırları ölçülür. Yalnız kesişim varsa avuç etrafında güvenli yön denenir. Dik eşyada düzeltme yalnız dik eksen çevresindedir. Bağlama ağaç dışında da yapılabildiği için parça dönüşümleri yerel düğüm zincirinden alınır.

İlk koşuda torba, sepet, çekiç, büyük sepet ve sandık kesişti. Son sabit kareli koşuda mevcut sekiz türün her biri 312 karede sıfır kesişim ve sıfır avuç sapması gösterdi. Ekipman testinin başlangıç kaydı, OGR-24 ilk görüş öğretici kaydını köy açılışından sonra okur ve diğer kayıt alanlarını önceki gibi karşılaştırır. Toplam beş headless hedef geçti. Headless import çıkış 0, betik/MD5 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-09 başlıyor (Kalfa)

Festive 700545ab güncel. Gerçek karakterlerin sekiz mevcut el eşyası ve göğüs/uyluk kemiklerinin kesişimi ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-08 tamamlandı (Kalfa)

Karakter muayenesi headless koşuda çizim karesi beklemeden mevcut karakterleri ve gerçek kliplerini örnekler. Model başına zemine göre en alçak ayak kemiği yüksekliğini hem JSON hem konsola yazar. Yuvarlamadan önce −8 cm altı hata sayılır. Görsel kipte mevcut temas sayfası kodu korunur. Hazır modeller aynı karakter listesinden alınır.

Önceki headless sahne rapora ulaşmadı. Son varsayılan koşuda 46 model ve 46 sayısal satır, sıfır gömülme hatası, çıkış 0. Geçici testte CHR-002 kök kemiği ölçüm anında 25 cm aşağı alındı. −20,47 cm, tek hata satırı, tek model kaydı ve çıkış 1 doğrulandı. Başsız koşular JPG üretmedi. Son headless import çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-08 başlıyor (Kalfa)

Festive c7d54fa1 güncel. Mevcut karakter muayene sahnesinde çizim gerektirmeyen gerçek iskelet ölçümü ve model başına gömülme hata satırı doğrulanacak. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-07 tamamlandı (Kalfa)

Köy yürüyüşündeki her görsel kök adımı, mevcut 0,60 m payla diğer köklere karşı süpürülerek sınanır. Geçiş gerekirse aynı ANI-13 bölgesinde yan adım denenir. Dolu başlangıçta uygun boş hücre seçilir. Hedefe varılamayan kısa hareket 250 ms sonra denenir. Düz koridorun ara noktası güvenli yandan geçilmişse geri dönülmez. Köşeler ve son hedef mevcut kesin varış şartını kullanır. Kapı sahnesindeki yürüyüş mevcut doğrudan çağrıyı kullanır.

İlk temiz koşuda iki kök 5,10 mm yaklaştı. Son gerçek ANI-13 karşılaşmaları bir hücrede 343 kare ve 2,74 s, iki hücrede 430 kare ve 3,47 s. En az aralık 0,60005 m ve 0,60030 m, ağ dışı 0. İki köylü karşı hedefe vardı. Dolu başlangıç testi ve kayıt değişmezliği geçti. Yedi hedef geçti. Cursor Görev 23 ile gelen sınıf önbelleği headless importla yenilendi. Son import çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-07 başlıyor (Kalfa)

Festive eb0c07bf güncel. Aynı ANI-13 koridorunda karşı yönlere yürüyen iki gerçek köylünün kök aralığı mevcut 0,60 m sınırına göre ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-06 tamamlandı (Kalfa)

Gerçek kabul şükran ve zararsız ret diz çökme kliplerini oynatır. Klip yoksa bu iki karar mevcut güvenli beklemeye döner, mevcut tepki süresi korunur. Öfkeli ret ve diğer duygu çağrılarının varsayılanı aynı kalır. Taban ölçümü canlı AyakZemini temaslarından yapılır.

İlk koşuda CHR-002 iki klipte geçti, klipsiz çiftçi prosedürel tepki verdiği için kaldı. Son değişken kareli koşuda şükran 89 kare ve 0 açıklık, diz çökme 74 kare ve en çok 3,41 cm, eksik klip 40 kare ve 0 açıklık. Kök sabit ve gömülme yok. Sabit 120 kare/s koşusunda üç senaryo da geçti. Değişken kareli bir yürüyüş koşusunda kısa çocuk klibi için örnek aralığı büyüdüğünde iki teması birleştiren ölçüm görüldü. Bir klibin beşte birini aşan örnek aralığında temas yeniden başlatılır ve 10 tam temas zorunlu kalır. Son koşuda çocukta bir kare atlandı, 10 tamamlanan temasta en çok 3,96 cm. Dört hedef geçti. İlk headless importta betik hatası 0 ve üç MD5 hatası, tekrarda betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-06 başlıyor (Kalfa)

Festive 5ae55e88 güncel. Cursor Görev 23(a) test güncellemeleri alındı. Gerçek kapı kararında şükran, diz çökme ve eksik klipte bekleme ayrı ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-05 tamamlandı (Kalfa)

Köy kapısının görseli ızgara kenarının 1 m dışındaydı. Eşik, mevcut muhafız durağı olan son sıra hücresinin merkezine alındı. Kapı görseli, nöbet ve devriye aynı hücreyi okur. Görsel yüksekliği mevcut köy arazisinden gelir. ANI-13 bölgesi ve kayıt şeması aynı kalır.

İlk gerçek navigasyon hedefi eski görsel eşik konumunu iki kontrolde reddetti. Son koşu gerçek NavigationServer3D rotasında çiftçiyi son segmente yürüttü. 56 karede 21 eşik teması, gömülme ve ağ dışı basış 0. Izgara dışındaki komşuya rota verilmedi. Devriye testinin eski kurulumuna güncel K2 kışla önkoşulları, yaşayan kişinin yapı bilgisi ve hazır K1 kulübe eklendi. Beş hedef geçti. İlk headless import çıkış 0, betik hatası 0 ve dört MD5 hatası. Tekrarda betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-05 başlıyor (Kalfa)

Festive 5b87091e güncel. Köy kapısının gerçek eşik konumu, mevcut muhafız durağı ve ANI-13 bölgesinde yürüyen bir modelin tabanları birlikte ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-04 tamamlandı (Kalfa)

Gerçek kapı yolunda çiftçi 29,58 cm yükselti farkıyla hedefe ulaştı, LOWPO demirci 4,89 cm yükselti farkından sonra yürüyüşü iptal etti. Normal oyun hızındaki 5,00 ve 5,01 saniyelik 620 ve 618 karede azami kök deltası 0, mevcut 1 cm eşik altında. Beklemeye karışım sonrasında yürüyüş klibi kapandı ve zemine en yakın taban noktası sıfır açıklık gösterdi. Yeni çalışma zamanı kodu gerekmedi. Aynı hedef SAH-01..03 gerçek sahne ölçümlerini de geçti. Headless import ilk çalıştırmada 0 betik hatası ve beş MD5 hatası, tekrarda 0 betik/MD5 ve üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-04 başlıyor (Kalfa)

Festive f67cb635 güncel. Gerçek eğimli kapı yolunda yürüyüş doğal bitince ve iptal edilince beş saniye boyunca kök konumu ve ayak teması ölçülecek. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-03 tamamlandı (Kalfa)

Hazır iskeletin ağaç dışındaki örneklemesinde küresel poz önbelleği donuyordu. Yerel pozlar her örnekte ebeveyn sırasıyla birleştirilir. UAL ve KayKit kaynak seçimi korunur. LOWPO yürüyüş klibinin hızı model boyuna ve rota hızına uyar. Yürümeye giriş karışımı 80 ms, duruş geçişi 300 ms. Mevcut bacak çözücüsü basan topuğun dünya temasını izler, yatay düzeltmeyi 18 cm ile sınırlar ve yükseltiye giren salınım ayağının açıklığını korur. Kök, rota ve hareket süresi korunur.

İlk gerçek ölçümde çiftçi 58,1 cm ve donuk LOWPO 149,3 cm kaydı. Normal hızdaki son kapı yolu koşusunda çiftçi 5,11 cm, demirci 5,74 cm ve CHR-006 çocuk 4,71 cm azami kayma gösterdi. Her modelde 10 temas, 15 cm eşik ve sıfır adım boyu aşımı. Tarla, patika ve eşikte 20+ klip turunda gömülme sıfır. İki LOWPO modelinde yürüyüş klibinin iki farklı iskelet pozu ürettiği doğrulandı. Yedi hedef geçti. İlk headless import çıkış 0, betik hatası 0, altı MD5 hatası. Tekrarda betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-03 başlıyor (Kalfa)

Festive 0a4c8031 güncel. Canlı yürüyüşte topuğun temas boyunca dünya konumu, iskelet ve hareket kökünün farkından ölçülecek. Mevcut sahne ayarındaki 0,15 m eşik kullanılır. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-02 tamamlandı (Kalfa)

Mevcut iskelet pozundan iki topuk ve varsa parmak noktaları okunur. Eğimde her bacak kendi zeminine, uyluk ve baldır uzunluğu korunarak hizalanır. Taban yönü yerel topuk/parmak yüksekliği farkını izler. Adımın havadaki ayağı yere çekilmez. Uzanma sınırında görsel gövde en çok 8 cm iner; kök ve rota etkilenmez. Sayısal temas için 4 mm yüzey farkı, 35 mm salınım açıklığı ve 0,55 radyan azami taban yön düzeltmesi seçildi.

İlk kırmızı hedefte 8,6 mm yüzey farkına rağmen topuklardan biri 4,4 mm açıkta kaldı. Dik ters yönde parmak yüzeyi ve bacak uzanma sınırı ayrı ele alındı. Son izole koşuda iki yönlü gerçek köylü ve LOWPO demirci örneklerinde yüzey farkları 8,63 mm, 41,22 mm ve 8,13 mm. En büyük topuk açıklığı 0,53 mm. Üç SAH-01 yürüyüş zemininin tamamında gömülme 0. Altı hedef yeniden geçti. İlk headless import çıkış 0, betik hatası 0, iki MD5 hatası. Tekrarda betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-02 başlıyor (Kalfa)

Festive 97b824c6 güncel. Mevcut SAH-01 ölçümünde eğimli kapı yolundaki iki topuğun farklı yüzey noktalarına ayrı temas etmesi doğrulanacak. Kök ve mevcut yürüyüş yolu korunur. Asset gerekmedi. kota görünmüyor.

## 10 Kasım 2026 — SAH-01 tamamlandı (Kalfa)

KarakterModel gerçek ayak ve parmak kemiklerinden dinlenme tabanını kalibre eder. AyakZemini son iskelet pozunu ve kök hareketini ayrı dinler; gereken düşey farkı yalnız görsel modele uygular. Tarla ve patika mevcut köy arazisini, kapı mevcut manzara ile eşikteki gerçek kalas ve taş üst yüzeylerini okur. Ayar verisi tek sefer yüklenir. Muayene iskeletin son pozundan imzalı ayak zemin farkını yazar. Kök/yürüyüş rotası korunur. Eğimde bağımsız ayak teması SAH-02 kabulüdür.

İlk gerçek hedef ölçer bağlı olmadığı için kaldı. İlk entegrasyonda kapı arka planı çerçeveden önce hazırlandı ve iskelet/kök örnekleri farklı zamanda okundu. Erken çerçeve için manzara yüzeyi ve iki güncelleme yolu bağlandı. Son gözlemde seçilen 0,1 mm sayısal toleransla tarla 21 tur/1039 kare, patika 20/1071, kapı eşiği 20/989, üçünde gömülme 0. Köylü, LOWPO demirci ve CHR gerçek klipleri kullanıldı. Her zeminde 8 cm alçaltılmış görsel kurtarıldı, kök aynı kaldı. Eşiğin üst yüzeyi gerçek kalasla eşleşti.

Altı izole headless hedef ve 13 Python testi geçti. Ekipman regresyonu eski yapı önkoşulunda takıldı; yaşayan kişi bilgisi ve K1 kulübe fixture içine eklendi. İlk headless import çıkış 0, betik hatası 0, beş MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 10 Kasım 2026 — SAH-01 başlıyor (Kalfa)

Festive 0783819b güncel. Görev 22'nin yeniden açtığı SAH-01'de gerçek iskelet ve yürünebilir zemin teması ölçülecek. Tarla, patika ve kapı eşiğinde mevcut zemin kaynakları kullanılacak. SAH-02 ve diğer ayak maddeleri ayrı kabul bekler. Masaüstü 0783819b sürümüne ilerletildi; iki yerel üretilmiş çeviri bb151acb Git stash kaydında. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — Görev 21: Temizlik ve SAH bağlama tamamlandı (Antigravity)

- Ana klasördeki 92 adet .uid dosyası yedeklenerek `Kapı_Muhafizi` `git pull --ff-only` ile güncellendi; kökteki `ilerleme_20` temizlendi ve ilerleme_20'deki uç hash `bc09da26` olarak düzeltildi.
- SAH-42 `data/ayarlar/sahne.json` içinde `kamera_uzaklik` olarak adlandırıldı; `src/dunya/kamera_surukleme.gd` `_ready()` anında tek seferlik önbelleğe alındı ve `koy_yonetim_sahnesi.gd` `yakinlas()` fonksiyonuna bağlandı.
- SAH-01..50 gerçek sistemlere (`karakter_model.gd`, `el_esyasi.gd`, `kalabalik_yol.gd`, `hareket_gecisi.gd`, `kamera_surukleme.gd`) bağlandı; büyük sahne entegrasyonu gerektirenler (SAH-02, 11, 34, 38) `[ ] (Kalfa bekleniyor)` bırakıldı, Kalfa'nın SAH-51+ maddelerine dokunulmadı; hedefli testler 0 hata ile GEÇTİ.

## 9 Kasım 2026 — Görev 20: SAH-01..SAH-50 ve YAP-24 denetim düzeltmesi (Antigravity)

- Muharrir'in 9 Kasım denetim bulguları doğrultusunda SAH-01..SAH-50 ve YAP-24 maddeleri `ROADMAP_2.md`'de `[ ]` durumuna geri alındı ve `(doğrulanmadı, oyuna bağlı değil — Görev 20)` olarak işaretlendi.
- `tests/unit/diyalog/kap18_yetim_metinleri_test.gd` ve `tests/unit/diyalog/ustalar_metin_test.gd` get() parse hataları ve şema dönüşleri giderildi, hata sayaçları eklendi (0 hata ile GEÇTİ).
- `tests/unit/dunya/hareket_gecisi_test.gd` parse hatası giderildi, SAH-25..28 fonksiyonları ROADMAP metnine göre yeniden yazıldı (`karisim_agirliklari`, `ust_konus_alt_yuru`, `eksik_klip_coz`, `geciste_ofset_koru`), hata sayacı eklendi (0 hata ile GEÇTİ).
- `tests/unit/dunya/sahne_yol_kamera_test.gd` SAH-49 look_at_from_position hatası ve transform erişimi düzeltildi; SAH-42 için `sahne.json` tek kaynak yapıldı (`min: 14.0, max: 80.0, varsayilan: 38.0`) ve `koy_yonetim_sahnesi.gd` `yakinlas()` fonksiyonuna bağlandı; hata sayacı eklendi (0 hata ile GEÇTİ).
- `docs/KARAR_SECENEKLERI.md` satır 200'de Karar 2 hücresi `**UYGULANDI: Seçenek 2.1 Aleni Mahkeme**` olarak düzeltildi.
- Testler: Hedefli headless testler 0 hata ile GEÇTİ.


## 10 Kasım 2026 — SAH-60 tamamlandı (Kalfa)

Eski değirmen ve atölye hedefleri yapı kilidinde durdu. Fixture kişilerine mevcut yapı bilgisi API'siyle gereken bilgi verildi. Hazır K1 kulübeden sonra gerçek inşaat API'si K2 yapılarını kurar. İki mevcut duman kaynağı yakında çalışır, uzakta emisyon ve görünürlük kapanır, aynı nesne yakına dönünce yeniden açılır. Orta mesafe bütçesi, düşük profil, reçete girdisi ve kayıt eşitliği de sınandı. Değirmen çarkı girdili gündüz döner, girdi yokken ve gece durur. Çuval rotası korunur. Oyun kodu ve parçacık tanımı değişmedi.

İzole headless atölye ve değirmen sahneleri ile iki birim hedefi geçti. İlk import çıkış 0, betik hatası 0, dört MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

938c1f40 alındı. Oyun raporunda iki katkı korundu. Yerel 88 UID ve iki üretilmiş çeviri 880c43f6 Git stash kaydında durur. Güncel tabanda iki sahne, iki birim, kapı replik ve gerçek oyun köprüsü olmak üzere altı hedef yeniden geçti. Güncel importta ilk altı MD5 hatası tekrarda sıfıra indi; betik hatası sıfır, bilinen üç kapanış hatası sürüyor.

## 9 Kasım 2026 — SAH-60 başlıyor (Kalfa)

Festive b2dc430d güncel. Mevcut değirmen hareketi ve mevcut iki duman kaynağında yakın, uzak ve geri dönüş davranışı headless ölçülecek. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — SAH-59 tamamlandı (Kalfa)

Muayene aynı gerçek çalışanı iki hava durumunda sayıyor. İlk eski hava sahnesi kulübe bilgi önkoşuluna takıldı. Test kişisine mevcut API ile kulübe bilgisi verildi, kulübe ve tarla gerçek inşaat/atamayla kuruldu. Açık hava örneği mevcut sulama süresiyle kuyu durağından çalışma durağına geçer. Açık havada tarlada 1, saçakta 0. Yağmurda tarlada 0, erişilebilir gerçek saçakta 1. Mevcut nöbet, kar hareketi, saçak yıkımı ve kayıt eşitliği korundu. Üretim ve hava rutini değişmedi.

İzole headless hava sahnesi, hava ve tarla birimleri ve SAH-57 tezgâh regresyonu geçti. İlk headless import çıkış 0, betik hatası 0, dokuz MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — SAH-59 başlıyor (Kalfa)

Festive fc18738b güncel. Aynı gerçek çalışan açık havada tarla durağında, yağmurda mevcut ANI-09 saçak durağında ölçülecek. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — SAH-58 tamamlandı (Kalfa)

Ateş kontrolünde beş gerçek iskelet ve beş ayrı durak kullanıldı. Yalnız testte 5812 tohumu seçildi. Mevcut modelin beş farklı ofseti aynı 0,5 saniyelik animasyon anına uygulanınca hem akşam hem gece beş farklı önkol yüksekliği ölçüldü. Doğru ısınma durumu ve mevcut görev/yol kontrolleri geçti. Oyun kodu ve RNG kullanımı değişmedi.

İzole headless ateş sahnesi geçti. İlk headless import çıkış 0, betik hatası 0, dört MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — SAH-58 başlıyor (Kalfa)

Festive 45a7a84a güncel. Beş gerçek ateş başı modelinin mevcut hareket ofseti ve ortak karede ürettiği kol pozu ölçülecek. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — SAH-57 tamamlandı (Kalfa)

Muayene sayımı rotayı tamamlamış ve doğru hareketi oynatan gerçek modelleri okur. İlk tezgâh kabulü güncel yapı kilidinde bina kuramadı. Test kişisine mevcut API ile kulübe, demirhane ve fırın bilgisi verildi. Mevcut inşaat API'sinden K1 kulübe kurulup yatağı kullanıldı, K2 demirhane önkoşulu karşılandı. Fixture gerçek rotayı konum adımlarıyla ilerletir. Gündüz tezgâh 2 ve ateş 0, gece tezgâh 0 ve ateş 1. Oyun rutini veya yapı kuralları değişmedi.

İzole headless tezgâh sahnesi, ateş sahnesi ve iki birim hedefi geçti. İlk headless import çıkış 0, betik hatası 0, üç MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — SAH-57 başlıyor (Kalfa)

Festive 8cae5a39 güncel. Gündüz tezgâha, gece ateşe ulaşan gerçek modeller ölçülecek. Eski tezgâh kabulü mevcut yapı bilgi/kademe önkoşulu altında bina kuramıyor. Test hanesi üretimdeki bilgi ve kademe API'leriyle hazırlanacak. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — SAH-56 tamamlandı (Kalfa)

Gerçek ilk aile kararında geri çekilmiş kapı kamerası doğrulandı. Kabul ve köy açılışında eski kamera serbest bırakılmış, köy kamerası kendi viewportunda etkin, hedefi (0, 0, 4), uzaklığı 38 ve kamera sürükleme bileşeni bağlıdır. Köy kökünde kapı kamera geçişi yoktur. İlk test sohbet konumunu son soru karar panelini açtıktan sonra örnekledi. Başlangıç ölçümü sorudan önceye alındı. Üretim dosyası değişmedi.

Gerçek oyun köprüsü son iki koşuda geçti; ikinci koşu APPDATA ve XDG_DATA_HOME ayrılmış geçici profildeydi. İlk koşular normal Godot profilinde performans günlükleri bıraktı. İçe aktarım ilk çıkış 0, betik hatası 0, iki MD5 hatası. Ayrı profilde tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Headless köprüde genel kare süresi uyarıları vardı. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — SAH-56 başlıyor (Kalfa)

Festive 5f7b6928 güncel. Gerçek ilk aile kararı sonrası kapı kamerasının kapanışı ve köyde bağımsız ANI-14 hedefi doğrulanacak. SAH-55 açık bırakıldı: ZAR-03 yardımcı işlevi var, canlı CHR akışı tansiyonu 10'da sınırlıyor ve kaçış adaptörünü çağırmıyor. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — SAH-54 tamamlandı (Kalfa)

Mevcut gerçek kapı sahnesinde aynı kişinin beş farklı kaynak repliği CHR replik sinyalinden geçti. Fixture mevcut düğüm kimliklerini sırayla seçer. Replik başına sekiz karede aynı kişi, etkin kamera, kamera dönüşümü ve FOV doğrulandı. Mevcut davranış kabulü karşılıyor, üretim dosyası değişmedi.

Fırtına, dört kişilik kadraj, karar mesafesi ve beş replik aynı hedefte geçti. İlk headless import çıkış 0, betik hatası 0, altı MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — SAH-54 başlıyor (Kalfa)

Festive 7d1657f4 güncel. Aynı CHR kişisinin beş gerçek repliği okunurken kamera ve FOV izlenecek. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — SAH-53 tamamlandı (Kalfa)

İlk aile kapısında gerçek kuruluş kaydındaki yaşayan eş, mevcut köylü modeli ve hane görünümüyle mevcut kapı sahnesine eklenir. Konumu kapı açıklığının sol yanında seçildi. Öğretici ipucunu atlamak sahnedeki eşi kaldırmaz. Gece çıkışında model temizlenir, sonraki gece kurulmaz. Bir kamera ve bir etkin bakış. ACL-02 kaydı, köy nüfusu ve replikler korunur.

Gerçek oyun köprüsü önce eş görünmediği için kaldı, sonra ilk ailede aynı kamera, öğretici atlama, karar ve sonraki gece kontrolleriyle geçti. Kamera görünürlüğü frustum üzerinden doğrulandı. İki genel headless kare süresi uyarısı vardı. Açılış olayı ve ipucu kayıt ikizi geçti. İlk headless import çıkış 0, betik hatası 0, yedi MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — SAH-53 başlıyor (Kalfa)

Festive e3a14805 güncel. İlk aile öğreticisinde mevcut hane eşinin kapıdaki görünümü ve tek etkin kamera doğrulanacak. ACL-02 sahipliği ve hane kaydı korunur. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — SAH-52 tamamlandı (Kalfa)

Gerçek karar paneli testi eski davranışta mesafe değişmediği için kaldı. Tek kapı kamera bileşeni karar açılınca yerel Z ekseninde 0,5 metre geri gelir; görüş açısı 46 derecede kalır. Bu adımı küçük ve kadrajı koruyacak mesafe olarak seçtim. Sohbete, ayrılışa ve kuyruk geçişine dönüş taban konumunu getirir. Hareket azaltma hedefi anında uygular, yeni istek eski tweeni iptal eder. Replik ve karar kayıtlarına yazılmaz.

Gerçek karar/sohbet dönüşü ve SAH-51/fırtına sahnesi, kamera iptal testi, Bölüm 35 ayarlar, CHR kapı ve sıra atlama geçti. İlk headless import çıkış 0, betik hatası 0, dört MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Kadraj headless kamera geometrisiyle sınandı. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — SAH-52 başlıyor (Kalfa)

Festive 02da50e6 güncel. Gerçek karar paneline geçişte kapı kamerası bir adım geri alınacak, konuşan yüzün kadrajı ve mevcut geçiş iptalleri korunacak. Sonraki kişi ve sohbet dönüşü de doğrulanacak. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — SAH-51 tamamlandı (Kalfa)

Mevcut fırtına kuyruğu kabulüne normal havada dört gerçek kayıtlı kişi ve model eklendi. Gerçek kapı sıradaki akışı ilk nesneyi konuşturur ve ikinci nesneyi sıranın başına ilerletir. On iki karede etkin kamera, dönüşüm ve görüş açısı sabit. Konuşan yüz kadrajda, sıradaki yüze göre merkeze daha yakın. Mevcut oyun davranışı kabulü sağladı, üretim dosyası değişmedi.

Fırtına kuyruğu ve SAH-51 aynı headless sahnede iki koşuda geçti, sonuncusu standart Python çalıştırıcısı üzerinden. İlk headless import çıkış 0 ve betik hatası 0, yedi MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — SAH-51 başlıyor (Kalfa)

Festive 6a9d75a9 güncel. Mevcut kapı sahnesinde dört gerçek modelle normal yaklaşma ve konuşma sırasında kadrajın sıradaki kişiye geçmediği doğrulanacak. Önceki SAH sahiplikleri korunuyor. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — DEN-79 tamamlandı (Kalfa)

Mevcut SYS-10 20 gece hedefi ve üç yıllık kayıt modu korunur. Aynı otomatik oyuncu, gece hesabı ve her gecenin JSON yüklemesiyle ayrı headless paket 1–100 tohumlarını çalıştırır. İlk saat dilimiyle uyumlu olarak kısa koşuyu altı gece veya daha önceki gerçek son olarak seçtim. İlerlemeyen gece ve bozuk kayıt koşuyu düşürür. Süre raporlanır; yeni süre tavanı eklenmedi.

İlk koşuda 100 oyun ve 600 gece 62,812 saniye, son Python çalıştırıcısında 100 oyun ve 600 gece 64,434 saniye sürdü. İkisinde erken son 0. Aynı çalıştırıcıdan eski 20 gece hedefi ve 13 Python birim testi geçti. Headless import ilk çıkış 0, betik hatası 0, bir MD5 hatası. Tekrarda çıkış 0, betik ve MD5 hatası 0, üç bilinen kapanış hatası. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — DEN-79 alındı (Kalfa)

Full pull sonrası SYS-10 duman akışını kullanan 100 kısa oyun hedefi, tam sanity çalıştırmadan doğrulanacak. Asset gerekmedi. kota görünmüyor.

## 9 Kasım 2026 — DEN-59 tamamlandı (Kalfa)

Olağan zorlukta 5454–5473 tohumları mevcut persona ve gerçek gece hesabıyla ölçüldü. İki bağımsız koşuda 20 tohumun aynı 16 tanesi 28 geceyi tamamladı ve tabloda tanımlı 0–12 bandında kaldı. Bu 16 koşuda 0–1 kriz görüldü. Dört erken bitiş 23, 27, 27 ve 27. gecelerdeydi ve kabul sayısına girmedi. 5469 tam 28. gecede sonlandı, tamamlanmış pencereye dahil edildi. Kıtlığın başlattığı isyan ikinci kez sayılmıyor. Salgın başlangıcı mevcut açık hastalık durumundan, kundak ve zehir mevcut uygulama makbuzundan okunur. Ölçüm düzeneği başlangıç yapı bilgisini taşıyor. Sonuç bu oyuncu stratejisine aittir.

Mevcut DEN-54 persona ve iki DEN kriz sahnesi geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — DEN-59 alındı (Kalfa)

Full pull sonrası hazır persona düzeneğiyle 20 sabit tohumda 28 gerçek gece ve kriz başlangıçları ölçülecek. Asset gerekmedi. kota görünmüyor.


## 8 Kasım 2026 — SAH-33..SAH-50 (Görev 20 ile [ ] durumuna geri alındı — Antigravity)

- SAH-33..SAH-40: `src/dunya/kalabalik_yol.gd` oluşturuldu; yol ağı tek navigasyon ağıdır (tek_ag_var_mi). Varış hücresi doluysa komşu boş hücre seçilir, iç içe model 0'dır (bos_hucre_bul). Kapı kuyruğu çizgi sırasını tutar (kuyruk_cizgisi). Dar kapı eşiği tek köke açıktır (esik_rezerve_et, esik_musait_mi). 2 saniye yol bulamayan kök bekle durumuna düşer, ışınlanma 0'dır (sikisma_durumu). Gece devriyesi kalabalığı delmez, rotası dolu hücreden kayar (devriye_rotasi_kaydir). 10 kişide yol hesabı kare bütçesi (sahne.json yol_butcesi_ms: 2.0) içindedir (butce_asildi_mi). Çocuk ve yaşlı aynı navigasyon ağını kullanır (ag_kimligi).
- SAH-41..SAH-48: `src/dunya/kamera_surukleme.gd` güncellendi; köy kamerası takip ve orta tuş sürüklemeyle tek rig'dir. Yakınlaştırma `sahne.json` kamera_yukseklik (min 14.0, max 80.0) sınırları içindedir, zemin delinmez (yukseklik_sinirla). Kamera odağı köy dışına taşmaz. Takip orta tuş sürüklemede bırakılır. Kamera modele girmez, minimum 1.2m mesafe korunur (model_mesafesi_guvenli_mi). Kapı kamerası FOV sabiti köy yakınlaştırmasından bağımsızdır (kapi_fov_koru). Köyde kamera sarsıntısı süresi 0'dır (koyde_sarsinti_suresi). Kamera ayarları kayıt göçüne girmez (kayit_kamera_alani_icermez).
- SAH-49..SAH-50: `src/kapi/kapi_kamera_vurgu.gd` oluşturuldu; kapıda sorgu açılınca konuşan kişi kadrajdadır ve BUG-13 FOV sınırları içinde kalır (kadraj_hesapla, kadrajda_mi). Vurgu heybe açıkken modeli örtmez, kamera minimum 1.8m mesafesini korur (heybe_ile_mesafe_koru, heybe_acikken_model_gorunur_mu).
- Testler: `tests/unit/dunya/sahne_yol_kamera_test.gd` (DÜZELTİLDİ: SAH-49 look_at_from_position ve SAH-42 sahne.json uyumu düzeltildi, hata sayacı ve quit(1)/quit(0) eklendi; oyuna tam bağlanmadığı için maddeler [ ] yapıldı).
Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — SAH-17..SAH-32 (Görev 20 ile [ ] durumuna geri alındı — Antigravity)

- SAH-17..SAH-24: `src/dunya/hareket_gecisi.gd` oluşturuldu; hız dur/yürü/koş olarak üç banttadır (hiz_bandi_bul, klip_adi_al). Durmadan yürümeye geçiş karışıktır (karisim_hesapla). Koşu yalnız kovalama ve kaçışta açılır, devriyede 0'dır (kosu_acik_mi). Durunca ayak cilası aynı karede devreye girer (durus_cila_etkin_mi). Yokuşta bant değişmez, adım ve hız kısalır (yokusta_hiz_uyarla). Yorgun yürüyüş ayrı klip istemez, hız düşer ve klip aynı kalır (yorgun_hiz). Kapıdaki bekleme yürümeyi keser, kök hız 0'dır (sorgu_hareketi). Geçiş süresi zorluk seviyesine göre değişmez (gecis_suresi).
- SAH-25..SAH-32: `src/dunya/hareket_gecisi.gd` animasyon karıştırma kuralları eklendi; üst gövde konuşurken alt gövde durur, yürüyüş ağırlığı 0'dır (ust_konus_alt_dur). Yürürken baş ve kol kısmi karışır (kismi_karisim_agirliklari). Karışım kemik bükülmesini önlemek için normalize kalır (agirlik_gecerli_mi). Boşta kalan kemik idle'a döner (bosta_kemik_klibi). Tezgâh başında kök hız 0'dır ve yürüyüş ağırlığı 0'dır (tezgah_klibi_agirlik). Hava tepkisi (üşüme) ayrı bir omuz katmanıdır (hava_katmani_ekle). Kayıt göçü klip ağırlığı tutmaz (kayit_klip_agirligi_icermez). Aynı karede üç geçiş olursa ortadaki atlanır (gecis_filtrele).
- Testler: `tests/unit/dunya/hareket_gecisi_test.gd` (DÜZELTİLDİ: Parse hatası ve SAH-25..28 fonksiyonları ROADMAP'e göre yeniden yazıldı; oyuna tam bağlanmadığı için maddeler [ ] yapıldı).
Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — SAH-01..SAH-16 (Görev 20 ile [ ] durumuna geri alındı — Antigravity)

- SAH-01..SAH-08: `src/dunya/ayak_zemini.gd` oluşturuldu ve `tests/oto/karakter_muayene.gd` güncellendi; topuk yürünebilir zeminin (tarla, patika, kapı eşiği) altından geçmez, gömülme karesi 0'dır (zemin_hizala). Eğik zeminde her ayak kendi değdiği noktayı izler (egik_zemin_hizala). Ayak kayması `data/ayarlar/sahne.json` eşiğini (0.15m) aşmaz (kayma_esik_altinda_mi). Hız sıfır olunca kayma birikmez, yokuşta aşağı akmaz (durus_kayma_esik_alti_mi). Kapı eşiği ağın bir hücresidir, ağ dışı basılmaz. Çömelme ve eğilmede taban zemindedir. İki model kök aralığı en az çarpışma payı (0.6m) kadardır. Muayene aracı gömülü ayak yüksekliği hata satırını yazar (ayak_muayenesi_yap).
- SAH-09..SAH-16: `src/dunya/el_esyasi.gd` ve `tests/oto/karakter_muayene.gd` güncellendi; el eşyası avuç noktasını kullanır, göğüs veya uyluk kemikleriyle kesişmez (kesisiyor_mu). Yürürken eşya ele göre 2 cm'den fazla gecikmez (gecikme_uygun_mu). Eğilince eşya zeminin altına inmez, asa dik kalır (zemin_altina_inmez). İki elde iki eşya omurgayı delmez (cift_soket_kesisimi_var_mi). Konuşma klibi eşyayı düşürmez (soket_dolu_mu). Kapı ve köyde aynı soket tanımı (`data/el_esyalari.json`) kullanılır. Çocuk modelinde yük oranında küçülür (cocuk_olcekle). Muayene aracı kesişen eşyayı SAH-EL-CAKISMA olarak listeler (esya_kesisim_muayenesi_yap).
- Testler: `tests/unit/dunya/sahne_ayak_esya_test.gd` (DÜZELTİLDİ: Hata sayacı ve quit(1)/quit(0) ile güncellendi; oyuna tam bağlanmadığı için maddeler [ ] yapıldı).
Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 9 Kasım 2026 — DEN-54 ölçüm düzeneği düzeltildi (Kalfa)

Full pull sonrası yapı planı 2/7’de durdu. Kontrollü persona hanesine mevcut yapı bilgisi API’siyle hızarhane, değirmen ve fırın bilgisi verildi. Gerçek kademe, maliyet ve inşaat akışı kullanıldı. Tohum 5454, plan 7/7, 28 gece ve iflas 0 ile geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Asset gerekmedi. ds yolları yok. kota görünmüyor.

## 8 Kasım 2026 — YAP-05 tamamlandı (Kalfa)

Güncel festive üretim kaynakları 9cdbbdcb arşivinden önbelleksiz TEMP kopyaya alındı. 21 hedefli kontrol geçti. Atama/duraklatma testinde aralıklı kapanış sızıntısı mevcut Ses.cik ile giderildi, üç tekrar geçti. Geçmiş akışı testi ilk saat kadrajını doğrulayacak ve sinyal yayan ekranı ertelemeli temizleyecek biçimde güncellendi. Başka üretim kaynağı değişmedi. Oda arayüzü, tek kuyruk ve bedel, gerçek gece sonucu, kayıt, yapı kilidi ve DEN geçti.

Soğuk import çıkış 0, Parley, script, parse ve MD5 hatası yok. YAP-05 öncesi a0f4aca9 kabulünde de görülen üç motor kapanış hatası sürüyor. Ayrıntı docs/denetim/YAP_05_SON_KABUL_2026-11-06.md ve JSON. Tam sanity çalıştırılmadı. Asset gerekmedi, mevcut YAP05-ODA kaydı korunuyor. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — KLT-73 tamamlandı (Kalfa)

Bu çalışma turunun başlangıç commit’i b58a5078 ile son ağaç arasında assets/ses altında WAV sayısı 47 → 47. Yol listesi, dosya içeriği ve yerel WAV durumu farkı sıfır. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — KLT-72 tamamlandı (Kalfa)

Tüm src GDScript dosyalarındaki Söz motoru veya yürütücü sınıfı bildirimleri tarandı. Tek eşleşme src/soz/soz_motoru.gd içindeki mevcut SozMotoru. 32 yazım kapısı testi geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Söz motoru akışı değiştirilmedi. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — KLT-65 tamamlandı (Kalfa)

Mevcut kadro sır kotası ile kurallar.json içindeki aynı alan eşit olmalı. Geçerli iki dosyada değer %50. Eksik, geçersiz veya farklı değer KLT-65 ile kopyayı keser. %50/%51 örneğinde, kadro boş olsa veya sır oranı da aşılmış olsa, tek kota tutarsızlığı döndü ve kabul dosyası yazılmadı. Söz motoru akışı değiştirilmedi. 31 yazım kapısı, 7 Söz dosyası denetimi ve headless şema testi geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — DEN-47, DEN-48, DEN-64, DEN-77, DEN-78 ve OGR-13 tamamlandı (Antigravity)

- DEN-47: src/sistemler/denge_olcumu.gd ve 	ests/unit/denge/denge_olcumu_test.gd güncellendi; rüşvet ekonomisinin 28 günlük kasa birikimi olağan zorlukta tablodaki (data/ayarlar/denge.json 
usvet_aralik_zorluk.olagan: 4..120) alt ve üst sınırlar arasındadır (
usvet_kasa_aralik, 
usvet_kasa_aralikta_mi).
- DEN-48: src/sistemler/denge_olcumu.gd güncellendi; rüşveti reddeden oyuncunun köy akçesi 28 günde 3 gece üst üste eksi olmaz, EKO-10 iflas olayı 0 kez tetiklenir (iflas_olayi_var_mi).
- DEN-64: src/sistemler/denge_olcumu.gd güncellendi; kriz ölçümünün Moğol sayacına yazmadığı, Moğol öncüsü kalan gününün (MogolOncusu.durum) kriz sayısından bağımsız olarak yalnız takvim gününe göre (aris_gunu - gun) azaldığı doğrulandı (mogol_kalan_gunu_hesapla).
- DEN-77: src/sistemler/denge_olcumu.gd güncellendi; dört oyuncu tipinin (
usvetci, 
eddeden, c, 	ok) dörder dağılımının birbirinden farklı olduğu doğrulandı (dort_tip_dagilimi_farkli_mi).
- DEN-78: src/sistemler/denge_olcumu.gd güncellendi; sabit tohum, persona ve zorlukta iki bağımsız koşunun deterministik olarak aynı nihai sonu verdiği doğrulandı (	ohumlu_son_belirle).
- OGR-13: src/soz/soz_dugumu.gd (gece_min), src/soz/konu_merkezi.gd (mevcut_konular(guncel_gece)) ve 	ests/unit/soz/konu_merkezi_test.gd güncellendi; gece 0 ilk aile sorgusunda konu merkezinde yalnız 2 konu açıktır (
ereden ve 
eden_yola_dustun), gece_min >= 1 olan konular sonraki ziyaretlerde açılır.
- Testler: 	ests/unit/denge/denge_olcumu_test.gd, 	ests/unit/soz/konu_merkezi_test.gd, 	ests/unit/denge/rusvet_test.gd, python tests/tools/test_denge_dogrula.py (hepsi 0 hata ile GEÇTİ).
Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — KLT-64 tamamlandı (Kalfa)

Yazım kapısının paket raporuna toplam, sır ve dinleyici sütunları eklendi. Rapor ile sır eşiği aynı sayımı kullanıyor. Dört kişilik gerçek komut örneğinde bir sır ve iki dinleyici ayrı sütunlarda çıktı, paket kabul edildi. 30 yazım kapısı testi geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — KLT-20 tamamlandı (Kalfa)

Yazım kapısı sır çekirdeği sınırını mevcut kadro_ozgunluk.json dosyasından okur. Sır ve başkasının sırrı etiketleri birlikte sayılır. Koruma yalanı ile dinlenmek isteyen ayrı kalır. Mevcut %50 sınırı geçerli, %100 sır kadrosu tek KLT-20 hatası üretir. Okunamayan veya geçersiz kota red verir. 29 yazım kapısı ve 2 kadro denetimi testi geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.


## 8 Kasım 2026 — KLT-60 tamamlandı (Kalfa)

Tester turu için örnek raporda oyun testi ve diyalog kabulü ayrıldı. Gerçek yazım komutu yasak kalıpta çıkış 1 ve tek hata verdi. Örnek turda oyun testi işaretli kalırken diyalog kutusu açık. 28 hedefli Python testi geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — KLT-19 tamamlandı (Kalfa)

Yazım kapısının ses dosyası veya seslendirme girdisi açmadığı kaynak taraması ve eksik dosya yolu içeren paketle doğrulandı. K6 sınırı Söz hattına yazıldı. 27 hedefli Python testi geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.


## 8 Kasım 2026 — DEN-68, DEN-74, OGR-14, OGR-31, OMR-44, OMR-49 ve OMR-50 tamamlandı (Antigravity)

- DEN-68: 	ests/unit/denge/zorluk_test.gd güncellendi; kolay zorlukta ilk 10 günde odun rezervi bitmez (odun dibi 0 değil, sonsuz da değil).
- DEN-74: src/sistemler/denge_olcumu.gd ve 	ests/unit/denge/denge_olcumu_test.gd güncellendi; iflas (EKO-10) ve yıkım ayrı sayılır, iflas bir son değildir ve beş son dağılımına 6. son olarak karışmaz (iflas_son_sayilir_mi == false, son_veya_surum_coz).
- OGR-14: src/kapi/defter_tanitimi.gd oluşturuldu; beyan defteri ilk çelişkide tanıtılır, çelişki görülene kadar veya kademeli HUD kapalı değilse kapıdaki defter düğmesi görünmez (celiski_goruldu_mu, celiski_kaydet, dugme_gorunur_mu, ipucu_ver).
- OGR-31: src/sistemler/ilk_saat.gd güncellendi; ilk kötü kararın (DYL-08) sabah raporunda bir açıklama satırı alması (ilk_kotu_karar_satiri) ve yalnızca bir kez hatırlatma verilmesi bağlandı.
- OMR-44: src/koy/meclis_sesi.gd güncellendi; Çınar meclisi Perde 2'de kriz olmasa bile hafta başında toplanır (Takvim.hafta_basi), dış hat konusu varsa köy şikayeti yerine dış hat konusu açılır.
- OMR-49: data/soz/hat_selamlari.json oluşturuldu ve src/sistemler/dis_hat_kapisi.gd içine hat_selami eklendi; muhafızın geçmişi hat yüzlerinin ilk cümlesini değiştirir (5 yüz × 4 geçmiş = 20 selam satırı).
- OMR-50: src/sistemler/dis_hat_kapisi.gd içine 	ohumlu_yuz_gecesi eklendi; oyun tohumu (RNG) dalga sınırları içinde kalarak hat yüzlerinin geliş gecesini belirler, dalga dışına çıkamaz.
- Testler: 	ests/unit/sistemler/omurga_test.gd, 	ests/unit/sistemler/ilk_saat_test.gd, 	ests/unit/denge/zorluk_test.gd, 	ests/unit/denge/denge_olcumu_test.gd, python tests/tools/test_omurga.py (hepsi 0 hata ile GEÇTİ).
Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — KLT-15 tamamlandı (Kalfa)

Yazım denetimi muhafız personası ve beş sonun dağılımı eklenmiş pakette aynı sonucu verdi. Bütün sonuçların tek sona yığıldığı örnek paket geçici test hedefine kopyalandı. Yazım kapısında son dağılımı eşiği taraması sıfır. 26 yazım kapısı testi geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — KLT-12 tamamlandı (Kalfa)

CSV ve yazım kapısı aynı OGR-08 öğretici uzunluk kuralını çağırır. Öğretici satırı 90 karakterde geçer, 91 karakterde tek hata verir. Söz motoru beklemede. 25 yazım kapısı, 21 metin denetimi testi ve gerçek metin CSV kontrolü geçti. Betik doğrudan ve Python modülü olarak açıldı. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.


## 8 Kasım 2026 — OMR-44 tamamlandı (Kalfa)

Çınar meclisi gerçek ikinci perdede Takvim.hafta_basi günlerinde köy ekranında açılır ve toplantı bitene kadar gece hesabı bekler. Öncelikli güncel dış hat haberi mevcut HaberciAgi kaydından okunur. Haber yoksa dış ilişkiler gündemi açılır. O hafta başında yeni köy şikâyeti açılmaz ve mevcut kriz ertesi uygun günde yeniden değerlendirilebilir. Önceki günden kalmış açık oylama korunur. Tamamlanmış toplantının tarihi mevcut meclis kaydında tutulur. Asset gerekmedi.

12 gecelik takvim taraması, öncelik, gerçek toplantı kartı, aynı gece şikâyet engeli, kayıt dönüşü, ertesi gece kriz ve mevcut meclis testleri geçti. Eski salgın testine mevcut Şifahane yapı bilgisi ve birinci kademe önkoşulu eklendi. İlk importta MD5 hataları görüldü, ikinci deneme autoload taramasında çıkış −1 verdi. Son headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — OMR-43 tamamlandı (Kalfa)

DEN, ikinci perdenin tamamlanan gecelerindeki gıda açılış, kapanış ve net farkını mevcut bilanço üzerinden okur. Geçiş gecesi dışarıda kalır. Yeni gece veya tüketim hesabı çalışmaz. Python runner komutu `python -B tools/python_test_runner.py --perde2-ambar --godot C:/Users/Ahmet/Desktop/Godot.exe --tohum 11`. Altı ardışık geceyi ve bilanço farkını doğrulayıp gecelik ortalamayı verir. Tohum 11 ve 23 ile kontrollü köyde stok 404 birimden 257 birime indi. İki koşunun ortalaması da gece başına −24,5 gıdaydı. Bu ölçüm, kurulmuş test köyündeki gece hesabına aittir. Gündüz ticareti veya oyuncu kararları örneklenmedi ve kriz çarpanının etkisi ayrıştırılmadı.

İki runner ölçümü ve DEN birim testi geçti. Headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.


## 8 Kasım 2026 — OMR-19, OMR-20, OMR-23, OMR-24, OMR-25, OMR-26, OMR-29, OMR-30, OMR-32, OMR-36, OMR-37 ve OMR-38 tamamlandı (Antigravity)

- `OMR-19` ve `OMR-20`: `src/sistemler/dis_hat_kapisi.gd` güncellendi; Moğol hattı 3 adım (duman -> haber -> öncü) dalga 1/2/3 sırasına bağlandı, adım atlanırsa sonraki tetiklenmez. Tekfur hattı 3 adım (elçi -> haraç -> heyet) sırasına bağlandı, elçi gelmeden haraç talebi 0'dır.
- `OMR-23`: `src/sistemler/dis_hat_kapisi.gd` güncellendi; Ahi hattı dalga 2'de `TezgahtaGun.isler` üzerinden TEZ teslim sayısını okur, teslim sayısı ≥ 1 değilse ahi gelmez.
- `OMR-24` ve `OMR-32`: `src/sistemler/dis_hat_kapisi.gd` güncellendi; aynı gecede en çok 1 dış hat yüzü gelir (`data/omurga.json` `hat_onceligi` sırası: sancak > tekfur > Moğol > oba > ahi), model kapıda kalır. Dalga başına en az bir yüz gelir; bütün hatlar kapatılmışsa veya uygun hat yoksa ulak (`sancak_cavusu`) gelir (3 dalgada en az 3 yüz).
- `OMR-25`, `OMR-26`, `OMR-29`, `OMR-30`: `src/sistemler/dis_hat_kapisi.gd`, `src/sistemler/nihai_son.gd` ve `src/arayuz/oda_gidisat_paneli.gd` güncellendi; üç karar (`tekfur_elci_red`, `mogol_oncu_kabul`, `ulak_aldat`) `atil_bayraklar.json` zincirine uyan bayraklar üretir ve hatları kapatır; tutulmayan sözler hattı kapatır. Kapatılan hat sonrası `oda_gidisat_paneli.gidisat_cumlesi` güncellenir; dört dış hat kapalı ve yozlaşma düşükken `nihai_son.son` varsayılan `uc_tutundu` döner.
- `OMR-36` ve `OMR-37`: `src/sistemler/dis_hat_kapisi.gd` güncellendi; dış hat yüzünden 1–2 gece önce yazılı haber planlanır; bir ziyaretçi haberi söylediyse (`sozluk_haber_*` veya `insandan_haber_*`) yazılı satır 0 olur.
- `OMR-38`: `src/sistemler/hafiza_defteri.gd` güncellendi; haberci ağının `bekleyen` listesi hafıza defterinin "Haber" sayfasına aktarılır (`haber_sayfasi`), `azami_metin` sınırı korunur.
- Testler: `python tests/tools/test_omurga.py`, `tests/unit/sistemler/omurga_test.gd`, `tests/unit/sistemler/hafiza_defteri_test.gd`, `tests/unit/kvr/dis_hat_kapisi_test.gd` (hepsi 0 hata ile GEÇTİ).
Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 8 Kasım 2026 — OMR-38 oyun arayüzü tamamlandı (Kalfa)

Full pull ile Antigravity güncellemeleri alındı, Ajan Masası okundu. Köy veya duraklat menüsünden açılan hafıza defteri, HaberciAgi tarafından doğrulanan bekleyen listeyi kendi sırasıyla okur. Bekleyen haber varken Haber sekmesi dört temel sayfaya eklenir. En yeni kaynak kaydı ve azami metin sınırı HaberciAgi üzerinden korunur. Defteri okumak haber kartını tüketmez. Yedi Türkçe ve İngilizce metin anahtarı doğrulandı.

Hafıza defteri, haberci birim ve gerçek haberci arayüzü testleri geçti. İlk defter koşusunda duraklat menüsü testi mevcut Kapı Usulü seçeneğini saymıyordu. Test beklentisi güncellendi. Son headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — DEN-36, DEN-63, DEN-70, DEN-73, DEN-75, DEN-76, DEN-80, OGR-04, OGR-19, OMR-27, OMR-39, OMR-41, OMR-42, OMR-45, OMR-47 ve OMR-48 tamamlandı (Antigravity)

- `DEN-36`, `DEN-63`, `DEN-70`, `DEN-73`: `data/ayarlar/denge.json`, `data/ayarlar/denge_sinirlari.json`, `tools/denge_dogrula.py`, `src/koy/meslek_yapilari.gd` ve testleri (`tests/tools/test_denge_dogrula.py`, `tests/unit/denge/meslek_verim_test.gd`, `tests/unit/denge/zorluk_test.gd`) güncellendi; nitelikli/geçici iş üretim oranı (`nitelikli_gecici_is_orani: 1.6`), üç zorlukta kriz/iflas/rüşvet aralıkları (`kriz_aralik_zorluk.siki.alt > olagan.ust`) ve beş sonun `%100`'e toplanan hedef aralıkları (`son_aralik`) doğrulandı.
- `DEN-75`, `DEN-76`, `DEN-80`: `src/sistemler/denge_olcumu.gd` ve `tests/unit/denge/denge_olcumu_test.gd` güncellendi; yalnız mevcut `TST-04` persona kimliği ve `TST-05` beş son dağılımı okunur, sapmalı ölçüm raporu `denge.json` dosyasına dokunmaz (bayt farkı 0).
- `OGR-04` ve `OGR-19`: `src/sistemler/ilk_saat.gd` (`koy_acik`), `src/arayuz/ana.gd` (`koy_acik_mi`), `src/arayuz/koy_hud/ilk_atama_vurgusu.gd` ve `src/arayuz/koylu_karti.gd` güncellendi; ilk kabulden önce köy ekranı kapalıdır ve ilk sürüklenebilir köylü kartı kulpunda bir kez vurgu + ipucu gösterilip ilk atamadan sonra kalkar (`tests/unit/sistemler/ilk_saat_test.gd` GEÇTİ).
- `OMR-27`, `OMR-39`, `OMR-41`, `OMR-42`, `OMR-45`, `OMR-47`, `OMR-48`: `src/koy/sabah_defteri.gd` (hüküm sabah satırında `adalet` alanı), `src/sistemler/dis_hat_kapisi.gd` (`dogrulanmis_haber_var_mi`), `data/ayarlar/denge.json` (`kriz_dalga_carpani: 1.25`), `src/sistemler/omurga_suzgeci.gd` (`cete_acik_mi`: nüfus < 14 iken çete/risk profili ağırlığı 0), `src/koy/kapi_nobeti.gd` (Perde 2 boş direk uyarı satırı), `src/sistemler/oyuncu_izi.gd` (`alinan_sonlar` ve `daha_once_satiri`) ve `src/arayuz/oda_gidisat_paneli.gd` (`alinmamis_son_satirlari`, soluk başlık ve 0 koşul metni) tamamlandı ve birim testleriyle doğrulandı.
Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OMR-35 tamamlandı (Kalfa)

Aynı tohum ve kapı kararlarıyla iki koşu aynı dönem ve dalga geçiş günlüğünü verdi. İkinci koşu dördüncü gecede ve perde geçişinde JSON kayıttan döner. Kuruluş 0, yerleşme 2, oturma 8, dalgalar 10, 14 ve 18. İlk provalarda iki koşu da isyanla erken bitti. Son test köyünde açlık ve evsizlik etkisini ayırmak için barınak ve ambar kapasitesi ile temel erzak yardımı kullanıldı. Üretim ayarları değişmedi.

Tempo ikizi, mevcut omurga ve dış hat dalgaları hedefli testleri geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Tam sanity çalıştırılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OMR-31 tamamlandı (Kalfa)

Başsız otomatik oyuncunun gerçek ikinci perde geçiş makbuzu Python runner ve DEN raporuna bağlandı. Yeni gece hesabı çağrılmaz. Ölçüm 30. gecede, perde geçişinde veya oyun sonunda kapanır. Ayar: `python -B tools/python_test_runner.py --perde1-suresi --godot C:/Users/Ahmet/Desktop/Godot.exe --tohum 11 --kabul-orani 0.75`. Aynı tohum ve olağan zorlukta kabul tercih eşiği 0,75 ve 0,15 ile iki bağımsız koşu da 18 nüfusta 5. geceyi verdi. Bu eşik, rastgele seçilen diğer kararların da köye alımla sonuçlanabilmesi nedeniyle gerçekleşen kabul oranı değildir. 20–30 gecelik öneri bandı sağlanmadı. Bir tohumdaki iki koşudan üretim dengesi veya OMR-03 rol ağırlığı değişikliği çıkarılmadı.

DEN birim testi, iki Perde 1 koşusu ve mevcut ilk saat ölçümü (6. gece, 171060 ms) geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — Ayar sıfırlama düzeltmesi (Kalfa)

OMR-31 otomatik oyuncu provasında tüm ayarları sıfırlama, ek anahtarları siliyor ve yeni oyunun zorluk okumasında script hatası veriyordu. Çekirdek ve ek anahtarlar kendi varsayılanlarına döner. Tanınmayan ileri sürüm alanları korunur ve ek ayarlar hemen uygulanır. Ayarlar, ek ayarlar ve bozuk ayar dosyasıyla gerçek menü testleri geçti. İkinci headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OMR-22 tamamlandı (Kalfa)

ACL-04 ulağı sekizinci nöbetin kuyruğuna ilk sırada ve bir kez girer. Kapıdaki üç ferman seçeneği mevcut HAR-04 aday, uygunluk ve karar kurallarını kullanır. Bir teftiş oyunu bitirmediyse ulak sonucunu sonraki nöbette iletir. İkisi aynı nöbete denk gelirse tek ziyaret ikisini taşır. Terminal teftiş raporu ve açılış ulağını görmemiş eski kayıtların yazılı akışı korunur. Kabul edilen teftiş haberi ve güncel kapı ziyareti kayda yansır. Ulak mevcut asker figürünü kullanır. Asset gerekmedi.

Headless import çıkış 0, script ve MD5 hatası yok. Bilinen üç kapanış hatası sürüyor. Sancak asker ve ulak kapı akışları, teftiş birim ve arayüz testleri geçti. Yeni testte JSON değeri açık Dictionary tipine çevrildikten sonra yeniden çalıştırıldı. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OMR-21 tamamlandı (Kalfa)

Full pull 9a0ecaa1 güncel, Ajan Masası okundu. Aydoğdu ilk kapı ziyaretini mevcut adlı kadroda yapar. İlk gerçek karardan en az dört gece sonra, oba hattı açıksa aynı kimlikle ikinci kez kapıya gelir. İlk ret de dönüşe izin verir. Köyde kalmış Aydoğdu'nun dönüşü için canlı köylü kaydı gerekir. İkinci ziyaret mevcut oba olayının seçenek ve etkilerini kapıda kullanır. Kabul veya savaşçı kabulü ittifak bayrağını açar. Aydoğdu ikinci kez nüfusa eklenmez. Karar bir kez uygulanır. Kapı anlık görüntüsü ziyaret gününü korur.

İki ziyaret, oba ittifakı, gerçek kapı arayüzü ve gerçek oyun köprüsü geçti. İlk UI koşusunda sohbet aşaması bekleniyordu. Test ikinci gelişin doğrudan karar aşamasına uyarlandı. İki CSV anahtarı iki dilde doğrulandı. Headless import çıkış 0, script ve MD5 hatası yok. Üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OMR-05 tamamlandı (Kalfa)

Full pull 94544323 güncel, Ajan Masası okundu. Perde 2 başlangıcından türeyen ortak kapı dört dış hattı bağlar. İlk dalgada Moğol, Tekfur, oba ve sancak haberleri mevcut HAR-09 kuyruğuna gider. İkinci dalgada Tekfur ve ferman mevcut takvimleriyle, oba takası mevcut koşullarıyla, Moğol heyeti mevcut uyarı makbuzuyla açılır. Tekfur baskını ve dört hattın gerçek durumuna dayalı sonuç haberleri üçüncü dalgada çözülür. Mevcut taleplere cevap verme yolları ve perde başlangıcı yazılmamış kayıtların eski zamanlaması korunur. Yeni sayaç yok.

Üç dalga Zaman Makinesi ile doğrulandı. İlk dalgada takvim denk geldiğinde Tekfur talebi 0, haber 1. Moğol takvimli uyarı, heyet ve varış geçti. Haraç, diplomatik heyet, haberci, köy yönetimi ve Zaman Makinesi dahil altı hedef geçti. CSV 13 iki dilli anahtar. Son import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.


## 7 Kasım 2026 — YAP-53, DEN-18, DEN-20, DEN-41, DEN-42, DEN-45 ve DEN-67 tamamlandı (Antigravity)

- `YAP-53`: `src/kapi/kapi_kavgasi.gd` ve `tests/unit/kapi/kavga_secenek_test.gd` güncellendi; başarılı `askerle_karsilik` sonucunda özel eşya kavga ganimeti düşebilir ve ayrı bir CAT eşya sınıfı açmadan doğrudan `data/ozel_esyalar.json` sözlüğünü kullanır.
- `DEN-18` ve `DEN-20`: `src/sistemler/denge_olcumu.gd` ve `tests/unit/denge/zar_kasa_test.gd` güncellendi; 100 başarılı ikna zarı rüşveti azaltmaz ve kasayı yalnız karar matrisi (`KOP-10`) kadar değiştirir; `d6` ve `d12` zar türleri aynı ekonomik kapıyı kullanır (kasa farkı 0).
- `DEN-41`, `DEN-42` ve `DEN-45`: `tools/denge_dogrula.py` (`rusvet_tavan_hatalari`) ve `tests/unit/denge/rusvet_test.gd` güncellendi; 20 rüşvet kararında köy akçesi sabit kalıp kişisel kasa (`muhafiz_akce`) matris kadar artar, rüşvet akçe tavanı matriste kalır (`denge.json` içinde ayrı tavan anahtarı yok) ve 20 ret kararında kasa deltası 0'dır.
- `DEN-67`: `tests/unit/denge/zorluk_test.gd` güncellendi; `ZAR-01` gerekli zar sayısı üç zorlukta (`kolay`, `olagan`, `siki`) eşittir.
Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — KOP-04 ve KOP-09 tamamlandı (Antigravity)

`tools/chr_parser.py`, `src/soz/karar_donusu.gd`, `src/veri/chr_sozlesmesi.gd`, `karakterler/CHR_001.md`..`CHR_030.md` ve `data/chr_runtime/CHR_001.tres`..`CHR_030.tres` güncellendi: (1) `KOP-04`: Gecikmeli karar dönüşleri ikinci bir kuyruk kurmadan `gecikmeli_etkiler` ve `sonraki_spawns` üzerinde `hedef_sistem` (`bar`, `dedikodu`, `spawn`, `kuyu_zehri`, `ambar_kundak`), `alan`, `deger`, `tur_offset` yapılandırılmış alanlarıyla taşınır; `chr_parser.py` içindeki bina adı tahmin listesi kaldırıldı ve tahmine muhtaç satır `--check` ile hata verir; Yusuf kabul dönüşü dahil aynı karar tek kuyrukta tek satırdır. (2) `KOP-09`: Dört spawn zorunluluğu kaldırıldı, `karakterler/CHR_*.md` Bölüm 5 içindeki sayfasız hayalet takip kimlikleri (`CHR_031`..`CHR_123`) temizlendi ve `validate_spawns` ile `ChrSozlesmesi.spawn_hatalari` sayfasız takip kimliklerini doğrulama hatasına çevirdi (`0 external follow-up IDs`). `tests/tools/test_chr_parser.py`, `tests/unit/soz/karar_donusu_test.gd`, `tests/unit/kvr/chr_derleme_test.gd`, `tests/unit/kvr/kvr_test.gd` ve `tests/unit/kvr/chr_bina_test.gd` 0 hatayla geçti. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OMR-03 tamamlandı (Kalfa)

Full pull ed9859b1 güncel, Ajan Masası okundu. Perde 1'de gerçek kapı kuyruğunun uygun adlı adayları mevcut omurga.json dönem paylarıyla seçilir. Esnaf sınıfında mevcut zanaat kimliği tüccar ve uzmanı ayırır. Takvim ve kadro uygunluğundan geçen aynı roldeki adaylarda mevcut güvenlik ve ticaret ağırlıkları korunur. Adayı bulunmayan rolün payı adsız yolcuya gider. Kuruluş asker payı 0,10. Perde 2 mevcut seçim yolunda kalır.

Yüzer gerçek kuyruk örneğinde kuruluş 51 köylü, 28 zanaatkâr, 14 tüccar, 7 asker. Oturma 26 köylü, 18 zanaatkâr, 27 tüccar, 29 asker. Dağılım, güvenlik, KOP-10 karar matrisi ve gerçek oyun köprüsü geçti. İlk import iki MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.


## 7 Kasım 2026 — OGR-54 tamamlandı (Kalfa)

Full pull 516c3ad4 güncel, Ajan Masası okundu. Aynı tohum, aynı ilk aile kararı ve altı geceyle iki koşu. Köy hız ipucu ve kapı öğreticisinin yalnız açık koşuda görünmesi doğrulanır. İki koşu ikinci gece sonunda DurumAnlikGoruntusu üzerinden yüklenir. Başlangıç dahil yedi anlık görüntü, yalnız ipucunun kendi görülme geçmişi çıkarılarak eşit karşılaştırılır. RNG, sayaçlar, barlar, stoklar ve iki kasa karşılaştırmaya dahildir.

İpucu kayıt ikizi ve HUD katmanı kayıt ikizi geçti. Genel TST-06 sahnesi repoda bulunmadığı için ikiz yöntemini mevcut gerçek kayıt noktası API'siyle uyguladım. İlk import iki MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — KOP-10 tamamlandı (Antigravity)

`src/kapi/chr_karar_matrisi.gd` oluşturuldu ve `src/sistemler/oturum.gd`, `src/sistemler/chr_sorgusu.gd`, `src/arayuz/kapi_ekrani.gd` içine bağlandı: adlı CHR ziyaretinde kapı kararının stat etkisi sınıf şablonundan (`k.etki(karar)` / `_bar_uygula`) değil `karar_matrisi` satırından (`kabul`, `gonullu_ret`, `zorunlu_ret`, `rusvet`, `kisla`) ve eşleşen varyanttan (`Flag_Sir_Tamamen_Cozuldu` açık/gizli) okunur, `-4…+4` sınırıyla köy durumuna (`Erzak`, `Guvenlik`, `Refah`, `Moral`, `Saglik`) bir kez yazılır. Sınıf şablonu ve rastgele ±1 titremesi yalnız adsız figürlerde (`diyalog_01_20.json` ve şablon) kalır. Rüşvet akçesi kişisel kasada (`muhafiz_akce`) kalır, kamu kasasına ikinci kez yazılmaz. Matriste olmayan karar düğmesi kapıda görünmez. `tests/unit/kapi/kop10_karar_matrisi_test.gd` ve `tests/unit/kvr/chr_sorgu_test.gd` 0 hatayla geçti. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OGR-46 tamamlandı (Kalfa)

Mevcut otomatik oyuncu sahnesi yeni oyun ekranından gerçek oyun seçimi yapar. Hedefli ölçüm, ilk köy ekranından altıncı gece özet kartına kadar geçen süreyi tek ILKSAAT_SURE satırına yazar. Python runner ayrı oyuncu dizininde başsız çalıştırır ve gece, süre, tohum ve script çıkışını doğrular. İlk koşudaki ayar sıfırlama hatası, ölçümde ayar taramasını atlayarak giderildi.

Tohum 11 ile altı gece 187187 ms, KOP-03 ve ZAR-05 ile birleşen sürümde 187078 ms. İki koşuda script hatası0. Mevcut eksik metin anahtarı uyarıları çıktı. Sonuç docs/tester/OGR-46_ILK_SAAT_SURESI.md içinde, insan hedefiyle otomasyon süresi ayrı belirtildi. Son başsız import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — KOP-03 tamamlandı (Antigravity)

`src/soz/bakis.gd` ve `src/kapi/hastalik_teshis_adaptoru.gd` birbirine bağlandı: `DYL-02` yüz ve eller bölgesi `KRI-11` belirtilerini (`Clue_Enfeksiyon_Ates`, `Clue_Enfeksiyon_KanliOksuruk`, `Clue_Enfeksiyon_Irin`) aynı `IpucuYoneticisi` kaydına yazar. Ayrı teşhis düğmesi sayısı 0'dır. Belirti satırı yokken veya ışık kapalıyken (`kosul.baglam.isik = false`) enfeksiyon ipucu oluşmaz; aynı bölgeye ikinci bakış yeni belirti üretmez; kabul duran karantina şartını bir kez açar; karakter kaçarsa ipucu kişi hafızasında kalır ve karantina açılmaz. `tests/unit/kapi/kop03_bakis_hastalik_test.gd` ve `tests/unit/soz/bakis_test.gd` 0 hatayla geçti. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — ZAR-05 tamamlandı (Antigravity)

`src/kapi/sorgu_zari.gd` içine beyaz (`tekrar`) ve kırmızı (`tek_sans`) zar kontrol türleri, koşul imzası (`kanitlar`, `tansiyon_bandi`, `guven_esigi`), aynı koşulla ikinci beyaz atış kilidi, kanıt eklenince yeniden açılma, `tek_sans` kontrolünün yalnız sır/ikilem düğümünde durması ve kalıcı kapanışı eklendi. `src/soz/soz_semasi.gd` içine şema düzeyinde `zar` kontrol türü doğrulaması bağlandı. Menü/odak değişimi tekrar hakkını düşürmez. `tests/unit/kapi/zar_tur_test.gd` ve `tests/unit/soz/sema_test.gd` 0 hatayla geçti. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OGR-44 tamamlandı (Kalfa)

Full pull fb5bb0ef güncel, Ajan Masası okundu. Mevcut tester sürücüsüne araç tablosu çıktısı eklendi. Heybe açma, beyan sorma ve nişan-yük inceleme gerçek UI eylemlerinde ölçülür. OGR-42 ile birlikte sekiz araç raporlanır. Canlı eylemi bulunmayan yemin ölçülmedi. Araç raporu, ölçülmeyeni kullanılmayan araçtan ayrı gösterir.

İlk saat ve CHR kapı hedefleri ile altı Python testi geçti. Gerçek başsız temkinli politika, tohum 11 ile altı geceyi hatasız tamamladı. Üretilen tablo docs/tester/OGR-44_ILK_SAAT_ARACLARI.md içinde. Bir araç kullanıldı, yedisi kullanılmadı, yemin ölçülmedi. Başsız import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OGR-42 tamamlandı (Kalfa)

Full pull 94c72487 güncel, Ajan Masası okundu. Gerçekte gösterilen köy hız ve atama ipuçları ile ilk kapının üç satırı ILKSAAT içinde birer kayıt üretir. İlk oyuncu kullanımı ayrı gecede tutulur. Otomatik hız değişimleri sayılmaz. İlk altı gecenin ölçümü normal oyun kaydına yazılmaz. Köprü anlık görüntüsünden dönerken aynı tester oturumunun ölçümü korunur. Python köprü sürücüsü tekil satırları mevcut JSON özetine alır.

İlk saat birimi, atama UI, gerçek oyun köprüsü ve beş Python tester testi geçti. Temkinli politika, tohum 11 ile gerçek başsız köprüde altı geceyi 201 saniyede tamamladı. Son yok, hata0, erzak38. Dört gösterim dört tekil JSON satırı verdi. İlk import dört MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OGR-41 tamamlandı (Kalfa)

Geçmiş seçilince mevcut BilgiEkrani üç çevrilmiş satırı gösterir. Satırlar muhafızın görevini, uç köyünün konumunu ve ilk kapı açılışını anlatır. Yeni oyun ekranı ve doğrudan geçmiş seçimi aynı geçişi kullanır. Devam tek girdidir ve oyun o girdiden sonra başlatılır. Bitmiş oyuncu izi varsa mevcut OGR-48 yordamı kadrajı atlar. Hazır geçmişle yapılan doğrudan program çağrısı mevcut hızlı giriş sözleşmesini korur.

CSV üç benzersiz anahtar, gerçek köy açılışı ve gerçek oyun köprüsü geçti. Üç satır, tek girdi ve bitmiş izde atlama doğrulandı. İlk import üç MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OGR-40 tamamlandı (Kalfa)

Full pull 42358c12 güncel, Ajan Masası okundu. ACL-04 ulağı ve ilk aile kararı gerçekleştiyse mevcut ikinci gece kısa raporu, sancak beyinin teftişte kapı defterini isteyeceğini tek satırda bildirir. Gece 0 ve 2'de satır yok. Mevcut gece raporu ve kayıt düzeni kullanıldı.

İlk saat birimi ve gerçek oyun köprüsü geçti. Başsız import exit0/script0/MD50. Üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 7 Kasım 2026 — OGR-38 tamamlandı (Kalfa)

İlk saat tetikleyicisi, geçmiş nedeniyle atlanan kavramın yerine o geçmişe ait tek satırı döndürür. Gece eşiği ve tek gösterim denetimi aynı akışta uygulanır. Mevcut ilk kapı öğreticisinde medrese geçmişi selam ipucunun yerine bu satırı gösterir. Konu ve karar satırları durur. Metinler Türkçe ve İngilizce ogretici.gecmis anahtarlarında, her dilde en çok 70 karakter.

İlk saat birimi ve medrese geçmişiyle gerçek kapı/köy köprüsü geçti. Tablodaki bütün geçmiş eşleşmeleri ve tekrar denetimi sınandı. İlk birim koşusundaki Ses autoload derleme sorunu, satır seçimini IlkSaat'e taşıyarak düzeltildi. Son import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-36 tamamlandı (Kalfa)

Full pull efa023e9, Ajan Masası okundu. Altıncı gecenin mevcut bilançosu kapıya gelen kişi sayısını, mevcut kabul ve ret sayaçlarını ve gecenin sonundaki köy nüfusunu tek satırda gösterir. Bir ailedeki kişiler ayrı sayılır. Aynı ziyaret aynı gece ikinci kez sayılmaz. İlk ulak mevcut açılış bayrağından bir kez eklenir. Geliş sayısı ilk altı gece için isteğe bağlı JSON alanında korunur. Alanı olmayan eski kayıtta geliş değeri çizgiyle gösterilir.

Bilanço, gerçek gece geçişi, oyun köprüsü ve HUD kayıt ikizi geçti. JSON dönüşü, altıncı gece tek satır ve diğer gecelerde yokluğu doğrulandı. İlk import üç MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-35 tamamlandı (Kalfa)

Kapı usulü, Esc ile açılan mevcut duraklat menüsünde. Bağlantı ana menü sınıfı yerine duraklat menüsünü kuran Ana'da. Tek kaydırılabilir sayfada kapı, köy, zar, göstergeler ve heybe için beşer satır var. 25 satır Türkçe ve İngilizce CSV'den okunur. Geri düğmesi veya mevcut geri eylemi duraklat menüsüne döndürür.

CSV anahtar denetimi, duraklat menüsü/kayıt ve gerçek köy açılışı geçti. İlk import altı MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-30 tamamlandı (Kalfa)

Full pull 5ffb8fb9 güncel, Ajan Masası okundu. Yeni hedefli sahne aynı tohumlu iki köy açılışını altı gerçek gece ilerletir. İkinci koşu ikinci gecenin sonunda mevcut JSON kayıt ve yükleme API'lerinden geçerek yeni köy ekranı kurar. İki günlük, sahne ağacındaki görünür katmanların kimliklerini sıralı karşılaştırır. İlk üç katman, takvimli tüccar sonrası harita ve altıncı gece sancak teftişi sonrası oda ayrıca doğrulanır. TST-06'nın genel kayit_ikizi.tscn sahnesi repoda bulunmadığı için onun kayıt ikizi yöntemi bu özel kontrolde mevcut API'lerle uygulandı.

Katman kayıt ikizi ve köy HUD geçti. İlk import beş MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. OGR-31, oynanışa bağlanmış DYL-08 sabah dönüşü bulunmadığından açık. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-29 tamamlandı (Kalfa)

AYR-12 Kademeli arayüz tercihi kapalıyken deneyimli oyuncu düzeni açılır. Tam köy HUD'ı, oda ve harita aynı anda açılır. Mevcut köy hız ipucu ile ilk kapı öğreticisi susar. İpuçları tercihi ayrıca korunur, kademeli düzene dönüldüğünde tekrar geçerli olur. HUD ayar değişimini anında dinler. Oyun sekmesindeki açıklama bu davranışı belirtir.

Köy HUD, gerçek açılış, Bölüm 35 ayarları ve ilk saat hedefleri geçti. İlk gece iki ayar durumu ve gösterilmeyen ipucunun kayda yazılmadığı doğrulandı. Başsız import exit0/script0/MD50. Üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-28 tamamlandı (Kalfa)

Kademeli köyde harita düğmesi kervan olayı, takvimli tüccarın kapı makbuzu veya ilk haberci raporundan sonra açılır. Üçüncü gece tek başına tetik sayılmaz. İlk haber günü mevcut haberci kaydında tutulur ve kart okunup kaldırıldıktan sonra da yüklenir. Eski bekleyen haberler açılış için kanıt sayılır. Eski açılış düzenindeki kayıtlar ve kademeli HUD kapalıyken doğrudan erişim sürer.

Köy HUD, harita ekranı ve haberci ağı hedefleri geçti. Tetiksiz üçüncü gece, takvimli ziyaret, kervan olayı ve okunan haberin kayıt dönüşü doğrulandı. İlk import beş MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-27 tamamlandı (Kalfa)

Kademeli açılışı kullanan ACL-01 köyünde oda düğmesi sancak teftişi veya yozlaşma kararı kaydından sonra ağaca eklenir. Karar için mevcut rüşvet, zimmet, haraç ve haksızlık kayıtları esas alındı. Eski açılış düzenindeki kayıtlar ve kademeli HUD kapalıyken doğrudan erişim sürer.

Köy HUD, gerçek sancak teftişi, muhafız odası ve harita hedefleri geçti. Tetiksiz kayıt yüklemesi ile teftiş ve rüşvetin bağımsız açılması kontrol edildi. İlk import iki MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-26 tamamlandı (Kalfa)

Köy HUD nüfus grubundaki karantina sayacı üçüncü gece katmanına eklendi. Aktif karantina kaydı varsa ilk gece de açılır, erken açılışta son kayıt temizlenince ağaçtan ayrılır. Yalnız aktif karantina sayısı okunur. Köylü kartı ve kapı HUD akışı korunur.

Köy HUD, gerçek açılış ve kayıt ikizi geçti. Hastalık teşhisi hedefi Nil ve izolasyon doğrulaması hatalarıyla kaldı. Aynı hatalar OGR-26 öncesindeki 8a7a42a8 masaüstü kopyasında tekrarlandı. İlk importta dört MD5 hatası vardı. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-25 tamamlandı (Kalfa)

Full pull 12c77358 güncel, Ajan Masası okundu. Köyün sürekli görünen üst HUD şeridinde ilk gece beş temel kaynak ve bir takvim/durum grubu vardır. Kaynak ve durum katmanları ilk_saat.json eşikleriyle ilk üç gecede açılır. Bekleyen kartlar hazırlanır ve eşik dolana kadar sahne ağacının dışında kalır. Acil uyarı ve onarımlar kendi durum verileriyle erken açılabilir. Bağlama bağlı menüler mevcut akışını korur.

Köy HUD, gerçek açılış, HUD işlemleri, kriz ve ilk saat hedefleri geçti. İlk import bir MD5 hatası verdi. İkinci import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity çalıştırılmadı. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-22 tamamlandı (Kalfa)

Full pull 5cb8b631 güncel, Ajan Masası okundu. İlk köy açılışında mevcut IpucuSeridi, GIR-26 eylemlerinden üç hız ve duraklatma atamasını okur. ROADMAP eski 1–5/P notu yerine geçerli harita esas alındı. 4/5 kapı kısayollarıdır. P nüfusu açar. Görülen ipucu ilk köy kaydında yazılır ve yüklemede tekrarlanmaz. Kapalı ipucu tercihi AYR-12 üzerinden uygulanır. Ek ayar henüz birleşmemişse mevcut AYR varsayılanı kullanılır.

İlk gerçek açılış RED, sonra açılış/yükleme, girdi yeniden atama, ilk saat ve ayarlar dört hedef PASS. CSV PASS. Mevcut YAZ-10 taramasında 13 öğretici satırı ve ihlal0. İlk import dört MD5 hatası verdi. İkinci exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity yok. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-09 tamamlandı (Kalfa)

Full pull 141137de güncel, Ajan Masası okundu. Mevcut dokuz ilk saat ipucu ve üç açılış yönlendirmesi ayrı ogretici.* CSV anahtarlarına taşındı. Metinler kısa, somut ve muhafızın kendi notu tonunda. İlk saat ve gerçek kapı öğreticisi aynı çeviri okumasını kullanır. Metin parametreleri, ilk görülme kuralları ve zar formülü korunur.

12 Türkçe satır Roadmap-2/soz_agaci/yapaylik.js mevcut YAZ-10 denetle API'sine muhafızın bağımsız satırları olarak verildi. Satır ihlali0. İki dilde 90 karakter sınırı ve biçim alanlarının eşleşmesi kontrol edildi. CSV, ilk saat birimi ve gerçek köprü akışı PASS. İlk başsız import iki MD5 hatası verdi. İkinci exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity yok. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-05 tamamlandı (Kalfa)

Full pull f187064e güncel, Ajan Masası okundu. Yeni oyunun 0–2 numaralı gecelerinde mevcut rapor gövdesi üç satırdır: gelenler, kalanlar, önceki ve sonraki ambar erzağı. Üçüncü geceden sonra mevcut ayrıntı yolu kullanılır. Ziyaret açılışları için sınırlı ad listesi yalnız bu dönemde optional oturum kaydına girer. Ulak mevcut ACL-04 işaretinden, kalanlar gerçek köy giriş gününden, erzak mevcut gece bilançosundan okunur. Gece bitince ziyaret listesi temizlenir. Cenaze kararları mevcut ayrı eylem akışındadır. Kayıt sürümü ve bilanço hesabı aynı.

Gerçek köprü ilk iki gece raporunda üç satırı, ulak ve aile adlarını, kabul edilen iki kişiyi, gerçek ambar miktarlarını ve kapıda kayıt dönüşünü doğruladı. Bilanço birimi gece0–3 sınırını, JSON dönüşünü ve önceki adların temizlenmesini doğruladı. Denge kriz gerçek raporu ve CSV doğrulaması geçti. İkinci başsız import exit0/script0/MD50, üç kaynak ve bellek ayırıcı kapanış hatası sürüyor. İlk import iki MD5 hatası yazdı. Asset gerekmedi. Tam sanity yok. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — OGR-02 tamamlandı (Kalfa)

Full pull 0a9aff04 güncel, Ajan Masası okundu. Mevcut ACL-04 ilk aile ziyaretinde tek kısıt sohbet/karar heybe ve sağlık incelemesi düğmelerini kapatır. Doğrudan heybe çağrıları da beyan/panel açmaz. Kabul ve ret mevcut ACL-04 yolundan, sorular mevcut azami_soru sınırından geçer. Öğreticideki heybe yönlendirmesi kaldırıldı. İlk ailede Söz/CHR zarı yoktur. Diğer ziyaretlerin mevcut akışı sürer.

İlk RED heybe eylemi, sonraki RED sağlık inceleme eylemi. Gerçek köprü testi son koşuda ilk gece kontrolleri, selam/konu, kabul, ertesi gün, kapıda kayıt ve köye dönüşle PASS. Mevcut ACL-04 birimi PASS. İlk import iki MD5 hatası, ikinci exit0/script0/MD50. Üç kaynak ve bellek ayırıcı kapanış hatası sürer. Asset gerekmedi. Tam sanity yok. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

OGR-04 ilk kabulden önce köy ekranını kapatmayı ister. Bu, kapanmış ACL-01 gerçek yeni oyun akışında köyde başlama kabulüyle çelişiyor. OGR-04 açık. OGR-05 bağımsız kısa rapor incelemesi sırada.

## 6 Kasım 2026 — DEN-72 tamamlandı (Kalfa)

Denge tablosunda üç sayısal zorluk çarpanı ve menü, panel, sekme, yazı boyutu alanı0 doğrulandı. Denge doğrulayıcısı PASS. Mevcut menü kapsamı AYR-23, AYR-34 ve Bölüm43. DEN-66/69 adaptörü oturum tercihi ve başlangıç erzağına bağlanır. Bu madde yalnız veri/sorumluluk kabulüdür. Oyun kodu ve asset değişikliği yok. DEN-71 başsız hedefler ve import kanıtı güncel. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — DEN-71 tamamlandı (Kalfa)

Full pull 7c8911fa güncel, Ajan Masası okundu. DEN-70 kabulü tamamlanmamış DEN-47 ve DEN-59 koşularını kapsar. Bu nedenle üç aralık tek başına kapanış sayılmadı. DEN-71 hedefi gerçek SYS-20 seçicisinde beş sonun durumlarını Kolay, Olağan ve Sıkı için kurup 15 gerçek JSON yüklemesi üzerinden aynı kimlikleri doğrular. Veri tam beş son içerir. Oyun kodu ve son kuralları aynı.

Yeni zorluk testi ve mevcut SYS-20 testi PASS. İlk import dört MD5 hatası verdi. İkinci exit0/script0, üç mevcut kaynak ve bellek ayırıcı kapanış hatası sürüyor. Asset gerekmedi. Tam sanity yok. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — DEN-69 tamamlandı (Kalfa)

Gerçek yeni oyun, mevcut haftalık erzak tabanına Sıkı için aşağı yuvarlanmış pay/çarpan ekler. Alt sınır gerçek bir gecelik erzak ihtiyacıdır. Mevcut 2×7 taban ve 16 pay ile Sıkı açılış26, Olağan30. Kayıt yüklemede26 korunur. Seçilen işlem yalnız payı böler ve tam erzak birimine aşağı yuvarlar. Yeni sayısal tablo veya çarpan eklenmedi.

Gerçek açılış RED iki hata, sonra açılış/devam, denge tablosu ve sınır denetimi üç hedef PASS. Python veri doğrulaması PASS. İkinci başsız import exit0/script0/MD50, üç mevcut kaynak/allocator kapanış hatası sürüyor. İlk import bir MD5 hatası yazdı. Asset gerekmedi. Tam sanity yok. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

DEN-68 ön kontrolü mevcut acilis_denge_kontrol exit1. Beş sıra 20 geceye erişiyor fakat taş ocağı0/5. Yaz/kış odun dibi24/0 ve beklenen fark1. Plan/kurallar değiştirilmedi ve bu sonuç DEN-68 kabulü sayılmadı. DEN-67 Söz/zar çalışmasına bağlı. DEN-70 bağımsız veri/ölçüm incelemesi sırada.

## 6 Kasım 2026 — DEN-66 tamamlandı (Kalfa)

Full pull 5c91d4e0 güncel ve Ajan Masası okundu. Yeni oyun mevcut ayar seçimini kuruluşta bir kez köyün mevcut zorluk değerine bağlar. Oturum tek kök zorluk alanını yazar ve yükler. Sıkı kayıt, global tercih Kolay olsa da aynı tüketimle Sıkı açılır ve yeniden Sıkı kaydedilir. Eksik veya bilinmeyen eski değer Olağan açılır. OGR-50 mevcut seçim erişimi durur. Kayıt sürümü aynı.

Gerçek açılış/devam testinde önce üç RED, sonra gerçek UI, kayıt göçü, denge tablosu, ayarlar ve çözümleme UI olmak üzere beş hedef PASS. İlk import üç MD5 hatası verdi. İkinci exit0, script/parse0 ve üç kapanış hatası. Kapanışta bildirilen kaynak sayısı 362'den 365'e çıktı. Asset gerekmedi. Tam sanity yok. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — DEN-65 tamamlandı (Kalfa)

Zorluk tablosu üç adı zaten taşıyordu. Dördüncü ustalik anahtarı geçerli sayısal sınırla birlikte iki doğrulayıcıdan da geçiyordu. RED ardından mevcut Python araç ve Godot açılış doğrulaması tam kolay/olagan/siki anahtar kümesini istiyor. 22 Python testi, tablo doğrulaması ve iki hedefli Godot testi geçti. Çarpan değerleri aynı. DEN-63 metnindeki aralık kesişimi çelişkisi açık kalır.

İlk başsız import MD5 ve kapanış hataları verdi. İkinci exit0, script/parse hatası0 ve üç mevcut kaynak/PagedAllocator kapanış hatası. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — Parley içe aktarım uyumu doğrulandı (Kalfa)

Ahmet onayıyla 2139e6e2 yalnız iki meclis dosyasının title başlığını ekledi. Diğer JSON alanları birebir aynı. Commitli soğuk import ve iki gerçek AST yükleme exit0. Parley hatası0. Masaüstü FF ve eski iki geçersiz yan kayıt TEMP yedeği sonrası iki AST yüklendi. Üç soğuk kapanış hatası sürüyor. YAP-05 seçili21 koşuda20 PASS, atama/duraklatma kapanış kaynak hatası nedeniyle FAIL. ROADMAP[/] Kalfa. Ayrıntılar docs/denetim/YAP_05_SON_KABUL_2026-11-06.md ve JSON. Asset gerekmedi. ds yolları yok. kota görünmüyor.

## 6 Kasım 2026 — DEN-62 tamamlandı (Kalfa)

Sağlıklı çalışan ve teşhis kaydı olmayan JSON başlangıcından 28 gerçek gece oynandı. 14. gecede kayıt yüklenip devam edildi. Nüfus1, terminal boş, bulaşıcı enfeksiyon ve salgın gecesi0. Son pozitif kontrolde mevcut humma kabulü enfeksiyonu oluşturdu. MEV kış hastalığı ayrı ölçümdür. İlk denemelerde testin bina dönüş alanı ve sabit hücre kurulumu düzeltildi. Son denge_kriz hedefi exit0, GEÇTİ ve script hatası0. DEN-60/61 aynı hedefte geçti. Üretim kodu değişmedi. Asset gerekmedi. kota görünmüyor.

## 6 Kasım 2026 — DEN-61 tamamlandı (Kalfa)

Mevcut denge_kriz.tscn içine KRI-06 gerçek Oturum.gece_sonu ölçümü eklendi. İlk gece erzak0/sayaç1, tetikleme0 ve kıtlık isyan satırı0; ikinci gece sayaç2/tetikleme1 ve tam bir kıtlık satırı. İlk gecenin gerçek JSON kaydı yüklenip ikinci gece oynanınca hem kriz makbuzu hem olaylar aynıdır. Eşik/gece/üretim kodu değişmedi. Aynı hedefte DEN-60 gerçek raporu da geçmeye devam eder.

Hedef exit0 ve SCRIPT ERROR0/PASS. Yalnız test/belge değişti; önceki DEN-60 import exit0/script0, mevcut kaynak/allocator kapanış hataları açık. Yeni import yapılmış denmedi. Tam sanity yok. Asset gerekmedi; ilgisiz dosyalar korundu. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — DEN-60 tamamlandı (Kalfa)

Yeni denge_kriz.tscn mevcut KRI-10 fixture/gerçek gece düğmesi ve mevcut rapor kartını kullanır. Aynı gece başında tam iki kriz (isyan ve belirtili salgın) vardır; fixture yalnız süreleri kapanış sınırına koyar. Mevcut gerçek gece ikisini kapatır. Tek rapor başlığı, iki kriz adını taşıyan tek kenetlenme satırı görünür; gün yalnız1 artar. DEN tekrar okuması kaydı/ödülü/geceyi değiştirmez. Yeni birleştirici, kriz veya formül yazılmadı.

Yeni gerçek UI ve mevcut KRI-10 birimi exit0/PASS. Yeni hedef standart test listesine bir kez eklendi; tam sanity çalıştırılmadı. Import exit0/script/parse0, mevcut kaynak/PagedAllocator kapanış hataları sürer. Performans günlüğünün headless fps uyarısı ölçüm çıktısıdır, performans kabulü yapılmış sayılmadı. Asset gerekmedi. YAP-05 Parley engeli ve DEN-54 plan2/7 açık. İlgisiz dosyalar korundu; ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-60 tamamlandı (Kalfa)

Eksik kilit çevirisi gerçek YapiKarti üzerinde printf biçimlendirme hatası üretiyordu (RED). Mevcut YapiKilidi.metin tek güvenli biçim okuyucusuyla bilgi ve fiziksel ön-kademe kilidinde eksik/bozuk şablonu biçimlendirmeden nötr CSV anahtarına düşürür. Kart ayakta kalır; kaynak/bilgi/ön-kademe kilidi, kayıt ve oyun mekaniği aynı kalır. Yeni pencere/ikon/font/asset yok.

Dört hedef PASS: yeni gerçek kart birimi (iki eksik kilit ve bozuk şablon), yapı kilidi birimi, mevcut gerçek yapı UI ve çözümleme gerçek UI. CSV kaynak doğrulaması PASS. Headless import exit0; SCRIPT ERROR/parse/Failed to load script0. Mevcut kaynak/PagedAllocator kapanış hataları sürer; sıfır hata veya tam sanity denmedi. YAP-05 Parley soğuk import engeli ayrı ve açık. İlgisiz import/translation/project.godot korundu. Asset gerekmedi. ds yolları yok; önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-38 tamamlandı (Kalfa)

Mevcut KAY-04 göçü yeterli; üretim kodu ve kayıt sürümü değiştirilmedi. Gerçek JSON v2 kaydından muhafiz_esyalari ve çözümleme alt kaydı çıkarıldığında mevcut göç boş eşya listesiyle oturumu açar, kaynak kayıt değişmez ve defter uydurmaz. Güncel deftersiz JSON içindeki diğer alet yığını aynen korunur. Defter ayrı zorunlu alan veya ikinci eşya sınıfı değildir. tests/unit/sistemler/kayit_gocu_test.gd exit0; YAP-20/YAP-38/ISG-62 geçer. Dolu/yinelenen defter yüklemesi önceki YAP-04/cold hedeflerinde geçti; gereksiz migration eklenmedi.

Asset gerekmedi. Yalnız kabul testi/belge değişti; oyun kodu değişmedi. Önceki YAP-46 import script0/exit0, mevcut import kapanış hataları açık. YAP-05 Parley soğuk import engeli ve DEN-54 plan2/7 açık. Tam sanity yok; ilgisiz dosyalar korundu. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-46 tamamlandı (Kalfa)

Mevcut DengeOlcumu.olustur raporunda tek cozumleme satırı mevcut kayıt durumunun derin kopyasını okur. Etkin iş/ilerleme, kuyruk ve tamamlananlar mevcut sözleşmedir; yeni sayaç/formül/gece/tahsilat yok. Önce iki RED, sonra gerçek çözümleme gecesi, DEN-05 ve iş/kuyruk/kayıt olmak üzere3 hedef PASS. Dönen raporun içini değiştirmek ve tekrar okumak oturum kaydı/para/gün/RNG değiştirmez. Oyun arayüzüne denge satırı eklenmedi.

Headless import exit0; script/parse/Failed to load script0. Mevcut kaynak/PagedAllocator kapanış hataları sürer. YAP-05 soğuk Parley import engeli ayrı raporda açık, çözülmüş denmedi. Asset gerekmedi. Tam sanity yok. İlgisiz import/translation/project.godot korundu. ds yolları yok; önceki istisna geçerli. Sonraki bağımsız hazır sıra YAP-38 optional eski defter kaydı kabulü; YAP-37 Söz, YAP-06 YAZ-01 onayı bekler. kota görünmüyor.

## 6 Kasım 2026 — YAP-40 tamamlandı; YAP-05 import engeli kayıtlı (Kalfa)

YAP-40 mevcut yetişkin işgücü kapısını kullanır; yeni yaş/formül yok. Çocuk ve yaşlı bağlı işçiyle gerçek JSON yüklenip gerçek gece oynandı: ilerleme1'de kaldı, tamamlanma/üretim etkisi0. Yeniden bağlama salt okunur ret; yetişkin aynı ilerlemeden2'ye devam eder. Üç hedef geçti: çözümleme gerçek gece, çözümleme iş/kuyruk ve mevcut UZM-08 yaş rolleri. Eski yaş testi YAP-01/02 sonrası değirmeni K1/bilgi olmadan kuruyordu; mevcut işçiye testte ambar/değirmen bilgisi ve gerçek K1 ambar inşası eklendi, kurulum hatası artık zaman aşımı yerine exit1 verir. Oyun kilidi gevşetilmedi. Asset gerekmedi.

YAP-05 c1569e66 commitli/önbelleksiz kabulü20 benzersiz hedefte21 koşu PASS; masaüstü gerçek UI PASS.9231 blob HEAD ile eşleşti; import sonrası project.godot hariç1973 kritik dosya aynı. Eklenti project.godot içine editor uzantı ayarı ekliyor ve sıralıyor, commit dışı. Import exit0/script0 ancak mevcut iki Parley title/AST hatası ve kaynak/allocator kapanış hataları nedeniyle sıfır hata kabulü sağlanmadı. YAP-05[/] kalır. Kanıt docs/denetim/YAP_05_SON_KABUL_2026-11-06.md ve JSON. Söz bekletildi, başkasının verisi/eklentisi değişmedi. Sonraki bağımsız hazır madde YAP-46 ölçümü. Tam sanity yok; ilgisiz dosyalar korundu. ds yolları yok; önceki istisna geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-05 mevcut kart arayüzü doğrulandı (Kalfa)

Oda kurulabilir=true; mevcut ambar yapımı bilgisi optional bilgi eşlemesiyle oda erişimini açar. Diğer yapı bilgileri ve geçmiş puanları değişmedi. Mevcut yapı kartına ince panel adaptörü eklendi: salt okunur ön kontrol, başlatma, ilerleme/durma sebebi, FIFO sıra, etkin ve sıradaki işi yeni oda/işçiye bağlama. Mevcut duraklatma kapısı her yazma çağrısında korunur. Yeni sahne/ikon/font yok; yalnız düz renk BoxMesh ve ad etiketi, YAP05-ODA envanteri güncel.

Gerçek UI testi Medrese geçmişinden mevcut kartla oda kurma/işçi atama, tek bedel, duraklatılmış geri çağrıyı reddetme, ikinci defteri sıralama, gerçek gece, yıkım, yeniden inşa, iki işi yeni odaya bedelsiz bağlama ve bilgi açılışını doğruladı. Eksik metin güvenli geri dönüşü ve açıkça yüklenen İngilizce kaynak kontrolü geçti. Önceki kurulabilir=false notu yalnız gerçek kurulumu engelliyordu; kartı gizlemiyordu, önceki menü ifadesi düzeltilmiştir. UI ilk İngilizce kontrolü proje yalnız TR yüklediği için başarısızdı; test kendi EN kaynağını yükler, proje ayarı değiştirilmedi.

Headless import exit0 ve script/parse hatası0; kaynak/allocator kapanış hataları sürüyor, hatasız import denmedi. YAP-05[/] kalır: commitli önbelleksiz son kabul sonraki adımdır. Tam sanity çalıştırılmadı. İlgisiz import/translation/project.godot korunur ve commit dışındadır. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-05 iş/gece/kayıt dilimi doğrulandı (Kalfa)

Çözümleme işi köyün mevcut kayıt sözlüğünde surum1 optional alt kayıt taşır: tek aktif iş, FIFO kuyruk, tamamlanan kimlikler, tek başlatma/son gece makbuzu. Canlı nesne kaydedilmez. Eski/bozuk/gelecek alt kayıt iş veya ödül üretmez. Oda/defter/yetişkin sağlıklı atama/bedel doğrulanmadan mutasyon yok. İlk iş tek kamu bedeli alır, ikinci aynı gün başlamaz ve ücret alınmadan sırada bekler. İşçi/oda yeniden bağlanınca ilerleme ve tahsilat korunur.

Oturum mevcut gece başında sıradaki işi başlatır; mevsim ve çalışma uygunluğunun salt okunur fotoğrafı alınır. Gece sonunda yine yaşayan/atanmış/defteri mevcut iş ilerler. Gece sonu iyileşmesi geçmişe çalışma yazmaz; ikinci çağrı aynı geceyi saymaz. Ölüm, yıkım, görevden alma ve defter yokluğu durdurur, ilerleme silinmez. Süre dolunca mevcut eşya çözüldü olur; mevcut kişi bilgi sözleşmesi kullanılır, sonuç kimliği bir kez saklanır ve tek köy bildirimidir. Hızarhane mevcut üretim hesabına tek ince çarpan okuması eklendi; başka hedef, bina seviyesi veya üretim motoru değişmedi.

Önce eksik iş API RED; iş/kuyruk/JSON testi geçti. İlk ölüm fixture sağlık0'ı gerçek ölüm sandı, mevcut evde iyileşme kişiyi hayatta tuttu; mevcut gerçek açlık/ölüm ile ayrı ölüm kabulü ve iyileşmenin geriye iş yazmama testi eklendi. Sağlık motoru değiştirilmedi.9 hedef geçti: çözümleme veri/iş/gece, köy yönetimi, kayıt göçü, defter ganimetleri, yapı bilgisi, mevsim, DEN ölçümü. Gerçek görevden alma/dönüş, ölüm/yıkım, mevsim kaydına0.25, yarım iş JSON'dan aynı bitiş/ücret, tek bildirim ve gerçek üretim çarpanı doğrulandı. CSV PASS. İlk recovery import exit0/script0, dokuz MD5/kapanış hatası; ikinci exit0/script0, üç PagedAllocator kapanış hatası sürer. Hatasız import veya tam sanity denmedi.

YAP-05[/] Kalfa kalır; oda kurulabilir=false. Sonraki dilim gerçek oyuncu inşa/bilgi/çalışan erişimi ve mevcut yapı kartında başlat/durum/kuyruktur; tamamlanınca oda açılır ve tam kabul yapılır. Bütün asıl gereksinimler tasks/yap05-todo.md içinde, kalanlar işaretlenmedi. Yeni asset gerekmedi; önceki YAP05-ODA envanteri durur. İlgisiz import/translation/project.godot commit dışında. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-05 veri dilimi doğrulandı; iş sürüyor (Kalfa)

YAP-05 açık oda şartına özgü cozumleme_odasi katalog satırı/K1 tablosu/tek iş yuvası eklendi. Diğer yapı türleri/seviyeler değişmedi. Oda kurulabilir=false: gerçek iş/UI/kayıt bağlantısı tamamlanana kadar inşa menüsünde açılmaz. Defter verisi süre3, tek kamu bedeli2 ve mevcut hızarhane üretimi için tek1.1 sonuç çarpanını tanımlar; bu değerler henüz oyun hesabına uygulanmıyor. Mevsim kaynağı mevcut insa_carpani alanıdır, ayrı kış sabiti eklenmedi. Yeni cozumleme.gd yalnız veri doğrulayıcı ve hazır oda sorgusudur; başlat/gece/ödül varmış gibi çağıran stub yok.

Önce eksik preload RED; sonra çözümleme veri testi, YAP kademe testi, defter/gerçek ganimet testi ve kademe CLI olmak üzere4 hedef geçti. Sıfır/negatif/bool/kesirli/sonsuz süre, bilinmeyen/çift hedef ve geçersiz çarpan reddedilir. CSV doğrulaması PASS. İlk recovery import exit0/script hatası0, yedi MD5/kapanış hatası; ikinci exit0/script hatası0, üç PagedAllocator kapanış hatası sürer. Hatasız import veya tam sanity denmedi. YAP05-ODA envanterde3D ölçü ve planlanan kutu/etiketle kayıtlı; asset üretimi/indirmesi yok.

YAP-05[/] Kalfa kalır. Bütün orijinal kabul koşulları tasks/yap05-plan.md ve yap05-todo.md içinde; veri kanıtı tam iş kabulü sayılmadı. Sonraki dilim tek etkin iş/kuyruk, yetişkin çalışan ataması, optional kayıt ve gerçek gecelik ilerlemedir; sonrasında tek sonuç adaptörü/oyuncu UI/kabul. DEN-54 plan2/7 regresyonu açık. ds yolları yeniden kontrol edildi, ikisi de yok; önceki Ahmet istisnası geçerli. İlgisiz import/translation/project.godot korunup commit dışında. kota görünmüyor.

## 6 Kasım 2026 — YAP-04 tamamlandı (Kalfa)

Usta defteri mevcut Oturum.muhafiz_esyalari sözlük listesine yazılır; yeni eşya sınıfı veya envanter kökü yok. data/usta_defterleri.json ilk marangoz defterini ve dört kaynak ağırlığını tutar. Gerçek HAR-05/HAR-14 başarısı, mevcut kervan koruma görevinin yaşayan kişiyle dönüşü, gerçek gece baskın raporu ve mevcut tüccar harç/rüşvet kararı bağlandı; ret kaynak değildir. Yeni takvim veya savaş yok. Mevcut görevin RNG değiştirmeme sözleşmesi korunur: seçim oyun tohumu + kaynak + mevcut olay makbuzu hashinin toplam ağırlığa bölümüyle belirlenir; RNG nesnesi/draw yok. Bu rutin uygulama kararıdır; aynı makbuz yeniden zar atmaz. Satır yoksa defter yok, yok ağırlığı tüccarın her ziyarette bırakmamasını sağlar.

Aynı kimlik tek kayıt/yığın1 kalır; gerçek JSON yükleyici de bilinen defter tekrarlarını tekleştirir ve diğer eşyaları korur. Çözümleme/bilgi/kademe yazılmaz; defter eldeyken veya çıkarıldıktan sonra hızarhane kilitli. Mevcut kişisel envanter gerçek UI kontrolünde tek adet ve adıyla görünür; okuma kayıt değiştirmez. Yeni UI hedefi standart listeye bir kez eklendi; tam sanity çalıştırılmadı. İkon YAP04-DEFTER tanımı/boyut/saydamlık/tekli İngilizce prompt docs/EKSIK_ASSET_ENVANTERI.md içinde; mevcut ColorRect/kutu ve ad etiketi kullanılır. Yeni png/ses/model üretilmedi/indirilmedi.

Sekiz hedef geçti: yeni model ve gerçek dört akış, eski yol güvenliği, pusu ticaret akışı, tüccar kapısı, kervan koruması, çift kasa, yapı bilgisi, yeni gerçek envanter UI. Kervan testinin eski kurulumuna gerçek K1 ve bilgiyle K2 kurulum eklendi. Yeni gerçek dönüş testinin ilk erzak yığını ambar tavanını aşıp açlık/firar üretti; kapasitesi uygun barınaklı fixture ile düzeltildi, oyun kuralı gevşetilmedi. İlk recovery import exit0/script hatası0, altı MD5/kapanış hatası; ikinci exit0/script hatası0, üç PagedAllocator kapanış hatası sürer. Hatasız import denmedi. YAP-05 çözümlemesi bu maddede yapılmadı. DEN-54 plan2/7 regresyonu çözülmüş sayılmaz.

İlgisiz import/translation/project.godot korunup commit dışında. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-02 tamamlandı (Kalfa)

Yeni yapi_bilgisi.gd kabul edilen kişinin optional bilgisini ve mevcut MeslekUyumu.UYGUN/usta sorgusunu okur; ikinci meslek/yetenek tablosu yok. Kabulden önce köyde bilgi yok, ret bilgi açmaz. ACL-06 geçmişi mevcut data/yapi_bilgisi.json kaynağından yalnız mevcut muhafıza bağlanır; seçim kuruluş öncesi/sonrası ve gerçek JSON yükleme sıraları geçer. Tekrar eden bilgi tektir. Üst kademe fiziksel ön şartları YAP-01 olarak durur.

UZM-11 tam usta olan, aynı yerdeki yaşayan öğretmenin UZM-04 eğitim bağını taşıyan kişi bilgiyi edinir. Yarı usta tek başına yeterli değildir. Bilgi kendi kişi kaydında kalır; öğretmenin ölümü/ayrılışı yeni kişi veya para doğurmaz. Gerçek on üretim gecesi ve JSON kaydı bunu doğrular. İlk eksik dosya RED; sonraki tek hata, ölüm sonrası fiziksel temizleme olmadan nüfus düşmesi bekleyen fixture idi ve düzeltildi. UZM-11 eski test kurulumu mevcut kişiye gereken yapının bilgisini açıkça veriyor; oyun kilidi gevşetilmedi.

Dokuz hedef geçti: yeni YAP-02 modeli/gerçek kapı ret-kabul/gerçek inşaat/on gece, geçmiş birimi, açılış, kayıt göçü, UZM-04, YAP kurulum, UZM-11, gerçek geçmiş UI akışı ve gerçek yapı UI. Son recovery import exit0/script hatası0; ilk import sekiz MD5/kapanış hatalı, ikinci üç PagedAllocator kapanış hatalı. Hatasız import denmedi. Ek DEN-54 persona tekrar exit1/plan2/7;28 gece ve iflas0 tek başına kabul değil. Bu regresyon giderilmiş sayılmadı. YAP-03 yeni ustaların gelişine bağlıdır ve KAP-16 hâlâ[/] testx; o sahipliğe dokunulmayacak.

Asset gerekmedi. Tam sanity yok. Eski ilişkisiz import/translation/project.godot korunup commit dışında. Yeni kaynakla ilişkili mevcut UID kimliği korunur. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-01 son kabul tamamlandı (Kalfa)

Ahmet mevcut katalog kaynaklarını koruma kararından sonra a0f4aca9 yalnız commitli git arşivinden yeni TEMP kopyaya çıkarıldı; başlangıçta .godot yoktu. Soğuk headless recovery import exit0, SCRIPT ERROR/Failed to load script0; üç PagedAllocator kapanış hatası sürer, tamamen hatasız import denmedi.14 hedefin tamamı bu kopyada exit0/script-error0 geçti: dört YAP model testi, köy yönetimi, bina seviyesi, geçici işler, DEN ölçümü, gerçek açılış, kapı kararları, divan, mevsim, veri CLI ve gerçek yapı UI kabulü. Kritik1960 kaynak/config dosyasının CRC ve boyutu commit arşiviyle aynı.22 yapı fiyatı önceki fotoğrafla birebir aynı. Sonuç yalnız YAP-01 kabulüdür, genel ROADMAP veya DEN-54 regresyonu tamamlandı demek değildir.

Konak K3 mevcut Ağalık anlamını korur; yeni bina kimliği yok. Bilgi kaydı/kilit/kurulum/hayalet, yetersiz bedel, önceki kademe, ADM ayrımı, işçi/hasta/kış/kesirli kayıt ve kartın uzun metin/hız korunumu geçer. YAP-02 geçmiş/usta/çırak bilgi edinimi sıradaki iştir. DEN-54 plan2/7 güncel regresyonu bu bilgi edinimi sonrası yeniden sınanacak. Asset gerekmedi. Tam sanity yok. İlgisiz import/translation/project.godot korunup commit dışında. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-01 bedel kararı geldi (Kalfa)

Ahmet mevcut katalog kaynaklarını korumayı seçti.22 yapının fiyatı koy.tres içine taşınmıyor; eski katalog .gd tanımları dahil kaynaklar korunuyor, yeni fiyat tablosu/sabiti eklenmiyor. ROADMAP ve kabul planındaki bedel şartı bu açık karara uyarlandı. Bu yalnız kaynak tercihi engelini kaldırır; YAP-01 henüz kapatılmadı. Son kabul ardından YAP-02 bilgi edinimi uygulanacak; DEN-54 plan2/7 regresyonu tamamlandı diye raporlanmaz. Asset gerekmedi. kota görünmüyor.

## 6 Kasım 2026 — DEN-59 ön kontrolünde DEN-54 regresyonu (Kalfa)

Full pull51b108ea güncel. DEN-59 için mevcut olağan oyuncu koşusu yeniden çalıştırıldı:28 gerçek gece tamam, terminal yok, iflas0; ancak yapı planı2/7 (kulübe/tarla/odunluk) ve test exit1. YAP-01 bilgi kilidi sonrası hızarhane ve devamındaki plan açılmıyor; önceki DEN-54 yeşil kanıtı güncel kaynaklar için yeterli değildir. Başarısız koşu DEN-59 kabulü sayılmadı, DEN-59 sahiplenilmedi veya kapatılmadı. Kilit gevşetilmedi ve persona fixture bilgisi uydurulmadı. YAP-01 bedel kaynağı kararı ve sonraki YAP-02 bilgi edinimi öncelikli açık bağlamdır. Bu not yeni üretim kodu içermez. Asset gerekmedi. Tam sanity yok. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — DEN-58 tamamlandı (Kalfa)

Mevcut BUG-18 testi DEN-58 gözlemiyle genişletildi: ayardaki tüm alışma günlerinde DEN raporu alındıktan sonra her risk profili10000 taban ağırlıkta da0; süre dolunca2 taban değeri aynen2. Ölçüm kayıt/RNG/takvim değiştirmez. Mevcut13. gün gerçek kuyruk/sabotaj/baskın0, HAR-02 ilerleme, resmi ulak/heyet,15. gün dönüş, debug ve eski kayıt kontrolleri birlikte geçti. Üretim kodu/denge/tehdit süresi değişmedi, ikinci kapı yok. Hedefli headless test exit0 SCRIPT ERROR/ERROR0; son aynı üretim kaynaklarının recovery importu exit0/script hatası0, üç PagedAllocator kapanış hatası sürer. Tam sanity yok. Asset gerekmedi. YAP-01 bedel tercihi açık. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — DEN-35 tamamlandı (Kalfa)

ISG-03 terk sorgusunun gece sonu kişi kimlikleri fotoğrafı mevcut gece/DEN raporuna eklendi. Yeni oyun sayacı veya eşik değişikliği yok. Salt okunur bosta_terk_raporu son20 ardışık geceyi toplar; aynı süren istek bir başlangıçtır, kapanıp yeniden açılırsa yeniden sayılır. Pencere öncesi fotoğraf varsa devam eden isteği ayırt eder; yoksa ilk gecedeki istek pencereye dahil sayılır. Mükerrer aynı fotoğraf sayılmaz; çelişen/bozuk/eksik/kesik kayıt kabul edilmez. Başlangıç bandı0–3 denge.json bosta_terk_aralik içindedir; bu kontrollü kabul bandıdır, genel denge sağlığı iddiası veya otomatik ayar değildir.

Üç gerçek yetişkinli boş köy tohum3535 ile20 gerçek geceyi bitirdi; ilk iki gecede erken istek0, toplam yeni istek3 ve bantta. Tekrar ölçüm kayıt/RNG değiştirmedi. Yeniden başlayan istek, bant dışı dört istek, bozuk id/gece ve pencere testleri geçti. Mevcut ISG-03 model/gerçek HUD-sohbet ve30 günlük iş ölçümü de geçti.41 Python denge testi ve gerçek tablo doğrulaması başarılı. İlk Python modül yolu paket olmadığı için yanlış çağrıydı; doğru discover ile41 test geçti. İlk import exit0/script hatası0, sekiz MD5/kapanış hatası; ikinci recovery import exit0/script hatası0, üç PagedAllocator kapanış hatası sürer. Hatasız import veya tam sanity denmedi.

Asset gerekmedi. YAP-01 bedel kaynağı kararı açık. İlgisiz import/translation/project.godot korunup commit dışında. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-61 tamamlandı (Kalfa)

Gerçek KoyEkrani hız düğmeleriyle1/2/3/duraklat seçildi; her seçimin gerçek Engine.time_scale ve SceneTree.paused sonucu önce doğrulandı. Mevcut yapı bilgi kartı açılıp kapandığında her iki değer aynen korunur. Yeni kart veya hız motoru/üretim kodu eklenmedi. Mevcut gerçek UI kabulü kilit, hayalet, bedel ve uzun bilgi kaydırmasıyla birlikte headless exit0, SCRIPT ERROR/ERROR0 geçti. Son aynı üretim kaynaklarının recovery importunda script hatası0, üç PagedAllocator kapanış hatası sürer; tam sanity yok. Asset gerekmedi. YAP-01 bedel tercihi bekleniyor; YAP-62 SAH bağımlılığı genel bölüm olduğundan hazır varsayılmadı. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-28 tamamlandı (Kalfa)

Gerçek KAP-17 aile kapı kabulünden gelen usta ve çocuğun aynı kalıcı hanesi doğrulandı. Mevcut YasRolleri ağır iş atamasını çocukken reddeder; çalışma listesine adı girse bile eğitim sıfırdır. Yaşı uygun yetişkin fixture girdisi gerçek Oturum JSON kaydet/yükle üzerinden korunur; çocuk normal atamayla aynı ustanın yanında mevcut beş ortak çalışma ile stat6 yarı usta olur. Yaş büyümesi elle fixture girdisidir, DNY-01 takvimi uygulanmış veya tamamlanmış sayılmaz. Yeni aile/çırak sistemi veya üretim kodu yok.

Genişletilmiş yaş kabulü, gerçek aile kafilesi ve mevcut UZM-04 eğitim/kayıt testi olmak üzere üç hedefli headless kontrol exit0, SCRIPT ERROR/ERROR0 geçti. Aynı üretim kaynaklarının son recovery importu exit0/script hatası0; üç PagedAllocator kapanış hatası ayrı sürer. Tam sanity yok. Asset gerekmedi. YAP-01 bedel kaynağı kararı hâlâ bekleniyor. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-29 tamamlandı (Kalfa)

NBT-02 nöbet yasağı mevcut CirakEgitimi.usta sorgusunu okur: düşük statlı adlı kaynak ustası da nöbete yazılamaz. Yeni usta listesi/meslek veya asker kuralı eklenmedi; eski yüksek stat/bayrak yasağı ortak sorguda korunur. Gerçek chr_013 stat5 karşı örneği önce iki RED verdi, sonra nöbet kabulü60 kontrol/0 hata ve çırak eğitimi geçti. Ret nöbet kaydını ve kişinin işini değiştirmez.

Ek nöbet yorgunluğu regresyonu YAP-01 bilgi kilidinden dolayı eski hızarhane fixture kurulumunda null üzerinde kaldı; ilgili headless süreç sonlandırıldı. Fixture gerçek hızarhane bilgisiyle kuruldu, null için çıkış koruması eklendi; tekrar test exit0, SCRIPT ERROR/ERROR0. Oyun kilidi gevşetilmedi. İlk recovery import exit0/script hatası0, yedi MD5/kapanış hatası; ikinci exit0/script hatası0, üç PagedAllocator kapanış hatası sürer. Tam sanity yok; hatasız import denmedi. Asset gerekmedi. YAP-28 usta ailesi kabulü doğrulanmadı ve açık; YAP-01 bedel kaynağı kararı bekleniyor. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — YAP-20 tamamlandı (Kalfa)

KAY-04 bağımlılığı tamamlanmış bağımsız YAP-20 kabulü, mevcut kayit_gocu_test.gd içinde gerçek Oturum JSON kaydet/yükle üzerinden doğrulandı. Bilgili kişinin eski kaydından yapi_bilgisi alanı çıkarılınca yükleme açılır, bilgi boş ve K2 kilitli kalır; tekrar kayıtta boş optional alan yazılmaz. Alan bulunan karşı örnekte bilgi JSON yüklemede aynen korunur. ISG-62 eski iş alanları kabulü de geçti. Üretim kodunda ek göç veya uydurma bilgi yazılmadı; mevcut Koylu sözleşmesi yeterli. Hedefli headless test exit0, SCRIPT ERROR/ERROR0; aynı üretim kaynaklarının önceki recovery importu script hatasız exit0, üç PagedAllocator kapanış hatası sürer. Tam sanity yok. Asset gerekmedi. YAP-01 bedel tercihi hâlâ bekleniyor; bu madde onu kapatmaz. ds yolları yok, önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — Full pull ve Konak K3 düzeltmesi (Kalfa)

Full fetch/pull --rebase tamamlandı; başlangıç festive 2b6dbe07 ile aynıydı. Ajan Masası son mesajları okundu. Mevcut Konak/Ağalık hedefi kademe verisinde K3 olarak sınıflandırıldı; katalog kimliği eklenmedi, eski Ağalık 0/1 anlamı korunuyor. Bozuk Konak verisi reddedilir. Veri, gerçek açılış/sur/kapı sınırı ve CLI doğrulayıcısı olmak üzere üç hedef geçti; SCRIPT ERROR/ERROR yok. Mevcut olay metni uyarıları ayrı sürüyor. İlk import exit0, script hatası0, beş MD5/kapanış hatası; ikinci recovery import exit0, script hatası0, üç PagedAllocator kapanış hatası. Hatasız import denmedi.

Önceki 2b6dbe07 yalnız commitli, önbelleksiz arşivde14 hedefle doğrulanmıştı; bu kanıt yeni Konak deltasına mal edilmez. YAP-01 hâlâ[/]: ROADMAP koy.tres bedel kaynağı derken mevcut22 yapı katalog kaynaklarından fiyatlanıyor. Mevcut kaynakları koruma / tüm fiyatları koy.tres'e taşıma tercihi Ahmet'e soruldu, cevap gelmeden bedel mimarisi değiştirilmedi.22 mevcut fiyatın karşılaştırma fotoğrafı yerel TEMP içinde alındı; fiyat değişmedi. YAP-02 alınmadı. Asset gerekmedi. Tam sanity yok. İlgisiz import/translation/project.godot ve geçici dosyalar korunup commit dışında. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.
## 6 Kasım 2026 — YAP-01 uygulama dilimi; temiz kabul bekleniyor (Kalfa)

Gerçek yerlesim/bina_kur bilgi kilidi, mevcut kartta gri K0–K3 metni, canlı kilit kaybında hayalet gizleme, kişi üzerindeki optional bilgi ve kesirli inşaat kaydı tamamlandı. K3 için tam önceki hazır kademe aranır; daha yüksek yapı, yıkılan K2 yerine geçmez. İnşaat yalnız mevcut sağlıklı boş yetişkin işgücü veya o gece gerçekleşmiş geçici yardım varsa ilerler; mevsim çarpanı MevsimYoneticisi kaydından okunur. Kış artığı JSON ile korunur. ADM-08 ve sur taksit tutarı/akışı ayrı kalır.

14 hedefli Godot kontrolü (dört yeni model, mevcut köy yönetimi/bina seviyesi/geçici iş/DEN/açılış/kapı/divan/mevsim, yeni veri CLI ve gerçek UI), CSV ve40 Python testi geçti. Kaynakta kilit/işçi varsayan iki eski fixture ilgili gerçek bilgi/işçiyle kuruldu; oyun kuralı gevşetilmedi. Sınır testi gerçek olayın1 akçe etkisini de doğrular, işlem uygulanmadan yanlış olumlu sonuç vermez. Modelde K2 yıkılıp K3 kaldığında yeniden K3 kurulumunun kapanması denetlenir.

Son çalışma kopyası recovery import exit0, SCRIPT ERROR/Failed to load script0; editör kapanışında298 kaynak/PagedAllocator hatası raporlandı (önceki veri diliminde296 idi). Bu kapanış sorununa temiz import veya tamamen aynı sayı denmedi; hedefli çalışma koşularında SCRIPT ERROR/ERROR yok. Üretim uygulaması yerel commit sonrası yalnız commitli arşivden önbelleksiz kontrol edilecek. Bu kanıt gelmeden YAP-01[/] kalır. Bilginin ustadan/geçmişten/çıraktan edinimi sonraki YAP-02 maddesidir, bu işte tamamlandı sayılmaz.

Asset gerekmedi. Tam sanity yapılmadı. ds yolları bu makinede yok; önceki Ahmet istisnası geçerli. Üretilmiş import/translation/project.godot korunup commit dışında. kota görünmüyor.

## 6 Kasım 2026 — YAP-01 veri dilimi doğrulandı; madde sürüyor (Kalfa)

K0–K3 tablosu22 mevcut kurulabilir bina kimliğiyle data/koy/yapi_kademeleri.json içine eklendi. YapiKilidi kademe/gereken bilgi/sur sorgusu ve veri doğrulayıcısı salt okunurdur; tablo dışı kurulabilir tür K0 ve uyarı listesi üretir. Sur1–3 mevcut seviyelerdir, yeni bina kimliği yoktur. KoyBinasi ADM-08 seviyesi/katalog bedelleri sorguda değişmez. Kış inşaat çarpanı0.5 rutin başlangıç seçimi olarak veridedir; henüz oyun hesabına bağlanmadı. JSON sayılarının Godot float okunması nedeniyle sur dizisi değer bazında doğrulanır, bool/kesirli/bozuk girdiler reddedilir.

Önce eksik preload RED, sonra veri modeli hedefli testi geçti. İlk import MD5 hatalı, ikinci recovery import exit0 ve SCRIPT ERROR/Failed to load script0; mevcut296 kaynak/PagedAllocator kapanış sızıntıları sürer. Temiz import denmedi. Yeni modül henüz kurulum/UI/gece hesabına bağlanmadı; bu yayın tamamlanmış veri bileşenidir, YAP-01 kabulü değildir. ROADMAP[/] Kalfa olarak kalır. Kalan bütün kabul şartları tasks/plan.md ve tasks/todo.md içinde tek tek korunuyor; doğrulanmayanlar[x] yapılmadı. Sonraki dilim gerçek bilgi kilidi + yerlesim/bina_kur ve mevcut kart/hayalet bağlantısıdır.

Asset gerekmedi. Tam sanity yapılmadı; üretilmiş import/translation/project.godot korunup commit dışında tutuldu. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — ISG-78 tamamlandı (Kalfa)

Mevcut TEZ-02 kabulüne normal KoyluKartiVerisi bina ataması/boşa alma ve GeciciIsler ataması eklendi. Bina ataması yeni yüz/sipariş oluşturmaz. Yüz yalnız TezgahtaGun.yuz_bagla ile bağlanır; bu yüzün gerçek TEZ durum fotoğrafı ve boş sipariş cümlesi sonraki ISG atamalarında aynen korunur. Üretim kodu değiştirilmedi; ikinci yüz/cümle kaynağı eklenmedi.

İlk fixture bez_evi için normal atama istedi; mevcut katalogda iş yuvası0 olduğu için test kurulumu başarısızdı. Yer tutucu slot uydurulmadı; gerçek atama odunluk üzerinden yapıldı, TEZ bez yüzü ayrı korundu. Son TEZ paketi60 kontrol/0 hata ve headless parse exit0, SCRIPT ERROR/ERROR0. Aynı oyun kaynaklarının son ISG-77 importu script hatasız exit0;296 kaynak editör kapanış sızıntısı ayrı sürer ve giderildi sayılmadı. Tam sanity yapılmadı. Asset gerekmedi. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — ISG-77 tamamlandı (Kalfa)

Gerçek Ana → AyarlarEkrani → Oyun sekmesi üzerinde dokuz ayar satırının ileri düğmeleri çalıştırıldı. Her ayarın değeri gerçekten değişti; köy kaydı (atamalar, nüfus, kasa ve RNG dahil) sabit kaldı. Başlangıçtaki dal_toplama geçici işi ve boşta kişi kapanışta korundu. Ayarlar ağacında hedef/gecici_is atama düğmesi bulunmadı. Üretim kodu değiştirilmedi; yeni kabul sahnesi standart hedef listesine bir kez eklendi.

Hedefli headless gerçek sahne exit0 ve SCRIPT ERROR/ERROR0. Oyuncunun ayar dosyasına dokunulmadı; yalnız açıkça adlandırılan user://kalfa_isg77_test.cfg yazıldı ve test sonunda o dosya kaldırıldı. İlk recovery import MD5 hatalıydı; ikinci exit0, script yükleme/parse hatası0, mevcut296 kaynak/PagedAllocator kapanış sızıntıları sürüyor. Hatasız import denmedi. Tam sanity yapılmadı. Asset gerekmedi. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — ISG-73 tamamlandı (Kalfa)

UZM-04 eğitiminde ve TEZ çırak okuyucusunda mevcut YasRolleri.atanabilir izni kullanılır. Yeni sayısal yaş/yaş grubu veya ikinci eğitim motoru eklenmedi. Eski/tutarsız ağır iş ataması ve çalışma listesi artık çocuk eğitimini ilerletmez; TEZ çırak titremesi de yazmaz. Mevcut hafif iş (örnekte bez_evi) izinleri ve5 ortak gecelik yarı ustalık korunur. DNY-01’in henüz açık28. gün büyüme mekanizması bu kabulün parçası değildir, tamamlandı denmedi.

Önce2 RED, sonra yeni yaş kaynağı testi, UZM-04 eğitim/kayıt testi, yaş rolleri ve53 kontrollü TEZ testi geçti. Normal ağır iş atama reddi, eski kaydın aynı izni koruması ve hafif işte pozitif eğitim/TEZ yolu doğrulandı. İki kaynakta yalnız mevcut izin kontrolü eklendi. İlk recovery import MD5 hatalıydı; ikinci exit0 ve SCRIPT ERROR/Failed to load script0, mevcut296 kaynak/PagedAllocator kapanış sızıntıları sürüyor. Hatasız import denmedi. Tam sanity yapılmadı. Asset gerekmedi. ds yolları yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 6 Kasım 2026 — ISG-67 tamamlandı (Kalfa)

Gece raporuna mevcut boşta kurallarından salt okunur yetişkin işgücü/boşta/gün fotoğrafı eklendi. Mevcut BostaKalma uygunluğu aynı sağlık/yaş kaynağına ayrıldı; HUD ve moral davranışı korunur. İşgücü çalışan/nöbetçi sağlıklı yetişkinleri içerir; çocuk, eş, oyuncu, hasta, karantina, zindan ve köy dışı kişiler hariçtir. DEN fotoğrafı kopyalar; DengeOlcumu.is_raporu son30 ardışık geceyi tek raporda toplar. Oran toplam boşta kişi-gün / toplam işgücü kişi-gündür. Aynı fotoğraf mükerrer sayılmaz, çelişen/bozuk/eksik gece hazır sayılmaz; işgücü olmayan pencere denge kabulü vermez.

Başlangıç gözlem bandı Kalfa rutin kararıyla denge.json is_olcumu altında0–%25 olarak kondu; bu oyun dengesinin sağlıklı olduğu iddiası değildir.30 gerçek gece,6767 tohumlu kontrollü fixture’da kış hastalığı işgücünü azalttı;15/54≈%27,78 bant dışı raporlandı. Hastalık kapatılmadı, oyun formülü değişmedi. Sentetik sınır kontrolleri0/%25 dahil ve son30 pencereyi doğrular. Tekrarlanan gözlem kayıt/RNG/oyun durumunu değiştirmedi.

Önce RED, sonra yeni30-gece kabulü, boşta/HUD/Parley, DEN ölçümü, köy yönetimi, iş memnuniyeti ve yerel denge sınır kontrolü olmak üzere6 hedefli Godot testi geçti.40 Python denge testi ve gerçek tablo doğrulaması geçti; bozuk/ters/sonsuz/bool/ek otomatik ayar alanı reddedilir. İlk recovery import MD5 hatalıydı. İkinci import exit0, SCRIPT ERROR/Failed to load script0; mevcut296 kaynak/PagedAllocator kapanış sızıntıları sürüyor. Hatasız import denmedi. Tam sanity yapılmadı; üretilmiş import/translation ve project.godot commit dışı. Asset gerekmedi. ds yolları bu makinede yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 5 Kasım 2026 — ISG-37 tamamlandı (Kalfa)

Eski yarım üretim başlığı, aynı maddenin açıkça yönlendirdiği tamamlanmış TEZ-07 ayrıntılı kabulüyle çelişiyordu. Rutin tutarlılık kararıyla TEZ-07 tek kaynak korundu: ustasız/çıraklı sabah gün ilerlemez, titreme1 artar, rütbe/teslim/ücret0’dır. ROADMAP başlığı ve kabulü buna uyarlandı. Yeni yarım üretim veya çırak motoru yazılmadı; oyun kodu değiştirilmedi.

Mevcut TEZ testi53 kontrol/0 hata geçti. Ek kabul aynı sabah ikinci çağrının köy kaydı ve gerçek TezgahtaGun.isler durumunu değiştirmediğini, teslim/parça/ücret açılmadığını denetler. Headless parse exit0, SCRIPT ERROR/ERROR0. Önceki ISG-35 importuyla aynı oyun kaynakları korunuyor; o kontroldeki296 kaynak editör kapanış sızıntısı ayrı olarak sürer, bu temiz hedef koşusuyla giderildi sayılmadı. TEZ-07’nin diğer bütün uç durumlarının yeni denetimi iddia edilmez. Tam sanity yapılmadı. Asset gerekmedi. ds yolları yok; önceki istisna geçerli. kota görünmüyor.

## 5 Kasım 2026 — ISG-35 tamamlandı (Kalfa)

Mevcut köylü kartı fare olmadan bina ataması, görevden çıkarma ve geçici iş atamasını destekliyor. Yeni gerçek sahne kabulü odak + ui_accept basma/bırakma ve TabBar ui_right girdilerini kullanır; fare olayı veya pressed.emit göndermez. Her kabul tam bir düğme sinyali üretir. İkinci UI/atama motoru eklenmedi. Test fixture’ı ISG-32 sahnesinin TestAna sınıfından yeniden kullanılır; standart hedef listesine bir kez eklendi.

İlk koşu davranışı geçti fakat testin null varsayılanlı get_meta çağrısı hata bastı; has_meta kontrolüyle düzeltildi. Son kabul exit0 ve SCRIPT ERROR/ERROR0. Headless recovery import ilk koşu uzun yeniden içe alma/MD5 hatalarıyla exit0; ikinci import exit0, script yükleme/parse hatası0, mevcut296 kaynak/PagedAllocator kapanış sızıntıları sürüyor. Hatasız import denmedi. Tam sanity yapılmadı. Asset gerekmedi. ds yolları yok; önceki istisna geçerli. kota görünmüyor.

## 5 Kasım 2026 — ISG-32 tamamlandı (Kalfa)

Duraklat menüsünün devre dışı bıraktığı ekran ile sıfır hızdaki sahne ağacı ortak koy_atama_kapisi tarafından doğrulanır. Kart, geçici iş/çıkarma, sürükleme başlatma/bırakma, bina bilgi atama/çıkarma ve konuşlanma düğmeleri mevcut model çağrısından önce döner. Ana duraklat altyapısı ve başsız model API’si korunur.

İlk denemede SceneTree unit runner autoload Ses’i derleyemedi; kabul gerçek sahne runner’ına taşındı. Doğru runner menüde bina/geçici iş için2 RED üretti. Sonrasında gerçek düğme sinyalleri ve sürükleme bırakması menüde delta0, sıfır hızda atamalar delta0, devamdan sonra bina ve geçici iş başarılı. Yeni kabul, mevcut sürükle-bırak ve duraklat menü/kayıt sahneleri geçti; SCRIPT ERROR/ERROR yok. Yeni sahne standart hedef listesine eklendi, tam sanity çalıştırılmadı.

İlk recovery import MD5 hatalı uzun yeniden içe alma yaptı; zaman sınırında süreç çalışıyordu, sonradan kapandı (çıkış kodu alınmadı). İkinci import exit0 ve script yükleme/parse hatası0;296 kaynak/PagedAllocator kapanış sızıntıları sürüyor. Hatasız import denmedi. Üretilmiş dosyalar commit dışında. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 5 Kasım 2026 — ISG-25 tamamlandı (Kalfa)

Boşta modelinin mevcut moralden gerçekten kestiği toplam, IsMemnuniyeti dönüşü üzerinden gece raporuna bosta_moral_bedeli olarak aktarılır. DEN aynı raporun tek satırını okur; doğrudan köy ve Oturum rapor zarfı desteklenir. Yeni hesap veya ikinci gece çağrısı yoktur; formül değişmedi. Moral1 iken ölçüm1, aynı gece ikinci çağrıda0 sınırı doğrulandı.

Önce9 RED, sonra boşta/HUD/Parley kabulü, DEN ölçümü, iş memnuniyeti ve köy yönetimi olmak üzere4 hedefli Godot testi geçti. Tekrarlanan DEN okuması kayıt ve RNG’yi değiştirmedi. Recovery import ilk koşu MD5 hatalı; ikinci exit0, SCRIPT ERROR/Failed to load script0, mevcut296 kaynak/PagedAllocator kapanış sızıntıları sürüyor. Hatasız import denmedi. Tam sanity yapılmadı. Asset gerekmedi. ds yolları yok, önceki istisna geçerli. kota görünmüyor.

## 5 Kasım 2026 — ISG-03 tamamlandı (Kalfa)

Boşta yetişkinin mevcut moralinden gecede bir kez veri tablosundaki 2 puan düşer. Optional kişi kaydı son bedel gecesini ve en çok üç günlük seriyi taşır; eski/bozuk kayıt güvenle boş başlar. Geçici iş, bina ve nöbet ataması seriyi anında sıfırlar, aynı gece damgasını korur. Çocuk, eş, hasta, karantina, oyuncu, zindan ve dış görev/nöbet hariçtir. Açlık sayacı ayrıdır. Mevsim çarpanı mevcut mevsim kaydından gelir; dört varsayılan çarpan 1’dir.

Mevcut HUD nüfus sütununa CSV anahtarlı sayı, mevcut Parley köy muhabbetinin ilk repliğine meslekli kişide üç tam gün sonunda tek terk isteği eklendi. Kişi silinmez. Gerçek sohbet deneyi eski adaptörün gida/salgin_var_mi/hazine erişimlerini ortaya çıkardı; mevcut kaynaklar/SaglikYoneticisi/akce API’sine ince uyarlama yapıldı. Parley sonuç ve bağlam nesneleri serbest bırakıldı; yeni kabul koşusunda SCRIPT ERROR, ERROR ve kapanış sızıntısı yok.

Yeni kabul testi ile geçici işler, kapı nöbeti, iş memnuniyeti, mevsim ve köy yönetimi hedefli testleri geçti. Eski boşta moral beklentisi yeni ISG-03 bedeline uyarlandı; diğer uyum/sabotaj beklentileri korundu. CSV kaynak doğrulaması geçti. Headless normal import exit0, script yükleme/parse hatası yok; 356 kaynak kapanış sızıntısı var. Recovery import exit0, script hatası yok; 296 kaynak/PagedAllocator sızıntısı var. Temiz import denmedi; tam sanity yapılmadı. Yerel üretilmiş translation/.import ve project.godot değişiklikleri commit dışında korundu. Asset gerekmedi. ds çalışma/ayna yolları yok, önceki Ahmet istisnası geçerli. kota görünmüyor.

## 5 Kasım 2026 — DEN-57 tamamlandı (Kalfa)

28 gecelik başlangıç denge hedefi kriz_aralik altında alt=0, ust=12 olarak kaydedildi. Bu rutin hedef seçimi Kalfa tarafından yapıldı; 20 tohumluk oyun ölçümü DEN-59 kabulüdür ve henüz yapılmadı. Sayısal sınır dosyası 0–140 fiziksel sayım tavanını tanımlar. Veri sözleşmesi yalnız alt/ust kabul eder; eksik, ters, kesirli, bool, sonsuz ve ek tetik kuralı içeren alanlar hata verir. KRI uygulamalarına kod eklenmedi.

Önce RED, ardından 39 hedefli Python testi, gerçek tablo doğrulaması ve Godot denge sınır testi geçti. İlk recovery import MD5 hatalıydı. İkinci import exit0 ve SCRIPT ERROR/Failed to load script 0; ortak sürümün 295 kaynak kapanış sızıntısı sürüyor. Hatasız import iddiası verilmedi. Asset gerekmedi. ds yolları önceki izinli istisna kapsamında yok. kota görünmüyor.

## 5 Kasım 2026 — DEN-54 tamamlandı (Kalfa)

Olağan zorlukta, 5454 tohumlu köy odaklı persona 28 gerçek geceyi oyun sonuna düşmeden tamamladı. Mevcut açılış oyuncusunun kapı ve yapı işlemleri yeniden kullanıldı; yatak/huzur koşulu, esnaf tercihi, meslek uyumlu atama, kervan ticareti ve aş dağıtımı normal API üzerinden işler. Yedi kuruluş adımı tamamlanır. Erken terminal, eksik plan ve tanımsız/ihlal edilen aralık test hatasıdır.

Ölçülen EKO-10 iflas olayı 0; iflas_aralik alt/üst 0/0 denge dosyasında, sayısal sınırlar ayrı sınır dosyasındadır. Bu persona ve tohum için ölçümdür. Son koşularda erzak 0, moral 7–8 çıktı; genel ekonomi sağlığı kabulü verilmedi. Yeni kontrol normal test listesine bir kez bağlandı; tam sanity çalıştırılmadı.

Doğrudan ve önbelleksiz kabul kopyasında persona/açılış kontrolleri, köy yönetimi ve pozitif iflas birim testi, 38 Python testi ve gerçek denge doğrulaması geçti. Kabul kopyası 9.151 Git dosyası üzerinden doğrulandı; Windows satır sonu dönüşümleri içerik eşitliğiyle denetlendi. İlk arşiv işlemi kapanışta takıldı; kendi arşiv süreci sonlandırıldı, kopya içerikleri Git nesne kimlikleriyle tek tek doğrulanıp görev dosyaları eklendi. Kopya C:/Users/Ahmet/AppData/Local/Temp/kalfa-den54-kabul-ykx49yqw.

Önbelleksiz recovery import exit0 ve SCRIPT ERROR/Failed to load script 0; ortak sürümdeki 295 kaynak/ObjectDB kapanış sızıntıları sürdü, temiz import diye raporlanmadı. Yeni asset gerekmedi. ds çalışma/ayna yolları bu makinede yok; önceki Ahmet istisnası geçerli. kota görünmüyor.

## 4 Kasım 2026 — DEN-44, Ahmet kararı uygulandı (Kalfa)

Ahmet teftiş riskinin 20 rüşvette açılmasını seçti. Tek kaynak data/muhafiz_terazisi.json içindeki rüşvet ağırlığı 5’ten 1’e indirildi; teftiş puan eşiği 20 kaldı. Bu tercih mevcut kayıt makbuzlarından türetilen diğer rüşvet/yozlaşma sonuçlarının katkısını da azaltır. Zimmet, haksızlık ve haraç ağırlıkları değişmedi. Denge tablosunda teftis_rusvet_sayisi=20; doğrulayıcı ilk risk sayısının terazi ve ODA-07 kaynağıyla uyuşmasını denetler.

19 gerçek rüşvette RNG çekilmedi, 20’de mevcut teftiş risk dalı açıldı. Mevcut ilk teftiş gecesi, tekrar aralığı ve bulunma olasılığı geçerlidir; yirminci rüşvet anında kesin teftiş yapılmaz. Terazi, adalet yeteneği, yoz yetenek, epilog, DEN rüşvet, gerçek teftiş UI ve oda yetenek UI hedefli kontrolleri geçti. 36 Python testi ve gerçek tablo doğrulaması geçti. Import ve recovery parse 0 koduyla, SCRIPT ERROR/Failed to load script olmadan bitti; yeni çekilen ortak sürümde editor kapanışında 381 ObjectDB/295 kaynak sızıntısı raporu sürüyor, hatasız import diye raporlanmıyor. Asset gerekmedi. kota görünmüyor.

## 4 Kasım 2026 — DEN-43 ve DEN-46 tamamlandı (Kalfa)

Tek gerçek rüşvet, mevcut ODA-12 sayacını 1 ve skoru tablo ağırlığı kadar artırdı. Terazi/dengeyi 20 kez okumak kaydı değiştirmedi. Hazır işyerindeki esnafa rağmen yetenek kapalıyken 20 haraç çağrısı 0 döndürdü; kasa, moral ve gece makbuzu korunuyor. Hedefli headless test geçti. İlk import MD5 hataları verdi, ikinci import hatasız tamamlandı. Asset gerekmedi. kota görünmüyor.

DEN-41/42, açık KOP-10’a bağlıdır; DEN-45/47/48 de bu zinciri bekler. DEN-44 karar bekliyor: başlık 20 rüşvet diyor, mevcut ODA-07 eşiği 20 puan ve rüşvet başına 5 puan olduğundan 4 rüşvet yeterlidir. Denge veya kabul metni tercihi Ahmet’e soruldu. DEN-36 kararı da bekliyor. ds aynası bu makinede yok.

## 4 Kasım 2026 — DEN ölçümleri (Kalfa)

DEN-30–34 ve DEN-39–40 tamamlandı, ayrı commitlerle festive dalına gönderildi. Aynı tohumda 20 gece aç üretim 5, tok üretim 27 taş. Üç açlık ölümü mevcut cenaze durumunda ve raporunda 3 olarak doğrulandı. Bar/denge gözlemleri kayıt fotoğrafını değiştirmedi. Atölyesiz kumaşçı 10 gecede 10 mevcut uyarı taşıdı. Çıraklık 4/5. gece sınırı ve salgınsız afyon 0 doğrulandı. 34 hedefli Python testi, hedefli Godot kontrolleri ve ikinci headless import geçti; ilk import MD5 hatalıydı.

DEN-29 açıklaması: 0 ölüm tüm nüfusun hayatta kalması değildir; normal isyan/firar açıktır. DEN-35, açık ISG-03’ü bekler. DEN-37/38, testx’in ACL-02 sahipliğini bekler. DEN-36 için chr_028’in geçici yün eğirme uygunluğu ile ekonomik değer ölçümü seçimi Ahmet’e soruldu. Asset gerekmedi. ds aynası yok, Ahmet masaüstünde fetch yapıldı. kota görünmüyor.

## 3 Kasım 2026 — ISG-01 tamamlandı (Kalfa)

Karar paneli eksik hazır meslek yapısını gösterir. Erzak payı EKO-09, verim ISG-02 tablosundan okunur. Meslek, panel, aile paneli ve uzmanlık testleri ile headless import geçti. Asset gerekmedi. kota görünmüyor.

## 2 Kasım 2026 — ISG-02 su koşulu düzeltildi (Kalfa)

ISG-01 incelemesinde katalogda olmayan kuyu koşulu bulundu; önceki sentetik test yapısı hatayı gizlemişti. ISG-02 yeniden açılıp gerçek katalog erişilebilirliği RED testiyle doğrulandı. Su işi artık hazır kulübe/çadır koşuluyla gerçek meydan kuyusundan rezerv taşır. SuDengesi aynı günlük akış makbuzunu kullanır; iki işçi son bir birimi aşamaz, yeni kuyu veya ikinci akçe bedeli yoktur. Gerçek yapı kuran canlı kartta su işi açıktır ve düğme alternatifi doğru atar.

Genişletilmiş iş modeli, su/yaz/yangın regresyonu, canlı kart, API sözleşmesi ve temiz son recovery import geçti. İlk kabul/çökme kayıtları audit dosyasında korunur, yanlış kapsam silinmedi. Asset gerekmedi; tam sanity/görünür pencere yok. ISG-01 sahipliği sürüyor; kabul uyarısına dönülecek. ds yolları yok; kota görünmüyor.

## 2 Kasım 2026 — ISG-02 tamamlandı (Kalfa)

Dokuz geçici iş tek dış tabloda; mevcut köylü kartındaki sekme ve mevcut sürükleme kulpu üzerinden atanır. Kişi tek iş taşır, bina/nöbet ataması bunu bırakır. Çocuk/yaralı/nöbetçi atanmaz; bir erzak payına ikinci bedel eklenmez. Taş mevcut yataktan; inşaat yardımı mevcut hesaptan; su/odun/ot mevcut ambardan geçer. Ot afyon üretmez, kışta 0 verir. Yün için yaşayan ağıl ve hazır ev gerekir; yeni iplik stoğu yerine mevcut kumaş kaynağı kullanılır. Bakım mevcut moral etkisidir, tedavi sayacı değildir. Yorgunluk mevcut kayıttadır. Havuz/sıra kayda gömülmez, kişinin ataması ve gece makbuzu korunur. Aynı tohum iki gece ve gerçek meclis gecesi kontrolleri geçti.

Sekiz hedefli kontrol (yeni model/kart, eski kart/atama, köy yönetimi, 55 taş yatağı, 29 nöbet, yorgunluk), API sözleşmesi, CSV kaynak ve filesystem açılış denetimi geçti. Uygulama 54ac3789 yerel commitinden yalnız commitli dosyalarla, .godot olmadan ayrı kabul kopyası kuruldu. İlk import CSV aşamasında Godot erişim ihlaliyle durdu; kabul sayılmadı, log korundu. Aynı kaynakta temiz import tekrarı, model, canlı kart ve gerçek ana menü/18 bağımlılık kontrolleri geçti; son loglarda hata/sızıntı yok. Tam sanity/görünür pencere yok. Ayrıntı docs/denetim/ISG-02-gecici-isler.md.

Özel iş aletleri henüz bağlanmadı; ISG02-ALETLER envanteri gerçek durum ve metre ölçüleriyle güncellendi. Yeni asset/font/ikon/portre üretimi/indirme yok. Söz motoru beklemede. ISG-01 örtük ön koşulu tablo artık hazır, sırada kabul uyarısı var. ds yolları yok; eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — YAZ-89 tamamlandı (Kalfa)

Söz dosyası/hafıza ve yeni optional alanları olmayan eski v2/v3 kayıt gerçek Oturum yolundan açıldı. Köy/gün/RNG korundu; kaynak girdiye veya yeniden kayda yeni Söz dosyası referansı yazılmadı. Mevcut göç yolu güvenilir Callable adımlarını kullanır, kayıttan Söz kaynak yolu okuyup dosya açmaz. Bekleyen ana Söz motoru kurulmadı; bu eski kayıt uyumu regresyonudur. Üretim kodu değişmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: work/yaz89_legacy_son.log ve yaz89_sys14.log geçti. Test yolu tests/unit/sistemler/soz_dosyasi_opsiyonel_test.gd seçildi: kvr/kayit_gocu_test.gd ile aynı dosya adı/runner etiketi çakışması önlendi; mevcut test korunur. Son recovery import yaz89_import_son.log; ilk cache MD5 logu korunur. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — YAZ-77 tamamlandı (Kalfa)

Mevcut YER-04/SYS-09 CSV doğrulayıcısı boş veya yalnız boşluk içeren Türkçe hücreye tam bir hata verir; İngilizce hücrenin boş kalması geçerlidir. Mevcut test paketine bu bağımsız kabul fikstürü eklendi. CSV/oyun metni/çeviri/üretim kodu değişmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: python -B -m unittest discover -s tests/tools -p test_metin_dogrula.py: 21 test geçti. python -B tools/metin_dogrula.py: gerçek metinler.csv PASS. GDScript/sahne değişmedi; KAY-71 temiz headless importu geçerli. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-71 tamamlandı (Kalfa)

Mevcut Ana ekran geçişi kapı/köy ekranını tek node grubunda işaretler; eski ekranın işareti geçişte kaldırılır. Göç yürütücüsü UI sınıfı import etmeden bu grubu okur. Gerçek sürüm dönüşümü aktif oyun ekranında hiçbir ara adımı çağırmadan geliştirme hatasıyla reddedilir. Güncel sürümün adımsız doğrulaması göç değildir ve eski kayıt ikizi API'si korunur. Açık Ana.devam_et isteği önce yükleme aşamasına geçer, sonra göç eder; oyuncu yüklemesi engellenmez. Yeni motor, zamanlayıcı veya kare başı tarama yok.

Kanıt: work/kay71_unit_son.log menüde göç/güncel doğrulama/grup yaşam döngüsü; izole negatif alt süreç gerçek geliştirme hatasını ve sıfır adım çağrısını doğrular, kasıtlı hata yalnız user pid negative.log içinde. kay71_acilis_goc.log gerçek Ana köy/kapı işareti, açık v2 Devam et ve menüye dönüş; kay71_menu.log başarısız göç ekranı; kay71_ikiz.log mevcut kayıt ikizleri. Dört hedefli kontrol ve kay71_import_son.log temiz recovery import geçti. İlk testte SceneTree kurulmadan grup sorgusu yapılmıştı, test deferred çalışmaya taşındı. İlk 300 kare sınırıyla yarım kalan açılış kabul sayılmadı; kendi 90 saniye sınırıyla gerçek test tamamlandı, son loglarda sızıntı yok. İlk cache MD5 logu korunur.

İnceleme: Ana'da yalnız ekran/yükleme sınırına ince adaptör, kayıt/göç API imzaları aynı; grup denetimi yalnız göç çağrısında çalışır. Asset gerekmedi. kota görünmüyor. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan işleri korunur.

## 2 Kasım 2026 — KAY-59 tamamlandı (Kalfa)

Mevcut tests/unit/kayit/soz_ikiz_test.gd tek komutta v2 fikstürünü kendi kurar, eksik eski alanlarla gerçek Oturum yüklemesinden geçirir, güncel sürüm 3/gün 9/tek kişi sonucunu ve kaynak verinin değişmediğini doğrular. Oyuncu dosyası veya ikinci göç aracı yok. Asset gerekmedi. kota görünmüyor.

Windows komutu: `& 'C:/Users/Ahmet/Desktop/Godot.exe' --headless --path . --script res://tests/unit/kayit/soz_ikiz_test.gd`. Kanıt work/kay59_komut.log: «KAY-59 GÖÇ FİKSTÜRÜ: 2 -> 3», ikizler geçti, çıkış 0. Son recovery import kay59_import_son.log temiz; ilk cache MD5 logu korunur. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-60 tamamlandı (Kalfa)

Mevcut +1 adım yürütücüsü onaysız doğrudan sürüm sıçramasını ve ortadaki eksik adımı reddeder; kayıt içindeki sahte surum_atlama_onayi alanı yetki sayılmaz. Reddedilen girdi değişmez. Bu bölümde atlama onayı verilmedi, mevcut ret politikası korundu; gelecek onay yerine otomatik istisna eklenmedi. ROADMAP_2.md birleşik Bölüm 31 tek geçerli karar yeridir; eski bölünmüş dosya oluşturulmadı. Üretim yürütücüsünde değişiklik gerekmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay60_zincir.log genişletilmiş KAY-03 testi geçti; mevcut sanity runner 12 testi geçti, tam paket çalıştırılmadı. Son recovery headless import kay60_import_son.log temiz; ilk cache MD5 logu korunur. Görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-55 tamamlandı (Kalfa)

Gerçek Ana.devam_et yolunda v2 kaydının SYS-14 göçü hatalı kişisel akçe nedeniyle reddedildi. Oyuncu mevcut kısa hata ekranını görür; yeni oturum veya tmp oluşturulmaz. Ana dosya hâlâ v2 ve ana/.bak/.bak.tmp baytları aynıdır. Saf göç dosyaya yazmadığından geri kopyalama veya ikinci atomik yazıcı gerekmez; göç öncesi ana kayıt yerinde kalır. Mevcut KAY-05 hata izolasyonu korunur.

Geçersiz oyuncu verisinin beklenen reddi Oturum.kayittan içinde hata yerine uyarı olarak raporlanır; null dönüşü ve ekran akışı değişmez. Testin bulduğu mevcut ayarlar_ek.gd:124 Variant çıkarım parse hatası yalnız açık Variant tipiyle düzeltildi, Antigravity/Muharrir issue #11 üzerinden bilgilendirildi. Kayıt/ayar API imzaları korunur. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay55_menu.log gerçek hata ekranı/üç dosya baytı/eski sürüm; kay55_ayar.log mevcut ayarlar; kay55_kesik.log KAY-64 menü; kay55_goc.log KAY-05 gerçek süreç hatası izolasyonu. Dört hedefli test ve son recovery import kay55_import_son.log geçti. İlk RED ve cache MD5 logları korunur; beklenen göç reddi uyarısı var. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi; diğer ajan işleri korunur.

## 2 Kasım 2026 — KAY-68 tamamlandı (Kalfa)

HAR-02 varış gününe göre başlangıç/5 gün kala/2 gün kala/varış/varış sonrası, MEV-01 mevsim günüyle ayrı ayrı gerçek JSON/v2–v3 göçünden geçirildi. Tehdit kalan günü ve tam mevsim durumu kendi değerlerinde kaldı; uyarı makbuzu korunur, aynı gece tekrar uyarı yazılmaz. Üretim sayaç/göç kodu değişmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay68_ikiz.log ve kay68_oncu.log mevcut HAR-02 regresyonu geçti. Son recovery headless import kay68_import_son.log; ilk cache MD5 logu korunur. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-67 tamamlandı (Kalfa)

Gerçek kapı rüşvet kararı ve KasaTransferi zimmet işlemiyle kurulan makbuzlar iki adalet düzeyinde gerçek JSON ve v2–v3 göçünden geçirildi. Adalet/yozlaşma/denge/unvan ile rüşvet/zimmet kaynak sayıları aynı kaldı. Tekrar yükleme puanı çoğaltmaz; kaynak oturum değişmez. Üretim terazi/formül/göç kodu değişmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay67_ikiz.log ve kay67_terazi.log mevcut terazi regresyonu geçti. Son recovery headless import kay67_import_son.log; ilk cache MD5 logu korunur. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-66 tamamlandı (Kalfa)

Tek yarım kulübe fikstürü, kimlik 7/konum 3,4/seviye 2/kalan inşaat 2 gün/malzeme maliyetiyle gerçek Oturum JSON ve v2–v3 göçünden geçirildi. Bina sayısı bir kaldı; inşaat bitmedi, seviye değişmedi, tüm bina verisi ve kaynak kayıt korundu. Tekrar yüklemede ilerleme yok. Üretim bina/göç kodu değişmedi. Asset gerekmedi. kota görünmüyor.

İlk testte JSON sonucunun çıkarımsal Variant uyarısı parse hatası sayıldı; açık Dictionary tipiyle düzeltildi. Kanıt work/kay66_ikiz_son.log, kay66_goc.log geçti. Son recovery headless import kay66_import_son.log; ilk cache MD5 logu korunur. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-65 tamamlandı (Kalfa)

Çalışan hekimli Şifahane fikstüründe gerçek KarantinaYoneticisi.al yolu kullanıldı. Bir ve iki gün süresi kalan hastanın kimliği, başlangıç/bitiş/bina kaydı, sağlık 35 ve humma enfeksiyonu güncel JSON yüklemede ve gerçek v2–v3 göçünde korunur. Temas engeli yükleme sonrası da sürer; göç tedavi yapmaz. Üretim sağlık/göç kodu değişmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay65_ikiz.log ve kay65_kriz.log mevcut KRI-02 regresyonu geçti. Son recovery headless import kay65_import_son.log, önceki cache MD5 logu korunur. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-47 tamamlandı (Kalfa)

SYS-20 beş sonunun girdileri ayrı fikstürlerde kuruldu; güncel JSON yükleme ve gerçek v2–v3 göçü her biri için aynı nihai kimliği verdi. Beş tanım ve izinli küme denetlenir; kayıp sonucu zafer kimliğine dönüşmez. Yeni son/koşul/üretim kodu eklenmedi. Asset gerekmedi. kota görünmüyor.

İlk deneme mevcut OGR-33 ilk altı gece son kilidine takıldı: sıfırıncı gün fikstürü son üretmiyordu. KAY-47 ve mevcut SYS-20 test fikstürü kilit sonrası güne taşındı; eski test ayrıca kilit öncesi son üretilmediğini denetler. Kilit veya son davranışı değiştirilmedi. Kanıt work/kay47_ikiz_son.log, kay47_son.log; ikisi geçti. Son recovery import kay47_import_son.log. İlk cache MD5 logu korunur. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan işleri korunur.

## 2 Kasım 2026 — KAY-46 tamamlandı (Kalfa)

MEV-01 gerçek salt okunur durum yüzeyi, ilk gün/sekiz mevsim sınırı/yıl dönüşü ve ileriki yılda test edildi. Her örnek güncel v3 ve gerçek v2–v3 yüklemesinde, sonra tekrar JSON yüklemesinde aynı oyun günü/mevsim/mevsim günü/yıl/sonraki mevsim süresini verir. Göç takvimi ilerletmez; kaynak oturum korunur. Üretim takvim/göç kodu değişmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay46_ikiz.log KAY-23/45/46 ikiz testi geçti. Son headless recovery import kay46_import_son.log; ilk cache MD5 logu korunur. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede; diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-45 tamamlandı (Kalfa)

Gerçek Oturum JSON ikiz testi [17 kişisel,71 köy], [0,83] ve [29,0] kasaları hem v3 hem gerçek v2–v3 göçünden geçirdi. İki tutar ayrı ve toplam para aynı kaldı; tekrar yükleme transfer yapmadı, kaynak veri/oturum korunur. Üretim para/göç kodu değişmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay45_ikiz_son.log KAY-23/45 ikiz testi, kay45_goc.log mevcut SYS-14 testi geçti. İlk import cache MD5 hataları verdi; son recovery kontrol kay45_import_son.log. Tam sanity/görünür pencere yok. ds yolları yok, eşitlenmedi. Söz motoru beklemede, diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-37 tamamlandı (Kalfa)

KAY-03 kayit_gocu_soz_test.gd mevcut tests/unit keşfiyle zaten sanity paketine giriyordu. İkinci çağrı/runner eklenmedi; keşif satırına açıklama ve mevcut runner testine tam bir kez listelenme, doğru dosya, headless ve başarı işareti denetimi eklendi. Asset gerekmedi. kota görünmüyor.

Kanıt: python -B -m unittest discover -s tests/tools -p test_sanity_check.py: 12 test geçti. work/kay37_goc.log: gerçek KAY-03 fixtürü geçti. Tam sanity çalıştırılmadı. GDScript/sahne değişmedi; önceki temiz headless import geçerli. ds yolları yok, eşitlenmedi. Söz motoru beklemede, diğer ajan sahiplikleri korunur.

## 2 Kasım 2026 — KAY-29 tamamlandı (Kalfa)

Mevcut ACL-05 dört yatak/dört yerleşik/iki açıkta/altı kişi fikstürü gerçek Oturum JSON kaydından açıldı. Güncel v3 ve gerçek SYS-14 v2–v3 göçünde toplam/dolu/açıkta/nüfus ve her kişinin ev ataması aynıdır. Tekrar kaydet–yükle atama yapmaz, kaynak sözlük ve kaynak oturum korunur. Yeni barındırma veya göç sistemi gerekmedi; üretim koduna dokunulmadı. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay29_unit.log, kay29_acl.log, kay29_goc.log üç hedefli test geçti. İlk import cache MD5 hataları verdi; temiz son kontrol work/kay29_import_son.log. Tam sanity/görünür pencere yok. ds yolları yok; eşitlenmedi. Söz motoru beklemede, diğer ajan sahiplikleri korundu.

## 2 Kasım 2026 — KAY-23 tamamlandı (Kalfa)

Gerçek Oturum JSON ikizi: 6. gecede doğan tanıklı dedikodu 8. gecede kaydedilip iki kez yüklendi. Yaşı iki gece, tanığı ve 9. gece yayılma tarihi korunur; yükleme yayın/basım yapmaz. Kaynak oturum ve iki ikiz gerçek gece_sonu sonrasında aynı tek yayını üretir. Yeni Söz motoru veya üretim kodu eklenmedi. Asset gerekmedi. kota görünmüyor.

Kanıt: work/kay23_son.log ve kay23_kayit.log hedefli testler. İlk ham Dictionary karşılaştırması JSON int/float ayrımını yakaladı; kay23_tani.log aynı değerleri gösterdi. Son karşılaştırma iki tarafı aynı JSON sınırından geçirir, yaş ayrıca tamsayı olarak doğrulanır. İlk import cache MD5 hataları verdi, son recovery import ayrı kontrol edildi. Tam sanity/görünür Godot yok. ds yolları yok; eşitlenmedi. Diğer ajanların sahiplikleri korunur.

## 2 Kasım 2026 — KAY-64 tamamlandı (Kalfa)

Kesik JSON ana kayıt sayılmaz; mevcut SYS-02 okuyucusu sağlam yedeğe gider, geçerli tmp ana kayıt diye açılmaz. Ana/yedek okuma sırasında baytları korunur. Sağlam yedek yoksa gerçek Ana.devam_et yolunda mevcut BilgiEkrani ile «Kayıt açılamadı» gösterilir; tek düğme «Ana menüye dön», yeni oturum kurulmaz ve yeni oyuna zorlanmaz. Gelecek sürüm aynı ekranda uygun sürümle açma açıklamasını görür. `src/arayuz/kayit_hata_paneli.gd` yeni ince sunum adaptörüdür; Ana'da yalnız iki başarısız yükleme dalı bağlandı. Yeni kayıt/rapor/arayüz sistemi yok.

Kanıt: `work/kay64_unit.log` dört kesik JSON biçimi, bayt koruması, tmp reddi ve sağlam yedek; `kay64_menu.log` gerçek Devam et, görünür hata verisi, dosya koruması, yalnız menü düğmesi; `kay64_gelecek_menu.log` KAY-02 gelecek sürüm regresyonu; `kay64_atomik.log` SYS-02; `kay64_acilis.log` gerçek normal açılış/devam. Beş hedefli kontrol ve recovery headless import (`kay64_import_ui_son.log`) geçti. Hata ekranı için önce RED gözlendi; ilk dosya testi tek başına oyuncuya hata gösterme koşulunu kanıtlamadığından UI bağlantısı eklendi. Test kapanışında çalan WAV sızıntısı ayrıntılı logda teşhis edildi; testler mevcut Ses.cik güvenli kapanışını kullanır, son loglarda sızıntı yok. Beklenen bozuk ana/yedek ve yeni sürüm uyarıları dışında hata yok. İlk MD5 import logları korunur, son import temiz. Tam sanity/görünür pencere yok.

İnceleme: hata halinde dosya silme/yazma ve göç çağrısı yok; kontrol mevcut menüye döner. Asset gerekmedi; var olan bilgi ekranı ve yazı/düğme kullanılır, envanter ihtiyacı yok. Söz motorunu bekletme kararı sürer. Ayrı hazırlık kopyası kullanıldı; başka ajan işleri korunur. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — KAY-12 tamamlandı (Kalfa)

Oturum mevcut `Dedikodu` sınıfından tek nesne taşır; kuyruk ve görülen olay kimlikleri aynı sınıfın kaydet/yükle yolu üzerinden optional kök alanında saklanır. Mutlak `kayit_gecesi`/`yayilim_gecesi`, tanık kimliği ve basım/yayılım bitleri korunur. Yükleme takvimi ilerletmez; gerçek gece çözümünde mevcut `gece_ilerlet(gun)` çağrılır. Yaş için ikinci sayaç yok. Eski kayıtta kuyruk boş açılır. Tanık kimliği olmayan bozuk satır yüklemede elenir; kayıt tanıksız habere dönüşmez. Diğer DIY-13/KOP-05 davranışları korunur.

Kanıt: `work/kay12_unit.log` gerçek Oturum JSON ikizi, 4. gece doğan/6. gece yayılacak kayıt 5. gecede yüklenince aynı yaşta/tanıkta; erken yayın 0, gerçek gece çözümünde bir satır, bozuk tanıksız satır 0, eksik optional kuyruk boş, kaynak oturum korunur. `kay12_eski.log` DIY-13 birim; `kay12_kop05.log` tek yazar fısıltı köprüsü; `kay12_grup.log` grup kaydı; `kay12_goc.log` SYS-14 regresyonu. Beş hedefli kontrol ve son recovery headless import (`kay12_import_son.log`) geçti. İlk importun engine MD5 hatalı logu korunur; temiz tekrar son kontrol olarak kullanıldı. Tam sanity/görünür pencere yok.

İnceleme: mevcut nesne ve mevcut mutlak takvim, additive optional kayıt, yükleme ilerletme yapmaz; yeni dedikodu veya Söz motoru yok. Asset gerekmedi; envanter ihtiyacı yok. Söz motoru bekletme kararı sürer, bağımsız kayıt güvenliği ilerler. Ayrı hazırlık kopyası kullanıldı; ana checkout indexi/başka ajan işleri korunur. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — KAY-11 tamamlandı (Kalfa)

Oturum mevcut `GrupItibari` sınıfından tek nesne taşır. `grup_itibari.kaydet()` altı puanı/yazım makbuzlarını kök kayda yazar; yükleme aynı sınıfın mevcut yükleyicisinden geçer. Eksik grup 0 olur, diğer puanlar korunur; alanı olmayan eski kayıt altı sıfır puanla açılır. Mevcut yükleyicinin −10…+10 kıskaçı korunur. Yükleme kaynak oturumu değiştirmez. İkinci itibar tablosu, yeni grup, karar motoru veya Söz şeması kurulmadı. Uygunsuz kök itibar tipi/kabul edilmeyen grup kaydı oturum yüklemesini reddeder.

Kanıt: `work/kay11_unit.log` gerçek Oturum JSON dönüşünde Türkmen −3/Rum +4, eksik Rum 0/Türkmen −3, altı grup, sınır ve eski kayıt; `kay11_eski.log` mevcut DIY-12 sınıf testleri; `kay11_goc.log` SYS-14 göç regresyonu; `kay11_bildirim.log` tek göç raporu regresyonu. Dört hedefli kontrol ve son recovery headless import (`kay11_import_son.log`) geçti. Önceki cache MD5 hatalı import logu korunur; son import temiz. Tam sanity/görünür Godot yok.

İnceleme: kayıt formülü mevcut sınıfa devredilir, additive optional alan, API imzaları korunur. Asset gerekmedi, yeni envanter ihtiyacı yok. Ahmetin Söz motorunu bekletme kararı sürer; bu bağımsız kayıt bağlantısıdır. Ayrı hazırlık kopyası indexi kullanıldı, ana checkout ve başka ajan işleri korunur. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — KAY-06 tamamlandı; Söz motoru beklemede (Kalfa)

Ahmet açık yanıtı: «Söz motorunu beklet; bağımsız maddeleri sürdür». Bu bir ana hedef durdurma değildir; DIY-01a/ana Söz motoru ve ona bağlı şema hattı alınmaz. Bağımsız hazır maddeler sırayla sürer; aynı onay yeniden sorulmaz.

Başarılı mevcut SYS-14 göçü kaynak/hedef sürümü içeren optional bildirim makbuzu üretir. Normal v3 yüklemesi üretmez. Makbuz Oturum kaydında korunur; ilk çözülen gecenin mevcut olay listesine tek satır eklenir, sonra tüketilir. Engellenen ilk akşam makbuzu tüketmez. Tek CSV anahtarı `kayit.goc.bildirimi`: «Kayıt %d sürümünden %d sürümüne güncellendi.» Yeni diyalog/ses/ekran veya ikinci rapor motoru yok; IflasYoneticisi mevcut olay biçimleyicisi gösterir.

Kanıt: `work/kay06_unit_son.log`: başarılı göç, arada kaydet-yükle, engellenen gece, ilk gece tek çeviri satırı, ikinci yüklemede tekrar yok, normal oturumda satır yok. `kay06_goc.log`: SYS-14 gerçek göç regresyonu; `kay06_zincir.log`: tek-adım yürütücü; `kay06_acilis.log`: gerçek köy açılışı; `kay06_atomik.log`: SYS-02 regresyonu. Beş hedefli kontrol ve son recovery headless import (`kay06_import_son.log`) geçti. Hazırlık kopyasında cache/import metadata yerleşirken önceki importlarda engine MD5 uyarıları görüldü; son ayrı import temizdir, önceki loglar korunur. CSV importundan önce görülen ham CSV fallback uyarısı son testte yoktur. Tam sanity/görünür pencere yok.

İnceleme: tek optional makbuz ve tek çeviri satırı, göç başarısı sonrası eklenir; eski kayıt/oyun sürümü ve mevcut alanlar korunur. Asset gerekmedi; envanter ihtiyacı yok. Çalışma `C:/Users/Ahmet/.codex/worktrees/kalfa-roadmap/Kapı_Muhafizi` ayrı kopyasında; ana checkout indexi ve Antigravity işleri korunur. festive tek remote entegrasyon dalı. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — KAY-05 tamamlandı (Kalfa)

KAY-03 tek-adım yürütücüsü tüm göçü kopyada yapar ve dosya yazmaz; başarısız göç ana/yedek/bak.tmp'yi yerinden çıkarmadığı için korunan yedek baytları aynen kalır. SYS-02 atomik yazıcısı ikinci kez kurulmadı; bu mevcut koruma gerçek süreç hatasıyla doğrulandı. Üretim koduna ikinci kurtarma yolu eklenmedi.

`tests/unit/sistemler/kayit_gocu_hata_test.gd`, pid adlı ayrı user slotuna ana/.bak/.bak.tmp/.tmp fikstürlerini koyar. `tests/fixtures/kay05_goc_hatasi.gd` yalnız bu testin başlattığı --headless alt süreçtir: ilk adım geçici kişi hafızasını değiştirir, ikinci adım bir kasıtlı assert hatası üretir. Alt süreç göçü boş sonuçla reddeder; ebeveyn asıl dört dosyanın baytlarını karşılaştırır ve eski sürümü tekrar açar. Sabit slot/gerçek oyuncu kaydı kullanılmaz. Çocuk süreç 30 kare üst sınırıyla çalışır, görünür pencere açmaz. Tam bir beklenen assert yalnız pid'li `.negative.log` dosyasındadır; ana test logu hatasızdır.

Kanıt: `work/kay05_unit.log` gerçek hata+reddetme işaretleri ve dört dosyada bayt koruması; `kay05_atomik.log` SYS-02 regresyonu; `kay05_zincir.log` KAY-03 adım testleri. Üç hedefli kontrol ve recovery headless import (`kay05_import.log`) geçti. Atomik negatif fikstürde beklenen bozuk ana/yedek uyarısı var. Tam sanity/görünür Godot yok.

Asset gerekmedi; envanter ihtiyacı yok. KAY-04, eksik `data/ayarlar/icerik.tres` ve henüz kurulmamış Söz eylem/sabah kayıt alanları nedeniyle kapanmadı. Başka ajan kaynakları ve sahiplikleri korundu. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — KAY-03 tamamlandı (Kalfa)

Mevcut SYS-14 `kayit_gocu.gd` tek-adım döngüsünü `src/sistemler/kayit_gocu_soz.gd` yürütücüsüne devreder. İkinci göç/depolama sistemi yok; GuvenliKayit'e ikinci göç çağrısı eklenmedi, mevcut Oturum.kayittan→SYS-14 tek yolu korunur. Gerçek sürüm hâlâ 3; v2→v3 fonksiyonu aynıdır. v1 hâlâ reddedilir, gelecekteki v4 oyun sürümü yaratılmadı. Yalnız test fikstürü N→N+1→N+2 zinciri kurar.

Adım listesi güvenilir kod Callable'larıdır; kayıt verisinden script/Resource/callable yolu yüklenmez. Her adım derin kopya alır ve tam bir sürüm artırmak zorundadır. Atlayan/gerileyen/kesirli/boş sonuç, geçersiz çağrı ve eksik ara adım boş sonuçla reddedilir. Başlangıç sözlüğü ve iç içe kişi hafızası korunur; göç kodu dosya yazmaz.

Kanıt: `work/kay03_unit.log` iki basamakta ara fonksiyon bir kez, doğru sıra, atlama/eksik/null/geçersiz çağrı/gelecek/kesir reddi ve derin kopya; `kay03_goc.log` mevcut gerçek v2→v3 + v1 reddi; `kay03_gelecek.log` ana/yedek gelecek sürüm bayt koruması; `kay03_atomik.log` SYS-02 atomik kayıt regresyonu. Dört hedefli kontrol ve recovery headless import (`kay03_import.log`) geçti. Beklenen olumsuz kayıt fikstürü uyarıları dışında hata yok. Tam sanity/görünür Godot yok.

İnceleme: önceki döngü yeni tek yürütücüyü çağırır, sürüm atlaması için test edilebilir dar sınır, kalıcı veride değişiklik yok. Asset gerekmedi; envanter ihtiyacı yok. ROADMAP yalnız Kalfa KAY-03 satırı indexe alınır, diğer ajan işi korunur. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — KAY-02 tamamlandı (Kalfa)

GuvenliKayit (gerçek yolu `src/koy/guvenli_kayit.gd`) gelecek sürüm ana/yedek kaydı okuma sınırında reddeder. Ana yeni sürümse eski yedeğe sessiz dönmez; yeni sürümlü dosya korunur. Gelen veri veya mevcut ana/yedek güncel SYS-14 sürümünden yeniyse yazı başlamaz, tmp yaratılmaz. Aynı mevcut `kayit_gocu.gd.GUNCEL_SURUM` okunur; ikinci sürüm sabiti yok. SYS-02 atomik yazıcı yeniden kurulmadı. Ana.devam_et boş/reddedilmiş sözlükte menüye döner; boş kaydı Oturum'a verip SCRIPT ERROR üretmez.

Kanıt: `work/kay02_unit.log` sürüm+1 ana/yedek, eski yedeğe dönmeme, bayt koruması, tmp yokluğu ve güncel sürüm; `kay02_menu.log` gerçek Ana Devam et yolunda menü ve dosya koruması; `kay02_atomik.log` atomik kayıt regresyonu; `kay02_goc.log` mevcut SYS-14 v2→v3 göç regresyonu; `kay02_acilis.log` gerçek köy açılış/devam. Beş hedefli kontrol ve recovery headless import (`kay02_import.log`) geçti. Gelecek sürüm/yedek fikstürlerinde beklenen push_warning mesajı var, hata/başarısız kontrol yok. Tam sanity/görünür pencere yok.

İnceleme: sürüm sınırı tek kaynaktan, ret dosya baytını değiştirmez, normal yazı/bozuk ana yedeği ve mevcut göç korunur. Asset gerekmedi, yeni envanter ihtiyacı yok. Sahiplik commitinde ortak ROADMAP'teki Antigravity CAT-02 kapanış satırı eşzamanlı olarak 0c992731'e girdi; kodu/günlüğü sahiplenilmedi, Ajan Masası'nda bildirildi. CAT-02 uygulayıcısı kendi kod teslimini 0ce9e5d9 ile tamamladı. Sonraki ROADMAP değişiklikleri yalnız kendi satırıyla ayrılacak. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — DIY-15 tamamlandı (Kalfa)

Muhafız seçenek tonu mevcut CHR paneline ince adaptörle bağlandı. Yeni `src/soz/muhafiz_tonu.gd`, mevcut ODA `MuhafizTerazisi` skorunu ve aynı veri eşiklerini okur: adil/sert/yoz. ACL-06 geçmişine özel seçenek geçmiş yoksa görünmez. Ton alanı olmayan mevcut içerik nötr kalır. Üç varyant metin anahtarı zorunludur; boş/kayıp metin veya farklı mekanik etki reddedilir. Ton varyantında hedef/zar/tansiyon gibi mekanik alanlara izin verilmez; seçenek kökünün etkisi tek kaynak kalır. Eksik ton CHR sözleşmesi ve gerçek panel yüklemesinde reddedilir. Karşı tepki DIY-09 SatirSecici üzerinden, ziyaret başındaki aynı bağlamla seçilir; ikinci ton/tepki motoru yok.

Yeni üretim repliği veya geçmiş mevcut CHR kaynaklarına yazılmadı. Gerçek panelin üç tonu işlemesi test fikstüründe doğrulandı; metin yazımı kendi YAZ hattında ve DIY-01a'nın bekleyen içerik onayındadır. Bu iş onay bekleyen ana konuşma şemasını/motorunu kurmaz. Mevcut içerik ton verisi taşımadığından kendi nötr metinleriyle çalışır.

Kanıt: `work/diy15_unit.log`: adil/yoz anahtar farkı, etki değişmezliği, orta sert, boş yoz tam 1 hata, farklı etki tam 1 hata, geçmiş kapısı/nötr ve bağlamsal tepki. `diy15_panel.log`: gerçek panel üç farklı metin, aynı hedef/tansiyon sonucu; kayıp metinle seçenek yüklenmez. `diy15_sezgi.log`: gerçek CHR/sezgi adaptörü regresyonu. `diy15_chr.log`: mevcut CHR sorgu testi. Dört hedefli kontrol ve recovery headless import (`diy15_import_final.log`) geçti. Kapanıştaki devam eden foley örneği nedeniyle ilk testte kaynak ömrü uyarısı görüldü; test teardown'u sesin bitişini bekler, son iki panel logu hatasız/uyarısız. Tam sanity/görünür Godot yok.

İnceleme: yalnız metin/tepki seçimi, ortak etki değişmez, eşik kopyalanmaz; optional alanı olmayan mevcut sahneler aynı kalır. Asset gerekmedi, yeni envanter ihtiyacı yok. Antigravity DIY-14/CAT-01 ve diğer sahiplikler korundu. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — ZAR-06 tamamlandı (Kalfa)

Zarsız sezgi mevcut CHR sohbet adaptörüne bağlandı. `src/soz/muhafiz_sezgisi.gd` veri dosyasındaki tek tecrübe eşiğini (4) ve ACL-06 geçmişini okur; DYL-02 aynı `esik()/esik_gecti()` erişimini kullanacak. Tüm mevcut 30 derlenmiş CHR için kaynağın `gorsel_hata` metni ve mevcut `gorsel_hata_ipucu` Clue kimliği okunur. Yeni replik, yeni ipucu adı veya sır kimliği uydurulmadı; gelecekte yeni/ dürüst çekirdeklerin sınıflaması DIY-01a onayı ve içerik hattındadır. Liste dışındaki/dürüst karaktere sezgi zorunlu kılınmadı.

DIY-09 SatirSecici geçmişe özel/genel varyantı seçer. Eşik altında hiçbir satır/ipucu yok; ışık kapalıysa görsel sezgi susar. DIY-08'in mevcut sayısal `isik` değeri bulanıklık yarıçapıdır (0 açık görüş, sis/tipi >0); boolean ışık bağlamında false kapalıdır. Bu mevcut anlam kodda açıkça ayrıldı, ikinci görüş tablosu yazılmadı. Özel geçmiş tutmazsa genel varsa gelir. Satır ziyaret başına bir kez görünür; snapshot görüldü işaretini saklar. Beyan/hafıza/zar atışı üretmez; aynı IpucuYoneticisi'ne mevcut Clue yazılır. Ziyaret dünya bağlamı aynı Gelen üzerinde bir kez tutulur, yüklemede canlı bağlam yeniden kurulur.

Kanıt: `work/zar06_unit.log` eşik-1/eşik, ışık/tipi, geçmiş/genel, RNG/son_zar/deneme değişmezliği, snapshot ve mevcut sır CHR kapsamı; `zar06_panel.log` gerçek CHR adaptöründe otomatik tek satır; `zar06_secici.log` mevcut satır seçici regresyonu; `zar06_aile.log` aile/snapshot regresyonu. Dört hedefli kontrol ve recovery headless import (`zar06_import.log`) geçti. İlk RED eksik sezgiydi; testte statik tiplendirme ve derlenmiş CHR kaynaklarını doğrudan tarama düzeltildi. Tam sanity/görünür pencere yok.

İnceleme: eşiğin tek kaynağı veri, görünüm/Clue orijinal Resource'tan, salt-okunur bağlam; tek ziyaret işareti dışında simülasyona ek yazım yok. Asset gerekmedi, yeni envanter ihtiyacı yok. DIY-01a onayı hâlâ bekliyor; şema/motor sahiplenilmedi. Antigravity DIY-12/13 ve diğer sahiplikler korundu. ds yolları yok, önceki istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — KAP-19 tamamlandı (Kalfa)

Mevcut BUG-16 denetçisine yaşayan hane sayımı/katman filtresi eklendi; ikinci seçici veya RNG yok. Optional `hane_id` aynı aileyi tek sayar, eski kayıtta hane alanı olmayan kişi kendi hanesi sayılır; evsiz aile tek tek kişi diye şişirilmez. Sağlık<=0 kişiler sayılmaz. 5/6/12/13 sınırları veri dosyasındadır. Üç açık liste `data/olaylar/nufus_katmanlari.json`: küçük 31, orta 34, büyük 35 kart. Orta liste küçük listeye bebek/düğün/salgını, büyük liste kaçak köylüyü ekler; mevcut tarih/bina/yaş/bar koşulları ayrıca geçmek zorundadır. Dosya havuzu dışındaki dinamik kartlar kendi eski koşullarını korur; üst listenin tüm 35 dosya kimliğini kapsaması testle doğrulanır.

Çocuk kartı bebek `cocuk_var`, düğün `yetiskin_hane_min:2` ister. Tek hanedeki çok sayıda yetişkin iki hane sayılmaz. Havuz yeni seçim anında okunur; açık olaya/nüfusa/kayıt/RNG'ye yazılmaz. Tüm kişi değişiklikleri yaşayan listeden türetilir, ayrı sayaç yok.

Kanıt: `work/kap19_unit.log` (3 kişi/30 gece, 13 hane/30 gece, 5/6/12/13 sınırları, ölü hane/çocuk, gerçek seçici ve liste kapsamı), `kap19_onkosul.log` (mevcut BUG-16 regresyonu), `kap19_koy.log` (köy birim testleri), 4 Python denetim testi, 35/35 olay koşul taraması ve recovery headless import geçti. İlk RED eksik yaşayan hane API'siydi; testte statik metoda dinamik erişim RefCounted örneğiyle düzeltildi. Tam sanity ve görünür pencere yok. İnceleme: salt aday filtresi/koşul, mevcut ağırlıklı seçici korunur; açık kartı değiştiren kod yok.

Asset gerekmedi; yeni ihtiyaç/envanter satırı yok. Antigravity DIY-09/11 ve testx sahiplikleri, ilgisiz yerel değişiklikler korundu. ds yolları yok, önceki izinli istisnayla eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — KAP-17 tamamlandı (Kalfa)

Aile tek Gelen/tek sorgudur; kabul tüm üyeleri, ret hiçbirini, ayrı «Yalnız çocukları al» yalnız çocukları köye yazar. Çocuksuz/tek kişilik kafilede bölme yok. Dört kişilik aile dört yatak ister. Karar makbuzu aile kimliğiyle kalıcıdır; snapshot dönüşünde reis kimliği boş olsa da ikinci karar reddedilir. `Koylu.hane_id` optional; açılış eşi/muhafızı da aynı hanedir. Eski kişilerde alan -1 kalır. İlk akşamın sabit iki yetişkin sahnesi aynı aile adaptöründen geçer, eski ikinci kişi eklemesi yinelenmez.

Takvim: `data/aile_kafileleri.json` ilk_gun=1/aralik=4; o gecenin ilk uygun adsız ziyaretçisi, kendi sorgusu korunarak iki yetişkin/çocuk/yaşlı kafilesi taşır. Adlı karakterler/heyet/tüccar ve KAP-16 akış hesabı değiştirilmez. Çocukları bölme mevcut vicdan yüküne ve adalete veri kaynaklı etki verir; `aile_kararlari.dedikodular` listesine tek satır makbuz bırakır. DIY-13 bu listeyi okuyacak; yayılım/ikinci dedikodu motoru yazılmadı. Üretim zinciri değişmedi.

Görsel: kapıda reise bağlı, onunla yürüyüp silinen isimli kutu refakatçiler (`src/dunya/aile_kapi_gorunumu.gd`); köy çocuğu mevcut LOWPO, yaşlı mevcut yetişkinin %92 boyu + açık yer tutucu etiketi. Tek görsel değiştirme noktaları envanterin KAP17-COCUK/YASLI satırlarında. Yeni asset indirme/üretimi ve 2D ihtiyacı yok; yaşlı gerçek modeli tamamlanmış sayılmaz.

Kanıt: work/kap17_unit.log, kap17_panel.log, kap17_acl04.log, kap17_bar.log, kap17_koy_unit.log, kap17_aclis.log: altı hedefli kontrol geçti. Recovery headless import (`kap17_import_final.log`) exit=0/hata yok. Köy testi kasıtlı bozuk kayıt/yedek uyarısını kendi fikstüründe verir; başarısız kontrol 0. Önce eksik uygulama RED görüldü; testte typed Array ataması, float karşılaştırması ve erken kapanan ses kaynağı ömrü düzeltildi. Son panel testi 0 hata/uyarı. Tam sanity/görünür Godot yok.

İnceleme: mevcut karar/heybe/kadro işlemi reiste bir kez; üye ekleri yeni adaptörde, snapshot şeması dar/doğrulamalı, tekrar makbuzla engelli. Testx KAP-16/39/45/48 sahiplikleri korundu; kapıda yalnız aile bağlantıları değişti. Antigravity DIY-09 sahipliği korunur. ds yolları yok, önceki izinli istisna geçerli; eşitlenmedi. kota görünmüyor.

## 2 Kasım 2026 — ACL-06 tamamlandı (Kalfa)

Yeni oyunda mevcut bilgi ekranı dört geçmiş ve geri dönüş sunar; seçimden önce kayıt silinmez/oturum kurulmaz. Tek kayıt alanı `muhafiz_gecmisi`; ikinci seçim ve yüklenen eski kayda sonradan seçim reddedilir. Yapı bilgisi `data/yapi_bilgisi.json` üzerinden tek kimliktir: eski levent→avcı, Ahi çırağı→atölye, medrese talebesi→ambar, çoban oğlu→tarla. Mevcut katalogla sınırlı karar: avcılık/alet ustalığı/ambar hesabı/tarla bilgisi; bedava bina veya maliyet/zar değişikliği yok. Medrese Farsça dil satırı türetilir. YAP-02 bu bilgi erişimini, DYL-06 dil erişimini okuyacak; o maddelerin motorları uygulanmış sayılmaz.

Doğrulama: muhafiz_gecmisi_test.gd, muhafiz_gecmisi_akis_test.tscn, kapi_acilis_olayi_test.gd ve acilis_koy_kontrol.tscn geçti; recovery headless import exit=0, hata yok. Akış testi ilk --script denemesinde autoload Ses çözülemedi; doğru Node/tscn koşusuna taşındı ve geçti. Normal editor importundaki mevcut assets/vfx/_karsilastirma/vfx_onizleme.gd:37 look_at hatası korundu; recovery import temiz. Loglar work/acl06_* altında, tam sanity çalıştırılmadı. Görünür Godot açılmadı. Kod incelemesi: tek optional alan, veri kaynaklı bilgi, minimal çekirdek adaptör, kayıt ve ekonomi korunması doğrulandı.

Asset gerekmedi; envanterde yeni ihtiyaç yok. İlgisiz Antigravity/UI/geçici dosyalar ve import çıktıları commit dışı. ds çalışma ve ayna yolu yok; önceki izinli istisna geçerli, eşitlenmedi. kota görünmüyor.

## Kalfa — Hazır asset entegrasyonu tamamlandı (28 Ekim 2026)

HAE-01–05 [x], açık [/] yok. df552f11 MegaKit; 562519f8 eşya/hayvan; b373744f Ses/kısa dere OGG; e6414923 dokulu GPU VFX; 452bb671 LOWPO/UAL. 27 İHT bağlantısı; kısmi gruplar tamamen kapanmadı. UAL ana, yalnız çekiç A03; yerel rig referansı Ahmet onaylı. 16 hedefli test geçti, tam sanity yok. project.godot temiz; 2D, mekanik, diyalog ve denge değişmedi. Eksik fırın/hayvan/özgül yapı görselleri isimli yer tutucuda. Ayrıntı docs/denetim/HAZIR_ASSET_ENTEGRASYONU_2026-10-28.md. ds yolları yok, izinli istisnayla atlandı. Kota %47/%92. Son talimat: görünür Godot açılmaz, yalnız headless.

## Kalfa — A03 ücretsiz animasyon kaynakları (24 Ekim 2026)

A03 KayKit Character Animations Free 1.1 / CC0: 9 seçili klip, 6 Godot kitaplığı (~285 KB), özgün lisans ve dosya bazında kaynak/tarih/SHA-256 eklendi. 8 ihtiyaca kısmi/uyarlama katkısı, tam kapanış 0. Gerçek chr_001_yuru iskeletinde ad/yol eşleme deneyi Idle_A için 19/21 iz; poz/ölçek ve bütün karakterlerde görsel retarget kabulü açık. Mevcut hareketler değiştirilmedi. Yeni 2D/font/VFX/Quaternius/ücretli katman yok; ham ZIP repoya alınmadı. Ayrıntı docs/asset_envanteri/UCRETSIZ_ASSET_EKLEME_2026-10-24.md. Hedefli 6 kitaplık/9 klip doğrulaması geçti; tam sanity Ahmet’in isteğiyle durduruldu (313 kontrol logu); tamamlandı denmez. Başkasının yerel değişiklikleri korunur; ROADMAP sahipliği değiştirilmez. ds yolları yok, izinli istisnayla ayna atlandı. Kota son ölçüm: kısa dönem %4, haftalık %85; sonraki kategori bekliyor.

## Antigravity — Taş yatağı ikinci kez yazılmaz (15 Ekim 2026)

Başlangıç taş yatağı kapasitesinin 20 olduğu, kurtarıcı tavanının 3 olduğu (TasYatagi.AYAR.kurtarici_azami: 3) ve oyun başında yatak sayısının tam olarak 1 olup ikinci bir yatak eklenmediği `tests/oto/acilis_denge_kontrol.gd` içine eklenen kontrolle ve hedefli Godot testleriyle (tests/oto/acilis_denge_kontrol.tscn, tests/unit/koy/tas_yatagi_test.gd) kanıtlandı (DEN-11).

## Antigravity — Açılışta akçe iki kasada da tablodadır (15 Ekim 2026)

Açılış köy akçesi (koy_akce: 10) ve muhafız akçesi (muhafiz_akce: 0) `data/ayarlar/denge.json` içinde iki ayrı satır olarak tanımlandı (DEN-14). Göçün veya kodun kasaları birleştirmediği (KAY-45), tabloda veya kodda birleşik bir "toplam" anahtarının yer almadığı Python doğrulaması ve hedefli Godot testiyle (tests/unit/denge/acilis_kasasi_test.gd) kanıtlandı.

## Antigravity — Başarısız zarların gece raporu tek satırdır (15 Ekim 2026)

O gecenin başarısız zar sayısının gece denge raporunda tek satırda (`basarisiz_zar_sayisi`) toplandığı, 3 veya 100 başarısızlıkta her zar için ayrı masraf/akçe veya bütçe satırı açılmadığı ve ekonomik tüketimlerin değişmediği kanıtlandı (DEN-22). Hedefli Godot testi (tests/unit/denge/denge_zar_raporu_test.gd) 0 hatayla geçti.

## Antigravity — Rapor oyuncuya açılmaz (15 Ekim 2026)

Denge ölçüm raporunun geliştirme günlüğünde tutulduğu, oyuncuya açık olmadığı (`oyuncuya_gorunur: false`, `oyuncuya_acik_mi() -> false`) ve kapı/köy üst kaynak şeridinde (Hud.STOKLAR) ya da oyuncu arayüzünde "denge" anahtarının yer almadığı (anahtar sayısı 0) doğrulandı (DEN-06). Hedefli Godot testi (tests/unit/denge/denge_hud_test.gd) ve Python testleri 0 hatayla geçti.

## Antigravity — Ölçüm raporu gece hesabını ikinci kez çalıştırmaz (15 Ekim 2026)

Denge ölçüm raporu `DengeOlcumu.olustur()` ile oluşturuldu (DEN-05). Rapor `gece_sonu()` dönüşünü salt-okunur tüketir, yeni bir tüketim/hesaplama fonksiyonu çalıştırmaz; nöbet maaşı, aç kişi oranı, çınar meclisi oy farkı, zindan ekmek payı ve sorgu eylem sayıları rapor satırları olarak bağlandı. Hedefli Godot testi (tests/unit/denge/denge_olcumu_test.gd) 0 hatayla geçti.

## Antigravity — Denge tablosu sürümü ve kayıt bağımsızlığı (15 Ekim 2026)

Denge tablosunun sürümü data/ayarlar/denge.json içinde surum: 1 olarak tanımlandı (DEN-02). Kaydın denge tablosunu içine gömmediği, kayıt sürümünden (KAY-04: 3) bağımsız kaldığı ve tablo sürümü artırılsa bile kayıttan yüklenen köylü sayısının değişmediği kanıtlandı. Hedefli Godot testi (tests/unit/denge/tablo_surumu_test.gd) ve Python denetimleri 0 hatayla geçti.

## Antigravity — Değiştirici listesi ekonomi üretmez (15 Ekim 2026)

ZAR-04 değiştiricilerinin yalnızca zar zorluğunu değiştirdiği ve akçe üretmediği doğrulandı (DEN-21). Asker yanındayken ve yokken kapı kararlarının (kabul, ret, rüşvet) kasaya etkisinin birebir aynı olduğu (kasa farkı 0) kanıtlandı. Hedefli Godot birim testi (tests/unit/denge/zar_kasa_test.gd) 0 hatayla geçti.

## Antigravity — Yaklaşım türleri ve zar değiştiricileri (15 Ekim 2026)

İkna, blöf, gözdağı ve gönül alma yaklaşımları için terazi, kanıt, grup itibarı, asker ve yorgunluk değiştiricileri sisteme bağlandı (ZAR-04). Değiştiriciler data/zar_degistiricileri.json tablosunda tutuluyor, toplam en çok -3 ile +3 arasında kırpılıyor, asker yalnız gözdağını etkiliyor ve beşinci tür ile kalp/romans anahtarları engelleniyor. Hedefli Godot birim testi (tests/unit/kapi/zar_degistirici_test.gd) 0 hatayla geçti.

## Antigravity — Kaçan kişinin ekonomik bedeli (15 Ekim 2026)

ZAR-03 kaçışının bedeli data/ayarlar/denge.json tablosunda tek satır olarak (kacan_bedeli.dedikodu: 1, kasa: 0) tanımlandı (DEN-19). Kaçışın kasayı (muhafiz_akce) değiştirmediği ve sınır dosyasında kasanın daima 0 olduğu doğrulandı. Hedefli 180 Python testi ve Godot birim testleri 0 hatayla geçti.

## Antigravity — Tansiyon kaçış eşiği ve karar akışı (15 Ekim 2026)

Tansiyon 10'u aştığında karakterin kaçması ve kararın 'kaçtı' olması sağlandı (ZAR-03). Eşik data/ayarlar/denge.json tablosundan okunuyor (zar_esigi.tansiyon_kacis_esigi: 10), ret sayacı kaçışta artmıyor ve tehlikeli karakter kaçınca asayiş riski yükseliyor. Hedefli Godot testi (tests/unit/kapi/tansiyon_kacis_test.gd) ve Python denge doğrulaması 0 hatayla geçti.

## Kalfa — ACL-04 ilk akşam açılışı tamamlandı (15 Ekim 2026)

Kod d34ed91: ilk Geceye geç çağrısı 8 saniyelik zorunlu ulak, sonra mevcut kapıda iki yetişkinlik ilk aile; öğretici atlanır, karar atlanmaz. Kabul iki kişi, ret sıfır kişi; ulak köylü olmaz. Bayraklar mevcut kayıtta korunur; ertesi normal gece sonrası HUD Kapı açık der. Genel aile motoru kurulmadı, geçici sahne data/gecis.json içinde.

379 kontrolün ilk sonucu 377 PASS / 2 ortak denge.json geçici yazım hatasıydı; 141 Python testi ve 20 gece geçti. Ayrı, yalnız commitli d34ed91 kopyasında temiz import exit=0 ve iki etkilenen sahne + ACL04 + gerçek menü geçti: 5/5, çözülmemiş hata 0. İlk başarısız loglar korunur, hata bütçesi gevşetilmez. Kanıt docs/denetim/ACL-04-sanity.json ve ACL-04-kapi-acilisi.md. Mevcut ACL04 arka plan promptu/ColorRect yolu envanterde; asset entegrasyonu üretim sonunda. Kota: kısa dönem %33; haftalık %90 kaldı. ds ayna yok, önceki kullanıcı istisnasıyla atlandı. Başka sahiplik değiştirilmedi.

## Antigravity — Karakter sorgu değeri ve zar türü (15 Ekim 2026)

Adlı karakterlerin profil şablonlarına [Zar] (d6/d12) ve [Sorgu_Değeri] alanları eklendi. 	ools/chr_parser.py doğrulayıcısı d6 için 1–5, d12 için 2–10 sınırlarını denetliyor ve eksik alanda hata veriyor (ZAR-02). 30 CHR profili ve runtime kaynakları güncellendi, 177 Python testi geçti.

## Antigravity — Zar dağılım testi doğrulaması (15 Ekim 2026)

ZAR-01'deki 10.000 atışlık dağılım testi (	ests/unit/kapi/sorgu_zari_test.gd) aynen korundu ve çağrıldı; yeni bir dağılım kapısı eklenmedi (DEN-24).

## Antigravity — Zar eşikleri ve tansiyon eki doğrulayıcısı (15 Ekim 2026)

Denge tablosundaki zar_esigi ile sorgu_kurallari.tres kaynak değerleri (gergin 4, panik 8) birebir eşleştirildi; farklı bir eşik yazılırsa veya tabloda ikinci bir tansiyon ek kuralı uydurulursa denetim kırmızı çıkıyor (DEN-17, DEN-23). Hedefli 172 Python testi geçti, tam sanity bekliyor.

## Antigravity — Görünür zar motoru (15 Ekim 2026)

İkna, blöf ve gözdağı için d6 ve d12 zar mekaniği eklendi (src/kapi/sorgu_zari.gd). Gerekli değer karakter zorluğu, tansiyon eki ve değiştiricilerle hesaplanıyor; d6 için 10.000 atışlık dağılım testi %2 sınırında geçti. Tam sanity henüz çalışmadı, hedefli Godot birim testi ve 168 Python testi geçti.

## Antigravity — İlk hafta erzağı formülü (15 Ekim 2026)

Açılış erzağı artık evdeki kişi sayısı çarpı yedi gece artı denge tablosundaki pay olarak yazılı; pay kodda sabit değil. İki kişilik açılışta 2×7×1+16 = 30 gıda köy ayarındaki değerle birebir tutuyor, tutmazsa denetim kırmızı çıkıyor. Tam sanity henüz çalışmadı, hedefli 168 Python testi geçti.

## Antigravity — Açılış stoku tek tablo (15 Ekim 2026)

Köyün açılış stoku yalnızca köy ayar dosyasından geliyor; denge tablosu ya ona işaret ediyor ya da aynı sayıları gösteriyor. İki dosyada farklı odun sayısı olursa ya da ikinci bir başlangıç dosyası açılırsa denetim kırmızı çıkıyor. Tam sanity henüz çalışmadı, hedefli 161 Python testi geçti.

## Antigravity — Denge anahtar kuralları (15 Ekim 2026)

Denge tablosundaki anahtarlar artık yalnızca küçük harf, rakam ve alt çizgi taşıyabiliyor; Türkçe harfli ya da boşluklu anahtar denetimde kırmızı çıkıyor. Tablodan bir anahtar silinirse oyun sessizce varsayılan sayı kullanmıyor, açılışta hata veriyor. Tam sanity henüz çalışmadı, hedefli 153 Python testi geçti.

## Antigravity — Denge tablosu sınırları ve zorluk çarpanı (15 Ekim 2026)

Denge sayılarının geçerli aralığı artık ayrı bir dosyada duruyor ve aralık dışı bir değer denetimi kırmızı yapıyor. Zorluk için kolay 0.8, olağan 1.0, sıkı 1.25 çarpanları tabloya girdi. Oyun açılışında net hata gösterme işi (DEN-03b), Kalfa'nın açılış çalışması bitince yapılacak. Tam sanity henüz çalışmadı, hedefli 146 Python testi geçti.

## Kalfa — Gece kapısı alfa paketi ve bütün 2D promptlar (12 Ekim 2026)

12 Ekim 2026 (Kalfa): pull 87399f3 ve son pull güncel. 27 kullanılabilir PNG, gerçek alfa/16px pay ve 9-slice hazırlığı tamam; ham 29+29 JPEG ve önceki üç aday PNG _inceleme altında korunur. Godot 4.7.2 boş TEMP projesinde 27/27 yükleme/boyut/alfa ve iki ölçüde 9-slice renderı geçti. Dört buton ve checkbox aynı temel şekilden türetildi. Beş yeniden üretim (sorgu, harita, amblem, mühür, tutma imleci), 25 hiç teslim edilmemiş UI promptu, 281 envanter promptu hazır; tekli kopyalama listesi 311 satırdır. 88 kaynak ID prompt hazır/Ahmet üretecek durumunda, açık görsel kuyruğu 114 3D satır/grup; ses ayrı kalır. YAP06 henüz tanımsız türlerde ortak ikon briefi, özgül sekiz eşya tamamlandı sayılmaz. Saydam kaynak istemi #00FF00 yeşil; temizleme kullanıcı izniyle mevcut yerel Pillow/NumPy/SciPy/OpenCV üzerinden, rembg/model indirme veya yeni AI resim üretimi yapılmadı. Aktif oyuna tema entegrasyonu ayrı ARY işi; oyun kodu, ROADMAP ve başka ajan sahipliği değişmedi. Hedefli üç alfa + altı envanter testi, hash/boyut/şekil/311 liste kapsamı geçti. Tek tam UTF-8 sanity tamamlandı: 368 PASS / 0 başarısız kontrol / 20 gece; loglar work/sanity_ui_alfa_20261012. Kanıt docs/arayuz/GECE_KAPISI_ALFA_KABUL.md; üretim UI_ASSET_PROMPTLARI_2.md ve GEMINI_SIRADAKI_URETIM_LISTESI.md. Yeni ROADMAP görevi alınmaz.

## Kalfa — Nano Banana araştırması ve tekli UI promptları (12 Ekim 2026)

Google resmi belgeleri ve geliştiricilerin kendi örnekleriyle araştırma tamamlandı. Resim üretimi ile kesin alfa/ölçü/9-slice hazırlığı ayrıldı. Yeni rehber 57 UI slotu için 51 tekli resim promptu ve altı durum türetme tarifi; ayrıca sabit ana portreden beş kare/4 prompt göz kırpma denemesi içerir. İkinci pakette 23 JPEG/22 farklı içerik, alfa yok; loading_fill adı dosya olarak bulunamadı. Kaynaklar değiştirilmedi. Belgeler: docs/arayuz/NANO_BANANA_OYUN_ASSET_ARASTIRMASI.md ve GEMINI_TEKLI_URETIM_PROMPTLARI.md. Katalog denetimi uygulanır; oyun/ROADMAP/ARY-01 değişmez, tam oyun sanity tekrarlanmaz, asset gerekmedi. Yeni kaynakların alfa/import hazırlığı ve bütün 2D envanter prompt işi açık; ds ayna yok, eşitlenemedi.

## Kalfa — Gece kapısı görsel denetimi (12 Ekim 2026)

12 Ekim 2026 gece_kapisi görsel denetimi: pull 8b814e7 güncel. 29 kaynak tek tek açıldı; tümü RGB/JPEG, alfa yok. main_menu_bg.png uzantısı sahte PNG idi; gerçek PNG dönüşümüyle düzeldi. 29 orijinal SHA-256 ile _inceleme/.gdignore altında korundu; yanlış parça adları içeriklerine göre variant adı aldı. Üç 2752×1536 opak arka plan geçici aday; 4K hedefi/menü dikdörtgeni/harita veri hizası sınırlamaları açık. 26 saydam teslim hatalı, 28 parça eksik; tüm 57 parça için ayrı düzeltme promptu ve ölçü/alfa/9-slice tablosu hazır. Beş palette sızıntısı; buton ailesi tutarsız; okunur yazı gözle görülmedi. Godot 4.7.2 temiz ayrı projede import/yükleme 3/3, nihai hata 0; piksel eşitliği ve kaynak hashleri geçti. Oyun kodu/ROADMAP sahiplikleri değişmedi, tam oyun sanity tekrarlanmadı. Kullanıcının son önceliğiyle bu teslim önce görsel denetimini kapatır; envanterin ikinci prompt paketi henüz yapılmadı. ds çalışma/ayna yolları yok, eşitlenemedi.

## Kalfa — UI görsel yön ve üretim promptları (12 Ekim 2026)

UI görsel yön araştırması: pull 82d4531, son pull güncel. Çini/Parşömen/Ocak kullanıcı tarafından reddedildi; ARY-01 Claude sahipliği ve seçim dosyası korunur. docs/arayuz/UI_ASSET_PROMPTLARI.md altı oyun için kaynaklı kısa dersler, gece kapısı ve minyatür/tezhip paletleri, her yön için 57 parça ve toplam 114 hazır İngilizce prompt içerir. Her promptta ortak stil cümlesi/no text; her dosyada boyut, alfa ve 9-slice payı vardır. Arka plan, panel, dört buton hali, kart/çerçeve, 24 ikon, süsler, imleç, yükleme ve ayarlar kapsamı doğrulandı. Yalnız belge değişikliği: görsel/oyun kodu/3D üretilmedi, asset gerekmedi; oyun sanity yeniden çalıştırılmadı. 114 prompt, dosya benzersizliği, ölçü ve kesim payı denetimi geçti; git diff --check temiz. Görselleri Ahmet Nano Banana Pro ile üretecek; yeni açık kullanıcı izni 2D menü üretimini serbest bırakır, 3D üretimi yasak kalır. ds çalışma kopyası/ayna yolları yok, eşitlenemedi. Yeni ROADMAP maddesi alınmadı.

## Kalfa — ACL-01 tamamlandı (12 Ekim 2026)

ACL-01 uygulama cbf04c0: yeni oyun mevcut köyde bir hazır ev, iki kişi ve dört yatakla açılır. İlk gün Kapı kapalı, kuyruk yok; bedel kesilmez, yıkım kaynak yaratmaz. Eski kayıt faz/günü korunur; eksik hane/eş kimliği yalnız kuruluş bayrağından türetilir. Gerçek açılış/kart/legacy ve köprü akışı, görünür sahne ve hedefli kontroller geçti. Nihai tek tam UTF-8 sanity 347 PASS / 0 hata / 20 gece; 347 logda hata satırı 0. Önceki başarısız/kesilmiş loglar korunur. Pull güncel, merge gerekmedi. Mevcut modeller renk/isimli yer tutucu; ACL01-MUHAFIZ/ES envanterde. Yeni asset gerekmedi; üretim/indirme yok. ds çalışma kopyası/ayna bulunamadı, eşitlenemedi. Ahmet’in 12 Ekim son yönüyle ACL-01 kapanışından sonra yeni görev alınmayacak.

## Kalfa — TEK-19/20 tamamlandı (11 Ekim 2026)

TEK-19/20 uygulama 0e6b81e: gerçek ilk menü tıklaması, sıfır panel, iki çağrıda tek kapı ekranı ve bitişte false yükleme bayrağı. Kıtlık fikstürü karakter yüklemesi tamamlanmadan köye dönüyordu; tüm yükleme panelleri beklenir, üç hedefli tekrar temiz. Oyun src/data değişmedi. Nihai tek tam UTF-8 sanity 345 PASS / 0 beklenmeyen hata / 20 gece. İlk başarısız loglar korunur; pull güncel, merge gerekmedi. Asset gerekmedi; ds ayna yok, eşitlenemedi. Muharrir yönü: yeni TEK alınmadan Faz 1 ACL-01 sırada.

## Kalfa — BUG-25 takip ve TEK-18 tamamlandı (11 Ekim 2026)

BUG-25 takip ve TEK-18 uygulama dd8f487. Aralıklı kuyu Material RID hatası için mevcut Pbr cachede aynı renkte tek malzeme paylaşılır: 200 yenilemede 200→1; memory_free yine beş cachei temizler, aktif kuyu korunur. Kriz/çınar üçer hedefli tekrar ve nihai tam koşuda geçti. Bozuk pid adlı ayrı test cfg sonrası tüm varsayılanlar ve gerçek menü açık; negatif çocuk süreçte tam iki kasıtlı config kaydı doğrulanır, genel hata bütçesi değişmez. Ömür/ölçü/bellek/geçiş 4 kontrol, kriz/çınar 6 tekrar, API/negatif cfg/import geçti. Nihai tek tam UTF-8 sanity 345 PASS / 0 beklenmeyen hata / 20 gece. Önceki başarısız koşu kanıt olarak korunur; pull güncel, merge gerekmedi. Kanıt docs/denetim/BUG-25-kapi-kuyu-donusu.md ve TEK-18-bozuk-ayar-menu.md. Asset gerekmedi; ds ayna yok, eşitlenemedi. Sonraki hazır aday TEK-19/20 yükleme kontrolü; faz döngüsü sorusu Ajan Masası’nda.

## Kalfa — TEK-16 tamamlandı (11 Ekim 2026)

TEK-16: TEK-01 kapalı; son tam UTF-8 sanity 343 PASS / 0 hata / 20 gece loglarında SCRIPT ERROR 0, Parse Error 0, Failed to load script 0, ERROR 0, KALDI 0. Kaynak/test/ayar ağacı a33c874 ile aynı; yalnız belge için aynı tam koşu tekrarlanmadı. Hata toleransı/istisnası eklenmedi, ikinci doğrulayıcı yok. Kanıt docs/denetim/TEK-16-sanity-hata-butcesi.md. Asset gerekmedi; ds ayna erişilemiyor, eşitlenemedi. TEK-17 KLT-10 bekler; sıradaki hazır aday TEK-18.

## Kalfa — TEK-13/14/15 tamamlandı (11 Ekim 2026)

TEK-13/14/15 test paketi a33c874: beş cache dönüş anahtarı/sayıları, gerçek Ana._goster yolunda üç düşük profil geçişi, ertelenmiş karelerde ikinci temizlik olmaması, aktif kliplerin korunması, kapalı performans şeridi ve aynı gerçek ses havuzu doğrulandı. Oyun src/data diff 0; ikinci önbellek/havuz/motor yok. 5 hedefli kontrol + tek tam UTF-8 sanity 343 PASS / 0 hata / 20 gece. Pull güncel, ek merge gerekmedi. Kanıt docs/denetim/TEK-13-14-15-bellek-efekt.md. Asset gerekmedi; ds ayna yok, eşitlenemedi. Sonraki hazır boş Faz 0 teknik borç TEK-16; TEK-17 KLT-10 bekler. BUG-22 ACL-01 bağımlılığı sürüyor.

## Kalfa — TEK-08 karar kaydı (11 Ekim 2026)

TEK-08 / ADV-05 karar olarak belgelendi: gizli kuluçka çözülmeden kenetlenme bonusu verilmez; bonusun gelmemesi dolaylı ipucu olarak kabul edilir, kişi ifşa edilmez. KRI-10 yeniden kurulmadı, yeni bonus yok. Oyun src/data/tools/tests ve bonus formülü diff 0; mevcut birim + gerçek UI 2 PASS / 0 hata. Az önceki tam sanity 342/0/20 gece ve merge sonrası 9 kontrol kanıtı geçerli; yalnız belge için tam koşu tekrarlanmadı. Kanıt docs/denetim/TEK-08-ADV-05-karar.md. Asset gerekmedi; ds ayna erişilemiyor, eşitlenemedi. Sonraki hazır adaylar aynı 41.3 alt başlığındaki TEK-13/14/15; pull sonrası sahiplik kontrol edilecek.

## Kalfa — BUG-25 tamamlandı (11 Ekim 2026)

BUG-25 uygulama 06cb592: iki kapı meşalesinin alev/ışık/soket farkı dört sur seviyesinde 0; mevcut kuyu taban 0,00 m, tepe 1,20 m, gerçek çiftçi başı 1,45 m. Görünür sahne ve 10 hedefli kontrol geçti. İlk renderer malzeme hatası tek atamayla düzeltildi; çınar üç tekrar + nihai tam koşuda geçti. Nihai UTF-8 sanity 342 PASS / 0 hata / 20 gece (uygulama öncesi), festive import temizliği/sahiplik merge sonrası 9 hedefli kontrol geçti. Kanıt docs/denetim/BUG-25-kapi-kuyu-donusu.md. Asset gerekmedi; ds ayna yok, eşitlenemedi. Sonraki boş hazır Faz 0 teknik borç TEK-08; BUG-22 ACL-01 bekler, TEK-06/12 Codex sahipliği korunur.

## Kalfa — BUG-20 tamamlandı (11 Ekim 2026)

Sıra bayılmasında veri ayarlı ölüm/sakatlık/ayrılma/toparlanma; yardım mevcut 1 erzak, kaynak yoksa düğme/API kapalı. Aynı gerçek Gelen ve model birlikte ilerler; ölen/ayrılan köylü olamaz, sakat kabul sağlık 35. Çift seçim/ikinci bayılma ve rapor tekrarı kilitli; optional pending rapor/snapshot korunur. Ölüm mevcut KRI-05'i sağlık taramasında bir kez çalıştırır. 1000 zar sapması yüzde3 altında, beş sonuç gerçek UI ve 17 hedefli kontrol geçti. Uygulama f4c19bc öncesi tek tam UTF-8 sanity 338 PASS / 0 hata / 20 gece; sonraki festive tarla/kural merge'i sonrası 10 hedefli entegrasyon kontrolü geçti. Push sırasında gelen BUG-24 kamera commit’i de merge edildi; CSV iki tarafın anahtarlarını koruyor, 7 ek hedefli kamera/sıra/köy kontrolü geçti. Kanıt docs/denetim/BUG-20-sira-olayi-sonucu.md. Asset gerekmedi, res://work test yolu yok; ds ayna yok, eşitlenemedi. Sonraki aday BUG-25; başkasının BUG-24/TEK sahiplikleri korunur.

## Kalfa — BUG-19 tamamlandı (11 Ekim 2026)

Beş sıra olayında metin/sonuç gerçek canlandırılan modelin yaş ve cinsiyetini okur. Eksik cinsiyet “biri”, çocuk “bir çocuk”; boş/tek görünür kuyrukta olay/RNG yok. 500 deneme ve gerçek sıra sahnesi; uygulama d1e851e öncesi tek tam UTF-8 sanity 331 PASS / 0 hata / 20 gece. Festive merge sonrası 11 hedefli entegrasyon kontrolü geçti (CSV/Python/import, sıra, taş yatağı, nüfus, köprü). CSV'nin iki tarafındaki anahtar ekleri birlikte korundu; aynı içerikli untracked UID kopyaları work altında yedeklendi. Reset/force yok. Kanıt docs/denetim/BUG-19-sira-olayi-kisisi.md. Asset gerekmedi; ds ayna yok, eşitlenemedi. Sonraki boş Faz 0 işi BUG-20; BUG-21 tamamlandı, BUG-23/24 başka ajanda, BUG-22 ACL-01 bekliyor.

## Kalfa — BUG-18 tamamlandı (11 Ekim 2026)

Tehdit başlangıcı JSON'da 14; mevcut gün, HAR-11 risk profilleri ve doğal sabotaj/baskın tetikleri ince adaptörle okunur. Erken doğal tehdit/fiil makbuzu yok; husumet sönümü ve Moğol/resmi bildiri/heyet sürer. Debug baskın izni geçici, kayda yazılmaz; eski gün geri sarılmaz. 29 hedefli kontrol + nihai UTF-8 tam sanity 330 PASS / 0 hata / 20 gece. Mevcut kaynak tur-offset/ganimet/RNG test iddiaları korundu. Kanıt: docs/denetim/BUG-18-tehdit-takvimi.md. Asset gerekmedi; ds ayna yok, eşitlenemedi.

## Kalfa — BUG-17 tamamlandı (11 Ekim 2026)

Fısıltı pusulası hazır bina ve yaşayan mevcut kişi kaydını okur; binasız köyde yer pusulası yok, yok olan bina ve ayrılan/ölen kişi anılmaz. {yer} kalıpları ve ince yer adaptörü; ikinci kişi listesi/RNG/kayıt alanı yok. Hedefli testler ve nihai tam sanity 329 PASS / 0 hata / 20 gece. İlk koşuda kalan iki UI fixture, restore ile aynı gerçek Oturum seçicisini kullanacak şekilde düzeltildi; kayıt/RNG eşitliği korunuyor. Asset gerekmedi. ds ayna yok; eşitlenemedi.

## Kalfa — BUG-16 tamamlandı (11 Ekim 2026)

Gece kartları mevcut bina, nüfus ve yaş koşullarından geçer; bilinmeyen koşul içerik hatasıdır. 34 kart tarandı, eksik koşullar tamamlandı. Mevcut seçici/RNG/kayıt korunur. Hedefli regresyon + tam sanity 328 PASS / 0 hata / 20 gece. Kanıt: docs/denetim/BUG-16-olay-on-kosullari.md. Asset gerekmedi. ds ayna bu bilgisayarda yok; eşitlenemedi.

# Kapı Muhafızı — Oyun Raporu (yerel)

## 11 Ekim 2026 — ADM-16 Oyun Köprüsü (Codex)
`OyunKoprusu` + Ana'da tek satır adaptör: yalnız `--` sonrasında `--bridge-port`
veya BRIDGE_PORT ile localhost TCP. Gerçek UI üzerinden kapı/sohbet, köy inşa,
atama/çıkarma/yıkım, gece/rapor/olay/mini oyun, mevcut kayıt noktası ve çıkış;
salt okunur oyuncu durumu ve pencereli screenshot. Kaynak/NPC/zaman hilesi yok.
Python tester üç politika, JSONL/özet, ayrı kayıt alanı, zaman aşımı ve süreç
temizliği; kayıp yanıt mutasyonu tekrarlamaz. GDD ve Tester §10 sözleşmesi eklendi.
Tam sanity 329 PASS / 0 başarısız / 20 gece model dumanı; Python 39 kontrol ve
gerçek köprü UI kabulü geçti. Son headless TCP: tohum 11, temkinli, 10 gece,
0 hata, 1849 adım; gece sınırı, son yok. Asset gerekmedi. Kanıt work/adm16/.
ROADMAP/CSV/project.godot değişmedi, commit/push ve .git yazımı yok. Zorunlu ds
aynaya yazma oturumda engelli; aktarım paketi/manifest hazır, eşitlendi denmiyor.

## 10 Ekim 2026 — KRI-12 kanonik doğrulama (Codex)
Bu tur ilk açık KRI-12 üzerinde başladı; Codex taslağı beklerken Claude KRI-12 … SYS-20 paketini kanonik kopyaya yayımladı. Claude'un `aclik_saglik.gd` uygulaması ve diğer tamamlanan maddeleri korundu. Seçilen KRI-12 için son kanonik paket baştan doğrulandı: tam sanity 319 PASS / 0 hata / 20 gece; yeni `aclik_saglik_test` ve gerçek HUD/gece/rapor/GuvenliKayit akışı dahil, tüm nihai loglar hata taramasından temiz, 2702 kaynak/metadata hash değeri sabit. Eski 306 kontrol taslağı/süreç çakışması/yayın sırasında değişen kaynak logları ayrı saklandı, başarı kanıtı sayılmadı. KRI-12'nin mevcut tasarımı gece başı erzak fotoğrafını kullanır, kirli su tifosu ayrı kalır; GDD'de açıklanmıştır. Oyun kodu bu doğrulamada değişmedi; asset gerekmedi, G envanteri kontrol edildi. Claude uygulayıcı olarak korunur; Codex kanonik doğrulamayı yaptı. Öz denetim bu tur açılmadı. Yayın/ayna betikte.

## 10 Ekim 2026 — KRI-10: krizden çıkış ve toplumsal kenetlenme (Codex)
Kesintisiz isyan/kıtlık, belirtili salgın, kuyu ve yas dönemi bütünüyle atlatılınca yerel yaşayan halka bir kez Sadakat +8/ekonomik Refah +10 (100 tavanı). Açlık, sıfır erzak, gizli enfeksiyon, bekleyen haksız söylenti veya terminal durum iyileşme ilanını engeller; çocuk/yaşlı/karantina dahil, dış görev/zindan hariç. Örtüşen krizler tek ödül; 7 gün tekrar bekleme, aynı gece ve optional JSON dönem makbuzu tekrar kazancı engeller. Gece başı fotoğrafı son hastanın gerçek gece iyileşmesini kaçırmaz; rapor gerçek toplam kazanımı gösterir, mevcut köylü kartı/Refah ortalaması tek kişi puanını okur. Yeni helper/config + KoyYonetimi gece/save/load ve IflasYoneticisi rapor ince adaptörleri; çekirdek Oturum/HUD/CSV/KAYIT_SURUMU/sinyaller/halk rutini değişmedi. Birim (yas/histeri/ölüm/tavan/legacy dahil) + gerçek gece→pazar kireçleme→süren tifo→doğal iyileşme→rapor→GuvenliKayit→sabah/kart→ödülsüz sonraki gece sanity listesinde. Denge/tasarım design/gdd/kriz-kenetlenmesi.md. tam sanity 302 PASS / 0 hata / 20 gece; asset gerekmedi, G envanteri kontrol edildi. Claude test bekliyor; yayın/ayna betikte.

## 10 Ekim 2026 — KRI-09: krizde levent firarı (Codex)
Ağır krizde sadakati≤30 olan adsız yetişkin asker; moral≤35/açlık/bordro borcunda düşük sadakat-moral-ID sırasıyla en fazla3 kişi kalıcı ayrılır. Kesintisiz kriz başına tek dalga ve aynı gece/optional JSON kilidi; adlı kişi, çocuk/yaşlı, tutuklu, karantina ve dış görev korunur. Mevcut nüfus/nöbet/model yenilemesi katkıyı kaldırır; kişi başına +12 asayiş riski tek Güvenlik hesabını düşürür, gece raporu gerçek önce/sonra değerini gösterir. Eski isyan firarı ve kıtlık yağması korunur; yeni yağma/ölüm/sürgün cezası yok. Denge data/koy/levent_firari.json, tasarım design/gdd/levent-firari.md. Yeni birim + gerçek gece/sabah/model/HUD/GuvenliKayit sahnesi sanity listesinde. tam sanity 299 PASS / 0 hata / 20 gece; 34 Python testi. İlk editör CA hatası izole test EditorSettings ile düzeltildi, paket baştan geçti; ilk log korunuyor. Sandbox için git çağırmayan kaynak/API denetimi, Python test fixture koşucusu ve tek sanity süreç kilidi eklendi. Asset gerekmedi; G envanteri kontrol edildi. Claude test bekliyor; yayın/ayna betikte.

## 9 Ekim 2026 — KRI-05 uygulama (Codex; Claude yönetimi)
Mevcut tek ölüm taraması/olenler üzerinden aynı gece raporuna cenaze seçimi: ücretsiz Toplu mezar veya en fazla6 erzak+6 kamu akçesiyle Cenaze töreni. Ölüm sayısı×3/tavan12 geçici moral kaybı iki gün sürer, yığılmaz; tören yeni kaybı yarıya indirir, gerçek kesinti makbuzuyla süre sonunda iade edilir. Tören en fazla6 yetişkinde yalnız bir gece üretim×0,9; salgın teması mevcut KRI-01 kapı/üç temas/iki vaka/aynı RNG yolundadır. Salgın toplu mezarı mevcut KRI-04 kirlet API'sini kullanır; normal kıtlık/donma mezarı kirletmez. Optional pending/aktif/bitmiş kayıt legacy güvenli; rapor/HUD/bilanço ve tek BoxMesh mezar güncellenir. Yeni helper/panel/görsel, birim ve gerçek ölüm→rapor seçimi→iki gün→GuvenliKayit sahnesi sanity listesinde. Tasarım design/gdd/cenaze-yasi.md; test kanıtı codex.md/Codex.md ve work/kri05/. KRI05-MEZAR asset envanterinde; asset üretilmedi/indirilmedi. ROADMAP `[/]` korunur; yalnız kanonik kopya, ayna/commit/push/.import değişikliği yok. Kapanış Claude Code incelemesindedir.

## 9 Ekim 2026 — KRI-03 uygulama (Codex; Claude yönetimi)
Mevcut Şifahanede çalışan CHR_003/008 veya adsız usta cerrah/otacı, bulaşıcı hastalık hasarına tek ×0,20 çarpan uygular; ölüm mevcut sağlık taramasında kalır. Mevcut reçeteden 1 afyon+1 su ile ilaç üretimi; bulaşıcı tedavide 1 ilaç/+25 sağlık, ilaçsız eski 2 erzak/+10 sağlık. Yanık/kış/salgın kotası ortaktır. Kart ve Şifahane bilgisi etkinlik/stoğu gösterir, gizli kimlik veya kuluçka açılmaz. Yeni HekimIlac/HekimIlacBilgisi + ince adaptörler, birim ve gerçek kart/reçete/gece/sabah/kayıt/karantina otomasyonu sanity listesinde. Tasarım: design/gdd/hekim-ilac.md; test kanıtı codex.md/Codex.md ve work/kri03/. İlaç ikonu mevcut ColorRect; KRI03-ILAC envanteri güncel, asset üretilmedi. ROADMAP `[/]` değiştirilmedi; kullanıcı talimatıyla yalnız kanonik kopya, ayna/commit/push/.import değişikliği yok.

## 9 Ekim 2026 — KRI-02 uygulama (Codex; Claude yönetimi)
Mevcut Şifahane içinde iki gecelik oyuncu karantinası; köylü kartından giriş/erken çıkış, iki yönde SaglikYoneticisi.temas_edebilir engeli ve otomatik dönüş. İş/ev ataması korunur, izolasyonda çalışma ve etkin nöbet durur. İşler Şifahane başına seviye1=2, seviye2–3=3, seviye4+=4 yer; giriş 1 erzak/kişisel moral −2, RNG çekilmez. Gizli kuluçkadan teşhis/etiket türetilmez; optional kayıt legacy güvenli. Yeni yardımcı/panel/rutin + ince adaptörler, birim ve gerçek kart/gece/sabah/kayıt otomasyonu, sanity sahne listesi. Tasarım: design/gdd/saglik-salgini.md; kanıt/güncel doğrulama: codex.md/Codex.md. Asset gerekmedi. ROADMAP `[/]`; kullanıcı talimatıyla yalnız kanonik kopya, commit/push/ayna/.import değişikliği yok.

## 9 Ekim 2026 — HAR-15 uygulama (Codex; Claude yönetimi)
Gerçek kapı/sur/devriye muhafızının stat/sağlığı üzerinden ağalıkta en çok20/100 canlı Güvenlik katkısı; mevcut gece temel nöbet payı çıkarılır. Tek `KervanKorumasi.guvenlik` adaptörü, yeni kayıt alanı/RNG yok; kervanda, zindanda ve yaralı kişi katkısız. Mevcut köylü kartında Güvenlik ve katkı, kiralama bilgi notunda yerel katkının kalkması görünür. Tasarım: design/gdd/savunma-guvenligi.md; birim ve gerçek UI testi, sanity sahne kaydı. Asset gerekmedi. ROADMAP `[/] (Codex)`; Claude kapanış incelemesini bekler. Kanonik kopya dışında yazım, commit/push ve `.import` değişikliği yapılmaz. Ayrıntılı test kanıtı codex.md/Codex.md.

## 9 Ekim 2026 — HAR-14 uygulama (Codex; Claude yönetimi)
Başarılı HAR-05 temizliği mevcut HAR-11 esnaf ağırlığına sonraki üç gün +1 (tavan3) verir; tek optional kayıt, mükerrer başarı koruması ve sınırlı yenileme. Mevcut uzman takvimi/kapı makbuzu korunur; HAR-13 normal ticaret yolcusunu ayrıca gösterir. Yeni helper/veri, minimal adaptörler, birim ve gerçek UI akış sahnesi; ayrıntı design/gdd/pusu-ticaret-akisi.md ve codex.md/Codex.md. Asset gerekmedi. ROADMAP `[/]`; bu görev yalnız kanonik kopyada, commit/push/ayna/`.import` yazımı olmadan teslim edilir. Aşağıdaki eski rapor tarihsel bağlamdır.

**Dal:** `claude/festive-volta-li1sfm` @ `de421a6` (origin ile eşit)
**Tarih:** 6 Ekim 2026 ~21:30 Europe/Istanbul
**Güncel talimat:** Değişiklikler iki yerel kopyada biriktirilir; Ahmet commit demeden stage/commit/push yapılmaz. Aşağıdaki önceki ortam raporu tarihsel bağlamdır.

---

## 1) Pull özeti (tam pull)

### Remote / yerel dallar
| Dal | Yerel HEAD | Remote | Not |
|---|---|---|---|
| `claude/festive-volta-li1sfm` (ana) | `de421a6` | eşit | FF: `5c56065` → `de421a6` (**3 commit**) |
| `claude/keen-cerf-42meo7` | `198397c` | eşit | Yeni commit yok |
| `cursor/chr-001-sati-4019` | `6401514` | eşit | FF 1 commit (`fd94690` → `6401514`) |

`git fetch --all --prune` yapıldı. Yedek klasör (`_import_yedek_*`) oluşturulmadı / yok.

### Festive'e gelen 3 commit
1. `3550088` — `d` — Köy HUD/hareket paketi: Cinzel font, `assets/ui/koy/*.svg`, `KaynakGostergesi` + `YapiKarti`, `KoyHalkHareketi` / `KoyRotasi`, QA kanıtları, `meshy_erisim.py`, `AGENTS.md` ekleri, `metinler.csv` HUD anahtarları.
2. `0f12879` — `d` — `AGENTS.md` genişleme + `CLAUDE.md` / `ReadmeGrok.md` küçük ekler.
3. `de421a6` — `docs: enforce automatic commits after development` — otomatik commit yetkisi notu; conflict marker temizliği.

### Diğer dal unique
- **keen:** festive'te olmayan Manor Lords / hayvan / HUD commitleri zaten önceki WIP'te (unstaged) birleştirilmiş; bu pull'da yeni remote commit yok.
- **chr-001:** `6401514` yalnızca `.meshy-api-key` ekler (API anahtarı; festive çalışma ağacına **alınmadı**, sadece local ref güncellendi).

### Pull sırası / WIP
1. CR/LF + festive+keen WIP → `stash -u`
2. `git merge --ff-only origin/claude/festive-volta-li1sfm`
3. Diğer local branch ref'leri remote'a hizalandı
4. `stash pop` → çakışmalar birleştirildi (her iki taraf korundu): `tema.gd`, `karakter_model.gd`, `koy_yonetim_sahnesi.gd`, `metinler.csv`
5. Festive `KaynakGostergesi` + WIP `KoyKaynakSeridi` ayrı dosyalarda tutuldu
6. Engelleyen tracked `.import` CR/LF temizlendi; commit yok

### Working tree (özet)
- HEAD festive ile sync.
- Unstaged WIP (festive+keen entegrasyon) duruyor: `koy_ekrani`, `koy_yonetim_sahnesi`, `karakter_model`, `oturum`, `tema`, `renkler`, `dunya3b`, `meshy_uret`, `metinler.csv`, session-logs.
- Untracked: Kenney/arayüz varlıkları, `koy_hud/*` WIP panelleri, `koy_sahnesi.gd` kalıntı, `koy/ai`, görsel arazi/atmosfer/dekor, `koy_kamerasi`, `OYUN_RAPORU.md`, vb.

---

## 2) OYUN_RAPORU güncellendi mi?

**Evet** — yol: repo kökü `OYUN_RAPORU.md` (untracked, commit edilmedi).
Tam yol: `C:\Users\Ahmet\Desktop\Cursor_All_DAta\Kapı_Muhafizi\OYUN_RAPORU.md`

---

## 3) Gemini 20 maddelik ROADMAP vs güncel kod

| # | Madde | Durum | Kanıt |
|---|---|---|---|
| 1 | Köy Yönetim Çekirdeği (KoyYonetimi + KoyYonetimSahnesi) | **VAR** | `src/koy/koy_yonetimi.gd` `KoyYonetimi`; `src/dunya/koy_yonetim_sahnesi.gd` `KoyYonetimSahnesi`; sinyaller `koy_ekrani.gd` (`devam_istendi`, `oturum_bitti`). Kalıntı: untracked `koy_sahnesi.gd` (ana yol değil). |
| 2 | koy_nufusu / nufus_yoneticisi demografi | **KISMİ** | `src/sistemler/koy_nufusu.gd` `KoyNufusu` var. `nufus_yoneticisi.gd` yok. |
| 3 | src/koy/binalar/ BinaTemel | **KISMİ** | `src/koy/binalar/` ve `BinaTemel` yok. Yerine `KoyBinasi` + `BinaKatalogu` + `BinaDekoratoru`. |
| 4 | gece_sonu() / gece_raporu Dictionary | **VAR** | `Oturum.gece_sonu() -> Dictionary`; dönüşte `rapor` anahtarı. Ayrı `gece_raporu` adı yok. |
| 5 | Kapı diyalog + tansiyon 0–10, diyalog_yoneticisi.gd | **KISMİ** | `data/diyalog/diyalog_01_20.json` + Oturum düzleştirme. `diyalog_yoneticisi.gd` yok. Tansiyon yalnız `karakterler/CHR_*.md` tasarımında. |
| 6 | Ipucu/Clue_* / ipucu_yoneticisi.gd | **YOK** | Yönetici dosyası yok; `Clue_*` yalnız MD'lerde. UI `ipucu` Label'ları yardım metni. |
| 7 | Karar matrisi dörtlü / karar_uygulayici.gd | **KISMİ** | `karar_uygulayici.gd` yok. Mantık: `Oturum.karar_ver` — kabul / harc / rusvet / kisla. |
| 8 | NPC kuyruk spawn turn offsets | **VAR** | `KapiEkrani._kuyruk` + `KapiSahnesi.kuyruk_doldur`; `i * ILERLEME_GECIKMESI` (0.35s). |
| 9 | karakter_model + _klip_onbellek + kur/yuru | **VAR** | `karakter_model.gd`: `kur`, `yuru`, `_klip_onbellek`; ayrıca `yurume_oynat` / `yurumeyi_durdur`. |
| 10 | Dunya3B, koy_kamerasi.gd | **VAR** | `dunya3b.gd` `Dunya3B`; `koy_kamerasi.gd` `KoyKamerasi`. |
| 11 | cevre_yoneticisi.gd meşale/ışık | **KISMİ** | `cevre_yoneticisi.gd` yok. `Dunya3B.mesale_kur(...)` var. |
| 12 | HUD KoyKaynakSeridi / KaynakKarti | **KISMİ** | Festive `KaynakGostergesi` + `YapiKarti`; WIP `KoyKaynakSeridi`. `KaynakKarti` adı yok. |
| 13 | Zaman hızı UI vs mantıksal tur | **VAR** | `ZamanKontrol` + `Engine.time_scale`; ekonomi `_geceye_gec` ile ayrı. |
| 14 | oturum koy_akce vs muhafiz_akce | **YOK** | Bu alan adları yok. Tek `akce` (`KoyYonetimi` / `Oturum.akce`). |
| 15 | guvenli_kayit KAYIT_SURUMU migration | **KISMİ** | `GuvenliKayit` var (tmp/bak). `KAYIT_SURUMU := 2` — eşleşmezse red; adım adım migration yok. |
| 16 | ses.gd _klip_onbellek dinamik audio | **KISMİ** | `ses.gd` kendi `_onbellek` ile yükler; `_klip_onbellek` `KarakterModel`'de (Ses clear eder). |
| 17 | metinler.csv yerelleştirme MISSING_KEY | **KISMİ** | `metinler.csv` var. `MISSING_KEY` string yok; `Katalog._anahtar_dogrula` eksikleri listeler. |
| 18 | otomatik_oyuncu.gd headless 20 tur | **KISMİ** | `tests/oto/otomatik_oyuncu.gd` + headless atlama var; sabit 20 tur yok. |
| 19 | Düşük donanım / memory_free | **YOK** | `src/` içinde yok. |
| 20 | tools/sanity_check.py veya .sh | **YOK** | `tools/` altında `sanity_check` yok. |

**AGENTS.md:** **VAR** (repo kökü; pull ile güncellendi).

---

## 4) Kısa özet (Gemini)

| Durum | Adet | Maddeler |
|---|---|---|
| **VAR** | 6 | 1, 4, 8, 9, 10, 13 |
| **KISMİ** | 10 | 2, 3, 5, 7, 11, 12, 15, 16, 17, 18 |
| **YOK** | 4 | 6, 14, 19, 20 |

AGENTS.md ayrıca **VAR** (20 maddeden bağımsız).

### Gemini'nin abarttığı noktalar
- İsimli dosya enflasyonu: `diyalog_yoneticisi`, `ipucu_yoneticisi`, `karar_uygulayici`, `cevre_yoneticisi`, `BinaTemel`, `nufus_yoneticisi`, `KaynakKarti`, `sanity_check` — çoğu yok veya farklı adla mevcut.
- Tansiyon/Clue sistemi MD'lerde dolu; **koda bağlı değil**.
- `ses._klip_onbellek` ve `MISSING_KEY` birebir yok (benzer mekanizma farklı isimle var).
- `koy_akce` / `muhafiz_akce` ayrımı yok.
- "20 tur headless" abartı; otomatik oyuncu var, tur sayısı sabit değil.
- `memory_free` yok.

### Eksik kalan öncelikler
1. Diyalog runtime: tansiyon 0–10 + Clue/ipucu motorunu tasarım MD'lerinden koda bağlamak.
2. Karar katmanı: `karar_uygulayici` ayırmak veya `karar_ver` dörtlüsünü net dokümante etmek.
3. Kayıt migration: `KAYIT_SURUMU` için gerçek yükseltme yolu.
4. `sanity_check` + isteğe bağlı düşük donanım yolu.
5. Bina maddesini `KoyBinasi`/`BinaKatalogu` ile hizalamak veya `BinaTemel` eklemek.
6. `koy_sahnesi.gd` kalıntısını ana yola sokmama (AGENTS).

---

## Pull sonrası festive yenilikleri (diskte)

- `KaynakGostergesi`, `YapiKarti`
- `KoyHalkHareketi`, `KoyRotasi`
- `assets/ui/koy/*`, Cinzel, `data/koy_hareket.json`
- QA `production/qa/evidence/koy-hud/`
- Testler: `koy_hud_kontrol`, `koy_hareket_kontrol`, `koy_rotasi` unit

WIP birleşimi: `halk_hareketi` + `_hayvanlar`/`_dekor`/`_gorunum` aynı `KoyYonetimSahnesi` içinde.

---

## Yenilik notu — ROADMAP.md

**Eklendi:** repo köküne ROADMAP.md (nihai Master Yol Haritası).
Kapsam: Bölüm 0–12 + Bölüm 2.5 (KVR) + SYS-09 anahtar standardı (replik/seçenek/heybe CSV isimlendirme).


---

## Yenilik notu — codex.md ajan günlüğü kuralı

**Eklendi:** `AGENTS.md` içine «Codex çalışma günlüğü ve ROADMAP işaretleme» kuralı (Muharrir hariç tüm ajanlar).
**Klasör:** `codex.md/` (klasör adı tam olarak `codex.md`); örnek rapor: `codex.md/Muharrir.md`.
Her commit/pull sonrası ajan kendini tanıtır, durum/plan yazar; ROADMAP’te kapanan adımları işaretler `(ajan)`.

---

## Yenilik notu — Claude / Codex / Gemini günlükleri

**Eklendi:** `CLAUDE.md` durum bölümü, `GEMINI.md`, `codex.md/Codex.md`.
Üç model için tanıt + durum + commit/pull sonrası güncelleme + ROADMAP `(Claude|Codex|Gemini)` işareti.
AGENTS yönlendirme notu: Claude→CLAUDE.md, Codex→codex.md/, Gemini→GEMINI.md; Muharrir kural dışı (isteğe bağlı).


## Codex — KVR-01 (6 Ekim 2026)

KarakterVerisi: entity_id, ad, sinif, fraksiyon, en_erken_tur sözleşmesi; eski id/en_erken_gece adaptörleri korunuyor. KVR Resource roundtrip ve mevcut 30 karakter regresyon testi başarılı.

Sıradaki: KVR-02. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-02 (6 Ekim 2026)

Şecere ve gündüz/gece davranışı kaynak anahtarlarıyla Resource alanlarına bağlandı; kayıt/yükleme ve veri izolasyonu testi geçti.

Sıradaki: KVR-03. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-03 (6 Ekim 2026)

obje_1/obje_2 sözlükleri ve StringName ipucu erişim adaptörü eklendi; iki ipucu roundtrip ve geçersiz nesne testleri geçti.

Sıradaki: KVR-04. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-04 (6 Ekim 2026)

Görsel hata ipucu, başlangıç tansiyonu ve poz anahtarları eklendi; 3/4 ve 7/8 eşikleri ile özelleştirilmiş animasyon Resource testi geçti.

Sıradaki: KVR-05. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-05 (6 Ekim 2026)

Düğüm/seçenek sözleşmesi, SYS-09 uyumlu metin anahtarları ve hedef/delta doğrulaması eklendi; kaynak izolasyonu ve bozuk zincir testleri geçti. CSV ve KAP-01 değiştirilmedi.

Sıradaki: KVR-06. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-06 (6 Ekim 2026)

Dört standart Flag sözlüğü ve sorgu başına izole kopya eklendi; bool tip/eksik/yabancı bayrak ve izolasyon testleri geçti.

Sıradaki: KVR-07. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-07 (6 Ekim 2026)

Beş kararın beş stat etkisi, kişisel akçe ve eşya alanları eklendi; eski bar API korunarak tip ve rüşvet ayrımı testleri geçti.

Sıradaki: KVR-08. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-08 (6 Ekim 2026)

Tipli gecikmeli olay dizisi ve pozitif tur/bina/olay/stat doğrulaması eklendi; negatif debuff roundtrip ve bozuk olay testleri geçti.

Sıradaki: KVR-09. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-09 (6 Ekim 2026)

Dört karar spawn sözlüğü ve kanonik CHR kimliği/pozitif offset doğrulaması eklendi; zincir roundtrip ve geçersiz veri testleri geçti.

Sıradaki: KVR-10. Yerel çalışma; commit/push yapılmadı.


## Codex — KVR-10 (6 Ekim 2026)

CHR derleyicisi 30 sayfayı doğrulayıp ayrı chr_runtime kaynakları üretiyor; 5 Python testi, 30 Resource kabul testi ve headless import geçti. Kaynak başlangıç tansiyonu 1–3 korunuyor; 93 harici spawn ID henüz kaynak sayfası olmayan referans olarak raporlanıyor. CSV/JSON kilidine dokunulmadı.

Sıradaki: KAP-04. Yerel çalışma; commit/push yapılmadı.


## Codex — KAP-04 (6 Ekim 2026)

CHR ziyaretine ayrı sorgu hafızası ve nişan inceleme paneli bağlandı; gerçek düğme tıklaması, tekrarlı inceleme ve ziyaret izolasyonu testi geçti. Mevcut heybe/JSON akışı korunuyor.

Sıradaki: KAP-05. Yerel çalışma; commit/push yapılmadı.


## Codex — KAP-05 (6 Ekim 2026)

Yük/gizli bölme eylemi ayrı ipucu üretiyor; nişanla karışmıyor ve geçersiz indeks reddediliyor. Panel inceleme sırasında alttaki ekranın tıklamalarını engelliyor; UI testi geçti.

Sıradaki: KAP-06. Yerel çalışma; commit/push yapılmadı.


## Codex — KAP-06 (6 Ekim 2026)

2D portre tıklaması kaynak fiziksel iz açıklamasını ve görsel ipucunu açıyor; mevcut portre dosyası yeniden kullanılıyor. Üç ipucunun bağımsızlığı ve tekrarlı inceleme testleri geçti.

Sıradaki: KAP-07. Yerel çalışma; commit/push yapılmadı.


## Codex — KAP-07 (6 Ekim 2026)

CHR diyalog paneli eklendi; kanıt seçeneği UI ve model katmanında kilitleniyor, herhangi bir geçerli ipucuyla açılıp parlıyor. Kaynak dallar/flaglar ve sessiz koşullu düğümler yürütülüyor; kilit, UI açılma ve sır çözme testleri geçti.

Sıradaki: KAP-08. Yerel çalışma; commit/push yapılmadı.


## Codex — KAP-08 (6 Ekim 2026)

Tansiyon 8 panik/Flag_Kilitlendi oluşturuyor, kabul ve harç kapanıyor; yalnız zorunlu ret/kışla/rüşvet kalıyor. UI ve Oturum API engeli ile duygu adaptörü eklendi; eşik, kalıcılık ve yan etkisiz ret testleri geçti.

Sıradaki: KAP-09. Yerel çalışma; commit/push yapılmadı.


## Codex — KAP-09 (6 Ekim 2026)

Blöf/ikna olasılığı ayrı Resource kurallarında; tecrübe artırıyor, tansiyon düşürüyor. Denenmiş seçenek yeniden zar atamaz; başarısızlık tansiyon/panik doğuruyor. Deterministik zar, tecrübe ve başarısızlık testleri geçti; tecrübe kayıtla korunuyor.

Sıradaki: KAP-10. Yerel çalışma; commit/push yapılmadı.


## Codex — KAP-10 (6 Ekim 2026)

Replik başında özgün kısa foley ve konuşma animasyonu tetikleniyor; metal/ferman/bebek/kabza/deri/sikke sesleri üretildi. Panel yenilemesi sesi tekrarlamaz; ses dosyaları, eşleme ve tekrar engeli testi geçti.

Sıradaki: EKO-01. Yerel çalışma; commit/push yapılmadı.


## Codex — EKO-01 (6 Ekim 2026)

Kamu/kişisel kasa ayrıldı; eski akce kamu aliası olarak kaldı. Rüşvet ve eşyası muhafıza, el koyma/harç köye gidiyor; şüpheli rüşvetin asayiş etkisi korunuyor. Çift kasa/JSON roundtrip, heybe ve kapı karar testleri geçti.

Sıradaki: SYS-01. Yerel çalışma; commit/push yapılmadı.


## Codex — SYS-01 (6 Ekim 2026)

v2 kayıtları v3 çift kasa/mevsim/yeni bina alanlarına derin kopyada göç ediyor; köy/kadro/RNG korunuyor. İdempotent göç, eski JSON yükleme ve bozuk/gelecek sürüm reddi testleri geçti. Köy içermeyen eski v1 biçimi tahmini dönüşüm yerine güvenle reddediliyor.

Sıradaki: SYS-02. Yerel çalışma; commit/push yapılmadı.


## Codex — SYS-02 (6 Ekim 2026)

Ana kayıt doğrulanmış tmp üzerinden değişiyor; yedek de bak.tmp ile atomik güncelleniyor. Yarım tmp, bozuk ana dosya ve başarısız yedek rename ana kaydı koruyor. Atomik kayıt, köy yönetimi ve headless import testleri geçti; KayitDeposu aynı güvenli APIye bağlandı.

Sıradaki: Son entegrasyon doğrulaması. Yerel çalışma; commit/push yapılmadı.


## Codex — öncelik paketi son doğrulaması

20 madde kapandı (KVR-01…10, KAP-04…10, EKO-01, SYS-01/02). 15 Godot birim testi + 5 Python testi ve gerçek kapı UI senaryosu geçti. CHR tansiyon 1–3 kararı uygulandı; kaynakta 1 olan beş karakter aynen kaldı. Festive 52cecad docs pull ve ROADMAP uzantıları korundu. CHR UI metinlerinden dahili Clue/Flag kimlikleri ayrıldı; çözülen sır eski köy bayraklarına aktarılıyor.

KVR karar/gecikmeli olay/spawn maddeleri veri şeması kapsamındadır; takip NPC sayfalarının 93 harici kimliği ve gece olaylarının uygulanması ilerleyen runtime paketlerine aittir. Teknik sınırlar: design/technical/chr-runtime.md. Commit/push yapılmadı.


## Codex — SYS-03 (6 Ekim 2026)

Tansiyon 0–3 ney/kopuz, 4–7 yaylı ve 8–10 kudüm/davul temalı özgün üç müzik katmanı eklendi. Eşikler 0.7 saniyede geçiyor; aynı eşik döngüyü yeniden başlatmıyor. Çıkışta sesler duruyor; müzik katmanı ve gerçek kapı UI testleri geçti.

Sıradaki: SYS-04. Yerel çalışma; commit/push yapılmadı.


## Codex — SYS-04 (6 Ekim 2026)

Gündüz çekiç/koyun/su, gece meşale/kurt/baykuş temalı özgün döngüler Ambiance→Efekt bus ile bağlandı. Köyün gece fazı sesi değiştiriyor; çıkışta bus geri dönüyor. Faz/idempotent geçiş ve gerçek köy UI/ses kapanışı testleri geçti.

Sıradaki: SYS-05. Yerel çalışma; commit/push yapılmadı.


## Codex — SYS-05 (6 Ekim 2026)

Ses.oynat bool API ve optional autoload adaptörü eklendi; eski cal korunuyor. Eksik/null dosya, hazır olmayan havuz, bozuk havuz indeksi ve döngü oynatıcısı güvenle atlanıyor. Yeni güvenli ses ve mevcut ses regresyon testleri geçti.

Sıradaki: SYS-06. Yerel çalışma; commit/push yapılmadı.


## Codex — SYS-06 (6 Ekim 2026)

tools/sanity_check.py tek komutta CHR/Python/headless import, 18 Godot birim testi ve 2 izole UI sahnesini çalıştırıyor. Sıfır çıkış koduyla Script Error, eksik tamamlanma işareti veya timeout başarı sayılmıyor; timeout yalnız kendi süreç ağacını kapatıyor. Tam koşu: 0 başarısız.

Sıradaki: SYS-07. Yerel çalışma; commit/push yapılmadı.


## Codex — SYS-07 (6 Ekim 2026)

Headless import tarayıcısı hata mesajlarını res://dosya ve satır bilgisiyle JSON/log raporuna çıkarıyor. Script Error ve yükleme hatası süreç 0 olsa da başarısız; warning ayrı tutuluyor. Çoklu tanı/path testi ve gerçek headless tarama geçti.

Sıradaki: SYS-08. Yerel çalışma; commit/push yapılmadı.


## Codex — SYS-08 (6 Ekim 2026)

Korumalı kur/yuru/gece_sonu, sinyal payloadları, akce/kayıt sürümü ve klip önbelleği Git tabanına karşı doğrulanıyor. Silme/tip/imza değişimi reddedilir; biçim ve sürüm değeri değişimi serbest. 4 denetçi testi ve gerçek API taraması geçti; sanity komutuna bağlandı.

Sıradaki: SYS-10. Yerel çalışma; commit/push yapılmadı.


## Codex — SYS-10 (6 Ekim 2026)

İzole model koşusu tam 20 geceyi, her gece JSON kayıt roundtrip ve bellek ölçümünü doğruladı; mevcut otomatik oyuncuya yalnız ortam değişkeni adaptörü eklendi. Tam sanity koşusu: 18 Godot birim testi, 3 kabul/duman sahnesi ve Python kontrolleri başarılı; gerçek kullanıcı kayıtları korunur.

Sıradaki: SYS-15. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — SYS-15 (6 Ekim 2026)

DUMAN_TESTI_20 modu sabit 20 iterasyon çalışır ve hem gece hem gün 20 olmadan başarılı çıkmaz. SYS-10 ile aynı doğrulanmış pakettir; normal otomatik oyuncu modu korunur.

Sıradaki: SYS-14. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — SYS-14 (6 Ekim 2026)

Göç motoru açık _v2_v3 adımı ve N→N+1 döngüsüyle ilerliyor; sürüm atlaması/kesirli sürüm güvenle reddedilir. Kişisel alanların korunması, derin kopya, idempotent yükleme ve 20 gecelik JSON dönüşüm testi geçti.

Sıradaki: KVR-12. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — KVR-12 (6 Ekim 2026)

CHR bina adı sözlüğü tüm 30 sayfanın gecikmeli hedeflerini katalog türlerine eşliyor; birleşik Ağıl/Ahır iki hedef olarak korunur. Yeni CHR türleri inşa/üretim uygulaması gelene kadar kurulamaz; mevcut 8 yapı verisi aynen kaldı. Bina sözlüğü, köy regresyonu ve headless script taraması geçti.

Sıradaki: KVR-13. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — KVR-13 (6 Ekim 2026)

Runtime tansiyonu doğrudan yazım dahil 0–10 sınırında; karar anlık beş stat kopyaları ve koşullu varyantlar −4…+4 sınırında. Kaynak Resource ve kişisel kasa tutarları değişmez. Sınır, sorgu/panik, çift kasa ve headless script testleri geçti.

Sıradaki: KVR-14. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.

---

## Yenilik notu — Gemini döngü 1–7 ROADMAP genişletmesi

**Güncellendi:** ROADMAP.md — Gemini döngü 1–7 birikimi (2026-10-06 Europe/Istanbul).
- Durum: KAP-01 [x]; KVR-04 başlangıç tansiyonu **1–3**; KVR-09 [/] (NPC kuyruk runtime; CHR okuma kaldı); EKO-09 [ ] BEKLEMEDE; SYS-01/10 kısmi + satır kanıtsız uyarısı (tam [x] yok).
- Örtüşme: KAP-15≡BUG-02; BUG-07≡SYS-09; ODA-02≡EKO-01/EKO-11.
- Yeni: KAP/KVR/EKO/SYS/BUG/CAS/ODA **+11…15** (taslak hedef yollar notlu).
- WIP (festive+keen) bu committe **yok**.

---

## Yenilik notu — Gemini döngü 8–10 ROADMAP genişletmesi

**Güncellendi:** ROADMAP.md — Gemini döngü 8–10 birikimi (2026-10-06 Europe/Istanbul).
- Yeni: MEV/HAR/KRI **+11…15** (taslak hedef yollar notlu).
- Örtüşme: MEV-02≡EKO-09 / MEV-11; KRI-14↔KRI-06; KRI-15↔KRI-03.
- HAR-15 [ ] BEKLEMEDE — "kodda var" geri çekildi (formül kanıtsız/taslak).
- KRI (Gemini gerçek çıktı): teşhis ibresi, açlık–sağlık çapraz, yatak/triyaj, nöbetçi ambar, şifalı ot toplama.
- WIP (festive+keen) bu committe **yok**.


## Codex — KVR-14 (6 Ekim 2026)

Null kaynak, eksik/bozuk düğüm, seçenek, bayrak, nesne, animasyon ve karar alanları kaynak verisi değiştirilmeden güvenle okunuyor. Bozuk geçiş/eşya/kasa alanları eylem üretmez; boş profil karar ekranına izin verir. Tam sanity ve ek fallback/çift kasa regresyonu geçti.

Sıradaki: KVR-15. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — KVR-15 (6 Ekim 2026)

KarakterVerisi.dogrula ve hata listesi 30 derlenmiş profili yüklemede denetliyor: CHR kimliği, başlangıç tansiyonu 1–3 ve karar/varyant stat tipleri. Geçersiz kaynak Gelen adaptöründe sorguya bağlanmıyor; eski katalog korunur. 30 profil, kaynak 1 değerleri, bozuk profil, sorgu ve headless testleri geçti.

Sıradaki: KAP-11. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — KAP-11 (6 Ekim 2026)

IpucuYoneticisi ziyaret başına oturumdan bağımsız Clue kaydı sunuyor; mükerrer kayıt/sinyal, boş anahtar ve Flag reddedilir. ChrSorgusu inceleme adaptörleri bu servisi kullanır; dışa verilen sözlük kopyadır. Servis, gerçek sorgu/UI ve headless testleri geçti.

Sıradaki: KAP-12. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — KAP-12 (6 Ekim 2026)

0–10 canlı tansiyon barı Sakin/Gergin/Panik eşik renkleriyle sorgu sinyaline bağlandı; kalıcı kabul kilidi açıklanıyor. Eşik, renk, değer clamp ve sahne çıkışı testleri geçti; gerçek kapı UI headless ve native görüntü kontrolü tamamlandı.

Sıradaki: KAP-13. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — KAP-13 (6 Ekim 2026)

Panikte Kabul düğmesi disabled olarak görünür ve gerekçesini gösterir; yalnız ret/kışla/rüşvet etkin kalır. Düğme/kısayol onay yolu ve doğrudan karar API'si kabulü yan etkisiz engeller. Gerçek kapı UI kabul testi ve korumalı API denetimi geçti.

Sıradaki: KAP-14. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — KAP-14 (6 Ekim 2026)

Nişan ve yük tıklaması kaynak fiziksel açıklamasını ayrı modal karta açıyor; alttaki girdi durur ve kapatma sorguya döner. Mevcut heybe akışı ve başka ajanın dosyaları korunur. Nişan/yük kartı, gerçek kapı native görüntü ve headless tarama testleri geçti.

Sıradaki: BUG-02. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.

## Codex — Son paket doğrulaması (6 Ekim 2026)

24 Godot birim testi, iki gerçek UI kabul sahnesi ve sabit 20 gece duman koşusu geçti; Python ve korumalı API kontrolleri başarılı. KVR-04 başlangıç sözleşmesi 1–3; CHR_022/024/026/028/030 değerleri 1 korunur. Geliştirmeler PR #3’te, iki yerel kopya eşit. Sıradaki BUG-02/KAP-15 kuyruk senkronu inceleniyor.


## Codex — BUG-02 (6 Ekim 2026)

Sıra atlama kabulünde aynı Gelen ve model erase/push_front ile birlikte öne taşınır, model doğrudan kapı çizgisine yürür. Tekrarlı model adları indeksle taşınır; rüşvet kişisel keseye gider. En az iki kişi koşulu eklendi; gerçek 3D sıra atlama, ret, kasa ve mevcut kuyruk regresyonu geçti.

Sıradaki: KAP-15. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — KAP-15 (6 Ekim 2026)

BUG-02 ile aynı doğrulanmış entegrasyon paketi: gece listesi ve model kuyruğu eşleşir, öne alınan nesne kapıda yeniden yaratılmaz. Yeni gerçek sahne testi sanity paketine bağlandı; korumalı API denetimi geçti.

Sıradaki: BUG-04. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — BUG-04 (6 Ekim 2026)

Kapı noktasal gölge atlası en çok 2048; meşale ışık/gölge mesafe sönümü renderer üzerinden ayarlanır, kare başına uzaklık taraması eklenmez. Düşük kalite ve sahne açıkken değişen tercihler korunur; son kapı kapanınca atlas geri döner. Profil/çoklu sahne/ayar testleri, native kapı görüntüsü ve korumalı API denetimi geçti.

Sıradaki: BUG-05. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — BUG-05 (6 Ekim 2026)

HUD yalnız görünür aktif uyarı varken işlenir; uyarısız/oturumsuz/gizli HUD set_process(false) ile uyur ve değişimde uyanır. El eşyasının yalnız delta kopyalayan boş _process callbacki kaldırıldı; skeleton_updated ve Node kare süresi kullanılır. Uyanma/gizlenme/renk sıfırlama, kapı/köy UI ve API testleri geçti.

Sıradaki: BUG-06. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — BUG-06 (6 Ekim 2026)

Mevcut queue_free akışında sızıntı üretilemedi: gerçek Meshy karakterleriyle 6 kabul/ret rotası ve rota ortasında sahne değişimi sonunda model silindi, orphan sayısı 0 kaldı. Bu lifecycle kontrolü sanity paketine eklendi; üretim akışı gereksiz yeniden yazılmadı.

Sıradaki: BUG-08. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — BUG-08 (6 Ekim 2026)

Köy ekranı gece hesaplaşmasını ekran başına tek kilitle yürütür; düğme disabled olur ve hız 1x kalır. 2x başlangıçta tekrar sinyal/metot çağrısı gün, tüketim, kasa veya RNGyi değiştirmedi; rapor kartı korunur. Gerçek üç köylülü UI, headless ve API testleri geçti.

Sıradaki: BUG-11. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — BUG-11 (6 Ekim 2026)

BUG-08 ile aynı doğrulanmış koruma: tek geçiş kilidi + disabled gece düğmesi + rapor boyunca 1x. Yeni köy ekranı kendi kilidini alır; Oturum.gece_sonu simülasyon API imzası ve akışı değişmedi.

Sıradaki: BUG-09. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — BUG-09 (6 Ekim 2026)

Eksik/silinmiş klip, boş veya silinen AnimationPlayer güvenle atlanır; gerçek idle (adlı kitaplık dahil) bulunur, idle yoksa ilk pozda durulur. Geçerli klip ve kur/yuru APIleri korunur. Fallback, gerçek Meshy ayrılış/orphan, headless ve API testleri geçti.

Sıradaki: BUG-12. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.


## Codex — BUG-12 (6 Ekim 2026)

BUG-09 ile aynı koruma: klip eşlemesi has_animation ile doğrulanır; eksik dosya negatif önbelleğe alınır, bozuk cache değeri Animation olarak dönmez. _klip_onbellek adı/API korunur ve eksik hareket idle fallbacke gider.

Sıradaki: BUG-10. İlgili kontroller ve yerel eşitleme sonrası otomatik commit/push uygulanır.
---

## Yenilik notu — Gemini döngü 11–15 ROADMAP genişletmesi

**Güncellendi:** ROADMAP.md — Gemini döngü 11–15 birikimi (2026-10-07 Europe/Istanbul).
- Yeni: ADM/TUC/UZM/ANI **+11…15** ve SYS-16…20 (taslak hedef yollar notlu); hepsi `[ ]` BEKLEMEDE.
- UZM-15: Gemini A örtüşme notu — Bölüm 5 ANI atama önizlemesi ile birleştir/adaptör; ID silinmedi.
- Örtüşme: ANI-04↔EKO-03, ANI-08↔UZM-01..05; TUC↔EKO-01/EKO-11 çift kasa; SYS-18↔KVR-06.
- Ahmet kararı: **15’te duruldu** — tur 16 YOK.
- WIP (festive+keen) bu committe **yok**.


## Codex — BUG-10 (7 Ekim 2026)

Grafik ayarlarına Normal/Düşük profil ve %50–100 bağımsız 3B ölçek eklendi; ana/alt viewport canlı güncellenir, 2B arayüz ölçeği korunur. Düşük mod CPU/GPU partikülleri ve gerçek shader alev/duman katmanlarını kapatır; normalde asıl emisyon/katmanlar döner, gündüz görünürlüğü korunur. Geç ekleme, disk roundtrip, UI seçim/varsayılan ve bağlantı temizliği testleri geçti; native ayar ekranı görüntüsü kontrol edildi.

Sıradaki: BUG-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — BUG-13 (7 Ekim 2026)

Gerçek kapı sahnesinde kuyruk tweeni ile karar dönüşü çakışınca FOV 46 yerine 28 kalıyordu; yeniden üretildi. Kamera geçişlerinin tek sahibi son istekte eski tween/adımları iptal eder, iptal edilen await askıda kalmaz; kuyruk 28, karar 37 ve normal 46 hedefleri korunur. Çakışma, geri dönüş, bakış hedefi, sahne kapanışı ve korumalı API testleri geçti. BUG-10 sonrası tam sanity: 0 başarısız.

Sıradaki: BUG-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — BUG-14 (7 Ekim 2026)

Sahne geçişinde kısa ses havuzu stop/stream=null ile temizlenir, sıra sıfırlanır ve ses cache referansları bırakılır; sabit altı oynatıcı yeniden kullanılır. Bitmiş efekt streami bırakılır; çalan yeni efekt, müzik ve ortam döngüleri korunur. Sekiz geçiş, havuz boyutu, yeniden kullanım ve referans temizliği testi ile headless import geçti.

Sıradaki: SYS-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — SYS-13 (7 Ekim 2026)

Düşük grafik profiline memory_free adaptörü bağlandı; sahne girişinde/profil değişiminde statik model, malzeme, klip, şekil ve sanat cache referansları bırakılır. Yalnız cachete tutulan Resource serbest kalır; aktif gerçek Meshy karakterinin animasyonları/malzeme kaynakları korunur ve sonraki model yüklemesi çalışır. Tekrarlı temizlik, zayıf referans, canlı model ve grafik regresyon testleri geçti; ölçülmemiş RAM/VRAM tasarrufu miktarı iddia edilmiyor.

Sıradaki: BUG-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — son doğrulama (7 Ekim 2026)

BUG-10 sonrası tam sanity 0 başarısız; sonraki kamera/ses/bellek değişiklikleri kendi testleri, gerçek sıra atlama ve Meshy karakter ömrü (orphan=0), final headless import ve API denetimi ile doğrulandı. Son kullanıcı talimatı: Ahmet commit demeden stage/commit/push yok. BUG-15 başka ajanın aktif heybe paketiyle çakıştığı için açık bırakıldı; BUG-01 giriş yüklemeleri incelemesi sıradaki iştir.


## Codex — BUG-01 (7 Ekim 2026)

Menü/kapı font, model, PBR doku ve shader kaynakları en çok dört load_threaded_request ile hazırlanır; get yalnız LOADED durumunda çağrılır. Gece kuyruğunun gerçek model/klipleri ayrı batch alır; yükleme katmanı girdiyi engeller, sahne ilk iki çizimi örtü altında yapar ve batch referansları sonra bırakılır. Eksik/mükerrer dosya, ana kare döngüsü, gerçek Ana menü→kapı, native görüntü/kapanış, 20 gece ve tam sanity kontrolleri geçti (0 başarısız). Bu optimizasyon her GPUda sıfır takılma/FPS artışı garantisi değildir; kapanışta silinen kesme örtüsü erişimi de korundu.

Sıradaki: ADM-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-01 (7 Ekim 2026)

Global AdminHud CanvasLayer F1/~ ile açılır, ESC ile kapanır; oyun pause/hızını değiştirmez. Kapalıyken işlem yapmaz; açıkken oturum günü ve iki kasayı okur, yardim/durum/temizle komutları ile 100 satır sınırlı geçmiş sunar. Tuş tekrarı, klavye odağı, kare ilerleme, gerçek menü→kapı kalıcılığı, native görüntü/kapanış ve API testleri geçti. BUG-01 sonrası tam sanity 0 başarısız; ilk GPU pipeline hazırlığı için örtü altında iki çizim adımı ve ilgili geçiş testi de doğrulandı.

Sıradaki: ADM-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-02 (7 Ekim 2026)

Konsola Kapıyı bitir→Köy düğmesi ve ayrı atlama adaptörü eklendi. Aktif/bekleyen tekil ziyaretler gerçek Oturum.karar_ver ile rastgele kabul/ret alır; panik kabul edilmez, sonuc uygulanmış Gelen referansı tekrar sayılmaz. Gerçek Ana._koye_git güvenli kayıt ve KoyYonetimSahnesi akışını kullanır; gün/gece tüketimi değişmez. Düğme, aynı nesne tekrarları, karar animasyonu sırasında atlama, tekrar engeli, test slotu, native köy görüntüsü ve API kontrolleri geçti.

Sıradaki: ADM-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-03 (7 Ekim 2026)

Konsola +1/+5/+10 gün gece-sonu kontrolü ve ayrı ZamanMakinesi eklendi. Her gece gerçek üretim/tüketim/kadro APIleri çalışır, raporlar tutulur; olaylar geçerli seçeneklerden rastgele çözülür, mini oyun simülasyonu 0 puan alır. Terminal sonuçta veya geçerli olay seçeneği kalmadığında gerçek ilerleme sayısıyla durur; son/olay ekranı korunur. 1/5/10 doğrudan gece çağrılarıyla tüm kayıt/RNG eşitliği, toplam 16 gün gerçek düğme/kayıt, 2x hız, rapor kilidi, terminal/pending UI ve native görüntü testleri geçti.

Sıradaki: ADM-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-04 (7 Ekim 2026)

İki kasa ve gıda/odun/taş/demir için sayısal artı/eksi enjektör eklendi; kapasite ve sıfır sınırları korunur. Ahmet kararıyla beş stat mevcut modele eşlendi: Refah=kamu akçesi (alias), Erzak=gıda (alias), Güvenlik=100−asayiş riski; Moral/Sağlık her köylüye sınırlı delta, arayüzde ortalama. Boş köyde sahte değer yazılmaz; rapor/olay kilidi ve gerçek güvenli kayıt kullanılır. Model, gerçek düğme/SpinBox girişi, kayıt roundtrip, headless/native ve korumalı API kontrolleri geçti; native panel incelendi. Metin odağında köy kamera kısayolları durur, atmosfer işlemeye devam eder.

Sıradaki: ADM-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-05 (7 Ekim 2026)

Global konsola katalog kimliklerinden NPC seçici eklendi; CHR_001–030 çağrılabilir. Yeni Gelen kuyruğun önüne alınır, zaten bekleyen kişi referansı taşınır; aktif sorgu/model, eski sıra, ziyaret/karar/gün/RNG korunur. Gerçek 3B kuyruk APIsi kullanılır; yükleme/heybe/karar animasyonu sırasında çağrı kilitli. Gezgin tüccar TUC-01 uygulaması gelene kadar açıklamayla devre dışı. Gerçek düğme, 30 kimlik, tekrar/taşıma, model eşleşmesi, modelin kapıda yeniden kullanılması, headless/native ve yükleme sırasında sahne kapanışı kontrolleri geçti. Kapanış testinin bulduğu yükleme etiketi callbacki WeakRef ile düzeltildi; varlık regresyonu geçti. ADM-04 tam sanity: 0 başarısız.

Sıradaki: ADM-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-06 (7 Ekim 2026)

Global Flag/Clue denetçisi aktif CHR ziyaretinin tanımlı Flag anahtarlarını açıp kapatır; Clue kayıtları canlı salt okunur listelenir. CHR Resource, diğer ziyaret ve kilitli JSON diyalog motoru değişmez; bu geçici ziyaret durumu kayda kalıcı diye sunulmaz. Eski ziyaret callbacki yeni sorguya uygulanmaz; kalıcı panik kilidi salt okunur korunur. Açıkken 0.5 saniyede değişiklik denetlenir, kapalıyken process yok; konsol kapanınca panel de kapanır. Model izolasyonu, gerçek checkbox aç/kapat, keşif listesi, stale callback, headless/native görüntü ve API kontrolleri geçti.

Sıradaki: ADM-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-07 (7 Ekim 2026)

Konsola Godot Performance tabanlı FPS, TIME_PROCESS kare ms, son kare Draw Call, statik Godot RAM ve renderer VRAM şeridi eklendi. RAM süreç RSSsi/VRAM kart toplamı gibi sunulmaz; tooltip ölçüm kapsamını açıklar. Headless veya desteklenmeyen grafik/bellek sayaçlarında ölçüm yok gösterilir. Açıkken gerçek zamanla en çok 0.5 saniyede örneklenir; oyun hızı sorgu sıklığını artırmaz, konsol kapalıyken process yok. Gerçek sayaç, headless yokluk, örnekleme sınırı, aç/kapat, konsol regresyonu ve native görüntü kontrolleri geçti. API tanımları resmi Godot Performance dokümanından doğrulandı.

Sıradaki: ADM-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


### ADM-07 ek doğrulama

Native sayaçlar gerçek değerlerle güncellendi. Aralıklı dummy renderer doku hatası sonrası headless threaded batch tek isteğe sınırlandı; gerçek renderer dört isteği korur. Üç ardışık menü→kapı ve varlık regresyonu doğrulandı.


## Codex — ADM-08 (7 Ekim 2026)

İnşaat tamamlama, normal bina/sur seviye atlatma ve yalnız sur için sağlam/hasarlı/yanmış kısayolları eklendi. Ahmet kuralı gerçek modele bağlandı: üretim ×(1+0.25×(N−1)); yatak/depo tabanı +%20/ek seviye, yukarı yuvarlama. Normal binada hasar yok; sur hasarı 0/50/100 savunma payını düşürür ve gerçek 3B görünümü değiştirir. Eski kayıt seviye 1/hasar 0 açılır, yeni alanlar normal güvenli kayıtla korunur. Gerçek üretim/kesir artığı, kapasite/barınma, düğmeler, sur/bina kimlik ayrımı, rapor kilidi, native görüntü ve tüm sanity (20 gece dahil) geçti: 0 başarısız. İki yerel kopya eşitlendi; commit yok.

Sıradaki: ADM-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-09 (7 Ekim 2026)

Üç senaryo gerçek gece döngüsünü çalıştırıyor; kıtlık üretim sonrası gıdayı tüketiyor, baskın tek gecelik ayarla zorlanıyor, veba hasta bayrağı ve sağlık düşüşü stres önayarı (bulaşma/tedavi KRI kapsamı). Model, gerçek UI, native görüntü ve tam sanity/20 gece geçti.

Sıradaki: ADM-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-10 (7 Ekim 2026)

Köy ve kapı sorgusu ayrı atomik JSON snapshot ile geri yükleniyor. Model/RNG, diyalog önbelleği, köy kamerası; kapıda aktif gelen, gerçek bekleyen kuyruk, legacy sorular/ilk karar onayı, konuşma kaydı, heybe eşya/alinan/astar durumu, CHR bayrak/ipucu/tansiyon/düğüm/deneme/64-bit zar ve tek replik durumu korunur. Restore yeni ziyaret/karar/gece üretmez; gerçek modeller doğru sırada kurulur. Açık rapor/olay/inceleme ve yürüyüş önce tamamlanmalı. Normal slot yazılamazsa mevcut oturum korunur. Köy RNG JSON hassasiyet kaybı metinle giderildi; eski sayısal kayıt okunur. Model, gelecek dört gece, yedek/bozuk slot, CHR ve legacy gerçek UI/native, mirror UI ve tam sanity/20 gece geçti: 0 başarısız. Önceki köy-only kapanışı bu turda yeniden açılıp kapı kapsamı tamamlandı.

Sıradaki: ADM-11. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-11 (7 Ekim 2026)

Kasalar paneli: köy ve muhafız bakiyesi ayrı ayarlanır, kişisel keseye akçe eklenir, kese sıfırlama kişisel akçe ve eşyaları temizler. Kamu kasası, geçmiş rüşvet kararları, kadro, kaynaklar, gün ve tüm RNG korunur. Kararlı köy/kapıda gerçek HUD ve güvenli kayıt güncellenir; rapor/olay/heybe/geçiş kilidi doğrudan sinyalle aşılamaz. Girdi 0–1.000.000, toplama 64-bit taşma korumalı; canlı göstergeler yazılmakta olan girdiyi ezmez. Kapalı panel işlemez, konsolla kapanır. Gerçek rüşvet kararı üstüne model/JSON kontrolleri, gerçek SpinBox/düğme/kayıt/kapı/köy testleri, native görüntü, mirror import/UI ve tüm sanity/20 gece geçti: 0 başarısız. CSV değişmedi; commit yok.

Sıradaki: ADM-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-12 (7 Ekim 2026)

İklim denetçisi: otomatik/4 mevsim ve normal/kar fırtınası/kuraklık; gün/RNG ve ortak ayarlar değişmeden zorlanır, doğal takvime reset. Önayar güvenli kayıt ve snapshot'ta korunur; eski kayıtta doğal iklim. Debug denge: kuraklık gıda ×1.5 (yukarı yuvarla), fırtına odun ×2; fırtına mevcut soğuk/tarla kaydırması ve eksik yakacak hasarını çalıştırır. Arazi/çimen kar shaderı, shader ile 600 yağış tanesi ve yoğun sis; düşük profilde dekoratif yağış kapalı. Normalde eski tüketim ve görünüm korunur. Gerçek gece tüketimi/soğuk/tarla, JSON, UI/shader/yağış/HUD/rapor kilidi/reset, native görüntü, mirror import/UI ve tam sanity/20 gece geçti: 0 başarısız. MEV paketleri kapatılmadı; CSV değişmedi, commit yok.

Sıradaki: ADM-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-13 (7 Ekim 2026)

Canlı köylü/zanaat denetçisi: tüm köylüler, gerçek bina ataması ve hareket rutini; üretimle ortak stat/bayrak/açlık/seviye formülü, brüt/gece ve stok/kış/inşaat engelleri. Salt okunur Tree 500 ms yenilenir, kapalıyken işlemez; model/RNG/kayıt korunur. Birim, headless ve native UI, yerel mirror UI ve kapsamlı sanity (20 gece dahil) sıfır hata.

Sıradaki: ADM-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-14 (7 Ekim 2026)

Kriz enjektörü: tek tuş veba (hasta, sağlık −40), köy kuyusu zehri (3 gerçek gece −25 sağlık/hasta), ambar kundaklama (her stok %50 kayıp, yukarı yuvarla). Debug denge varsayımları panelde açık; gün/RNG/kasalar/binalar korunur, normal binaya hasar alanı yok. Zehir süresi güvenli kayıt ve snapshot modelinde korunur; eski kayıtta 0, hatalı alanlar reddedilir. Ölüm/üretim/iyileşme normal gece modelinden; KRI bulaşma/karantina/dezenfeksiyon paketleri kapatılmadı. Rapor/geçiş kilidi, kapalı işlem hijyeni, headless/native gerçek düğmeler, mirror import/UI ve tüm sanity (20 gece dahil) geçti: 0 başarısız; CSV değişmedi.

Sıradaki: ADM-15. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — ADM-15 (7 Ekim 2026)

Diyalog debug paneli: CHR gerçek düğmelerini ve eski soru API akışını 500 ms arayla yürütür; denenmemiş ilk açık geçiş, döngü/kapalı clue/karar ekranı duruşu, 64 adım sınırı. Karar, gün ve kasa uygulanmaz; ziyaret/modal/stale callback korunur. Ziyaret tansiyonu doğal/2/5/9: ince setter adaptörü ile seçim deltasından önce kilit, 9 mevcut kalıcı panik; kapatma/ayrılma debug kilidini çözer ama panik bayrağını geri almaz. Kaynak JSON, KAP-01 ve CSV değişmedi. Birim, gerçek otomatik UI/düğme/döngü/eski akış, native görüntü, mirror import/UI ve kapsamlı sanity (20 gece dahil) 0 başarısız. SYS-09 bekleyen CSV maddeleri ve diğer ajan heybe işi atlanarak UZM-01 sırada.

Sıradaki: UZM-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-01 (7 Ekim 2026)

ZanaatTuru.Tur: 22 sabit kimlikli meslek (Çiftçi/Bostancı/Çoban/Değirmenci/Kalaycı/Cerrah/Demirci/Asker/Tellal/Kâtip ve kaynak rolleri). 30 CHR birincil gerçek uzmanlığı Bölüm 1 Gerçek_Kimlik üzerinden açık eşleme; maske/suç eğilimi meslek sayılmaz, tanımsız roller Belirsiz. Eski sinif ve zanaat/stat 1–10 ayrı korunur; KarakterVerisi getter, Koylu zanaat_turu ve ince kabul adaptörü, JSON kayıtlarında kararlı enum anahtarı; eski/hatalı kayıtta kimlik/sınıf fallback. Gerçek kapı kabulü cerrah rolünü taşır; köylü denetçisi meslek ve beceriyi birlikte gösterir. Üretim dengesi bu pakette değişmedi (UZM-03). 30 profil, gerçek karar, enum/JSON/eski kayıt, native görüntü, mirror import/unit/UI ve tüm sanity/20 gece 0 başarısız; CSV değişmedi, commit yok.

Sıradaki: UZM-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-02 (7 Ekim 2026)

PasifOzellikler: 30 CHR için Gerçek_Kimlik/geçmiş/postür/davranışa dayalı açık güçlü-zayıf çift matrisi; Gece nöbetçisi/Ağır yük ustası/Hırsızlığa meyilli/Korkak dahil ayrık kataloglar. KarakterVerisi getter ve gerçek köylü kabulünde bağımsız kopya, üretilen köylüde deterministik kişisel çift (RNG tüketmez). Kalıcı JSON/oturum kaydı, eski kayıt fallback ve bozuk matris reddi; kaynak Flag/Clue/JSON/CSV değiştirilmez. Debug köylü tablosunda ayrı güçlü/zayıf sütunlar, yatay taşma düzeltilip native görüntü doğrulandı. Trait verisi bu pakette; meslek çarpanları UZM-03 ve kaza/tutum tüketicileri ilgili paketlerde. 30 profil/kopya ayrımı/gerçek karar/deterministik çeşitlilik/eski-yeni kayıt, native ve mirror import/unit/UI, tüm sanity ve 20 gece 0 başarısız.

Sıradaki: UZM-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-03 (7 Ekim 2026)

MeslekUyumu: uygun meslek/bina ×1.6, uyumsuz ×0.5; belirsiz/genel esnaf nötr, Haydarın kaynak döküm uzmanlığı ayrı korunur. Çarpan gerçek üretim + seviye/flag/açlık formülüne ve salt okunur denetçi önizlemesine ortak bağlandı. Uyumsuz üretimde kişi/gece %10 (denge varsayımı) en çok 1 alet kırılması gerçek model RNGsi ve gece raporunda; alet/girdi yok veya ambar doluysa risk zarı atılmaz. Bostan ve Demirhane artık ayrı kurulabilir üretim türü; Tarla/Atölye bedel-reçete tabanını yeni katalog adaptörüyle kullanır, eski türler ezilmez. Eski tarla/atölye görselleri ince alias, bina adı/açıklaması CSVye dokunmadan okunur. Güncellenen üretim beklentileri ve gerçek stok/kesir/input/alet-RNG/restore/ikinci uzmanlık unit testi, yeni iki bina ve risk tooltip UI, native görüntü, mirror import/unit/UI geçti. Kapsamlı sanity (20 gece dahil) 0 başarısız + ek yeni UI/son risk sınır testi geçti; CSV değişmedi, commit yok.

Sıradaki: UZM-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-04 (7 Ekim 2026)

Usta–çırak eğitimi gerçek ortak üretimden gece başına bir kez ilerler; beş gecede beceri en az 6 ve öğrenilen meslek uygulanır, tam ustalık verilmez. Osman Dayı kaynak ustalığı tanınır; hastalık/girdisizlik/isyan/çalışmama ilerletmez, usta veya bina değişimi yarım sayacı sıfırlar. Sayaç güvenli JSON yüklemeyle korunur ve canlı denetçi ipucunda görünür. Tam sanity 0 hata, beş gerçek gece/kayıt/tek terfi birim testi, native Tree ve ayna import/birim/UI kontrolleri geçti.

Sıradaki: UZM-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-05 (7 Ekim 2026)

IsKazalari yeni dosyası gerçek gece üretimi ve nöbetten uyumsuzluk kazası üretir. Denge varsayımı: fiili uyumsuz üretimde %8, −20 sağlık ve sonraki üç gece mevcut agir_yarali verimi; uyumsuz nöbette %10, −3 moral/+5 asayiş ve o gece etkin muhafız gücü kaybı. Görev yuvası/sayısı/maaş korunur; savunma, husumet ve asayiş yalnız etkin muhafız sayısını kullanır. Geçici kaza güvenli JSON/RNG ile korunur; eski kayıt boş, bozuk süre reddedilir, kaynak yaralı bayrakları silinmez. Çalışmama/isyan/uyumlu işte kaza zarı yok. Gerçek sakatlanma, üç gece, nöbet, maaş, savunma, JSON/RNG ve native canlı tablo testleri; ayna import/birim/UI ve tam sanity (20 gece dahil) geçti: 0 hata. UZM-12 iş duruşu/Şifahane ve UZM-14 yorgunluk ayrı bekleyen paketlerdir; CSV değişmedi.

Sıradaki: UZM-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-06 (7 Ekim 2026)

IsMemnuniyeti yeni dosyası mevcut meslek/atama/moral/pasif veriden kişisel memnuniyet ve isyan eşiği türetir; yeni zorunlu kayıt alanı yok. Denge: fiili uyumlu iş/nöbet +2 moral, uyumsuz −2; nötr/bosta işte bonus yok. Eşik 20, öfkeli/inatçı/kibirli 30, aksi halde dayanıklı 10. Eşik altındaki uyumsuz çalışan kendi üretimini ve etkin nöbetini reddeder; yuva/maaş korunur. Sağlıklı aktif uyumsuz işte sabotaj %2, eşik altında %12, zorla nöbette iki kat; olay en çok 1 alet veya 3 gıda, +3 asayiş/−2 sadakat. Türev UI bilgisi salt okunur; ana köy isyan akışı korunur. Gerçek gece üretim/iş reddi/ambar/moral/eşik/sabotaj, JSON-RNG replay, native canlı Tree ve ayna import/birim/UI testleri; tam sanity (20 gece dahil) 0 hata. CSV değişmedi. Kullanıcı yeni limit devir/geri alma talimatı AGENTS.md ve docs/DEVIR.md olarak iki kopyaya yazıldı.

Sıradaki: UZM-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-07 (7 Ekim 2026)

KanDavasi yeni dosyası açık grup/düşman grup ilişkilerini simetrik değerlendirir; farklı fraksiyon tek başına düşman değildir. Kaynak CHR001/004 aile intikamı ve CHR005 kan davası, CHR007 sancak divanına köy adaptörüyle bağlandı; CHR sözleşmesi değişmedi. Aynı hazır binadaki düşmanlar tüm üretimi durdurur; girdi/alet tüketimi ve üretim risk zarları çalışmaz. Denge: bina/gece tek %20 kavga zarı; her ilgili kişi en çok bir kez −5 sağlık/−4 moral, köy +5 asayiş; gerçek gece raporu. Kişileri ayırınca üretim döner; normal bina bilgi paneli çözümü açıklar ve eski bekliyor alanını doğru filtreler. İlişki optional JSON/old-save fallback; RNG ve sonraki gece replay korunur. Gerçek kapı kabulleri, 3 çalışan/2 çift/tek hasar, genel köy ilişkisi, bozuk kayıt, ayırma, atölyede gerçek girdilerin korunması; native bina paneli/Tree ve ayna import/unit/UI geçti. Tam sanity (20 gece dahil) 0 hata + son girdili atölye ek testi iki kopyada geçti. CSV ve indeksler korunuyor.

Sıradaki: UZM-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-08 (7 Ekim 2026)

YasRolleri kaynakta yaşlı CHR003/008/013 ve şecerede çocuk CHR006 ayrımını taşır; Genç etiketi çocuk yapılmaz. Optional yaş grubu JSON ve eski/hatalı alan fallback; yeni zorunlu CHR alanı yok. Çocuk/yaşlı ağır fiziksel iş ve nöbet kısıtları gerçek atama, üretim, kış kaydırması/bahar dönüşü, inşaat yardımı ve etkin savunmada uygulanır. Nitelikli yaşlı (Osman tarla/Haydar döküm) ağır işi yapmadan usta danışman olur; kendi girdisi/çıktısı yok, yalnız yanındaki fiili üretim gecesi çırak eğitimine sayılır. Sağlıklı yaşlı değirmen danışmanı binaya bir kez %15 üretim bonusu verir; hasta/aç danışman veya ikinci danışman ek bonus sağlamaz. Değirmen yeni ince katalog adaptörüyle kurulabilir; toplu gıda modelinde geçici 2 ham erzak → 3 temel işlenmiş erzak reçetesi (ayrı buğday/un zinciri EKOya bırakıldı); mevcut katalog ezilmedi, özel değirmen görseli eklenmedi ve mevcut genel yapı görseli kullanılır. Salt okunur canlı rol/üretim önizlemesi; gerçek öğütme girdisi, 4.8→5.52 brüt/kesir, yaş blokları/JSON, danışman ile eski beş gece çırak eğitimi, headless/native yeni UI ve ayna import/unit/UI geçti. Tam sanity, yeni yaş UI ve 20 gece dahil 0 hata; CSV değişmedi.

Sıradaki: UZM-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-09 (7 Ekim 2026)

GizliEgilimler yeni dosyası kaynak CHR haydutlarını ve ihtiyaç koşullu fırsatçılığı mevcut gece döngüsüne ince adaptörle bağlar. Gündüz gerçek üretim sürer; gece %20 haydut/%35 aç veya düşük sadakatli fırsatçı girişimi, etkin nöbetçi yakalaması ve çalışanın örtüsü uygulanır. Kayıp kişi/gece en çok 3 mevcut erzak; yakalanmayan fail raporda anonim, yakalanan açık hirsiz kanıtı ve adlandırılmış rapor üretir. Özel sayaçlar JSON/RNG replay ile korunur, bozuk/eski kayıt kaynak varsayılanına döner; yeni CHR025/028/030 hikâyeleri eski hirsiz bayraklarıyla ezilmez. Gizli bilgi yalnız DEBUG denetçisinde; oyuncu bilgisi açık kanıtla sınırlı. Gerçek kapı kabulü/gece üretim-ambar-tüketim/yakalama, tek erzak ve hastalık sınırları, native canlı Tree, ayna import/birim/UI ve tüm sanity (20 gece dahil) 0 hata. CSV değişmedi; stage/commit/push yok.

Sıradaki: UZM-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-10 (7 Ekim 2026)

KoyluKartiVerisi/KoyluKarti ve KoyluSecimi yeni dosyaları, mevcut KoyEkrani üzerinde ince adaptörlerle figür tıklaması, nüfus listesi ve yapı çalışanlarından gerçek köylü kartı açar. Mevcut zanaat/beceri, moral/sağlık/sadakat, güçlü/zayıf yön, köye geliş günü ve eğitim geçmişi gösterilir; gizli bayrak/özel hırsızlık sayaçları oyuncuya sızmaz. Uzmanlığa uygun bina önerileri ve meslek uyumuna göre sıralı gerçek yapı seçenekleri, danışman rolü, inşaat/yaş/dolu yuva engelleri; gerçek ata/muhafiz_ata/bosalt API, tıklama anında yeniden doğrulama ve kayıt/yüklemede kalıcılık. Bina adı fallback mevcut CHR sözlüğünü kullanır, CSV değişmez. Yerleşim kipleri korunur; sahne dışında kalan köylülere nüfus listesinden erişilir. Birim/native figür girdi+düğme/UI ve ayna testleri geçti. Tam sanity tek ad eşleme tür hatası buldu; düzeltildi, son import/kart birim/UI yeniden kontrolü 0 hata, tam pakette diğer tüm kontroller ve 20 gece geçti. Her iki indeks boş; stage/commit/push yok.

Sıradaki: UZM-11. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-11 (7 Ekim 2026)

KoyluGelisimYoneticisi yeni dosyası gerçek gece üretim kayıtlarını kullanır; sağlıklı/fiili/fiziksel/mesleğe uygun çalışma her gece 1 XP, her 5 gece Kalfa ve ardından Usta kademesi kazandırır. Denge varsayımı: kazanılmış Kalfa +%10/Usta +%20 kişisel üretim çarpanı; kaynak beceri statı ezilmez, kaynak ustalar tanınır ve mevcut eski kayıt üretimi ilk gün değişmez. Kazanılmış ustalık usta-çırak öğretmen API sine bağlanır; UZM04 beş ortak gece eğitimi korunur. Deneyim meslek bazında optional JSON kayıt, doğrulanan tam sayılar ve aynı-gece koruması; uyumsuz/boşta/hasta/eksik girdi/dolu ambar deneyim kazandırmaz. Gerçek 10 gece terfi, kesir artığıyla gerçek 3.52 üretim, JSON/RNG replay, tam ambar ve demir girdi yokluğu, eski kayıt ve bozuk veri, native canlı kart ve ayna kontrolleri geçti. Tam sanity (yeni gelişim UI ve 20 gece dahil) 0 hata. Belgeler/iki kopya eşitlendi; CSV değişmedi, stage/commit/push yok.

Sıradaki: UZM-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-12 (7 Ekim 2026)

ZanaatKazalari ve Sifahane yeni dosyaları mevcut alet kırma (%10)/iş kazası (%8) zarlarına ince adaptörle bağlandı; ek veya çift kaza zarı yok. Uyumsuz aceminin kırık aleti ve ocak yanığı sonraki bir fiili üretim gecesini durdurur; duruşta reçete girdisi/üretim/XP yok. Ocak yanığı mevcut -20 sağlık/yaralı etkisini kullanır ve ayrı tedavi ihtiyacı taşır. Şifahane yeni kurulabilir hizmet türü: iki iş yuvası, cerrah/otacı başına gecede bir yanık tedavisi, hasta başına 2 erzak; hazır bina/sağlıklı uygun çalışan/çatışmasız/isyan dışı koşulları ve gerçek stok harcaması. Tedavi +20 sağlık ve yalnız bu kazaya ait yaralı bayrağını temizler; kaynak yaralı bayrakları korunur. Optional doğrulanmış JSON kaza kaydı, gece raporu, canlı köylü kartı ve debug duruş bilgisi. Gerçek ocak yanığı/sonraki üretim-girdi duruşu/alet kırma, yetersiz erzak ve isyan tedavi engeli, gerçek Şifahane iyileşmesi, JSON RNG replay, native kart ve ayna kontrolleri; tam sanity (yeni kaza UI/20 gece dahil) 0 hata. Şifahane özel sanat yerine mevcut genel bina görünümü kullanır. CSV değişmedi; stage/commit/push yok.

Sıradaki: UZM-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-13 (7 Ekim 2026)

MeslekGrevi yeni dosyası kaynak CHR007 Şemsettin/kâtip veya açık/gizli soylu-okumuş niteliğinin mesleğe uygun olmayan ağır fiziksel işte yüksek moralde dahi grevini gerçek gece döngüsüne bağlar. Uygun uzmanlık/yaşlı danışman, nöbet ve fiziksel olmayan işler hariç; uygun göreve aktarım veya boşaltma grevi bitirir. Grev üretim/reçete girdisi/XP yi durdurur; denge varsayımı gecede grevci -5 moral/-2 sadakat/+3 asayiş, aynı işyerindeki sağlıklı diğer köylüye -2 moral (çok grevcide bir kez). Mevcut kişisel iş reddi API genişletilir; grev ikinci sabotaj zarı veya çift moral cezası üretmez, genel isyan sırasında ikinci grev cezası yok. Optional doğrulanmış JSON gece geçmişi ve aynı gece koruması; kartta grev açıklaması/atama önuyarısı, debugda gerçek duruş. Gerçek kapı kabulü/gece üretim-girdi-XP duruşu, aynı işyerinde sınırlı/dedup kışkırtma, JSON RNG replay, salt okunur gözlem, uygun görevle çözüm, native Şemsettin kartı ve ayna testleri; tam sanity (grev UI ve 20 gece dahil) 0 hata. CSV değişmedi; stage/commit/push yok.

Sıradaki: UZM-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — UZM-14 (7 Ekim 2026)

NobetYorgunlugu yeni dosyası son gerçek uyanık nöbet gecesini optional JSON alanıyla kaydeder. Ertesi gün mevcut kaza/uyuklama olasılığı ×1.40: uyumsuz yaralanma %8→%11.2, nöbet uyuklaması %10→%14; sıfır riskli uyumlu iş/nöbet davranışı korunur. Nöbetsiz dinlenme gecesinden sonra etki takvimle sona erer; uyuyakalan veya önceki uyuklama süresi o gece devam eden kişi yeni uykusuz vardiya sayılmaz. Sağlık/yaş/iş reddi/duruş koşulları ve gerçek nöbet adayları mevcut API lerden; ek RNG veya kalıcı üretim cezası yok. Kart/debug yorgunluğu ve güncel riski gösterir. Gerçek nöbet ve artırılmış aralıktaki zarla uyuklama/etkin muhafız kaybı, nöbet sonrası yanlış işte gerçek yaralanma, JSON RNG replay, dinlenme/eski-bozuk kayıt ve salt okunur gözlem; native canlı yorgunluk/dinlenme kartı ve ayna testleri geçti. Tam sanity (yorgunluk UI ve 20 gece dahil) 0 hata. CSV değişmedi; stage/commit/push yok.

Sıradaki: UZM-15. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.

- 7 Ekim 2026: Kullanım %5 kalınca Claude’a devretme ve limit yenilendiğinde Codex’in görevi geri alma kuralı AGENTS.md içinde kalıcı olarak doğrulandı; canlı kalan oran %10/%86, devir henüz yapılmadı.


## Codex — UZM-15 (7 Ekim 2026)

Kart sürüklerken izole model kopyasında gerçek üretim formülüyle yeşil/kırmızı brüt bina verimi, uyum ve danışman sinerjisi önizlenir; canlı RNG/stok/atama değişmez. Bırakma gerçek ata API ile koşulları yeniden denetler; boş hedef ve sonradan kullanılamaz olan bina görevi değiştirmez, kart geri açılır. Birim, gerçek native GUI ve GitHub yerel kopyası kontrolleri geçti; tam sanity ve 20 gece: 0 başarısız. Brüt tahmin net stok/olay sonucu olarak sunulmaz.

Sıradaki: EKO-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.

## Codex — EKO-02 devam ediyor (7 Ekim 2026)

Limit yenilendi; Claude devri erişim nedeniyle gerçekleşmedi. Orman kampı 3 tomruk/kişi üretir; hızar 2 tomruğu 1 kalas (mevcut kereste alanı) veya 3 yakacak oduna işler. Eski tarif kimlikleri ve stoklar korunur; tomruksuz hızar durur. Gerçek gece üretim/girdi, JSON ve çocuk reddi testi geçti; native HUD/sürükleme regresyonu geçti. UI zincir kabulü ve tam sanity tamamlanmadan ROADMAP maddesi kapatılmaz. Stage/commit/push yok.


## Codex — EKO-02 (7 Ekim 2026)

Orman Kampı gerçek katalogdan kurulup çalışan başına 3 tomruk üretir; hızarın mevcut tarif kimlikleri 2 tomruğu 1 kalasa (kereste stok alanı) veya 3 yakacak oduna işler. Ham katalog verisi tarif erişim adaptörüyle korunur; tomruksuz üretim durur. Tomruk HUD/ikon, kamp inşaat kartı, ağır iş yaş/grev adaptörleri eklendi; CSV değişmedi. Gerçek gece, eksik girdi, çocuk reddi, eski/yeni JSON, native Vulkan UI/görsel ve ayna kontrolleri geçti; düzeltilmiş tam sanity/20 gece 0 başarısız. Miktarlar açık denge varsayımıdır; ağaç tükenmesi ve öküz lojistiği sonraki paketlerdir.

Sıradaki: EKO-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — EKO-03 (7 Ekim 2026)

Claude güncel brifingi alındı: açık kod işi yok. Yeni CekiLojistigi hayvan sahipliği, hazır ahır kapasitesi, kervan günü kamu kasasından alım ve tomruk sevkiyat kuyruğunu yönetir. Sefer yükü 3→9, süre 1→0.5 gece; üretim/inşaat çarpılmaz, yük ambar doluyken veya zaman yetmeyince korunur. Eski/yeni JSON, gerçek gece karşılaştırması, alım sınırları, native Vulkan pazar UI/görüntü ve ayna kontrolleri geçti; tam sanity/20 gece 0 hata. ANI-04 görsel rota ve TUC-02 özel celep ayrı paketlerdir; CSV değişmedi.

Sıradaki: EKO-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — EKO-04 (7 Ekim 2026)

TahilZinciri ve dış JSON denge verisiyle tarla/bostan buğday hasadı, değirmende un, Köy Fırınında un+odundan ekmek/erzak zinciri eklendi. Eski erzak/ogutme tarifleri ve gida stok kimliği korunur; unsuz fırın odun da tüketmez. Buğday/un ambar ve HUD ikonları, gerçek tarif seçim UI ve fırın girdi bilgisi eklendi. Gerçek gece, eksik girdi, eski/yeni JSON, native Vulkan UI/görüntü ve ayna kontrolleri geçti; tam sanity/20 gece 0 hata. Lojistik denge değerleri de JSON dosyasına taşındı, sayı türü düzeltildi; ilgili birim ve UI regresyonları tekrar geçti. CSV değiştirilmedi.

Sıradaki: EKO-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — EKO-05 (7 Ekim 2026)

HarcZinciri ve dış JSON denge verisiyle ham taş/yakacak→kireç→harç; harç gerektirmeyen Kireç Kuyusu ve harçlı altı yataklı Taş Ev eklendi. Mevcut ham taş, eski ahşap yapı maliyetleri ve kayıt kimlikleri korunur. Taş sur seviye 2/3 son taksiti gerçek taş/harç tüketir; eksik malzemede kasa, ödenmiş taksit ve seviye korunur. UI bütün taksitlerde bedeli açıklar, eksik son taksiti engeller; model tekrar denetler. Yeni stok/HUD/SVG, tarif seçimi, ağır iş/grev adaptörleri; özel sanat yerine mevcut genel yapı görünümü. Gerçek iki gece, girdisizlik, taş ev bedeli/yıkım iadesi, erken/son/azami taksit, eski-yeni JSON, native Vulkan gerçek UI/görsel ve ayna import/birim/UI geçti. Tam sanity work/sanity_eko05 ve 20 gece: 0 başarısız; ek üçüncü sur/iade birimi iki kopyada tekrar geçti. CSV değişmedi; stage/commit/push yok.

Sıradaki: EKO-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — EKO-06 (7 Ekim 2026)

DemirZinciri ve dış JSON denge verisiyle yeni Demir Madeni cevher çıkarır, Demir Ocağı cevher+yakacakla mevcut demir stoğuna işler; mevcut demirhane/atölye alet üretir. Alet gereken gerçek üretim stok sıfırken ×0.30; gerçek çalışan başına 0.1 kesirli aşınma birikir, tam olunca bir alet tüketir. Yeni üretilen alete geçmiş kullanım borcu yok; duruş/girdisizlik/dolu ambar/boşta iş aşındırmaz. Optional doğrulanmış JSON aşınma alanı, eski demir/alet kimlikleri korunur. Aynı verim formülü gerçek üretim, denetçi ve salt okunur atama önizlemesinde; yeni cevher/demir HUD ikonları, ocak girdi ve aletsiz uyarısı, ağır iş/grev adaptörleri. Gerçek gece zinciri, %70 düşüş/üretim kesri, aşınma/alet tükenmesi, eski-yeni-bozuk JSON ve gözlemde model/RNG korunumu; native Vulkan UI/görsel, ayna import/birim/UI geçti. İlk native koşuda eksik demir SVG bulundu, eklendi ve yeniden sıfır hatayla geçti. Tam sanity work/sanity_eko06 ve 20 gece 0 başarısız; genişletilmiş son birim iki kopyada tekrar geçti. Özel sanat yerine mevcut genel yapı görseli; EKO-13 ayrı paket. CSV değişmedi; stage/commit/push yok.

Sıradaki: EKO-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## Codex — EKO-07 (7 Ekim 2026)

MuhafizMaasi dış JSON verisiyle gerçek kurulabilir kışla; kışla çalışanları ve eski muhafız görevi aynı küresel yuva/maaş/savunma sözleşmesinde. Kişi başı mevcut 1 kamu akçesi ve eski maaş borcu birlikte ödenir. Ödenmezse mevcut moral kaybı, gerçek görev bırakma/etkin savunma kaybı ve +10 asayiş; %25 nöbet hattı usulsüz geçişi gizli 2 akçe ledgerı/+8 asayiş üretir, kamu veya oyuncu kişisel kasasına gelir yazmaz, rapor anonimdir. Borçlu yeniden atama savunmayı açmaz; kamu borcu+cari maaş ödenince toparlanır. Optional doğrulanmış JSON bordro, tekrar gece koruması; eski kayıtta borç uydurulmaz. Gerçek savunma kışla kartı/maaş açıklaması; atama önizlemesinde salt okunur etkin nöbet farkı/borç uyarısı. Gerçek gece/maaş, kişisel kasa ayrımı, rüşvet dalı, kayıt, çocuk/yuva sınırı, ödeme ile toparlanma; native Vulkan UI/görsel, ayna import/birim/UI geçti. Tam sanity work/sanity_eko07 ve 20 gece: 0 başarısız; son genişletilmiş bordro ve atama birimleri iki kopyada tekrar geçti. Kışla özel sanat yerine mevcut genel yapı görseli, rüşvet geçişi kapı kuyruğunu değiştirmez; gerçek etkisi asayiş/baskın hesabında. CSV değişmedi; stage/commit/push yok.

Sıradaki: EKO-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; commit talimatına kadar stage/commit/push yapılmaz.


## EKO-08 ilerleme — 7 Ekim 2026
Codex sorumlu. VergiPolitikasi ve dış JSON oranları, gerçek haftalık kamu tahsilatı, Moral etkisi, muafiyet ve aynı gece tekrar koruması; pazar düğmeleri ve optional kayıt uzantısı eklendi. Eski orta oran korunur. Birim eski/yeni/bozuk JSON, gelir/Moral ve salt okunur gözlem kontrolü source/aynada geçti. Native RTX3060 pazar düğmesi ve ekran görüntüsü work/eko08_vergi.png doğrulandı. 378 intended dosya iki kopyada eşitlendi. Tam sanity work/sanity_eko08 canlı süreçte; son gözlem diyalog_deneyi_test PASS, kapanış yok. Kullanıcının Refah eşlemesi sorusuna yanıt bekleniyor: önceki ADM-04 kamu akçesi kararına karşı ağır verginin Refahı azaltması çelişiyor. Bu sözleşme değiştirilmedi. ROADMAP EKO-08 [/] kalır. Son canlı kullanım kısa dönem %27, haftalık %28 kullanılmış; resetler 1791398546 / 1791948615, devir eşiğine ulaşılmadı. Stage/commit/push yok; CSV korunuyor. Festive fetch başarılı, ff-only pull dal ayrışması nedeniyle uygulanamadı.


## EKO-08 doğrulama kontrol noktası
Tam sanity work/sanity_eko08, bütün birimler/gerçek UI senaryoları ve 20 gece: 0 başarısız. Son genişletilmiş gerçek gece/vergi raporu birimi iki kopyada ayrıca geçti; düşük/orta/ağır gerçek pazar düğmelerinin kendi oranını seçmesi ve ayna UI tekrar geçti. Native ekran work/eko08_vergi.png incelendi. Canlı test süreci kalmadı. 379 intended dosya iki kopyada eşit. EKO-08 [/] ve Refah kararı beklemede: mevcut Refah=kamu akçesi sözleşmesi korunuyor, ağır verginin istenen Refah kaybı henüz uygulanmadı. Sıradaki EKO-09 henüz başlatılmadı. CSV ve indeksler korunuyor; stage/commit/push yok.


## EKO-09 ön inceleme — EKO-08 kapanmadan bağımsız kanıt
EKO-08 hâlâ [/] ve kullanıcı Refah kararı bekleniyor. EKO-09 henüz kapanmadı veya ürün kodu değişmedi. Mevcut KoyYonetimi._tuket kişi başı gida_kisi (varsayılan 1) ile Erzak tüketir; soğuk odunu _hane_sayisi × kis_odun_hane × IklimDeneyi.odun_carpani üzerinden hesaplar. Bu, EKO-09 kişi başı +1 Odun tarifinden farklıdır; MEV-11 ise mevcut hane tarifini kullanır. Eksik yakacak bütün köylülere soguk_saglik kaybı, açlık son gelenlere ac bayrağı ve aclik_saglik kaybı verir; _saglik_ve_moral sağlık sıfırında gerçek nüfustan çıkarıp rapora ölüm yazar. Yeni tests/unit/kvr/tuketim_olum_test.gd gerçek gece açlık/donma ölümü, üç kişi üç Erzak ve kayıt restore sonrası aynı ölüm/tüketim/RNG sonucunu doğrular. Source birim geçti. Gelecek EKO-09 uygulaması bu doğrulanan ölüm/kayıt davranışını korumalı; kişi/hane odun sözleşmesi açıklığa kavuşturulmadan madde tamamlanmış sayılmaz. CSV, ürün çekirdeği ve indeksler değiştirilmedi; commit/push yok.


## Kullanıcı yeni yetkisi — 7 Ekim 2026
Kullanıcı tüm projeyi Codex’in otonom geliştirmesini, rutin kararlar için duraksamamasını ve şu ana kadarki bütün Codex işini GitHub’a pushlamasını açıkça istedi. Önceki commit bekleme şartı bu yayın için kaldırıldı. 380 dosyalık değişiklik kümesi eşitleme manifestiyle birebir uyuşuyor, dışarıda bağımsız değişiklik yok; source/ayna HEAD 29a3a6a. Son tam sanity EKO-08 0 hata/20 gece, son tüketim ölüm birimi iki kopyada geçti. EKO-08 hâlâ aktif; yayın tamamlanmış özellikler ile bu açık geliştirme kontrol noktasını birlikte içerir, Refah bitmiş sayılmaz. Açık karar Codex tarafından köylü ekonomik Refahını kamu hazinesinden ayrı ele alarak çözülecek; mevcut kamu/kişisel kasalar korunacak. Commit/push bu kontrol noktası için şimdi uygulanır, teslim kanıtı yayın sonrası doğrulanır.


## Codex — EKO-08 (7 Ekim 2026)

VergiPolitikasi dış JSON düşük/orta/ağır oranlarını gerçek pazar ve haftalık kamu tahsilatına bağlar; eski orta taban, muafiyet ve aynı gece koruması korunur. Kullanıcının otonom tasarım yetkisiyle Refah kamu kasasından ayrı köylü ekonomik yaşam standardı (0–100, dış başlangıç 50) oldu; ağır vergi gelir getirirken Moral/Refah -5, düşük +2. Optional doğrulanmış kişi JSON, ADM-04 enjektör/pazar/köylü kartı gerçek puanı gösterir. Kamu/kişisel kasa ve CHR/CSV isimleri korunur. Source/ayna gerçek vergi/Refah/JSON birimleri ve UI geçti; native RTX3060 ekran incelendi. Tam sanity work/sanity_eko08_refah ve 20 gece: 0 başarısız. Önceki 380 dosyalık kontrol noktası GitHub 3973e30 olarak yayımlandı; yeni karar ADR ile kayıtlıdır.

Sıradaki: EKO-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Claude devri iptal — güncel kullanıcı talimatı
Kullanıcı “Claude’a iş aktarma, sen devam et” dedi. Codex tek sorumlu olarak otonom geliştirmeye devam eder. Eski %5 eşiğinde Claude’a mesaj/devir ve reset sonrası geri alma kuralları kaldırıldı; bu dosyanın önceki devir bölümleri tarihsel kayıttır, çalıştırılmayacak. gamedevoloper-limit-ve-claude-devri otomasyonu PAUSED yapıldı. EKO-09 tam sanity 0 başarısız ve 20 gece geçti; son aynı ev/boş köy birimi source/aynada tekrar geçti. Sıradaki kapanış ve GitHub yayınıdır.


## Codex — EKO-09 (7 Ekim 2026)

TuketimDengesi ve gerçek src/dunya/mevsim_tuketim_adaptoru.gd (MEV-11) ile her yaşayan köylü/yaş grubu kişi başı 1 Erzak, soğukta +1 Odun; kuraklık/fırtına çarpanları ortak hesapta. Önceki hane tarifi EKO-09 kişi sözleşmesine geçirildi, eski ayar alanı uyumluluk için kaldı. Gerçek gece tüketimi, gıda süresi ve HUD tooltip aynı formülü kullanır; açlık/soğuk sağlık ve gerçek ölüm/RNG döngüsü korunur. Üç kişinin aynı gerçek kulübede üç odun tüketmesi, boş nüfus, dört iklim, ölüm ve kayıt restore source/aynada geçti. Native HUD tooltip görüntüsü incelendi, ayna import/UI geçti. Tam sanity work/sanity_eko09 ve 20 gece: 0 başarısız. MEV-11 tamamlandı; MEV-02 özel 1–3 donma olayı ayrıca açık. Claude devir kuralı kullanıcının son talimatıyla iptal edildi; otomasyon PAUSED, Codex devam eder.

Sıradaki: EKO-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — EKO-10 (7 Ekim 2026)

Üç ardışık negatif kamu kapanışında tek tefeci baskını; kamu bina/stok el koyması, özel kese korunması, eski/yeni JSON ve gerçek gece/UI kontrolleri geçti. Tam sanity 0 başarısız, 20 gece dahil; iki kopya doğrulandı. Claude devri iptal, Codex sorumlu.

Sıradaki: EKO-11. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — EKO-11 (7 Ekim 2026)

Kişisel kese HUD eklendi; gerçek rüşvet sinyali, kamu/kişisel ayrımı, eşya adedi, JSON geri dönüşü ve salt okunur çizim UI testinde geçti. Native ekran büyük bakiyeyi okunur gösterdi; çift kasa ve HUD regresyonları geçti. İki eski SVG UTF-8 kodlaması düzeltildi.

Sıradaki: EKO-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — Ajan düzeni kalıcı kayıt (7 Ekim 2026)

Ahmet talimatları codex.md/SOUL.md ve AGENTS.md içine kaydedildi. Festive tek çalışma dalı; olgun paket commit/push, güncel ROADMAP/status ve Ahmet–Muharrir raporu. Yeni Ahmet Windows yolu bu makinede yok; full pull uygulandı denmedi. Claude görev devri iptal kararı korunur.


## Codex — Açılış bağımlılık / eksik commit denetimi (7 Ekim 2026)
Commitli festive arşivinden önbelleksiz import sonrası 20 bağımlılık, gerçek Ana._ready menü, Katalog HAZIR, Ses havuzu ve runtime input testi geçti. kapi_kuyrugu_test.gd.uid içindeki eski merge artığı uzlaştırıldı. Statik UTF-8/BOM/class/UID/sahne/CSV denetimi ve gerçek açılış sahnesi sanity'ye alındı. Ahmet'in `_iskelet`/`EL_KEMIGI` 338–349 hata metni güncel 330 satırlık karakter_model.gd ile uyuşmuyor; eski keen el kodu/buffer farkı incelenmeli, sahte tanım eklenmedi. CSV ve Quest PR #4 değiştirilmedi. Tam dosya/14 madde raporu docs/denetim/2026-10-07-acilis.md; tam regresyon work/sanity_acilis_denetimi 0 başarısız / 20 gece; kaynak/ayna açılış ve statik kontrolleri geçti.


## Codex — EKO-12 (7 Ekim 2026)

Ambar kapasite daralması/restore sınırı, gecelik %2 kalan gıda bozulması, kesir/gece/pending kayıp JSON, mevcut HUD ipucu ve ayrı ziyan raporu. 120 kontrol (düzeltilen dört test tekrar geçti), izole 20 gece, native UI ve ayna import geçti.

Sıradaki: EKO-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — EKO-13 (7 Ekim 2026)

EKO-06 aşınma adaptörü korundu; tarla/taş ocağı/demir madeninde son aletli tam üretim ve sonraki %30 verim doğrulandı. Mevcut alet HUD ipucu gerçek stok/kesir/ortak dengeyi salt okunur gösteriyor. Dört ilgili birim, headless/native UI, kaynak/ayna import ve API denetimi geçti.

Sıradaki: EKO-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Cursor — BUG-03 (7 Ekim 2026)

Rüşvet kabul ve ret kararında diyalog kutusu `anlati.sonuc.rusvet` / `anlati.sonuc.ret` satırını ve varsa çevrilmiş ziyaretçi yanıtını alır; konuşma mevcut `sfx_chr_sikke` veya `sfx_chr_deri` ile tetiklenir. `73f8172` UID denetimiydi, sessizlik ayrı kaldı. Yeni ses, görsel veya model üretilmedi. Ayrı seslendirme dosyası yok. CSV, KAP-02/03, EKO-14 ve SYS-09 validator değişmedi. Godot 4.7.2 headless import hatasız; `karar_replik_test.gd` 0 hata. Ahmet ve ds Windows kopyaları bu makinede yok.

## Cursor — BUG-15 (7 Ekim 2026)

Heybe paneli yeniden yazılmadı. `HeybePaneli` ve zemin `ColorRect` `mouse_filter = STOP`. Headless `heybe_tik_test`: panel açıkken dünya alanı ve 3B görüntü kapısı sol tık almaz, panel kapanınca aynı nokta ikisine de gider. KAP-02/03, EKO-14, BUG-03 ve CSV değişmedi. Windows aynaları bu ortamda yok.

## Codex — EKO-14 (8 Ekim 2026)

Mevcut iki kasa arasında atomik açık kurtarma ve günlük sınırlı, sosyal bedelli zimmet; dış JSON, optional kayıt ve aynı gün restore koruması, mevcut pazar/HUD adaptörü. 123 kontrol/20 gece, native UI ve ayna import geçti.

Sıradaki: EKO-15. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — EKO-15 (8 Ekim 2026)

gece_sonu dönüşüne salt okunur bilanco: kamu/kişisel açılış-kapanış, gerçek ödenen maaş/vergi, tüm stok hareketleri ve taşma mutabakatı. Önceki gündüz taşması tekrar gider sayılmaz; eski borç ödemesi, restore ve kopya güvenliği geçti. 124 kontrol ve 20 gece hatasız.

Sıradaki: ANI-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-01 (8 Ekim 2026)

Mevcut ElEsyasi soketinde kılıç/mızrak, gündüz kalkan ve gece meşale; dört gölgesiz ışık bütçesi. Gerçek el pozu/özgün CHR görünürlüğü, görev/faz/tekrar yenileme, kayıt-RNG değişmezliği doğrulandı; 126 sanity kontrolü ve izole 20 gece geçti.

Sıradaki: ANI-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-02 (8 Ekim 2026)

Mevcut halk A* kuyruğunda kapı/hazır kışla/işlevli sur kuleleri devriyesi; gece nöbeti, erişilemeyen durakları atlama ve görev bırakınca normal rutin. Dört ahşap platform dekoratörü; 14 ilgili kontrol, izole 20 gece, native RTX3060 ve ayna sahne geçti.

Sıradaki: ANI-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-03 (8 Ekim 2026)

Hazır tarla/bostan çalışanının mevcut A* kuyruğunda kuyu/kova/su arkı/dinlenme döngüsü; gerçek sağ el, dolu kova ve yalnız varışta akış, gece temizliği, JSON ayarları. 14 ilgili kontrol ve izole 20 gece, native RTX3060 görüntüsü ve ayna sahnesi geçti; ekonomi/RNG/kayıt korunur.

Sıradaki: ANI-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.

## Ahmet yerel full pull — 8 Ekim 2026 ~01:10 (Europe/Istanbul)

`git fetch --all --prune`; yalnız festive değişti (`ec23ee9` → `51313e0`, 5 Codex commiti, yazar berk103458). Diğer 9 uzak dal yeni commit almadı ve hepsi yerelde takipte. Yerel 7 commit (PR #7 envanter, PR #6 BUG-03, PR #8 BUG-15) korunarak `origin/festive` merge edildi → yerel `691a5de` (origin'e göre 8 ileri, 0 geri; **push yok**).

Gelenler:
- `7d57fb8` EKO-14 — iki kasa arası acil kurtarma + günlük sınırlı zimmet (`kasa_transferi.gd`, pazar paneline tek satır `KasaTransferPaneli`, Oturum'a optional kayıt alanı).
- `3522842` EKO-15 — gece sonu bilançosu (`gece_bilancosu.gd`, `gece_sonu()` dönüşüne `bilanco` alanı; eski alanlar korunur).
- `05fb593` ANI-01 — muhafızlara kılıç/mızrak/kalkan ve gece meşalesi (`muhafiz_donanimi.gd`, mevcut ElEsyasi soketi).
- `95edcf7` ANI-02 — kapı/kışla/sur kuleleri devriyesi (`muhafiz_devriyesi.gd`, sahneye tek kule dekoratörü çağrısı).
- `51313e0` ANI-03 — çiftçi kuyu → kova → su arkı rutini (`sulama_rutini.gd`, kuyu konumu ayardan).

ROADMAP: EKO-14, EKO-15, ANI-01, ANI-02, ANI-03 `[x] (Codex)`; ANI-04 `[/]` (Codex sıradaki). BUG-03/BUG-15 `[x] (Cursor)` yerelde korunur (origin'de henüz yok; PR #6/#8 açık).

Conflict yalnız doküman: `OYUN_RAPORU.md`, `docs/MUHARRIR_RAPORU.md` (iki taraf alt alta birleştirildi), `codex.md/Codex.md` (Cursor bölümleri korundu, Codex'in tek kontrol noktası EKO-13 → ANI-03 güncel hâliyle alındı). Kod conflict'i yok; BUG-03/BUG-15 dosyalarına Codex dokunmadı.

Doğrulama (yerel Godot 4.7.2 headless): import hatasız; `kasa_transferi`, `gece_bilancosu`, `muhafiz_donanimi`, `muhafiz_devriyesi`, `sulama_rutini`, `karar_replik`, `heybe_tik` testleri GEÇTİ. Conflict marker yok; `koy_sahnesi` / `KoyYerlesimi` / `KoyluAI` geri gelmedi.

## Codex — ANI-04 (8 Ekim 2026)

Mevcut A* kuyruğunda orman kenarı/balta/hızar/kamp döngüsü; gerçek öküz/ahır bütçesi, elle taşıma fallback, varışta balta, gece temizliği. 15 ilgili kontrol ve izole 20 gece, native RTX3060 ve ayna import/sahne geçti; EKO-02/03 kayıt/stoğu/RNG korunur.

Sıradaki: ANI-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-05 (8 Ekim 2026)

CHR ağıl gerçek katalog/üretim adaptörü; dört koyunluk başlangıç sürüsü, aynı A* grafiğinde sabah çayır/akşam kapı dönüşü. Kapı tüm sürü dönünce kapanır; çobansız sürü, yıkım ve kopuk rota güvenli. 134 sanity kontrolü/20 gece, native ve son ayna sahnesi geçti.

Sıradaki: ANI-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-06 (8 Ekim 2026)

Gerçek çalışan/girdi/depo koşullarıyla dönen ahşap çark, el kemiğine bağlı çuval ve erişilebilir ön sundurma durağı; mevcut ekonomi ve kayıt değişmez. 15 ilgili kontrol ve 20 gece, son durak düzeltmesi sonrası headless/native/ayna sahne kontrolü geçti.

Sıradaki: ANI-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-07 (8 Ekim 2026)

Boşta köylüler akşam/gece mevcut ateşte ayrı ve güvenli A* duraklarında ısınır; gerçek iskelette iki el önde, gündüz duruş kapanır. Atanmış çalışan/guard rutinleri korunur. 15 ilgili kontrol/20 gece, native görüntü ve ayna import/sahne geçti.

Sıradaki: ANI-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-08 (8 Ekim 2026)

Gerçek fiziksel çalışan/reçete/girdi/ambar koşullarıyla örs çekiç ve fırın küreği döngüleri; mevcut modifier/el soketi, tek noktada düz kutu yer tutucular. 17 ilgili kontrol ve 20 gece; son alet açı düzeltmesi native/ayna sahnesinde geçti. Envanter G güncel, asset üretilmedi/indirilmedi.

Sıradaki: ANI-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-09 (8 Ekim 2026)

Mevcut iklim sözleşmesine yağmur; aynı A* ile erişilebilir düz kutu saçağa sığınma, muhafız görevini koruma, kar fırtınasında görsel hız ×0.72 ve mevcut modifierde hafif büzülme. Ekonomi/RNG değişmez. Tam 144 kontrol ve izole 20 gece sıfır başarısız; native ve ayna geçti. Envanter G/VFX-YAGMUR güncel; asset üretilmedi/indirilmedi.

Sıradaki: ANI-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.

## Ahmet yerel full pull — 8 Ekim 2026 ~02:05 (Europe/Istanbul)

`git fetch --all --prune`; yalnız festive değişti (`af876a7` → `3fb1810`, 5 Codex commiti, yazar berk103458). Diğer 9 uzak dal yeni commit almadı ve yerel takip dalları uzakla eşit. Yerelde ileri commit yoktu; merge fast-forward oldu, conflict yok.

Gelenler:
- `7a416e7` ANI-07 — akşam/gece boşta kalan köylüler meydan ateşi çevresinde ayrı A* duraklarında ısınır (`src/koy/gorsel/ates_basi_rutini.gd`; meydan ocağı konumu sahnede tek çağrıyla).
- `afe0907` merge — Cursor BUG-03/BUG-15 düzeltmeleri ve 8 Ekim asset kuralı korunarak birleştirildi.
- `8825b61` ANI-08 — örs/çekiç ve fırın küreği döngüleri, düz kutu yer tutucularla (`src/koy/gorsel/zanaat_tezgahi.gd`, `data/zanaat_tezgahi.json`).
- `c7572f8` ANI-09 — yağmurda saçak altına sığınma, kar fırtınasında yavaş ve büzülmüş yürüyüş (`src/koy/gorsel/karakter_hava_tepkisi.gd`; `durus_duzeltici.gd` içinde `hava_egimi`; iklim denetçisine "Yağmur").
- `3fb1810` ANI-09 commitli temiz açılış denetimi notu; asset gerekmedi.

ROADMAP: ANI-07/08/09 `[x] (Codex)`; ANI-10 `[/] (Codex)`. KAP-02/03 `[/]` → `[ ]` (sahipsiz). Yeni png/glb/ogg/wav dosyası yok; envanter G tablosuna ANI07-ISINMA, ANI08-TEZGAH, ANI08-HAREKET, ANI09-SACAK, ANI09-BUZULME eklendi.

Doğrulama (yerel Godot headless): import hatasız; `ates_basi_rutini_test`, `zanaat_tezgahi_test`, `karakter_hava_test`, `karar_replik_test` ile `ates_basi_rutini_kontrol`, `zanaat_tezgahi_kontrol`, `karakter_hava_kontrol`, `acilis_bagimlilik_kontrol` sahneleri GEÇTİ. Conflict marker yok; `koy_sahnesi` / `KoyYerlesimi` / `KoyluAI` geri gelmedi.

## Codex — ANI-10 (8 Ekim 2026)

Mevcut gizli eğilim/sabotaj riskine bağlı gece kuytu ve nöbetçiden kaçış; tek satırlık plan/kare/hız adaptörleri, kayıt/RNG korunur. Tam sanity ve 20 gece sıfır hata, native/ayna geçti. Asset üretimi yok, ANI10-SINSI envanter G kaydı tamam.

Sıradaki: BEKLEME — 05:10 limit yenilenmesi. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.

## Cursor — BUG-07 / SYS-09 / SYS-11 / SYS-12 / KVR-11 (8 Ekim 2026)

Kritik BUG-07 kapandı. Önceden `metinler.csv`'de tek bir anahtar eksik ya da boş olunca Katalog doğrulaması HATALI dönüyor ve oyun "Oyun içeriği yüklenemedi" ekranında kalıyordu; bozuk tırnak bir satırdan sonraki tüm metinleri yutabiliyordu. Artık eksik anahtar uyarı olur, oyun açılır; eksik metin yerine `[KEY_NOT_FOUND] anahtar` görünür ve günlüğe bir kez uyarı düşer. İçe aktarılmış tablo bozuk/eksikse geliştirme kopyasında ham CSV hoşgörülü okunur (kapanmamış tırnak bir sonraki anahtar satırında kesilir, bozuk satır atlanır).

Dosyalar: `src/sistemler/guvenli_metin.gd` (yeni), `Ana._ready` 1 satır, `Katalog._anahtar_dogrula` 4 satır; `tools/metin_dogrula.py` (PR #2 tabanı + KVR-11 biçimi + kod/katalog anahtarı ve yer tutucu sayısı denetimi); `tools/sanity_check.py` içinde `metin-csv` adımı; `docs/METIN_ANAHTAR_STANDARDI.md`; testler `tests/unit/metin/guvenli_metin_test.gd`, `tests/tools/test_metin_dogrula.py`.

Doğrulama: Godot 4.7.2 headless import hatasız; tam `sanity_check` (ANI-10 dahil, 20 gece duman testi dahil) 0 başarısız; ana sahne açılışı hatasız. Asset gerekmedi. `koy_sahnesi`/`KoyYerlesimi`/`KoyluAI` yok.


## Codex — ANI-11 (8 Ekim 2026)

Mevcut zanaat aletleri tek gerçek BoneAttachment3D soketinde; mola/gecede aynı nesne görsel stokta, geri dönüşte yeniden kullanılır. 26 kontrol/20 gece ve native/ayna geçti; G tablosu ANI11-ALET mevcut ihtiyacı referanslıyor, asset üretimi yok. Halk hareketine yeni mantık eklenmedi.

Sıradaki: ANI-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-12 (8 Ekim 2026)

0.1–1.5 saniye kararlı idle ofseti ve mevcut modifierde üç profil; gerçek son kemik pozu farkı doğrulandı. 27 kontrol/20 gece, native/ayna geçti. Yeni klip üretilmedi; G tablosu ANI12-IDLE.

Sıradaki: ANI-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-13 (8 Ekim 2026)

Mevcut patika A* sırası bina/arazi dışı NavigationRegion3D koridorlarına bağlandı; async hazırlık ve güncel güvenli rota yedeği, gerçek kapı/engel sorgusu ve kayıt/RNG korunumu doğrulandı. Asset gerekmedi.

Sıradaki: ANI-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-14 (8 Ekim 2026)

Mevcut köylü kartı seçimine aynı strateji kamerasıyla takip ve tek Label3D ad/zanaat/eylem etiketi bağlandı; WASD/sağ tık/yapı kipi iptali, zoom, figür kaybı, gizli bilgi ve kayıt/RNG korunumu doğrulandı. Asset gerekmedi.

Sıradaki: ANI-15. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ANI-15 (8 Ekim 2026)

Duman/kıvılcım/su CPUParticles3D mekanikleri hazır bina/gerçek çalışma varışına bağlandı; uzaklık LOD, düşük grafik katmanı, reçete girdisi/gece kapanışı ve kova akışı kaynağı doğrulandı. Yeni asset yok; düz BoxMesh yer tutucuları ve eksik efektler envanter G ANI15-DUMAN/KIVILCIM/SU.

Sıradaki: TUC-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-01 (8 Ekim 2026)

Mevcut kervan 4 gun varis/2 gun konaklama; dort uzman, tek pazar satiri ve kayit gununden saf takvim. 15 kontrol, native ve ayna UI gecti; asset gerekmedi.

Sıradaki: TUC-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-02 (8 Ekim 2026)

Celep konaklamasinda okuz/inek/beygir ahira, koc agila; mevcut lojistik kaydi ve tek pazar korunur. Kapasite/kasa/uzman/kayit ve dort gercek UI islemi gecti. Eksik modeller envanter G TUC02 satirlarinda.

Sıradaki: TUC-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-03 (8 Ekim 2026)

Nalbur ziyaretlik demir/civi/tirpan/balta stogu; tek kasa/ambar ve mevcut HUD. Kalan stok optional kayitta korunur; eski demir API ayni siniri kullanir. 163 kontrol son log denetiminde sifir hata (ilk turda yakalanan dort test duzeltme sonrasi tekrar gecti), native ve ayna UI gecti. Ikonlar envanter G TUC03 satirlarinda.

Sıradaki: TUC-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-04 (8 Ekim 2026)

Kumasci/Aktar mevcut ziyaret stogunda afyon/sargi/kece/kumas satar; tek ambar/HUD. Sifahane basarili tedavisine cift malzeme +5 saglik; oyuncu kontrollu luks dagitimi dusuk Refah once. 27 ilgili kontrol, native ve ayna UI gecti; UTF-8 isim kontrolu eklendi. Ikonlar envanter G TUC04 satirlarinda.

Sıradaki: TUC-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-05 (8 Ekim 2026)

Mevcut ziyaretlerden deterministik siparis teklifi, yedi gun vade ve kalici tek sozlesme defteri. Gercek UI kabul, tekrar/uc acik siniri ve stok/kasa/RNG korunumu; 20 ilgili kontrol, native uzun pazar/defter ve ayna UI gecti. asset gerekmedi.

Sıradaki: TUC-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-06 (8 Ekim 2026)

Tam siparis teslimi tek kamu odulu ve tuccara ozgu itibar verir; cift odul engeli, vade ve sonraki sadakat stogu korundu. Mevcut pazar/defter icerigi sinirli kaydirma, sabit kapanis ve kisa icerikte dogal boy kullanir. 23 kontrol, native ve ayna UI gecti; asset gerekmedi.

Sıradaki: TUC-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-07 (8 Ekim 2026)

Siparis ihlali, tek Refah kaybi, kalici tuccar borcu, faiz ve mevcut defterden kisim/tam kamu odemesi; 23 kontrol native ve ayna UI gecti, asset gerekmedi.

Sıradaki: TUC-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-08 (8 Ekim 2026)

Silah tuccari zirh/yay/kalkan ve tek ziyaretlik kac ak tutsak teklifi; mevcut ambar, kamu kasasi, kabul/barinma yolu. 26 kontrol, native ve ayna UI gecti; G TUC08 ikon ihtiyaclari kayitli.

Sıradaki: TUC-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-09 (8 Ekim 2026)

Ortak mevsim fiyati: odun/erzak kis x3 yaz x0.75; UI ve kamu tahsilati ayni, Tekfur alet farki korunur. 27 kontrol native yaz/kis ve ayna UI gecti; asset gerekmedi.

Sıradaki: TUC-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-10 (8 Ekim 2026)

Tek pazarda kamu/kisisel satis hedefi; mevcut zimmet limit ve sosyal bedeli. 31 kontrol, native ve ayna UI gecti; asset gerekmedi.

Sıradaki: TUC-11. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-11 (8 Ekim 2026)

Kisisel karaborsa ve ayni muhafiz oda envanteri; kamu/ambar ayrimi, ziyaret makbuzu, 33 kontrol native ve ayna UI gecti. G TUC11 ikonlari kayitli.

Sıradaki: TUC-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.

TUC-11 kapanışında 33 kontrol, native/ayna UI geçti; G TUC11 ihtiyaçları kaydedildi. TUC-12 henüz alınmadı. Canlı kullanım %95 kontrol noktası; Claude devri yok. Yalnız commitli temiz açılış denetimi ve ilk materializasyon sınırlaması docs/denetim/2026-10-08-ticaret-acilis.md içindedir.


## Codex — TUC-12 (8 Ekim 2026)

Tek ziyaretlik tuccar kapi makbuzu; resmi bac kamuya, hizli giris rusveti kisisel keseye. Ret/bekleme ticareti kapatir; nufus ve CHR korunur. Tam sanity, final unit, native ve ayna UI gecti; asset gerekmedi.

Sıradaki: TUC-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-13 (8 Ekim 2026)

Mevcut sozlesme tesliminde yuzde 10/20 kisisel komisyon; ayni zimmet siniri ve sosyal bedel, tek stok/odul/itibar. 44 kontrol, native ve ayna UI gecti; asset gerekmedi.

Sıradaki: TUC-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-14 (8 Ekim 2026)

Canli hayvan kamu geri satisi; mevcut kayit/barinak/ceki, tek uretim carpani ve satin alinan koc ayni coban surusunde. 54 kontrol final unit native ve ayna UI gecti. G TUC02-OKUZ/INEK/KOC TUC14 icin guncel; asset uretilmedi.

Sıradaki: TUC-15. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — TUC-15 (8 Ekim 2026)

Mevcut kislada sureli kervan korumasi: tek kamu pesinati, ayni kisi/atama/bordro, yerel etkin nobet ve gecici Guvenlik azalmasi. 68 kontrol final unit native ve ayna UI gecti; asset gerekmedi.

Sıradaki: MEV-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-01 (8 Ekim 2026)

Dort mevsim/yedi gun ve 28 gunluk yil tek MevsimYoneticisi hesabi; eski Takvim API ince adaptor, gercek gun ve Admin iklimi ayri. 38 kontrol native iklim ve ayna unit gecti; asset gerekmedi.

Sıradaki: MEV-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-02 (8 Ekim 2026)

Single winter fuel accounting, capped cold threshold, existing resource tooltip; 42 checks passed, asset gerekmedi.

Sıradaki: MEV-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-03 (8 Ekim 2026)

Existing field and garden winter production verified, spring assignment return and save parity; 13 checks passed, asset gerekmedi.

Sıradaki: MEV-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-04 (8 Ekim 2026)

Natural winter snow ramp, shared ground/roof shader cover, single box precipitation; 11 regressions plus new UI passed; G inventory recorded.

Sıradaki: MEV-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-05 (8 Ekim 2026)

Heavy snow roof load and idle adult clearing, existing removal and equipment APIs; 52 regressions plus final UI/equipment passed, G inventory recorded.

Sıradaki: MEV-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-06 (8 Ekim 2026)

Spring melt breaks the existing water barrier; shared stone/lime repair and deferred event; 56 checks passed, asset gerekmedi.

Sıradaki: MEV-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-07 (8 Ekim 2026)

Shared well flow and reserve accounting, summer water x2, bounded spark/fire loss; 58 checks plus final overflow/rain/Admin resource passed; G inventory recorded.

Sıradaki: MEV-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-08 (8 Ekim 2026)

Full autumn granary with actual food triggers one annual harvest feast after daily morale costs; existing night report and moral HUD reach 100. Save, repeat, starvation rejection and real UI verified; 62 checks passed, mirror/native passed; asset gerekmedi.

Sıradaki: MEV-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-09 (8 Ekim 2026)

Storm/fog blur only existing CHR visual clue portrait; buttons and text stay readable, evidence unlock unchanged. 69 regression checks: two compatibility failures corrected and final CHR/weather reruns passed; native and mirror UI passed; asset gerekmedi.

Sıradaki: MEV-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-10 (8 Ekim 2026)

Winter wolf raids use existing granary and effective guards; three BoxMesh wolves follow same A* and retreat from torch patrols. 79 regression checks, final gate-test audio cleanup corrected and rerun passed; native/mirror wolf UI passed. G MEV10-KURT recorded; clean committed 343a79d opening passed after known first resource import.

Sıradaki: MEV-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-12 (8 Ekim 2026)

Existing HUD season label now shows year/day and short weather; no second panel or clock. Actual HUD boundaries, five weather presets, forced calendar distinction, restore and no side effects; 21 checks passed, native and mirror UI passed; asset gerekmedi.

Sıradaki: MEV-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-13 (8 Ekim 2026)

Severe winter adds one bounded cold patient using existing negative production flag and health. Burns/cold share persisted daily Sifahane staff slots; own flag cleanup and no double treatment. 91 checks passed, final native readable patient card and mirror import/unit/UI passed; asset gerekmedi.

Sıradaki: MEV-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-14 (8 Ekim 2026)

Shared hay stock from wheat harvest and existing market; once per cold night actual base/owned animal death, production/haul/resale and same herd arrays reflect loss. 98 regression checks plus final unit/native UI and mirror checks passed; G MEV14-SAMAN placeholder registered.

Sıradaki: MEV-15. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — MEV-15 (8 Ekim 2026)

Storm narrows existing visible gate queue to 1 or 0; all visitors retained in order, waiting NPC stress uses CHR tension/panic. 33 regression checks plus final native and mirror import/unit/UI passed. No assets needed; G checked. MEV-14 clean committed opening cb22bf4 recorded.

Sıradaki: CAS-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-01 (8 Ekim 2026)

Persist bounded hidden night target/actual-action ledger; existing theft and work-sabotage hooks add no extra RNG/damage. Intent is not evidence, only observed real acts exposed. 41 regression checks, final actual-sabotage unit and mirror import/unit passed; asset gerekmedi, G checked.

Sıradaki: CAS-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-02 (8 Ekim 2026)

Existing paid healthy night guard observes actual CAS ledger acts; one persistent report uses the same event card, intent excluded, no repeated loss, JSON and double-click safe; 43 checks, native and mirror passed; asset gerekmedi.

Sıradaki: CAS-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-03 (8 Ekim 2026)

CHR002/009 source tur/decision/stat poisoning uses actual fresh well water and existing health/food/morale once; admission secret snapshot prevents it, public symptoms hide culprit, CAS patrol observes real act; 50 checks plus native/mirror passed; asset gerekmedi.

Sıradaki: CAS-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-04 (8 Ekim 2026)

CHR001/006 source arson targets/timing use one shared existing fire outcome; same reserve water prevents loss, otherwise no-refund real building cleanup and source stock/stats; 52 checks, native and mirror passed, clean eb7e127 opening verified; asset gerekmedi.

Sıradaki: CAS-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-05 (8 Ekim 2026)

Existing square court scene reads only observed CAS acts, one modal and one existing selected figure with temporary box table/benches; pause/camera/pose restore, source evidence not duplicated; 54 checks plus final native/headless/mirror stage test passed, G CAS05-DIVAN.

Sıradaki: CAS-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-06 (8 Ekim 2026)

Actual discovered source Clue IDs continue once in villager save; same court presents only found own clues, two independent pieces incl cargo plus observed act permit one confession; no source/CSV/RNG/cash mutation; 56 checks, final native/mirror passed; asset gerekmedi.

Sıradaki: CAS-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-07 (8 Ekim 2026)

65 checks; one court verdict, jail capacity and consumption, exile/execution actual population, JSON/UI/native/mirror passed; G CAS07-ZINDAN registered.

Sıradaki: CAS-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-08 (8 Ekim 2026)

31 checks; actual third-night single shared raid, JSON and duplicate protection, native/mirror passed; asset gerekmedi.

Sıradaki: CAS-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-09 (8 Ekim 2026)

33 checks plus final actual-night unit; anonymous allegation is not guilt, immutable secrets/RNG/resources, one pending card, JSON/UI/native/mirror passed; asset gerekmedi.

Sıradaki: CAS-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-10 (8 Ekim 2026)

35 checks plus final native/pose/clue regressions; unjust rumor jail, documented sibling departure, public compensation and JSON release passed; asset gerekmedi.

Sıradaki: CAS-11. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-11 (8 Ekim 2026)

36 checks plus final 30-CHR/repeat/foreign/native/mirror; canonical Clue continuation preserves court progress and source; asset gerekmedi.

Sıradaki: CAS-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-12 (8 Ekim 2026)

37 checks; exact poison Clue/4Flag contract, discovered-load-only hint, rawFlag/legacy/JSON and native/mirror passed; asset gerekmedi.

Sıradaki: CAS-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-13 (8 Ekim 2026)

38 checks plus final wrong-Clue guard; exact fire Clue/4Flag and shared water, same building card, JSON/native/mirror passed; asset gerekmedi.

Sıradaki: CAS-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.

## Muharrir — local full pull + PR #9 hazirlik (8 Ekim 2026, TR)

- Dal: `claude/festive-volta-li1sfm`
- Onceki HEAD (onceki ozet): `59cbcc5`; bu turda origin'den CAS-07..12 fast-forward ile alindi
- Festive (merge oncesi): `6da34ad`
- Alinan: `git fetch --all --prune` + `git merge --ff-only origin/claude/festive-volta-li1sfm` (CAS-07..CAS-12, conflict yok)
- Onceki pull ozeti (59cbcc5'e kadar ANI/TUC/MEV/CAS-01..06) korundu; WIP / `_tmp_*` / stash dokunulmadi; reset/force yok
- Siradaki is: PR #9 (`cursor/roadmap-gap-verify-0b16`) merge — sadece ROADMAP.md, codex.md/Cursor.md, docs/MUHARRIR_RAPORU.md; CAS koduna dokunulmaz

## Muharrir — PR #9 merge tamam (8 Ekim 2026, TR)

- Merge commit: festive uzerinde `merge(PR-9): ROADMAP gap verify KAP-02/03`
- Festive once: `6da34ad` (CAS-12); sonra muharrir pull ozeti + PR #9 merge; push oncesi CAS-13 (`1ae259d`) birlestirildi
- Degisen dosyalar (PR): ROADMAP.md, codex.md/Cursor.md, docs/MUHARRIR_RAPORU.md
- KAP-02 / KAP-03: ROADMAP `[x] (Cursor)`; CAS-13 `[x] (Codex)`; CAS-14 Codex'te
- `python -B tools/metin_dogrula.py --kaynak` PASS
- WIP / `_tmp_*` / stash (godot-import-noise) dokunulmadi; force yok


## Codex — CAS-14 (8 Ekim 2026)

Existing court list displays only discovered source Clue cards and uses the existing submit operation; 39 checks passed, native and mirror UI passed; asset gerekmedi.

Sıradaki: CAS-15. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — CAS-15 (8 Ekim 2026)

Documented existing KAP discovery to village proof continuation ownership; all 30 CHR, repeated/foreign admission, startup source and CSV checks passed; asset gerekmedi.

Sıradaki: ODA-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-01 (8 Ekim 2026)

Independent box-placeholder room opened from the existing village actions; 36 checks and final physical-key native/headless/mirror tests passed; ODA01 asset needs recorded in inventory G.

Sıradaki: ODA-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-02 (8 Ekim 2026)

Room stash reads the existing personal purse and item count without transfers or duplicate storage; 37 checks and final zero/restore/native/mirror UI passed; asset gerekmedi.

Sıradaki: ODA-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-03 (8 Ekim 2026)

Existing personal inventory rendered as read-only room rows and bounded table boxes; 38 checks and final native/mirror, real CHR gift, JSON, empty and long-list tests passed; asset needs in G.

Sıradaki: ODA-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-04 (8 Ekim 2026)

Pure justice/corruption view from existing bribe, embezzlement and unpaid injustice receipts; 40 checks and native/mirror passed, actual decisions and repair/JSON boundaries verified; asset gerekmedi.

Sıradaki: ODA-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-05 (8 Ekim 2026)

Permanent Goz Yumma and Harac Kesme choices extend the existing purse; 42 checks plus 2 insolvency checks passed, native/mirror and actual night/ledger/JSON/overflow verified; asset gerekmedi.

Sıradaki: ODA-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-06 (8 Ekim 2026)

Ayni kalici yetenek agacinda Keskin Bakis/Gonul Bagi: kisisel odeme, gercek CHR/heybe incelemesi ve adalet/yozlasma kosullu mevcut isyan esigi; 57 kontrol onarim tekrar/native/ayna gecti. Asset gerekmedi.

Sıradaki: ODA-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-07 (8 Ekim 2026)

Gercek kisisel kasa ve yozlasmadan tek gece teftisi; integer zar/JSON, temiz/bos/bulunamadi/azil/idam, mevcut terminal ve gece raporu/Ana son ekrani; 59+5 kontrol final native/ayna gecti. Asset gerekmedi.

Sıradaki: ODA-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-08 (8 Ekim 2026)

Tek kisisel oda/yorgunluk kaydi; gercek karar ve gece, etkin CHR tecrubesi, kisisel yatak/askilik/kutuphane ve gunluk dinlenme; 63 kontrol final gece/native/ayna gecti. G uc model ihtiyaci kayitli, asset uretilmedi.

Sıradaki: ODA-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-09 (8 Ekim 2026)

Gercek haksiz ret ve gece olumunden tek vicdan/kabus makbuzu; ayni yorgunluk ve acik ruya kutusu, Clue/kimlik yok; 65 kontrol final native/ayna gecti. G ODA09-KABUS kayitli, asset uretilmedi.

Sıradaki: ODA-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-10 (8 Ekim 2026)

Saf tek epilogue: mevcut terazi/kisisel kasa, koyden bagimsiz kader, teftis onceligi; 67 regresyon ve final150/native/ayna gecti. Asset gerekmedi.

Sıradaki: ODA-11. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-11 (8 Ekim 2026)

EKO01/11 ve ODA02 tek rusvet/kasa sozlesmesi; 6 kaynak/API/gercek kasa/gosterge kontrolu gecti. Ikinci kasa yazilmadi; asset gerekmedi.

Sıradaki: ODA-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-12 (8 Ekim 2026)

Mevcut MuhafizTerazisi tek runtime, kalici makbuzlardan turetim; 6 birim/UI/API kontrolu gecti. Ikinci alan/HUD yok; asset gerekmedi.

Sıradaki: ODA-13. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-13 (8 Ekim 2026)

Gercek iki izole save/state ve yedek tam gece teftisi; 6 import/API/birim/UI kontrolu ve ayna gecti. Tek state kaynagi, ikinci slot motoru yok; asset gerekmedi.

Sıradaki: ODA-14. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-14 (8 Ekim 2026)

Mevcut ortak KeseGostergesi, tek bakiye/oda-koy yenilemesi; 6 birim/UI/API kontrolu gecti. Ikinci HUD yok; asset gerekmedi.

Sıradaki: ODA-15. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — ODA-15 (8 Ekim 2026)

ODA10 tek kader secicisinin tamamlayici denetimi; 6 kaynak/API/birim/gercek son UI gecti. Ikinci secici yok; asset gerekmedi.

Sıradaki: HAR-01. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.

## Codex — HAR-01 inceleme checkpoint
ODA01–15 tamam ve push; harita henüz mekanik olarak yapılmadı. Yukarıdaki plan codex.md/Codex.md; asset gerekmedi (yalnız inceleme).


## Codex — HAR-01 (8 Ekim 2026)

Tek salt okunur cevre haritasi, dort bolge/gercek Tekfur sayaci; 70 regresyon ve final150/native/ayna gecti. Kasa/kamera/RNG/modal korunur; G HAR01-HARITA.

Sıradaki: HAR-02. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-02 (8 Ekim 2026)

72 checks passed; native and mirror verified; asset gerekmedi

Sıradaki: HAR-03. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-03 (8 Ekim 2026)

74 checks passed; same six-night public wheat tribute; native/mirror verified; HAR03-HEYET inventory

Sıradaki: HAR-04. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-04 (8 Ekim 2026)

80 checks passed plus actual native gate; full intended package; asset gerekmedi

Sıradaki: HAR-05. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-05 (8 Ekim 2026)

91 checks passed; native/mirror same market and queue; asset gerekmedi

Sıradaki: HAR-06. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-06 (8 Ekim 2026)

99 regression checks; final real tower and next-day public-name forecast unit/headless/native/mirror PASS; BoxMesh/ColorRect placeholders recorded in G; actual day1 label verified.

Sıradaki: HAR-07. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-07 (8 Ekim 2026)

107 regression checks PASS; final real Pazar trade unit/headless/native/mirror with same-scene horse and alp refresh; public wheat and existing records, no new assets required; G verified.

Sıradaki: HAR-08. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-08 (8 Ekim 2026)

109 regression checks PASS; real Cete Pazar unit/headless/native/mirror, public payment and existing loot protection; no new assets required; G verified.

Sıradaki: HAR-09. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-09 (8 Ekim 2026)

111 regression checks PASS; actual night public reports to same event card unit/headless/native/mirror; bounded receipts, original priorities; ColorRect placeholders in G.

Sıradaki: HAR-10. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-10 (8 Ekim 2026)

Tactical placement of real guards via existing villager card, patrol and sockets; bounded optional ledger, constraints, 123 regressions and final native/mirror passed; box placeholders inventoried; HAR15 formula unchanged.

Sıradaki: HAR-11. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Codex — HAR-11 (8 Ekim 2026)

Security thresholds weight only existing eligible CHR and fallback class; neutral RNG preserved, 40 relevant regressions and native/mirror passed; asset gerekmedi.

Sıradaki: HAR-12. İlgili kontroller sonrası iki yerel kopya eşitlenir; yayın kullanıcının son yetkisine göre yapılır.


## Claude — HAR-12 (9 Ekim 2026)

Codex'in yazdığı HAR-12 paketi yeniden yazılmadan doğrulandı: Moğol (5/2/0 uyarı) ve Ağalık Tekfur heyeti aynı Gelen kuyruğunun başına kararlı sırayla eklenir; dinlemeden ileri/klavye/sıra rüşveti/sıra olayı ile geçilemez; ödeme yalnız kamu akçesi + buğday; nüfus/kadro/kese/RNG değişmez; makbuz kayıt ve snapshot'ta korunur. Birim + headless UI ve tam sanity (275 PASS, 0 hata, 20 gece) geçti. Bilinen `boulder_01.gltf` UID uyarısı sürüyor (fallback, hata değil). Asset gerekmedi.

Sıradaki: HAR-13 (Gözcü ertesi gün kafile/heyet önizlemesi). Görev düzeni: Codex yönlendirir, Claude uygular.


## Codex + Claude — HAR-13 (9 Ekim 2026)

Gözcü öngörüsü ertesi günün kafile özetini (yolcu/tüccar/heyet sayısı ve öncelikli heyetler) mevcut Hisar bilgi alanında gösterir; aynı izole kuyruktan üretilir, RNG/stok/kasa/makbuz değişmez, gizli CHR verisi gösterilmez.
Doğrulama (Claude): tam sanity 277 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset gerekmedi.

Sıradaki: HAR-14. Görev düzeni: Claude yönetir/doğrular, Codex uygular.


## Codex + Claude — HAR-14 (9 Ekim 2026)

Başarılı göç yolu (pusu) temizliği sonrası 3 gün boyunca esnaf seçim ağırlığı +1 (tavan 3); mevcut HAR-11 ağırlıklarına ince adaptör, ikinci takvim yok, aynı temizlik iki kez bonus vermez, kayıtta optional alan; pazar/harita/gözcü özetinde görünür.
Doğrulama (Claude): tam sanity 279 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset gerekmedi.

Sıradaki: HAR-15. Görev düzeni: Claude yönetir/doğrular, Codex uygular.


## Codex + Claude — HAR-15 (9 Ekim 2026)

Ağalıkta gerçek konuşlanmış muhafızların savunma hazırlığı tek Güvenlik hesabına eklenir: kişi başı floor((beceri+rol payı[devriye 1/kapı 3/sur 4])×sağlık/100) − mevcut nöbet payı, toplam tavan +20; yaralı/zindanda/kervandakiler sayılmaz, çift sayım yok. Köylü kartında görünür (not: satır kartın alt kısmında, kaydırma gerekir).
Doğrulama (Claude): tam sanity 281 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset gerekmedi.

Sıradaki: KRI-01. Görev düzeni: Claude yönetir/doğrular, Codex uygular.


## Codex + Claude — KRI-01 (9 Ekim 2026)

Kapıdan kabul edilen hasta sığınmacı gizli humma/veba kaydı getirir; ortak hazır binada gece bulaşma (kaynak başına 3 temas, gece en çok 2 yeni vaka, mevcut RNG), gece sağlık kaybı, doğal veya Şifahane (ortak kontenjan) iyileşmesi; belirti açılınca köylü kartında görünür. Codex başlattı, limit dolunca Claude tamamladı.
Doğrulama (Claude): tam sanity 283 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset gerekmedi.

Sıradaki: KRI-02. Görev düzeni: Claude yönetir/doğrular, Codex uygular.


## Codex + Claude — KRI-02 (9 Ekim 2026)

Şifahane karantinası: köylü kartından 2 gün (1 erzak, kişisel moral −2), kontenjan işler Şifahane hekimine bağlı 2–4; karantinadaki kişi bulaştırmaz/bulaşmaz, çalışmaz, maaş/inşaat/savunmaya sayılmaz, iş/ev ataması korunur, süre sonunda döner; gizli kuluçka ifşa edilmez.
Doğrulama (Claude): tam sanity 285 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset gerekmedi.

Sıradaki: KRI-03. Görev düzeni: Claude yönetir/doğrular, Codex uygular.


## Codex + Claude — KRI-03 (9 Ekim 2026)

Şifahanede çalışan yetkin hekim (CHR_008 otacı Dudu / CHR_003 cerrah Haydar; adsız usta cerrah/otacı) bulaşıcı hastalık sağlık kaybını ×0,20 yapar (veba −12→−2); Şifahaneye ilaç reçetesi (1 afyon + 1 su), ilaçla tedavi +25 sağlık, ilaç yoksa eski 2 erzak/+10. BİLİNEN SORUN (eski, KRI-03 dışı): bina çalışan satırında uzmanlık sınıftan türetiliyor (oturum.gd:378 esnaf→demirci), CHR_008 'usta demirci' görünüyor.
Doğrulama (Claude): tam sanity 287 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset gerekmedi.

Sıradaki: KRI-04. Görev düzeni: Claude yönetir/doğrular, Codex uygular.

## Codex — KRI-04 uygulaması (9 Ekim 2026; Claude incelemesi bekleniyor)

Mevcut tek kuyu kaynağında üç gecelik kirlenme; gerçek CAS sabotajı, debug kuyusu, kırık bent ve açık hasta yoğunluğu eşik geçişi bağlı. Tifo aynı sağlık motorunda su kaynaklıdır, kişiler arası bulaşmaz; temas/su gecelik iki yeni vaka sınırını paylaşır. Meydan kuyu tıklaması mevcut bina bilgisinde durumu ve 2 kireçle acil dezenfeksiyonu açar; hasta kartında açık tifo belirtisi görünür. Önce ayrılmış su korunur, kirli kuyudan yeni rezerv ayrılmaz. Bent onarımı ve CAS kanıt/ifşa kuralları korunur; kireç hastayı iyileştirmez. Optional/legacy kayıt, birim ve gerçek gece/kart/kayıt otomasyonu eklendi; GDD design/gdd/kuyu-kirliligi.md. Asset gerekmedi.

KRI-04 ROADMAP [/] kalır; kapanış yetkisi Claude Code'da. Bu teslimde yalnız kanonik kopya; commit/push/ayna/.import yok. Son headless kanıt ve “KRI-04 nerede kaldı” notları codex.md/Codex.md ve work/kri04/ içinde.


## Codex + Claude — KRI-04 (9 Ekim 2026)

Taşkın, CAS kuyu sabotajı, debug enjektörü veya hasta yoğunluğu (≥3 kişi ve ≥%25) kuyuyu 3 gece kirletir; kirli kuyudan taze su içenlerde %25 tifo (KRI-01 motorunda su kaynaklı, kişiler arası bulaşmaz, gece 2 vaka sınırı paylaşılır); meydan kuyusu/su binası bilgisinden ve pazardan 2 kireçle acil dezenfeksiyon; fail kimliği ifşa edilmez.
Doğrulama (Claude): tam sanity 289 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset gerekmedi.

Sıradaki: KRI-05. Görev düzeni: Claude yönetir/doğrular, Codex uygular.


## Codex + Claude — KRI-05 (9 Ekim 2026)

Ölüm olan gecenin raporunda Toplu mezar / Cenaze töreni seçimi (seçilmeden sabaha geçilmez; otomatik oyuncuda ücretsiz toplu mezar). Yas: ölü başına −3 moral, tavan −12, 2 gün, yığılmaz, kesilen miktar geri verilir. Tören: ölü başına 2 erzak + 2 akçe (tavan 6), yası yarıya indirir, katılanlar o gün −%10 üretim, salgında katılımcılar arası temas KRI-01 kapısıyla. Salgında toplu mezar kuyu kirliliği (KRI-04). Mezar kutu yer tutucu.
Doğrulama (Claude): tam sanity 291 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset: kutu yer tutucu (envanter KRI05-MEZAR).

Sıradaki: KRI-06. Görev düzeni: Claude yönetir/doğrular, Codex uygular.

## Codex uygulaması — KRI-06 (9 Ekim 2026, Claude incelemesi bekliyor)

İki ardışık gece erzak 0 → mevcut isyanın kıtlık tetikleyicisi, kırık ortak ambar kapısı, yiyecek dışı stoktan deterministik yağma (tür başına 5 / toplam 20 tavan; tek mevcut Güvenlikle azaltılır), −8 moral/huzur etkisi. Aynı kıtlık tekrar yağmalanmaz; gerçek erzak girişi sayacı anında sıfırlar. Onarım: 4 taş + 6 kereste; bu yapılana kadar kapasite %80 ve yerel ambar koruması Güvenlikten 20 düşük. Dolu ambardaki EKO-12 taşması yağmadan ayrı rapor/bilanço kalemidir. HUD/bina kartı ve gece raporu, optional/legacy kayıt, KRI-14 için kitlik_tetiklendi sinyali hazır. Açık raporda gündüz onarımı kilitlidir.

Yeni KitlikIsyani + AmbarKapisiPaneli; mevcut çekirdeğe ince adaptörler. Birim ve gerçek iki gece/sabah/onarım/GuvenliKayit sahnesi sanity listesinde. İstenen tüketim, iflas, mevcut isyan/memnuniyet, ambar, kundak, cenaze, muhafız/devriye, Güvenlik ve 20 gece headless kontrolleri geçti. Tasarım: design/gdd/kitlik-isyani.md; ayrıntı ve kanıt codex.md/Codex.md, work/kri06/.

Asset gerekmedi; envanter kontrol edildi. ROADMAP [/] değişmedi. Kullanıcının bu paket talimatıyla yalnız kanonik kopya; commit/push/ayna/.import değişikliği yok. Claude'un tam sanity/görünür oyun incelemesi ve kapanışı bekleniyor; KRI-07 alınmadı.


## Codex + Claude — KRI-06 (9 Ekim 2026)

Erzak 2 gece üst üste 0 → mevcut isyan akışında kıtlık isyanı: ambar kapısı kırılır, gıda dışı stoktan tavanlı yağma (tür başı 5, toplam 20; Güvenlik yağmayı azaltır), moral −8, kapı 4 taş + 6 kereste ile onarılana kadar ambar kapasitesi −%20; erzak gelince seri sıfırlanır; KRI-14 için kitlik_tetiklendi sinyali. Claude düzeltmesi: ambar_kapisi_paneli.gd KoyEkrani statik tipini kaldırdı (hud.gd → Ses autoload derleme hatası, hud_islem_test FAIL idi).
Doğrulama (Claude): tam sanity 293 PASS / 0 hata / 20 gece (ilk koşu 1 FAIL, düzeltildi); Godot görünür pencerede incelendi. Asset: asset gerekmedi.

Sıradaki: KRI-07. Görev düzeni: Claude yönetir/doğrular, Codex uygular.

## 9 Ekim 2026 — KRI-07 uygulama notu (Codex, Claude incelemesi bekliyor)
Çınar altı meclisi mevcut HUD'dan aktif kıtlık isyanı, açık salgın belirtisi, kirli kuyu ve yas için toplanır. 2–3 somut seçenek mevcut aş/vergi/karantina/kireç/cenaze API'lerini kullanır. Moral, sadakat, açık etkilenme ve aynı toplumsal grubun açık sıkıntıları deterministik oy üretir; yalnız toplam oy dağılımı gösterilir, kimlik/gizli eğilim/RNG yok. Uygulama +4 sadakat/+3 moral, muhafız reddi −5 adalet/−6 sadakat. Kriz başına bir kez, genel 2 gün bekleme, bedel anında kontrol ve optional/legacy güvenli kayıt. KRI-06 erzak sayacı sıfırlansa da aktif kıtlık kaynaklı isyan dönemi sürer; aş kararı için erzak tedarik edilebilir. Yeni dosya + ince HUD/köy/gece/kayıt adaptörü; HUD bağımlılığında statik KoyEkrani/autoload tipi yok. Yeni birim ve gerçek GuvenliKayit/oy/uygulama-ret/kıtlık sahnesi sanity listesinde. Tasarım: design/gdd/cinar-alti-meclisi.md. Asset gerekmedi; mevcut HUD/Button/Label kullanıldı, envanter kontrol edildi. ROADMAP [/] korunur; kapanış, commit/push/ayna yapılmadı.


## Codex + Claude — KRI-07 (9 Ekim 2026)

Aktif krizde (kıtlık isyanı, salgın belirtisi, kirli kuyu, yas) HUD'dan çınar altı meclisi: kriz başına bir kez, 2 gün bekleme; 2–3 somut seçenek mevcut API'lerle (aş, vergi, karantina, kireç, tören/toplu mezar); köylüler moral/sadakat/açlık/belirti/grup durumuna göre deterministik gizli oy (kayıtta tekil oy/kimlik yok); halkın kararını uygulamak sadakat/moral artırır, muhafız reddi adalet/sadakat düşürür; karar beklerken gece kapalı.
Doğrulama (Claude): tam sanity 295 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset: asset gerekmedi.

Sıradaki: KRI-08. Görev düzeni: Claude yönetir/doğrular, Codex uygular.


## Codex + Claude — KRI-08 (10 Ekim 2026)

Ağır kriz (kirli kuyu, salgın yası, kıtlık isyanı) sürerken fısıltı söylentisi yalnız açık önyargı tetikleyicisi olan (otacı/cerrah ya da açık yabancı bayrağı) masum bir köylüyü hedef alır; gizli kimlik/CHR sırrı/cinsiyet kullanılmaz. Oyuncu: Koru (kısa moral bedeli, adalet+), Gerçek sebebi göster (kriz çözülünce), Göz yum/Sürgün (hedef ayrılır, adalet/vicdan çöker, şifacıysa hekim kaybı). Kart masumiyeti açıkça söyler.
Doğrulama (Claude): tam sanity 297 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset: asset gerekmedi.

Sıradaki: KRI-09. Görev düzeni: Claude yönetir/doğrular, Codex uygular.


## Codex + Claude — KRI-11 (10 Ekim 2026)

KRI-11: kapıda yüz/heybe incelemesiyle açık hastalık belirtisi (irin, kanlı öksürük, ateş) mevcut IpucuYoneticisi'ne şüphe olarak düşer; kabul yolları karantina şartına bağlanır (KRI-02). Gizli kuluçka ifşa edilmez. Codex yazdı, Codex limiti dolunca Claude tam sanity ve görsel incelemeyle tamamladı.
Doğrulama (Claude): tam sanity 304 PASS / 0 hata / 20 gece; Godot görünür pencerede incelendi. Asset: asset gerekmedi.

Sıradaki: KRI-12. Görev düzeni: Claude yönetir/doğrular, Codex uygular.

## Claude — KRI-12 … SYS-20 (10 Ekim 2026)

KRI-12 açlık–sağlık çaprazı, KRI-13 Şifahane triyajı/yatak çöküşü, KRI-14 kıtlıkta nöbetçi ambara, KRI-15 salgında şifalı ot, SYS-16 diyalog sırası kaydı, SYS-17 diyalog mantığı, SYS-18 atıl bayraklar, SYS-19 2. perde 12 gece, SYS-20 beş nihai son + epilog. Codex limiti 15 Ekim'e kadar dolu olduğundan Claude yazdı; tam sanity 319 PASS / 0 hata / 20 gece; görünür Godot vitrini (KRI-12/13/15 rapor satırları, SYS-20 son ekranı). Asset gerekmedi.

ROADMAP'te açık madde kalmadı. Sıradaki: Codex limiti yenilenince öz denetim + Claude son denetimi.

## 15 Kasım 2026 — GRV-02 (Codex-Berk)
Ayarların zemini mevcut Tema Panel stilini miras alır; yerel ColorRect kaldırıldı, 760 piksel sağ kenar 160 oldu. Gerçek ekran 1600x900/1280x720 ve negatif ColorRect mutasyonu doğrulandı; ayarlar regresyonu geçti. Import script/parse hatası yok; editör kapanış sızıntıları sürüyor. ARY-01 seçimi yapılmadı, asset gerekmedi.

## 15 Kasım 2026 — GRV-09 (Codex-Berk)
Pazar satış/fiyat/kaydırma dosyalarının mevcut tema bağları hedefli headless taramayla doğrulandı. Üç betik yüklenir ve oyunda çağrılır; yerel renk/stil 0. Ham Color ekleme mutasyonu testte exit1 üretir. Yeni test eklendi, fiyat motoru değiştirilmedi. Asset gerekmedi.

## 15 Kasım 2026 — GRV-14 (Codex-Berk)
Tema kullanan gerçek köylü kartındaki güvenlik satırı iki çözünürlükte görünür, modelle aynı, kaydırma dışında ve tema fontundadır. Yeni hedefli headless test exit0, negatif mutasyon exit1. Üretim kodu değişmedi; asset gerekmedi.

## 15 Kasım 2026 — GRV-17 (Codex-Berk)
Ortak odak stili AYR odak_cercevesi normal/kalın/normal geçişinde 1/3/1 kalınlık verir; iki düğme aynı kaynak ve metin rengini kullanır. Hedefli test exit0, bozuk kalınlık mutasyonu exit1. Üretim kodu değişmedi; asset gerekmedi.

## 15 Kasım 2026 — GRV-24 (Codex-Berk)
Hafıza defteri ortak panel stilini miras alır; var olan seçilmiş sayfa dokusu korunur. Soluk satır renk tanımlamak yerine yalnız saydamlığı değiştirir. Hedef kabul ve HFZ-01…32 birim testi exit0/0 hata. Asset gerekmedi.

## 15 Kasım 2026 — GRV-25 (Codex-Berk)
Kontroller ve dil seçenekleri artık mevcut ayar sekmelerinde çalışır. Yeni ince köprü, mevcut tuş eşleme ve dil API'sini kullanır. Yedi gerçek sekme geçişinde tek ekran/tek içerik; negatif köprü testi ve ayarlar regresyonu geçti. Asset gerekmedi.

- 2026-11-15 GRV-46 (Codex-Berk): Harman çizimi ve ıska geri bildirimi mevcut Kabuk/Renkler/Hud paletine bağlandı; gerçek fabrika, isabet ve kaçırma davranışı sınandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-47 (Codex-Berk): Okçuluk hedefi ve ok çizimleri ortak Kabuk/Renkler/Hud paletini okur; gerçek merkez atışı ve ıska puanı sınandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-49 (Codex-Berk): Kapı görüş uyarısındaki 22 sabiti Kabuk.KUCUK kaynağına bağlandı; shader ve hava davranışı korundu. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-51 (Codex-Berk): Divan sorgusu zaten tema mirasını kullanıyor; dosya taraması, canlı çağrı bağı ve dört düğme durumu kabul testine eklendi. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-52 (Codex-Berk): Hüküm panelinin ortak temadan aldığı düğme durumları, oyundaki çağrısı ve yerel stil yokluğu sınandı; hüküm mekaniği regresyonu da geçti. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-53 (Codex-Berk): Haksızlık paneli ortak tema mirasıyla çalışır; tarama ve gerçek tazminat ekranı regresyonu doğrulandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-55 (Codex-Berk): Ambar onarım düğmesi ortak temayı miras alır; yerel renk/stil yokluğu ve canlı HUD çağrısı doğrulandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-57 (Codex-Berk): Meclis kabuğu tema mirasını kullanır; kaynak taraması ve gerçek meclis UI regresyonu doğrulandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-58 (Codex-Berk): Harita bağlantısı ortak düğme durumlarını kullanır; tarama ve mevcut harita ekranı regresyonu doğrulandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-59 (Codex-Berk): Hekim bilgi satırı tema mirasını kullanır; kaynak ve gerçek ilaç bilgi ekranı regresyonu doğrulandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-62 (Codex-Berk): Kese göstergesi mevcut ortak renk kaynağını kullanır; tarama ve kişisel para göstergesi regresyonu doğrulandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-31 (Codex-Berk): CHR konuşma seçeneklerinde yerel renk/stil yokluğu ve canlı oyun çağrısı bağı doğrulandı; mevcut ortak tema korunur. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-36 (Codex-Berk): Köy alt kabuğu ve eylem düğmesindeki yerel stil kopyaları kaldırıldı; ortak panel ve dört düğme durumu doğrudan tema mirasından gelir. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-50 (Codex-Berk): Divan panelindeki yerel stil kopyası kaldırıldı; aynı PanelContainer ortak tema stilini miras alır. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-54 (Codex-Berk): Divan kanıt kartındaki yerel panel stili kaldırıldı; ortak tema mirası ve canlı çağrı doğrulandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-101 (Codex-Berk): Teşhis adaptörünün ortak tema mirası, yerel renk/stil yokluğu ve canlı kapı çağrısı doğrulandı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-38 (Codex-Berk): Atama önizlemesinin olumlu ve olumsuz rengi mevcut Kabuk.MORAL ve Hud.UYARI kaynaklarına bağlandı; atama kuralları değişmedi. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-34 (Codex-Berk): Eşya kartı yerel boş düğme stilleri yerine ortak tema ve flat davranışını kullanır; kenar alfa değerleri ortak renk kopyasında ayarlanır. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-48 (Codex-Berk): Tansiyon üç rengi ortak kabuk kaynaklarına bağlandı; ProgressBar stili tema mirasından gelir ve mevcut kademe rengi çubuğa uygulanır. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-61 (Codex-Berk): Kaynak kartının renkleri Kabuk kaynaklarına bağlandı; PanelContainer ortak panel stilini miras alır. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-70 (Codex-Berk): Yapı kartındaki özel düğme stilleri kaldırıldı; normal, odak, basılı ve kapalı stiller ortak temadan gelir. Kilit ve maliyet koşulları korundu. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-94 (Codex-Berk): Gezgin stok kutusu Kabuk.yer_tutucu üzerinden kurulur; saman rengi veriden, su ve kumaş renkleri ortak kabuktan gelir. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-96 (Codex-Berk): Kişisel eşya kutusu ortak Kabuk.yer_tutucu fabrikasına bağlandı; kişisel para ve stok davranışı değişmedi. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-06 (Codex-Berk): Kapının tam ekran zemin kutusu ortak Panel stilini miras alır; 3B sahne ve konuşma akışı korunur. İki konuşma dosyasında yerel stil taraması sıfırdır. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-10 (Codex-Berk): Divan ekranı ile sorgu, hüküm ve haksızlık panellerinin dördü ortak temayı kullanır; birleşik dosya kabulü sıfır yerel stil doğruladı. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-11 (Codex-Berk): Odanın yerel zemin rengi ve panel stili kaldırıldı; mevcut 3B oda korunarak Panel ve PanelContainer ortak temayı miras alır. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV-08 (Codex-Berk): Köy HUD klasörünün tamamı ortak kaynak taramasından geçti; kalan yerel renk/punto ve kutu kurulumları Kabuk/Tema kaynaklarına taşındı. İşlevler değiştirilmedi. Hedefli headless kabul ve bozulma deneyi geçti. Asset gerekmedi.

- 2026-11-15 GRV kapanışı (Codex-Berk): 27 madde yayımlandı; 63 HUD betiği ortak kaynak taramasında temiz. Soğuk commitli kopyada gerçek menü testi exit0/script0/ERROR0. Import script/parse0, editör kapanışında3 kaynak ERROR. Dört oyun regresyonu ve kapsam dışı metin/kabuk kontrolleri kaldığından tam kapanış verilmedi. Kanıt: docs/denetim/2026-11-15-grv-codex.md. Asset gerekmedi; kota görünmüyor.

- 2026-11-16 GRV-56 (Codex-Berk): Eski fixture yap? bilgisi ve faz s?zle?mesine uyarland?; assertionlar ge?ti, renderer ERROR1 nedeniyle [/] korunuyor. Asset gerekmedi.

- 2026-11-16 GRV-60 (Codex-Berk): Şifahane fixture yaşayan kişide yapı bilgisi, hazır K1 taş ocağı ve gereken alet stoğuyla kurulur. Null kurulum erken başarısız çıkar; koruma, sürgün, kayıt ve kireçleme gerçek oyun testi geçti. Hedefli testler temiz, bozulma yakalandı. Asset gerekmedi.

- 2026-11-16 GRV-63 (Codex-Berk): Ambar fixture gerçek yapı bilgisi ve yeterli kapasiteyle kurulur; geçici kurulum kişisi yangın nüfusuna katılmaz. Gerçek ipucu, suyla yangını kurtarma ve çift gece tıklaması testi temiz geçti. Hedefli testler temiz, bozulma yakalandı. Asset gerekmedi.

- 2026-11-16 GRV-64 (Codex-Berk): Gerçek kuyu testi hatası giderildi: gecikmeli spawn ilk varış/dönüş tarihine uyar, uygun olmayan karakter ve makbuz sonraki güne kalır. Aynı kayıt tek kişi üretir. Erken varış/dönüş ve çift çağrı regresyonu geçti; uygunluk koruması kaldırılan mutasyon exit1 verdi. Hedefli testler temiz, bozulma yakalandı. Asset gerekmedi.

- 2026-11-16 GRV-16 (Codex-Berk): MenuSatiri yerel boş StyleBox override yerine ortak düğme stillerini miras alır; tema zemini çizilir, süs ve erişilebilir metin korunur. Gerçek Ana.ana_menu kayıtsız Devam görünür/disabled ve etkin ilk odak kabulü geçti. flat=true mutasyonu testte dört hata verdi. Hedefli testler temiz, bozulma yakalandı. Asset gerekmedi.

- 2026-11-16 GRV-07 (Codex-Berk): Gerçek KapiEkrani._karar_goster fabrikasıyla karar satırlarının normal/hover/pressed/disabled StyleBox kimliği ortak temayla eşleşti; görünür kapalı karar ve kayıt değişmezliği geçti. GRV-16 ortak satır düzeltmesi üstünden doğrulandı; yeni karar türü yok. flat=true mutasyonunu gerçek kapı testi yakaladı. Hedefli testler temiz, bozulma yakalandı. Asset gerekmedi.
