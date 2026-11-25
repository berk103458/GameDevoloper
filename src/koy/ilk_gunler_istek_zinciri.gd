## Başlık 6: İlk 3 günde köylü mikro-istekleri ve Eş akşam sohbeti eylem yankısı.
class_name IlkGunlerIstekZinciri
extends RefCounted

const VERI_YOLU := "res://data/soz/ilk_gunler_istek_zinciri.json"

static var _veri_onbellek: Dictionary = {}


static func veri() -> Dictionary:
	if not _veri_onbellek.is_empty():
		return _veri_onbellek
	if FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_veri_onbellek = okunan
	return _veri_onbellek


static func cozuldu_bayragi(gun: int) -> StringName:
	return StringName("ilk3_istek_gun_%d_cozuldu" % gun)


static func gunluk_istek(o: Oturum) -> Dictionary:
	if o == null or o.gun not in [1, 2]:
		return {}
	if o.bayraklar.has(cozuldu_bayragi(o.gun)):
		return {}
	var istekler: Dictionary = veri().get("istekler", {})
	if o.gun == 1:
		var kabul_mu := str(o.bayraklar.get(&"acl04_aile_karari", "")) == "kabul"
		var anahtar := "gun_1_kabul" if kabul_mu else "gun_1_ret"
		var d: Dictionary = (istekler.get(anahtar, {}) as Dictionary).duplicate(true)
		d["gun"] = 1
		d["id"] = anahtar
		return d
	var d2: Dictionary = (istekler.get("gun_2_istihbarat", {}) as Dictionary).duplicate(true)
	d2["gun"] = 2
	d2["id"] = "gun_2_istihbarat"
	return d2


static func istek_uygula(o: Oturum, secenek_idx: int) -> Dictionary:
	if o == null or o.yonetim == null:
		return {"olur": false}
	var istek := gunluk_istek(o)
	if istek.is_empty():
		return {"olur": false}
	var secenekler: Array = istek.get("secenekler", [])
	if secenek_idx < 0 or secenek_idx >= secenekler.size():
		return {"olur": false}
	var sec: Dictionary = secenekler[secenek_idx]
	var etkiler: Dictionary = sec.get("etkiler", {})
	var y := o.yonetim
	for k in etkiler.keys():
		var ad := String(k)
		var v: Variant = etkiler[k]
		if ad == "bayrak":
			o.bayraklar[StringName(String(v))] = true
		elif ad == "moral":
			for koylu in y.koylular:
				koylu.moral = clampi(koylu.moral + int(v), 0, 100)
		elif ad == "adalet":
			y.adalet = clampi(y.adalet + int(v), 0, 100)
		elif ad == "asayis_riski":
			y.asayis_riski = clampi(y.asayis_riski + int(v), 0, 100)
		elif ad == "tecrube":
			o.muhafiz_tecrubesi += int(v)
		else:
			var d := int(v)
			if d > 0:
				y.kaynaklar.ekle(ad, d)
	o.bayraklar[cozuldu_bayragi(o.gun)] = true
	return {"olur": true, "sonuc_metni": String(sec.get("sonuc", ""))}


static func aksam_yankisi_ekle(o: Oturum, sohbet: Dictionary) -> void:
	if o == null or o.gun > 2 or sohbet.is_empty():
		return
	var yankilar: Dictionary = veri().get("es_yankilari", {})
	if yankilar.is_empty():
		return
	var cumle := ""
	if int(o.bayraklar.get(&"rusvet_sayisi", 0)) > 0:
		cumle = String(yankilar.get("rusvet_uyarisi", ""))
	elif o.bayraklar.has(&"ilk3_celiski_yuzlestirildi"):
		cumle = String(yankilar.get("celiski_yuzlestirildi", ""))
	elif o.bayraklar.has(&"ilk3_ali_sicak_karsilama"):
		cumle = String(yankilar.get("ali_sicak_karsilama", ""))
	elif o.bayraklar.has(&"ilk3_ocak_harlandi"):
		cumle = String(yankilar.get("ocak_harlandi", ""))
	elif o.bayraklar.has(IlkGunlerMiniGorevleri.yapildi_bayragi(o.gun)):
		cumle = String(yankilar.get("mini_gorev", ""))

	if cumle.is_empty():
		return
	var replikler: Array = sohbet.get("es_replikleri", [])
	if not (cumle in replikler):
		replikler.append(cumle)
		sohbet["es_replikleri"] = replikler
