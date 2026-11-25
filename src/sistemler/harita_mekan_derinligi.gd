# res://src/sistemler/harita_mekan_derinligi.gd
# Kapı Muhafızı — 14 Harita Mekânı İçin Yerel Şahsiyetler, Ulak/Ticaret/Tahkimat Eylemleri ve Kapı Yansıması
class_name HaritaMekanDerinligi
extends RefCounted

const VERI_YOLU := "res://data/harita/mekan_derinlikleri.json"
static var _onbellek: Dictionary = {}


static func veri() -> Dictionary:
	if _onbellek.is_empty() and FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_onbellek = okunan
	return _onbellek


static func bilgi(bolge_id: String) -> Dictionary:
	var mekanlar: Dictionary = veri().get("mekanlar", {})
	var kayit: Variant = mekanlar.get(bolge_id, {})
	return kayit.duplicate(true) if kayit is Dictionary else {}


static func gun_eylem_bayragi(gun: int, bolge_id: String, eylem_id: String) -> StringName:
	return StringName("harita_eylem_%s_%s_g%d" % [bolge_id, eylem_id, gun])


static func eylem_yapildi_mi(o: Oturum, bolge_id: String, eylem_id: String) -> bool:
	if o == null:
		return false
	return o.bayraklar.has(gun_eylem_bayragi(o.gun, bolge_id, eylem_id))


static func eylem_uygula(o: Oturum, bolge_id: String, eylem_id: String) -> Dictionary:
	if o == null or o.yonetim == null:
		return {"olur": false, "sebep": "oturum_yok"}
	if not CevreHaritasi.kesfedildi_mi(o, bolge_id):
		return {"olur": false, "sebep": "kesfedilmedi"}
	if eylem_yapildi_mi(o, bolge_id, eylem_id):
		return {"olur": false, "sebep": "bugun_yapildi"}

	var d := bilgi(bolge_id)
	var eylem: Dictionary = {}
	for e in d.get("eylemler", []):
		if e is Dictionary and String(e.get("id", "")) == eylem_id:
			eylem = e
			break
	if eylem.is_empty():
		return {"olur": false, "sebep": "eylem_yok"}

	var m_akce := int(eylem.get("maliyet_akce", 0))
	var m_erzak := int(eylem.get("maliyet_erzak", 0))
	if o.akce < m_akce:
		return {"olur": false, "sebep": "yetersiz_akce"}
	if m_erzak > 0 and o.yonetim.kaynaklar.miktar(&"erzak") < m_erzak:
		return {"olur": false, "sebep": "yetersiz_erzak"}

	o.akce -= m_akce
	if m_erzak > 0:
		o.yonetim.kaynaklar.harca({&"erzak": m_erzak})

	o.bayraklar[gun_eylem_bayragi(o.gun, bolge_id, eylem_id)] = true

	var guven_d := int(eylem.get("odul_guven", 0))
	var moral_d := int(eylem.get("odul_moral", 0))
	var akce_d := int(eylem.get("odul_akce", 0))
	var odun_d := int(eylem.get("odul_odun", 0))
	var tas_d := int(eylem.get("odul_tas", 0))
	if guven_d != 0:
		o.yonetim.adalet = clampi(o.yonetim.adalet + guven_d, 0, 100)
	if moral_d != 0:
		for koylu in o.yonetim.koylular:
			koylu.moral = clampi(koylu.moral + moral_d, 0, 100)
	if akce_d != 0:
		o.akce += akce_d
	if odun_d > 0:
		o.yonetim.kaynaklar.ekle(&"odun", odun_d)
	if tas_d > 0:
		o.yonetim.kaynaklar.ekle(&"tas", tas_d)

	var elci := String(eylem.get("kapi_elcisi", ""))
	if not elci.is_empty():
		o.bayraklar[StringName("harita_bekleyen_elci_%s" % elci)] = true

	return {
		"olur": true,
		"rapor": String(eylem.get("rapor", "Sınır harekâtı tamamlandı.")),
		"elci": elci,
	}


static func bekleyen_elcileri_ekle(o: Oturum, kuyruk: Array[Gelen]) -> Array[Gelen]:
	if o == null:
		return kuyruk
	var elci_tanimlari := {
		"harita_bekleyen_elci_tuc_gezgin": {
			"id": &"harita_kervan_sungur",
			"ad": "Kervancı Sungur (Alayhan)",
			"sinif": &"esnaf",
			"portre": "craftsman_01",
			"acilis": "Alayhan'dan gönderdiğiniz haber üzerine kervanımla kapıya geldim ağam.",
		},
		"harita_bekleyen_elci_turkmen_alp": {
			"id": &"harita_oba_bamsi",
			"ad": "Bamsı Alp (Ertuğrul Obası)",
			"sinif": &"asker",
			"portre": "aydogdu_oba",
			"acilis": "Obadan selam ve keşif haberi getirdim muhafız.",
		},
	}
	for bayrak_str in elci_tanimlari.keys():
		var b := StringName(bayrak_str)
		if not o.bayraklar.has(b):
			continue
		o.bayraklar.erase(b)
		var t: Dictionary = elci_tanimlari[bayrak_str]
		var g := Gelen.new()
		g.id = t["id"]
		g.adli = false
		g.ad_anahtari = String(t["ad"])
		g.sinif = t["sinif"]
		g.portre = String(t["portre"])
		g.stat = 6
		g.acilis = String(t["acilis"])
		g.secenekler = PackedStringArray(["kabul", "ret"])
		g.etkiler[&"kabul"] = PackedInt32Array([3, 2, 0, 0])
		g.etkiler[&"ret"] = PackedInt32Array([-1, 0, 0, 1])
		g.heybe = o.heybe_uret(g.sinif)
		kuyruk.append(g)
	return kuyruk
