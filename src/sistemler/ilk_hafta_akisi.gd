# res://src/sistemler/ilk_hafta_akisi.gd
# Kapı Muhafızı — Gün 4..7 (gun == 3..6) Olay, Sorgu, Karantina ve İlk Hafta Çınar Altı Meclisi
class_name IlkHaftaAkisi
extends RefCounted

const VERI_YOLU := "res://data/ilk_hafta_akisi.json"
static var _onbellek: Dictionary = {}


static func veri() -> Dictionary:
	if _onbellek.is_empty() and FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_onbellek = okunan
	return _onbellek


static func gun_bayragi(gun: int) -> StringName:
	return StringName("ilkhafta_olay_g%d" % gun)


static func hazir_olay(o: Oturum) -> Dictionary:
	if o == null or o.perde != 1 or o.gun < 3 or o.gun > 6:
		return {}
	if o.bayraklar.has(gun_bayragi(o.gun)):
		return {}
	var gunler: Dictionary = veri().get("gunler", {})
	var kayit: Variant = gunler.get(str(o.gun), {})
	if not kayit is Dictionary or (kayit as Dictionary).is_empty():
		return {}
	var d := (kayit as Dictionary).duplicate(true)
	d["gun"] = o.gun
	if o.gun == 6:
		d["karne"] = hafta_karnesi(o)
	return d


static func hafta_karnesi(o: Oturum) -> Dictionary:
	if o == null or o.yonetim == null:
		return {"unvan": "Uç Muhafızı", "ozet": ""}
	var rusvet := int(o.bayraklar.get(&"rusvet_sayisi", 0))
	var unvan := "Yozlaşmış Kapı Bekçisi" if rusvet >= 2 else ("Adil Sınır Muhafızı" if o.yonetim.adalet >= 55 else "Temkinli Nöbetçi")
	var ozet := "Karne: %s · Adalet %d · Moral %d · Rüşvet %d" % [unvan, o.yonetim.adalet, o.gosterge(1), rusvet]
	return {"unvan": unvan, "ozet": ozet, "rusvet": rusvet}


static func secim_uygula(o: Oturum, secenek_indeksi: int) -> Dictionary:
	var olay := hazir_olay(o)
	if olay.is_empty():
		return {"olur": false, "sebep": "olay_yok"}
	var secenekler: Array = olay.get("secenekler", [])
	if secenek_indeksi < 0 or secenek_indeksi >= secenekler.size():
		return {"olur": false, "sebep": "gecersiz_secenek"}
	var sec: Dictionary = secenekler[secenek_indeksi]

	var d_akce := int(sec.get("akce", 0))
	var d_erzak := int(sec.get("erzak", 0))
	if d_akce < 0 and o.akce < abs(d_akce):
		return {"olur": false, "sebep": "yetersiz_akce"}
	if d_erzak < 0 and o.yonetim.kaynaklar.miktar(&"erzak") < abs(d_erzak):
		return {"olur": false, "sebep": "yetersiz_erzak"}

	o.akce += d_akce
	if d_erzak > 0:
		o.yonetim.kaynaklar.ekle(&"erzak", d_erzak)
	elif d_erzak < 0:
		o.yonetim.kaynaklar.harca({&"erzak": abs(d_erzak)})

	var d_odun := int(sec.get("odun", 0))
	var d_tas := int(sec.get("tas", 0))
	if d_odun > 0:
		o.yonetim.kaynaklar.ekle(&"odun", d_odun)
	if d_tas > 0:
		o.yonetim.kaynaklar.ekle(&"tas", d_tas)

	var d_moral := int(sec.get("moral", 0))
	var d_guven := int(sec.get("guven", 0))
	if d_moral != 0:
		for koylu in o.yonetim.koylular:
			koylu.moral = clampi(koylu.moral + d_moral, 0, 100)
	if d_guven != 0:
		o.yonetim.adalet = clampi(o.yonetim.adalet + d_guven, 0, 100)

	var rusvet_ek := int(sec.get("rusvet", 0))
	if rusvet_ek > 0:
		o.bayraklar[&"rusvet_sayisi"] = int(o.bayraklar.get(&"rusvet_sayisi", 0)) + rusvet_ek

	o.bayraklar[gun_bayragi(o.gun)] = true
	var bayrak := String(sec.get("bayrak", ""))
	if not bayrak.is_empty():
		o.bayraklar[StringName(bayrak)] = true

	return {"olur": true, "etiket": String(sec.get("etiket", "")), "bayrak": bayrak}
