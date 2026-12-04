# Animasyon Denetimi (Alpha)

**Tarih:** 4 Aralık 2026  
**Kapsam:** `assets/model/karakter/*_yuru.glb` (**68** dosya) ve `assets/model/hareket/*.res` (**383** dosya; 67 karakter × standart klipler + `muhafiz_temkinli_bekle.res`).  
**Önizleme Sahnesi:** `tests/oto/animasyon_onizleme.tscn` (pencereli çoklu kare çekimi + biyomekanik ölçüm, temas sayfaları `tests/oto/ekran/2026-12-04/animasyon_onizleme/*.jpg`).

## Özet

- Denetlenen karakter: **68**
- Denetlenen standart klip: **450** (+1 özel ek klip: `muhafiz_temkinli_bekle.res`)
- Sorun saptanan klip: **263**

> **Görsel Doğrulama Notları (Kritik Bulgular):**
> - **`aydogdu` (`bekle`, `konus`, `sevinc`, `ofke`, `panik`, `gergin`):** Tüm `.res` kliplerinde baş/omurga geriye bükülüp sırtın içine gömülüyor, gövde ters dönüyor (`Spine02` 136°–142°, `Hips` 110°–124°, `uzuv_kirik` + `yanlis_iskelet`). Yalnız `yuru` klibi düzgün.
> - **`asker` (`bekle`, `konus`, `sevinc`, `ofke`, `panik`, `gergin`):** Baş sürekli sağa 71°–101° yatık (`Head` dinlenme sapması).
> - **`haberci` (`bekle`..`gergin`):** Omuz ve üst kollar dışa doğru bükük/kırık görünümde (`BOZUK_KARAKTER_YEDEK` içinde `turkmen_bey_adami`na yönlendirilmiş).
> - **`ciftci`:** İnce uzun kollar ve şişik göğüs deformasyonu (`BOZUK_KARAKTER_YEDEK` içinde `usta`ya yönlendirilmiş).
> - **`chr_011`:** Sırtındaki dev çuval yürüyüş ve eğilme kliplerinde baş/gövdeyi örtüyor (`BOZUK_KARAKTER_YEDEK` içinde `esnaf`a yönlendirilmiş).
> - **`panik` klipleri (genel):** Çoğu karakterde yere çökme ve kalkma sırasında kök XZ/Y kayması (`0.28–0.35 m`) ve son karede kadraj dışına taşma görülüyor.

## Bozuk / Sorunlu Klipler Listesi

