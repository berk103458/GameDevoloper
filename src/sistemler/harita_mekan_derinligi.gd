# res://src/sistemler/harita_mekan_derinligi.gd
# Kapı Muhafızı — 14 Harita Mekânı İçin Yerel Şahsiyetler, Ulak/Ticaret/Tahkimat Eylemleri ve Kapı Yansıması
class_name HaritaMekanDerinligi
extends RefCounted

const VERI_YOLU := "res://data/harita/mekan_derinlikleri.json"
const ARMA_DIZINI := "res://assets/ui/harita/arma_%s.png"
static var _onbellek: Dictionary = {}
static var _arma_onbellek: Dictionary = {}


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


static func bolge_armasi(bolge_id: String) -> Texture2D:
	if _arma_onbellek.has(bolge_id):
		return _arma_onbellek[bolge_id] as Texture2D
	var yol := ARMA_DIZINI % bolge_id
	var doku: Texture2D = null
	if ResourceLoader.exists(yol):
		doku = load(yol) as Texture2D
	elif FileAccess.file_exists(yol):
		var img := Image.load_from_file(ProjectSettings.globalize_path(yol))
		if img != null and not img.is_empty():
			doku = ImageTexture.create_from_image(img)
	if doku != null:
		_arma_onbellek[bolge_id] = doku
	return doku


static func zincir_asama(o: Oturum, bolge_id: String) -> int:
	if o == null:
		return 0
	var say := 0
	for i in 3:
		if o.bayraklar.has(StringName("harita_zincir_%s_%d" % [bolge_id, i])):
			say += 1
	return say


static func zincir_adimi_bilgisi(o: Oturum, bolge_id: String) -> Dictionary:
	var d := bilgi(bolge_id)
	var zincir: Array = d.get("zincir", [])
	var idx := zincir_asama(o, bolge_id)
	if idx < 0 or idx >= zincir.size():
		return {}
	var adim: Variant = zincir[idx]
	return adim.duplicate(true) if adim is Dictionary else {}


static func _zincir_odul_uygula(o: Oturum, bolge_id: String, idx: int, adim: Dictionary) -> void:
	o.bayraklar[StringName("harita_zincir_%s_%d" % [bolge_id, idx])] = true
	var akce_d := int(adim.get("odul_akce", 0))
	var guven_d := int(adim.get("odul_guven", 0))
	var moral_d := int(adim.get("odul_moral", 0))
	var odun_d := int(adim.get("odul_odun", 0))
	var tas_d := int(adim.get("odul_tas", 0))
	if akce_d != 0:
		o.akce += akce_d
	if guven_d != 0:
		o.yonetim.adalet = clampi(o.yonetim.adalet + guven_d, 0, 100)
	if moral_d != 0:
		for koylu in o.yonetim.koylular:
			koylu.moral = clampi(koylu.moral + moral_d, 0, 100)
	if odun_d > 0:
		o.yonetim.kaynaklar.ekle(&"odun", odun_d)
	if tas_d > 0:
		o.yonetim.kaynaklar.ekle(&"tas", tas_d)


static func zincir_ilerlet(o: Oturum, bolge_id: String) -> Dictionary:
	if o == null or o.yonetim == null:
		return {"olur": false, "sebep": "oturum_yok"}
	if not CevreHaritasi.kesfedildi_mi(o, bolge_id):
		return {"olur": false, "sebep": "kesfedilmedi"}
	var gun_bayrak := StringName("harita_zincir_gun_%s_g%d" % [bolge_id, o.gun])
	if o.bayraklar.has(gun_bayrak):
		return {"olur": false, "sebep": "bugun_yapildi"}
	var idx := zincir_asama(o, bolge_id)
	var adim := zincir_adimi_bilgisi(o, bolge_id)
	if adim.is_empty():
		return {"olur": false, "sebep": "zincir_tamamlandi"}
	var m_akce := int(adim.get("maliyet_akce", 0))
	if o.akce < m_akce:
		return {"olur": false, "sebep": "yetersiz_akce"}
	o.akce -= m_akce
	o.bayraklar[gun_bayrak] = true
	var senaryo := String(adim.get("savas_senaryo", ""))
	if not senaryo.is_empty():
		return {
			"olur": true,
			"savas_gerekli": true,
			"savas_senaryo": senaryo,
			"bekleyen_bolge": bolge_id,
			"bekleyen_asama": idx,
		}
	_zincir_odul_uygula(o, bolge_id, idx, adim)
	return {
		"olur": true,
		"savas_gerekli": false,
		"asama": idx + 1,
		"rapor": String(adim.get("rapor", "Bölge seferi tamamlandı.")),
	}


static func gece_baskini_gerekli_mi(o: Oturum) -> bool:
	if o == null or o.yonetim == null:
		return false
	return o.yonetim.asayis_riski >= 35 and not o.bayraklar.has(StringName("baskin_savunuldu_g%d" % o.gun))


static func savas_sonucu_uygula(o: Oturum, senaryo_id: String, ozet: Dictionary, bolge_id: String = "") -> Dictionary:
	if o == null or o.yonetim == null:
		return {"olur": false}
	var zafer := String(ozet.get("sonuc", "")) == "zafer"
	o.bayraklar[StringName("baskin_savunuldu_g%d" % o.gun)] = true
	if zafer:
		o.yonetim.asayis_riski = maxi(0, o.yonetim.asayis_riski - 20)
		o.akce += 18
		if not bolge_id.is_empty():
			var idx := zincir_asama(o, bolge_id)
			var adim := zincir_adimi_bilgisi(o, bolge_id)
			if not adim.is_empty():
				_zincir_odul_uygula(o, bolge_id, idx, adim)
		return {"olur": true, "zafer": true, "rapor": "%s zaferle sonuçlandı (+18 Akçe, Asayiş -20)." % senaryo_id}
	if o.yonetim.kaynaklar.miktar(&"gida") > 0:
		o.yonetim.kaynaklar.azalt(&"gida", 3)
	for koylu in o.yonetim.koylular:
		koylu.moral = clampi(koylu.moral - 4, 0, 100)
	return {"olur": true, "zafer": false, "rapor": "%s bozgunla bitti (-3 Erzak, -4 Moral)." % senaryo_id}
