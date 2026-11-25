# res://src/dunya/karakter_gorunum_cesitliligi.gd
# Kapı Muhafızı — Kuyruk ve Köy İçin 3B Karakter Görünüm Çeşitliliği (Klon Önleme)
class_name KarakterGorunumCesitliligi
extends RefCounted

const HAVUZ_ERKEK_CIFTCI := ["usta", "yusuf", "karaca_usta", "erkek_cirak", "yasli", "sorhan"]
const HAVUZ_KADIN_KOYLU := ["ciftci_kadin", "ayse_baci", "saruca_hatun", "sorhan_karisi", "kiz_cirak"]
const HAVUZ_ESNAF := ["esnaf", "aktar", "nalbur", "kumasci", "hasan_celebi", "celep", "dervis"]
const HAVUZ_ASKER := ["asker", "cavus", "turkmen_bey_adami", "nogay", "aydogdu", "silah_tuccari"]
const JENERIK_PORTRELER := ["", "farmer_01", "farmer_02", "craftsman_01", "soldier_01"]


static func _havuz_sec(sinif: StringName, portre: String) -> Array[String]:
	var p := portre.to_lower()
	if "farmer_02" in p or "kadin" in p or "hatun" in p or "baci" in p:
		return _filtrele(HAVUZ_KADIN_KOYLU)
	if sinif == &"asker":
		return _filtrele(HAVUZ_ASKER)
	if sinif == &"esnaf":
		return _filtrele(HAVUZ_ESNAF)
	return _filtrele(HAVUZ_ERKEK_CIFTCI)


static func _filtrele(adaylar: Array) -> Array[String]:
	var sonuc: Array[String] = []
	for ad in adaylar:
		var s := String(ad)
		if Dunya3B.model_var_mi(s + "_yuru", "karakter"):
			sonuc.append(s)
	return sonuc


static func kapi_modeli(g: Gelen, onceki_model: String = "", sira_indeksi: int = 0) -> String:
	if g == null:
		return "usta"
	if g.has_meta(&"kapi_model_adi"):
		return String(g.get_meta(&"kapi_model_adi"))
	var temel := Dunya3B.karakter_adi(g.id if g.adli else &"", g.portre, g.sinif)
	if g.adli or (not (g.portre in JENERIK_PORTRELER) and (Dunya3B.PORTRE_MODEL.has(g.portre) or g.portre == "haberci")):
		g.set_meta(&"kapi_model_adi", temel)
		return temel
	var havuz := _havuz_sec(g.sinif, g.portre)
	if havuz.size() <= 1:
		g.set_meta(&"kapi_model_adi", temel)
		return temel
	var idx := absi(hash([String(g.id), g.ad_anahtari, g.portre, sira_indeksi])) % havuz.size()
	var secilen := havuz[idx]
	if secilen == onceki_model and havuz.size() > 1:
		secilen = havuz[(idx + 1) % havuz.size()]
	g.set_meta(&"kapi_model_adi", secilen)
	return secilen


static func koy_modeli(k: Koylu, temel_ad: String) -> String:
	var hazir_ad := HazirKarakterler.koy_adi(k, temel_ad)
	if k == null or k.adli_id != &"" or hazir_ad != temel_ad:
		return hazir_ad
	if temel_ad not in ["ciftci", "usta", "esnaf", "asker", "ciftci_kadin"]:
		return hazir_ad
	var havuz := _havuz_sec(k.sinif, k.portre)
	if havuz.is_empty():
		return hazir_ad
	return havuz[absi(k.id * 2654435761) % havuz.size()]


static func boy_carpani(tohum: int) -> float:
	return 0.96 + (float(absi(tohum * 1103515245) % 81) / 1000.0)