| Karakter | Klip | Süre (s) | Sorun Türü | Açıklama |
|---|---|---:|---|---|
| `aktar` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.17 m |
| `aktar` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `aktar` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `asker` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 55.1°; Ayak yüksekliği zemin dışı: 0.16 m |
| `asker` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 101.6°; İlk kare neck dinlenme sapması 43.0°; İlk kare RightShoulder dinlenme sapması 49.2° |
| `asker` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 78.5°; İlk kare RightShoulder dinlenme sapması 51.8° |
| `asker` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 71.3°; İlk kare RightShoulder dinlenme sapması 52.8° |
| `asker` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 74.1° |
| `asker` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık, Kayan / zemin dışı | İlk kare Head dinlenme sapması 86.4°; İlk kare neck dinlenme sapması 66.7°; İlk kare RightShoulder dinlenme sapması 47.4°; El açıklığı=0.63*boy, maks kare değişim=33.5°; Yerinde klipte kök XZ kayması: 0.33 m |
| `asker` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 76.4°; İlk kare neck dinlenme sapması 43.1° |
| `aydogdu` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması, Kollar/bacaklar kırık | İlk kare LeftShoulder dinlenme sapması 122.0°; İlk kare RightShoulder dinlenme sapması 112.0°; İlk kare Spine dinlenme sapması 37.9°; İlk kare Spine02 dinlenme sapması 136.2°; İlk kare Hips dinlenme sapması 116.7°; Uzuv kemiğinde >142° aşırı bükülme |
| `aydogdu` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması, Kollar/bacaklar kırık | İlk kare LeftShoulder dinlenme sapması 124.1°; İlk kare RightShoulder dinlenme sapması 114.4°; İlk kare Spine02 dinlenme sapması 140.1°; İlk kare Hips dinlenme sapması 123.1°; Uzuv kemiğinde >142° aşırı bükülme |
| `aydogdu` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması, Kollar/bacaklar kırık | İlk kare LeftShoulder dinlenme sapması 124.2°; İlk kare RightShoulder dinlenme sapması 114.2°; İlk kare Spine02 dinlenme sapması 137.5°; İlk kare Hips dinlenme sapması 123.4°; Uzuv kemiğinde >142° aşırı bükülme |
| `aydogdu` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması, Kollar/bacaklar kırık | İlk kare LeftShoulder dinlenme sapması 122.8°; İlk kare RightShoulder dinlenme sapması 114.0°; İlk kare Spine02 dinlenme sapması 135.1°; İlk kare Hips dinlenme sapması 122.2°; Uzuv kemiğinde >142° aşırı bükülme |
| `aydogdu` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kollar/bacaklar kırık, Kayan / zemin dışı | İlk kare neck dinlenme sapması 44.4°; İlk kare LeftShoulder dinlenme sapması 123.3°; İlk kare RightShoulder dinlenme sapması 113.9°; İlk kare Spine02 dinlenme sapması 142.7°; İlk kare Hips dinlenme sapması 110.8°; Uzuv kemiğinde >142° aşırı bükülme; Yerinde klipte kök XZ kayması: 0.30 m |
| `aydogdu` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması, Kollar/bacaklar kırık | İlk kare LeftShoulder dinlenme sapması 122.6°; İlk kare RightShoulder dinlenme sapması 114.0°; İlk kare Spine02 dinlenme sapması 138.2°; İlk kare Hips dinlenme sapması 124.5°; Uzuv kemiğinde >142° aşırı bükülme |
| `ayse_baci` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 52.3°; İlk kare RightShoulder dinlenme sapması 52.1° |
| `ayse_baci` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 137.5°; İlk kare neck dinlenme sapması 124.0°; İlk kare RightShoulder dinlenme sapması 80.0° |
| `ayse_baci` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 116.3°; İlk kare neck dinlenme sapması 113.4°; İlk kare LeftShoulder dinlenme sapması 51.6°; İlk kare RightShoulder dinlenme sapması 82.1° |
| `ayse_baci` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 111.8°; İlk kare neck dinlenme sapması 111.8°; İlk kare LeftShoulder dinlenme sapması 50.8°; İlk kare RightShoulder dinlenme sapması 83.2° |
| `ayse_baci` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 112.2°; İlk kare neck dinlenme sapması 115.1°; İlk kare LeftShoulder dinlenme sapması 52.0°; İlk kare RightShoulder dinlenme sapması 73.5° |
| `ayse_baci` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık, Kayan / zemin dışı | İlk kare Head dinlenme sapması 117.6°; İlk kare neck dinlenme sapması 136.5°; İlk kare LeftShoulder dinlenme sapması 53.5°; İlk kare RightShoulder dinlenme sapması 80.3°; El açıklığı=0.70*boy, maks kare değişim=33.3°; Yerinde klipte kök XZ kayması: 0.31 m |
| `ayse_baci` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 115.0°; İlk kare neck dinlenme sapması 117.4°; İlk kare LeftShoulder dinlenme sapması 48.7°; İlk kare RightShoulder dinlenme sapması 72.6° |
| `bey` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `bey` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `bey` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `cavus` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `cavus` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `celep` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.17 m |
| `celep` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `celep` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `celep` | `gergin` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_001` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_001` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_001` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 46.9° |
| `chr_001` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık, Kayan / zemin dışı | İlk kare Head dinlenme sapması 83.7°; İlk kare RightShoulder dinlenme sapması 49.0°; El açıklığı=0.66*boy, maks kare değişim=34.2°; Yerinde klipte kök XZ kayması: 0.35 m |
| `chr_001` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 59.4° |
| `chr_002` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_002` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_002` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_003` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_003` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_003` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 141.5° |
| `chr_003` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_003` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 141.4° |
| `chr_004` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_004` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 46.4° |
| `chr_004` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 47.7° |
| `chr_004` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık, Kayan / zemin dışı | İlk kare Head dinlenme sapması 119.6°; İlk kare RightShoulder dinlenme sapması 52.3°; El açıklığı=0.63*boy, maks kare değişim=33.4°; Ayak yüksekliği zemin dışı: 0.18 m |
| `chr_004` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 94.1°; Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_005` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_005` | `panik` | 2.57 | T/A-pozda kollar açık, Kayan / zemin dışı | El açıklığı=0.63*boy, maks kare değişim=33.1°; Yerinde klipte kök XZ kayması: 0.34 m |
| `chr_006` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 46.2°; Yerinde klipte kök XZ kayması: 0.34 m |
| `chr_007` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_007` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 48.0°; Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_007` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 52.3° |
| `chr_007` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 53.7° |
| `chr_007` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 47.7° |
| `chr_007` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 61.8°; El açıklığı=0.64*boy, maks kare değişim=33.4°; Ayak yüksekliği zemin dışı: 0.17 m |
| `chr_007` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 53.0°; Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_008` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_008` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.27 m |
| `chr_008` | `gergin` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_009` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.18 m |
| `chr_009` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_009` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.31 m |
| `chr_010` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_010` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_010` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.32 m |
| `chr_011` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 46.1°; İlk kare RightShoulder dinlenme sapması 61.2°; Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_011` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 65.1°; El açıklığı=0.67*boy, maks kare değişim=48.3°; Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_011` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 68.9° |
| `chr_011` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 70.2° |
| `chr_011` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 58.9° |
| `chr_011` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık, Kollar/bacaklar kırık, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 68.4°; El açıklığı=0.83*boy, maks kare değişim=33.0°; Uzuv kemiğinde >142° aşırı bükülme; Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_011` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık | İlk kare RightShoulder dinlenme sapması 57.6°; El açıklığı=0.69*boy, maks kare değişim=52.3° |
| `chr_012` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.29 m |
| `chr_013` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 50.8°; Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_013` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 46.5° |
| `chr_013` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 51.3° |
| `chr_013` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 52.5° |
| `chr_013` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 55.7° |
| `chr_013` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 49.7°; Yerinde klipte kök XZ kayması: 0.27 m |
| `chr_013` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 55.1° |
| `chr_014` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_014` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_015` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_015` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.29 m |
| `chr_016` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_016` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.31 m |
| `chr_017` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_017` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.28 m |
| `chr_018` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_018` | `panik` | 2.57 | T/A-pozda kollar açık, Kayan / zemin dışı | El açıklığı=0.63*boy, maks kare değişim=33.0°; Yerinde klipte kök XZ kayması: 0.28 m |
| `chr_019` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.18 m |
| `chr_019` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_019` | `konus` | 4.00 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_019` | `sevinc` | 7.70 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_019` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_020` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_020` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_020` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 55.6° |
| `chr_020` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_020` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 53.1° |
| `chr_021` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.18 m |
| `chr_021` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_021` | `konus` | 4.00 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_021` | `sevinc` | 7.70 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_021` | `panik` | 2.57 | T/A-pozda kollar açık, Kayan / zemin dışı | El açıklığı=0.66*boy, maks kare değişim=33.0°; Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_021` | `gergin` | 4.03 | T/A-pozda kollar açık | El açıklığı=0.63*boy, maks kare değişim=52.3° |
| `chr_022` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_022` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_022` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_023` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 53.4°; İlk kare RightShoulder dinlenme sapması 50.5°; Ayak yüksekliği zemin dışı: 0.17 m |
| `chr_023` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 50.4°; Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_023` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 55.1° |
| `chr_023` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 55.8° |
| `chr_023` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 45.6° |
| `chr_023` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_023` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 43.2° |
| `chr_024` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 46.7°; Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_024` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_024` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 48.6° |
| `chr_024` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 49.7° |
| `chr_024` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 114.3°; İlk kare neck dinlenme sapması 97.9° |
| `chr_024` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_024` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 116.1°; İlk kare neck dinlenme sapması 84.3° |
| `chr_025` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `chr_025` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_025` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 178.2° |
| `chr_025` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_025` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 178.6° |
| `chr_026` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 63.0°; İlk kare RightShoulder dinlenme sapması 53.9°; Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_026` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 50.0°; İlk kare RightShoulder dinlenme sapması 54.9°; Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_026` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 54.4°; İlk kare RightShoulder dinlenme sapması 59.0° |
| `chr_026` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 54.4°; İlk kare RightShoulder dinlenme sapması 60.1° |
| `chr_026` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 111.6°; İlk kare RightShoulder dinlenme sapması 59.5° |
| `chr_026` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kollar/bacaklar kırık, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 53.3°; Uzuv kemiğinde >142° aşırı bükülme; Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_026` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 113.3°; İlk kare neck dinlenme sapması 41.3°; İlk kare RightShoulder dinlenme sapması 58.6° |
| `chr_027` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `chr_027` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_027` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 160.6° |
| `chr_027` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_027` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 160.1° |
| `chr_028` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 48.3°; Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_028` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 46.4°; Ayak yüksekliği zemin dışı: 0.13 m |
| `chr_028` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 49.6° |
| `chr_028` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 50.5° |
| `chr_028` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_029` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_029` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `chr_030` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 54.0°; Ayak yüksekliği zemin dışı: 0.15 m |
| `chr_030` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 46.3° |
| `chr_030` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 46.3° |
| `chr_030` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `ciftci` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 59.8°; İlk kare RightShoulder dinlenme sapması 61.5°; Ayak yüksekliği zemin dışı: 0.14 m |
| `ciftci` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare neck dinlenme sapması 63.7°; İlk kare LeftShoulder dinlenme sapması 49.9°; İlk kare RightShoulder dinlenme sapması 88.8°; İlk kare Spine01 dinlenme sapması 43.5° |
| `ciftci` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare neck dinlenme sapması 72.4°; İlk kare LeftShoulder dinlenme sapması 50.0°; İlk kare RightShoulder dinlenme sapması 89.6°; İlk kare Spine01 dinlenme sapması 42.2° |
| `ciftci` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare neck dinlenme sapması 63.4°; İlk kare RightShoulder dinlenme sapması 70.0°; İlk kare Spine01 dinlenme sapması 38.3° |
| `ciftci` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare neck dinlenme sapması 42.8°; İlk kare RightShoulder dinlenme sapması 80.8°; İlk kare Spine01 dinlenme sapması 39.5°; İlk kare Spine02 dinlenme sapması 32.2°; Yerinde klipte kök XZ kayması: 0.33 m |
| `ciftci` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare neck dinlenme sapması 55.1°; İlk kare RightShoulder dinlenme sapması 69.2°; İlk kare Spine01 dinlenme sapması 32.9°; İlk kare Spine02 dinlenme sapması 32.3° |
| `ciftci_kadin` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `ciftci_kadin` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 108.5°; İlk kare neck dinlenme sapması 97.9° |
| `ciftci_kadin` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 111.3°; İlk kare neck dinlenme sapması 96.1° |
| `ciftci_kadin` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 108.5°; İlk kare neck dinlenme sapması 87.2° |
| `ciftci_kadin` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 111.2°; İlk kare neck dinlenme sapması 90.3° |
| `ciftci_kadin` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 125.8°; İlk kare neck dinlenme sapması 114.2°; Yerinde klipte kök XZ kayması: 0.31 m |
| `ciftci_kadin` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 110.8°; İlk kare neck dinlenme sapması 108.2° |
| `cocuk` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.20 m |
| `denetci` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.17 m |
| `denetci` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `denetci` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `dervis` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `dervis` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `erkek_cirak` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `erkek_cirak` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `esnaf` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 47.2°; Ayak yüksekliği zemin dışı: 0.16 m |
| `esnaf` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 61.6° |
| `esnaf` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 51.4°; İlk kare neck dinlenme sapması 62.7°; Yerinde klipte kök XZ kayması: 0.33 m |
| `esnaf` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare neck dinlenme sapması 40.6° |
| `haberci` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 58.8°; İlk kare RightShoulder dinlenme sapması 46.2°; Ayak yüksekliği zemin dışı: 0.15 m |
| `haberci` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 64.1° |
| `haberci` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 54.9° |
| `haberci` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 55.8° |
| `haberci` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 64.7°; İlk kare RightShoulder dinlenme sapması 54.3° |
| `haberci` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, T/A-pozda kollar açık, Kayan / zemin dışı | İlk kare LeftShoulder dinlenme sapması 60.8°; El açıklığı=0.63*boy, maks kare değişim=32.3°; Ayak yüksekliği zemin dışı: 0.13 m |
| `haberci` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 66.8°; İlk kare RightShoulder dinlenme sapması 54.9° |
| `hasan_celebi` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 46.8°; İlk kare RightShoulder dinlenme sapması 48.0° |
| `hasan_celebi` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 69.0°; İlk kare RightShoulder dinlenme sapması 46.5°; Ayak yüksekliği zemin dışı: 0.17 m |
| `hasan_celebi` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 90.7°; İlk kare LeftShoulder dinlenme sapması 48.6°; İlk kare RightShoulder dinlenme sapması 51.4°; Ayak yüksekliği zemin dışı: 0.15 m |
| `hasan_celebi` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 107.6°; İlk kare neck dinlenme sapması 42.2°; İlk kare LeftShoulder dinlenme sapması 48.0°; İlk kare RightShoulder dinlenme sapması 52.6°; Ayak yüksekliği zemin dışı: 0.15 m |
| `hasan_celebi` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 97.2°; İlk kare RightShoulder dinlenme sapması 47.8°; Ayak yüksekliği zemin dışı: 0.15 m |
| `hasan_celebi` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 67.9°; İlk kare LeftShoulder dinlenme sapması 46.9°; İlk kare RightShoulder dinlenme sapması 53.9°; Ayak yüksekliği zemin dışı: 0.19 m |
| `hasan_celebi` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 94.6°; İlk kare RightShoulder dinlenme sapması 46.5°; Ayak yüksekliği zemin dışı: 0.15 m |
| `karaca_usta` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `karaca_usta` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.30 m |
| `kiz_cirak` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `kiz_cirak` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.30 m |
| `kumasci` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `kumasci` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `kumasci` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `miraen` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `miraen` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 42.6° |
| `miraen` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.33 m |
| `muhafiz` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.17 m |
| `muhafiz` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `muhafiz` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `muhafiz` | `gergin` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `muhafiz_esi` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `muhafiz_esi` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `muhafiz_esi` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `muhafiz_sinsi` | `yuru` | 2.87 | T/A-pozda kollar açık, Kayan / zemin dışı | El açıklığı=0.64*boy, maks kare değişim=65.8°; Ayak yüksekliği zemin dışı: 0.18 m |
| `muhafiz_yagmur` | `yuru` | 23.83 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `nalbur` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.18 m |
| `nalbur` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `nalbur` | `konus` | 4.00 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `nogay` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `nogay` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.33 m |
| `saruca_hatun` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `saruca_hatun` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 47.8° |
| `saruca_hatun` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 51.9° |
| `saruca_hatun` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 53.2° |
| `saruca_hatun` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 51.4°; Yerinde klipte kök XZ kayması: 0.30 m |
| `silah_tuccari` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.18 m |
| `silah_tuccari` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `silah_tuccari` | `konus` | 4.00 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `sorhan` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `sorhan` | `panik` | 2.57 | Kayan / zemin dışı | Yerinde klipte kök XZ kayması: 0.31 m |
| `sorhan_karisi` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.17 m |
| `sorhan_karisi` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `tahsildar` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.17 m |
| `tahsildar` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `tahsildar` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `tekfur_askeri` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `tekfur_askeri` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `tekfur_elcisi` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.17 m |
| `tekfur_elcisi` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `tekfur_elcisi` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `thessra` | `yuru` | 1.07 | Yanlış iskelet / dinlenme sapması | İlk kare LeftShoulder dinlenme sapması 54.7° |
| `thessra` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 63.1°; İlk kare neck dinlenme sapması 41.6°; İlk kare LeftShoulder dinlenme sapması 57.7° |
| `thessra` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 69.4°; İlk kare neck dinlenme sapması 43.7°; İlk kare LeftShoulder dinlenme sapması 62.7° |
| `thessra` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 82.1°; İlk kare neck dinlenme sapması 56.8°; İlk kare LeftShoulder dinlenme sapması 62.9° |
| `thessra` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 74.3°; İlk kare neck dinlenme sapması 50.0° |
| `thessra` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare Head dinlenme sapması 48.7°; İlk kare neck dinlenme sapması 40.3°; İlk kare LeftShoulder dinlenme sapması 49.3°; Yerinde klipte kök XZ kayması: 0.33 m |
| `thessra` | `gergin` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 71.9° |
| `turkmen_bey_adami` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `turkmen_bey_adami` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `turkmen_bey_adami` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.14 m |
| `usta` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.18 m |
| `usta` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `usta` | `konus` | 4.00 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `usta` | `sevinc` | 7.70 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `usta` | `ofke` | 20.83 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `usta` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.16 m |
| `usta` | `gergin` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `yasli` | `yuru` | 1.07 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.15 m |
| `yasli` | `bekle` | 4.03 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.12 m |
| `yasli` | `panik` | 2.57 | Kayan / zemin dışı | Ayak yüksekliği zemin dışı: 0.13 m |
| `yusuf` | `bekle` | 4.03 | Yanlış iskelet / dinlenme sapması | İlk kare RightShoulder dinlenme sapması 64.9°; İlk kare Spine01 dinlenme sapması 32.6° |
| `yusuf` | `konus` | 4.00 | Yanlış iskelet / dinlenme sapması | İlk kare neck dinlenme sapması 43.6°; İlk kare RightShoulder dinlenme sapması 69.0°; İlk kare Spine01 dinlenme sapması 32.5° |
| `yusuf` | `sevinc` | 7.70 | Yanlış iskelet / dinlenme sapması | İlk kare Head dinlenme sapması 45.8°; İlk kare neck dinlenme sapması 55.7°; İlk kare RightShoulder dinlenme sapması 69.7° |
| `yusuf` | `ofke` | 20.83 | Yanlış iskelet / dinlenme sapması | İlk kare neck dinlenme sapması 45.4°; İlk kare RightShoulder dinlenme sapması 46.4° |
| `yusuf` | `panik` | 2.57 | Yanlış iskelet / dinlenme sapması, Kayan / zemin dışı | İlk kare RightShoulder dinlenme sapması 58.0°; Yerinde klipte kök XZ kayması: 0.27 m |

## Karakter × Klip Özet Matrisi (68 Karakter)

| Karakter | Kemik | Boy (m) | yuru | bekle | konus | sevinc | ofke | panik | gergin |
|---|---:|---:|---|---|---|---|---|---|---|
| `aktar` | 24 | 1.64 | kayan | kayan | OK | OK | OK | kayan | OK |
| `asker` | 24 | 1.61 | yanlis_iskelet,kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,t_poz,kayan | yanlis_iskelet |
| `aydogdu` | 24 | 1.51 | OK | yanlis_iskelet,uzuv_kirik | yanlis_iskelet,uzuv_kirik | yanlis_iskelet,uzuv_kirik | yanlis_iskelet,uzuv_kirik | yanlis_iskelet,uzuv_kirik,kayan | yanlis_iskelet,uzuv_kirik |
| `ayse_baci` | 24 | 1.38 | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,t_poz,kayan | yanlis_iskelet |
| `bey` | 24 | 1.68 | kayan | kayan | OK | OK | OK | kayan | — |
| `cavus` | 24 | 1.67 | kayan | OK | OK | OK | OK | kayan | OK |
| `celep` | 24 | 1.68 | kayan | kayan | OK | OK | OK | kayan | kayan |
| `chr_001` | 24 | 1.64 | kayan | kayan | OK | yanlis_iskelet | OK | yanlis_iskelet,t_poz,kayan | yanlis_iskelet |
| `chr_002` | 24 | 1.47 | kayan | kayan | OK | OK | OK | kayan | OK |
| `chr_003` | 24 | 1.60 | kayan | kayan | OK | OK | yanlis_iskelet | kayan | yanlis_iskelet |
| `chr_004` | 24 | 1.64 | kayan | OK | yanlis_iskelet | yanlis_iskelet | OK | yanlis_iskelet,t_poz,kayan | yanlis_iskelet,kayan |
| `chr_005` | 24 | 1.61 | kayan | OK | OK | OK | OK | t_poz,kayan | OK |
| `chr_006` | 24 | 1.55 | OK | OK | OK | OK | OK | yanlis_iskelet,kayan | OK |
| `chr_007` | 24 | 1.62 | kayan | yanlis_iskelet,kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,t_poz,kayan | yanlis_iskelet,kayan |
| `chr_008` | 24 | 1.46 | kayan | OK | OK | OK | OK | kayan | kayan |
| `chr_009` | 24 | 1.59 | kayan | kayan | OK | OK | OK | kayan | OK |
| `chr_010` | 24 | 1.58 | kayan | kayan | OK | OK | OK | kayan | OK |
| `chr_011` | 24 | 1.69 | yanlis_iskelet,kayan | yanlis_iskelet,t_poz,kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,t_poz,uzuv_kirik,kayan | yanlis_iskelet,t_poz |
| `chr_012` | 24 | 1.51 | OK | OK | OK | OK | OK | kayan | OK |
| `chr_013` | 24 | 1.53 | yanlis_iskelet,kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,kayan | yanlis_iskelet |
| `chr_014` | 24 | 1.63 | kayan | OK | OK | OK | OK | kayan | OK |
| `chr_015` | 24 | 1.54 | kayan | OK | OK | OK | OK | kayan | OK |
| `chr_016` | 24 | 1.61 | kayan | OK | OK | OK | OK | kayan | OK |
| `chr_017` | 24 | 1.49 | kayan | OK | OK | OK | OK | kayan | OK |
| `chr_018` | 24 | 1.50 | kayan | OK | OK | OK | OK | t_poz,kayan | OK |
| `chr_019` | 24 | 1.56 | kayan | kayan | kayan | kayan | OK | kayan | OK |
| `chr_020` | 24 | 1.62 | kayan | kayan | OK | OK | yanlis_iskelet | kayan | yanlis_iskelet |
| `chr_021` | 24 | 1.59 | kayan | kayan | kayan | kayan | OK | t_poz,kayan | t_poz |
| `chr_022` | 24 | 1.60 | kayan | kayan | OK | OK | OK | kayan | OK |
| `chr_023` | 24 | 1.57 | yanlis_iskelet,kayan | yanlis_iskelet,kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | kayan | yanlis_iskelet |
| `chr_024` | 24 | 1.58 | yanlis_iskelet,kayan | kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | kayan | yanlis_iskelet |
| `chr_025` | 24 | 1.62 | kayan | kayan | OK | OK | yanlis_iskelet | kayan | yanlis_iskelet |
| `chr_026` | 24 | 1.58 | yanlis_iskelet,kayan | yanlis_iskelet,kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,uzuv_kirik,kayan | yanlis_iskelet |
| `chr_027` | 24 | 1.58 | kayan | kayan | OK | OK | yanlis_iskelet | kayan | yanlis_iskelet |
| `chr_028` | 24 | 1.59 | yanlis_iskelet,kayan | yanlis_iskelet,kayan | yanlis_iskelet | yanlis_iskelet | OK | kayan | OK |
| `chr_029` | 24 | 1.55 | kayan | OK | OK | OK | OK | kayan | OK |
| `chr_030` | 24 | 1.58 | yanlis_iskelet,kayan | OK | yanlis_iskelet | yanlis_iskelet | OK | kayan | OK |
| `ciftci` | 24 | 1.60 | yanlis_iskelet,kayan | — | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,kayan | yanlis_iskelet |
| `ciftci_kadin` | 24 | 1.42 | kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,kayan | yanlis_iskelet |
| `cocuk` | 24 | 1.06 | OK | OK | OK | OK | OK | kayan | OK |
| `denetci` | 24 | 1.61 | kayan | kayan | OK | OK | OK | kayan | OK |
| `dervis` | 24 | 1.51 | kayan | OK | OK | OK | OK | kayan | OK |
| `erkek_cirak` | 24 | 1.47 | kayan | OK | OK | OK | OK | kayan | OK |
| `esnaf` | 24 | 1.59 | yanlis_iskelet,kayan | yanlis_iskelet | OK | OK | OK | yanlis_iskelet,kayan | yanlis_iskelet |
| `haberci` | 24 | 1.67 | yanlis_iskelet,kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,t_poz,kayan | yanlis_iskelet |
| `hasan_celebi` | 24 | 1.68 | yanlis_iskelet | yanlis_iskelet,kayan | yanlis_iskelet,kayan | yanlis_iskelet,kayan | yanlis_iskelet,kayan | yanlis_iskelet,kayan | yanlis_iskelet,kayan |
| `karaca_usta` | 24 | 1.56 | kayan | OK | OK | OK | OK | kayan | OK |
| `kiz_cirak` | 24 | 1.42 | kayan | OK | OK | OK | OK | kayan | OK |
| `kumasci` | 24 | 1.65 | kayan | kayan | OK | OK | OK | kayan | OK |
| `miraen` | 24 | 1.66 | kayan | OK | OK | yanlis_iskelet | OK | kayan | OK |
| `muhafiz` | 24 | 1.65 | kayan | kayan | OK | OK | OK | kayan | kayan |
| `muhafiz_esi` | 24 | 1.55 | kayan | kayan | OK | OK | OK | kayan | OK |
| `muhafiz_sinsi` | 24 | 1.32 | t_poz,kayan | — | — | — | — | — | — |
| `muhafiz_yagmur` | 24 | 1.56 | kayan | — | — | — | — | — | — |
| `nalbur` | 24 | 1.65 | kayan | kayan | kayan | — | — | — | — |
| `nogay` | 24 | 1.61 | kayan | OK | OK | OK | OK | kayan | OK |
| `saruca_hatun` | 24 | 1.46 | kayan | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | OK | yanlis_iskelet,kayan | OK |
| `silah_tuccari` | 24 | 1.67 | kayan | kayan | kayan | — | — | — | — |
| `sorhan` | 24 | 1.62 | kayan | OK | OK | OK | OK | kayan | OK |
| `sorhan_karisi` | 24 | 1.59 | kayan | kayan | OK | — | — | — | — |
| `tahsildar` | 24 | 1.62 | kayan | kayan | OK | OK | OK | kayan | OK |
| `tekfur_askeri` | 24 | 1.64 | kayan | OK | OK | OK | OK | kayan | OK |
| `tekfur_elcisi` | 24 | 1.68 | kayan | kayan | OK | OK | OK | kayan | OK |
| `thessra` | 24 | 1.56 | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,kayan | yanlis_iskelet |
| `turkmen_bey_adami` | 24 | 1.68 | kayan | kayan | OK | OK | OK | kayan | OK |
| `usta` | 24 | 1.65 | kayan | kayan | kayan | kayan | kayan | kayan | kayan |
| `yasli` | 24 | 1.55 | kayan | kayan | OK | OK | OK | kayan | OK |
| `yusuf` | 24 | 1.30 | OK | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet | yanlis_iskelet,kayan | OK |

---

## Tripo Çiftçi Hareket Seti (`assets/model/hareket_tripo/`) — 4 Aralık 2026

- **Referans iskelet:** `ciftci_iskelet.glb` (`78` kemik, `meshes=1`, `skins=1`).
- **Uyumlu klipler (`12/12`, `tools/tripo_dogrula.py` ve `TripoAnimasyonDogrulayici` ile doğrulandı):**
  - Köy / genel (`7`): `ciftci_bekle.glb`, `ciftci_capa.glb`, `ciftci_ek.glb`, `ciftci_hasat.glb`, `ciftci_tasi.glb`, `ciftci_otur.glb`, `ciftci_kapi_bekle.glb`.
  - Kapı (`5`): `ciftci_heybe_uzat.glb`, `ciftci_aranma.glb`, `ciftci_rusvet_uzat.glb`, `ciftci_bas_onde_don.glb`, `ciftci_ofkeli_don.glb`.
- **Eksik klip:** `ciftci_yuru.glb` klasörde **bulunmamaktadır** (Tripo yürüyüş klibi henüz yok; köy yürüyüşü mevcut `*_yuru.glb` / Kalfa yürüyüş yedeğiyle sürüyor).

## Canlı Görsel Turda Gözlenen Yürüme ve Pop-in Durumu (`tests/oto/ekran/2026-12-04/`, Kalfa `7a8edb0d` sonrası)

- **Yürüme ve ayak teması:** Köy karelerinde (`01_koy_sabah.png`..`06b_tezgah_3b_sahne.png`, `koylu_durumu.txt`) Kalfa'nın `6c8cf7d0` / `518124c3` / `7a8edb0d` düzeltmeleri sonrası `ayak_y` köyde `0.000..0.076 m` aralığında (8 cm eşiği aşan ayak taşması `0`). Kapıda `Saruca Hatun` `-0.049 m` (eşik tahtasına ~4.9 cm gömülü), kuyruktaki `Thessra` `+0.023 m`.
- **Yön / bakış açısı:** Kalfa'nın `3cf0d75a` dönüş birleştirmesine rağmen köy telemetrisinde `Nöbetçi Kaya` (`aydogdu`, `yaw=0.0°`, `bakis_fark=180.0°`), `Tarlacı Veli` (`hasan_celebi`, `149.6°–154.0°`), `Fırıncı Ayşe` (`sorhan`, `106.2°–180.0°`) ve `Gezgin Hasan` (`celep`, `120.8°–151.4°`) hedef yönüyle `>90°` sapma göstermeyi sürdürüyor (**Kalfa'ya**).
- **Pop-in / belirme:** `01a_koy_acilis_belirme.png` karesinde tüm köylüler `gor=1.00` ile yumuşak belirmiş durumda; `04_kapi_kuyrugu.png` ve `04b_kapi_heybe_arama.png` karelerinde `Saruca Hatun` ve kuyruktaki `Thessra` `gor=1.00` ile kesintisiz görünüyor (birden belirme/pop-in görülmedi).
- **Not:** `01a_koy_acilis_belirme.png` karesinde sabah parşömen/mühür açılış perdesi (`~0.35 sn`) henüz sönmekte olduğu için ekranın ortasını kapatıyor; `01_koy_sabah.png` ve sonrasında ise `"4. Gün — Kervanbaşı Sungur'un Pazarlık Kervanı"` olay penceresi sahne merkezinin üstüne açılıyor.
