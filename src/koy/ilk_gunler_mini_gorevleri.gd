## Başlık 5: İlk 3 güne özel günlük "Bizzat El At!" mini görevleri ve ödülleri.
class_name IlkGunlerMiniGorevleri
extends RefCounted


static func yapildi_bayragi(gun: int) -> StringName:
	return StringName("ilk3_mini_gun_%d_yapildi" % gun)


static func gunluk_gorev(o: Oturum) -> Dictionary:
	if o == null or o.gun < 0 or o.gun > 2:
		return {}
	if o.bayraklar.has(yapildi_bayragi(o.gun)):
		return {}
	match o.gun:
		0:
			return {
				"gun": 0,
				"tur": &"kazik",
				"etiket": "🔨 Kazıkları Pekiştir",
				"odul_ozet": "+1 Odun, +4 Moral",
			}
		1:
			return {
				"gun": 1,
				"tur": &"harman",
				"etiket": "🌾 İlk Harmanı Savur",
				"odul_ozet": "+1..+3 Gıda",
			}
		2:
			return {
				"gun": 2,
				"tur": &"okculuk",
				"etiket": "🏹 Sınır Nöbet Talimi",
				"odul_ozet": "-6 Risk, +1 Tecrübe",
			}
	return {}


static func odul_uygula(o: Oturum, gun: int, puan: int, azami: int) -> Dictionary:
	if o == null or o.yonetim == null or gun < 0 or gun > 2:
		return {"olur": false}
	o.bayraklar[yapildi_bayragi(gun)] = true
	var oran := float(puan) / float(maxi(1, azami))
	var y := o.yonetim
	var metin := ""
	match gun:
		0:
			var odun_ek := 2 if oran >= 0.75 else 1
			var moral_ek := 4 if oran >= 0.5 else 2
			y.kaynaklar.ekle("odun", odun_ek)
			for k in y.koylular:
				k.moral = clampi(k.moral + moral_ek, 0, 100)
			metin = "Kazıklar sağlamlaştı (+%d Odun, +%d Moral)." % [odun_ek, moral_ek]
		1:
			var gida_ek := 3 if oran >= 0.75 else (2 if oran >= 0.4 else 1)
			y.kaynaklar.ekle("gida", gida_ek)
			metin = "Harman savruldu (+%d Gıda)." % gida_ek
		2:
			var risk_dus := 6 if oran >= 0.5 else 3
			y.asayis_riski = maxi(0, y.asayis_riski - risk_dus)
			o.muhafiz_tecrubesi += 1
			metin = "Sınır nöbet talimi tamamlandı (-%d Asayiş Riski, +1 Tecrübe)." % risk_dus
	return {"olur": true, "sonuc_metni": metin}
