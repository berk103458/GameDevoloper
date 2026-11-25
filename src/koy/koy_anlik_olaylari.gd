## Başlık 2: İlk 3 günde köy ekranında gerçek zamanlı tepki gerektiren canlı olaylar.
class_name KoyAnlikOlaylari
extends RefCounted

const VERI_YOLU := "res://data/koy/koy_anlik_olaylari.json"

static var _veri_onbellek: Dictionary = {}


static func veri() -> Dictionary:
	if not _veri_onbellek.is_empty():
		return _veri_onbellek
	if FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_veri_onbellek = okunan
	return _veri_onbellek


static func cozuldu_bayragi(olay_id: String) -> StringName:
	return StringName("ilk3_anlik_%s_cozuldu" % olay_id)


static func gunluk_olaylar(gun: int) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	for ham in veri().get("olaylar", []):
		if ham is Dictionary and int((ham as Dictionary).get("gun", -1)) == gun:
			sonuc.append(ham as Dictionary)
	return sonuc


static func siradaki_olay(o: Oturum) -> Dictionary:
	if o == null or o.gun < 0 or o.gun > 2:
		return {}
	for olay in gunluk_olaylar(o.gun):
		var oid := String(olay.get("id", ""))
		if oid.is_empty():
			continue
		if not o.bayraklar.has(cozuldu_bayragi(oid)):
			return olay
	return {}


static func olay_bul(olay_id: String) -> Dictionary:
	for ham in veri().get("olaylar", []):
		if ham is Dictionary and String((ham as Dictionary).get("id", "")) == olay_id:
			return ham as Dictionary
	return {}


static func secenek_uygun_mu(o: Oturum, secenek: Dictionary) -> bool:
	if o == null or o.yonetim == null:
		return false
	var ger: Variant = secenek.get("gereksinim", {})
	if not (ger is Dictionary):
		return true
	var y := o.yonetim
	for k in (ger as Dictionary).keys():
		var gereken := int((ger as Dictionary)[k])
		if k == "akce":
			if y.akce < gereken:
				return false
		elif y.kaynaklar.miktar(String(k)) < gereken:
			return false
	return true


static func uygula(o: Oturum, olay_id: String, secenek_idx: int) -> Dictionary:
	if o == null or o.yonetim == null:
		return {"olur": false}
	var olay := olay_bul(olay_id)
	if olay.is_empty():
		return {"olur": false}
	var secenekler: Array = olay.get("secenekler", [])
	if secenek_idx < 0 or secenek_idx >= secenekler.size():
		return {"olur": false}
	var secenek: Dictionary = secenekler[secenek_idx]
	if not secenek_uygun_mu(o, secenek):
		return {"olur": false}

	var etkiler: Dictionary = secenek.get("etkiler", {})
	var y := o.yonetim
	for k in etkiler.keys():
		var ad := String(k)
		var v: Variant = etkiler[k]
		if ad == "bayrak":
			o.bayraklar[StringName(String(v))] = true
		elif ad == "akce":
			y.akce = maxi(0, y.akce + int(v))
		elif ad == "moral":
			for koylu in y.koylular:
				koylu.moral = clampi(koylu.moral + int(v), 0, 100)
		elif ad == "adalet":
			y.adalet = clampi(y.adalet + int(v), 0, 100)
		elif ad == "asayis_riski":
			y.asayis_riski = clampi(y.asayis_riski + int(v), 0, 100)
		else:
			var d := int(v)
			if d > 0:
				y.kaynaklar.ekle(ad, d)
			elif d < 0:
				y.kaynaklar.harca({ad: -d})

	o.bayraklar[cozuldu_bayragi(olay_id)] = true
	return {
		"olur": true,
		"olay_id": olay_id,
		"sonuc_metni": String(secenek.get("sonuc_metni", "")),
	}


static func zaman_asimi_uygula(o: Oturum, olay_id: String) -> Dictionary:
	if o == null or o.yonetim == null:
		return {"olur": false}
	o.bayraklar[cozuldu_bayragi(olay_id)] = true
	for koylu in o.yonetim.koylular:
		koylu.moral = clampi(koylu.moral - 1, 0, 100)
	return {"olur": true, "zaman_asimi": true}
