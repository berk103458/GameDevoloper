# res://src/kapi/sancak_eskal_panosu.gd
# Kapı Muhafızı — Sancak Subaşısı Arananlar & Kaçak Eşkal Pusulası
class_name SancakEskalPanosu
extends RefCounted

const VERI_YOLU := "res://data/kapi/sancak_eskalleri.json"
static var _onbellek: Dictionary = {}


static func veri() -> Dictionary:
	if _onbellek.is_empty() and FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_onbellek = okunan
	return _onbellek


static func gunun_ilani(o: Oturum) -> Dictionary:
	var gun := o.gun if o != null else 0
	var ilanlar: Array = veri().get("ilanlar", [])
	for il in ilanlar:
		if not il is Dictionary:
			continue
		var gunler: Array = il.get("gecerli_gunler", [])
		for g in gunler:
			if int(g) == gun:
				return il
	if not ilanlar.is_empty():
		return ilanlar[gun % ilanlar.size()]
	return {}


static func eskal_uyuyor_mu(o: Oturum, g: Gelen) -> bool:
	if o == null or g == null:
		return false
	var ilan := gunun_ilani(o)
	if ilan.is_empty():
		return false
	var sinif_uyum := String(g.sinif) == String(ilan.get("hedef_sinif", ""))
	var yalan_uyum := g.heybe != null and g.heybe.yalan_var()
	var tehlikeli_uyum := bool(g.tehlikeli)
	return (sinif_uyum and (yalan_uyum or tehlikeli_uyum)) or bool(g.get_meta(&"sancak_aranan", false))


static func kisla_odulu_uygula(o: Oturum, g: Gelen) -> Dictionary:
	if not eskal_uyuyor_mu(o, g):
		return {"odullendi": false, "akce": 0}
	var ilan := gunun_ilani(o)
	var ilan_id := String(ilan.get("id", "eskal"))
	var bayrak := StringName("eskal_yakalandi_%s_%d" % [ilan_id, o.gun])
	if o.bayraklar.has(bayrak):
		return {"odullendi": false, "akce": 0}
	o.bayraklar[bayrak] = true
	var akce := int(ilan.get("odul_akce", 15))
	var itibar := int(ilan.get("odul_itibar_asker", 2))
	o.akce += akce
	if o.grup_itibari != null:
		o.grup_itibari.uygula("asker", itibar, false)
	return {"odullendi": true, "akce": akce, "itibar": itibar, "baslik": String(ilan.get("baslik", "Aranan Kaçak"))}
