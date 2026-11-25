# res://src/savas/uc_savas_motoru.gd
# Kapı Muhafızı — ROADMAP 3 (K1-K15) Sıra Tabanlı Uç Savaşı Motoru (Saf RefCounted)
class_name UcSavasMotoru
extends RefCounted

const VERI_YOLU := "res://data/savas/uc_savas_verisi.json"
const AZAMI_BIRIM := 20  # K15

static var _veri_onbellek: Dictionary = {}

var rng := RandomNumberGenerator.new()
var senaryo_id := ""
var senaryo_adi := ""
var genislik := 10
var yukseklik := 7
var gece := true
var tur := 1
var aktif_taraf := "dost"
var bitti := false
var sonuc := ""  # "zafer", "maglubiyet", "cekilme"
var birimler: Array[Dictionary] = []
var aydinlik_kareler: Dictionary = {}  # Vector2i -> true
var niyetler: Dictionary = {}  # dusman_id -> {"hedef_id": int, "eylem": String}
var gunluk: Array[String] = []
var yara_sonuclari: Array[Dictionary] = []


static func veri() -> Dictionary:
	if _veri_onbellek.is_empty() and FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_veri_onbellek = okunan
	return _veri_onbellek


static func yeni(p_senaryo_id: String, tohum: int = 1243) -> UcSavasMotoru:
	var m := UcSavasMotoru.new()
	m.rng.seed = tohum if tohum != 0 else 1243
	m.senaryo_id = p_senaryo_id
	var v := veri()
	var sen: Dictionary = (v.get("senaryolar", {}) as Dictionary).get(p_senaryo_id, {})
	if sen.is_empty():
		sen = (v.get("senaryolar", {}) as Dictionary).get("kapi_duellosu", {})
	m.senaryo_adi = String(sen.get("ad", p_senaryo_id))
	var iz: Array = sen.get("izgara", [10, 7])
	m.genislik = int(iz[0])
	m.yukseklik = int(iz[1])
	m.gece = bool(sen.get("gece", true))

	var sablonlar: Dictionary = v.get("birimler", {})
	var silahlar: Dictionary = v.get("silahlar", {})
	var uid := 1
	for grup_ad in ["dostlar", "dusmanlar"]:
		for b in sen.get(grup_ad, []):
			if m.birimler.size() >= AZAMI_BIRIM:
				break
			var sb: Dictionary = sablonlar.get(String(b.get("sablon", "")), {})
			var sil_ad := String(sb.get("silah", "kilic"))
			var sil: Dictionary = silahlar.get(sil_ad, {"ad": "Kılıç", "hasar": 3, "menzil": 1, "sur_bonusu": 0})
			var max_can := int(sb.get("can", 10))
			m.birimler.append({
				"id": uid,
				"sablon": String(b.get("sablon", "")),
				"ad": String(sb.get("ad", "Birim")),
				"taraf": String(sb.get("taraf", "dost")),
				"can": max_can,
				"max_can": max_can,
				"savunma": int(sb.get("savunma", 5)),
				"zirh": int(sb.get("zirh", 0)),
				"silah": sil_ad,
				"silah_ad": String(sil.get("ad", "Kılıç")),
				"hasar": int(sil.get("hasar", 3)),
				"menzil": int(sil.get("menzil", 1)),
				"sur_bonusu": int(sil.get("sur_bonusu", 0)),
				"hiz": int(sb.get("hiz", 3)),
				"x": int(b.get("x", 0)),
				"y": int(b.get("y", 0)),
				"sur": bool(b.get("sur", false)),
				"eylem": 2,
				"siper": false,
				"dustu": false,
				"muhafiz_mi": bool(sb.get("muhafiz_mi", false)),
			})
			uid += 1
	m._dusman_niyetlerini_guncelle()
	m.gunluk.append("%s başladı. Tur 1 — Muhafız tarafı." % m.senaryo_adi)
	return m


func birim_bul(id: int) -> Dictionary:
	for b in birimler:
		if int(b["id"]) == id:
			return b
	return {}


func karede_birim(x: int, y: int) -> Dictionary:
	for b in birimler:
		if not bool(b["dustu"]) and int(b["x"]) == x and int(b["y"]) == y:
			return b
	return {}


func mesafe(a: Dictionary, b: Dictionary) -> int:
	return maxi(absi(int(a["x"]) - int(b["x"])), absi(int(a["y"]) - int(b["y"])))


func birim_ilerlet(id: int, hx: int, hy: int) -> Dictionary:
	return yuru(id, hx, hy)


func yuru(id: int, hx: int, hy: int) -> Dictionary:
	if bitti:
		return {"olur": false, "sebep": "savas_bitti"}
	var b := birim_bul(id)
	if b.is_empty() or bool(b["dustu"]) or int(b["eylem"]) <= 0:
		return {"olur": false, "sebep": "eylem_yok"}
	if String(b["taraf"]) != aktif_taraf:
		return {"olur": false, "sebep": "sira_degil"}
	if hx < 0 or hy < 0 or hx >= genislik or hy >= yukseklik:
		return {"olur": false, "sebep": "sinir_disi"}
	if not karede_birim(hx, hy).is_empty():
		return {"olur": false, "sebep": "kare_dolu"}
	var adim := maxi(absi(hx - int(b["x"])), absi(hy - int(b["y"])))
	if adim == 0 or adim > int(b["hiz"]):
		return {"olur": false, "sebep": "menzil_disi"}
	b["x"] = hx
	b["y"] = hy
	b["eylem"] = int(b["eylem"]) - 1
	b["siper"] = false
	gunluk.append("%s (%d,%d) karesine ilerledi." % [String(b["ad"]), hx, hy])
	return {"olur": true}


func kalkan_siperi(id: int) -> Dictionary:
	var b := birim_bul(id)
	if bitti or b.is_empty() or bool(b["dustu"]) or int(b["eylem"]) <= 0 or String(b["taraf"]) != aktif_taraf:
		return {"olur": false}
	b["siper"] = true
	b["eylem"] = 0
	gunluk.append("%s kalkan siperine geçti (+2 Savunma)." % String(b["ad"]))
	return {"olur": true}


func mesale_at(id: int, hx: int, hy: int) -> Dictionary:
	var b := birim_bul(id)
	if bitti or b.is_empty() or bool(b["dustu"]) or int(b["eylem"]) <= 0 or String(b["taraf"]) != aktif_taraf:
		return {"olur": false}
	if hx < 0 or hy < 0 or hx >= genislik or hy >= yukseklik:
		return {"olur": false}
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			aydinlik_kareler[Vector2i(hx + dx, hy + dy)] = true
	b["eylem"] = int(b["eylem"]) - 1
	gunluk.append("%s (%d,%d) bölgesini meşale ile aydınlattı." % [String(b["ad"]), hx, hy])
	return {"olur": true}


func saldir(saldiran_id: int, hedef_id: int) -> Dictionary:
	if bitti:
		return {"olur": false, "sebep": "savas_bitti"}
	var s := birim_bul(saldiran_id)
	var h := birim_bul(hedef_id)
	if s.is_empty() or h.is_empty() or bool(s["dustu"]) or bool(h["dustu"]) or int(s["eylem"]) <= 0:
		return {"olur": false, "sebep": "gecersiz"}
	if String(s["taraf"]) != aktif_taraf or String(s["taraf"]) == String(h["taraf"]):
		return {"olur": false, "sebep": "taraf"}
	var d := mesafe(s, h)
	if d > int(s["menzil"]):
		return {"olur": false, "sebep": "menzil_disi"}

	var gerekli := int(h["savunma"]) + (2 if bool(h["siper"]) else 0)
	if gece and int(s["menzil"]) > 1 and not aydinlik_kareler.has(Vector2i(int(h["x"]), int(h["y"]))):
		gerekli += 1
	if bool(s["sur"]):
		gerekli = maxi(2, gerekli - int(s["sur_bonusu"]))

	var zar := rng.randi_range(1, 12)
	var isabet := (zar == 12) or (zar > 1 and zar >= gerekli)
	s["eylem"] = int(s["eylem"]) - 1

	var hasar := 0
	if isabet:
		var hasar_zar := rng.randi_range(1, 6)
		hasar = maxi(1, int(s["hasar"]) + hasar_zar - int(h["zirh"]))
		h["can"] = maxi(0, int(h["can"]) - hasar)
		if int(h["can"]) == 0:
			h["dustu"] = true
			gunluk.append("%s -> %s (d12=%d >= %d İSABET, %d hasar — DÜŞTÜ!)" % [String(s["ad"]), String(h["ad"]), zar, gerekli, hasar])
		else:
			gunluk.append("%s -> %s (d12=%d >= %d İSABET, %d hasar, Kalan HP:%d)" % [String(s["ad"]), String(h["ad"]), zar, gerekli, hasar, int(h["can"])])
	else:
		gunluk.append("%s -> %s (d12=%d < %d ISKALADI)" % [String(s["ad"]), String(h["ad"]), zar, gerekli])

	_bitis_denetle()
	return {"olur": true, "zar": zar, "gerekli": gerekli, "isabet": isabet, "hasar": hasar}


func turu_bitir() -> void:
	if bitti:
		return
	if aktif_taraf == "dost":
		aktif_taraf = "dusman"
		for b in birimler:
			if String(b["taraf"]) == "dusman" and not bool(b["dustu"]):
				b["eylem"] = 2
				b["siper"] = false
		_dusman_turunu_oynat()
		if not bitti:
			aktif_taraf = "dost"
			tur += 1
			for b in birimler:
				if String(b["taraf"]) == "dost" and not bool(b["dustu"]):
					b["eylem"] = 2
					b["siper"] = false
			_dusman_niyetlerini_guncelle()
			gunluk.append("Tur %d — Muhafız tarafı." % tur)


func _dusman_niyetlerini_guncelle() -> void:
	niyetler.clear()
	for d in birimler:
		if String(d["taraf"]) != "dusman" or bool(d["dustu"]):
			continue
		var en_yakin: Dictionary = {}
		var en_mesafe := 999
		for dost in birimler:
			if String(dost["taraf"]) == "dost" and not bool(dost["dustu"]):
				var m := mesafe(d, dost)
				if m < en_mesafe:
					en_mesafe = m
					en_yakin = dost
		if not en_yakin.is_empty():
			niyetler[int(d["id"])] = {
				"hedef_id": int(en_yakin["id"]),
				"eylem": "saldir" if en_mesafe <= int(d["menzil"]) else "yaklas",
			}


func _dusman_turunu_oynat() -> void:
	for d in birimler:
		if bitti or String(d["taraf"]) != "dusman" or bool(d["dustu"]):
			continue
		for _step in 2:
			if bitti or int(d["eylem"]) <= 0:
				break
			var en_yakin: Dictionary = {}
			var en_mesafe := 999
			for dost in birimler:
				if String(dost["taraf"]) == "dost" and not bool(dost["dustu"]):
					var m := mesafe(d, dost)
					if m < en_mesafe:
						en_mesafe = m
						en_yakin = dost
			if en_yakin.is_empty():
				break
			if en_mesafe <= int(d["menzil"]):
				saldir(int(d["id"]), int(en_yakin["id"]))
			else:
				var dx := clampi(int(en_yakin["x"]) - int(d["x"]), -int(d["hiz"]), int(d["hiz"]))
				var dy := clampi(int(en_yakin["y"]) - int(d["y"]), -int(d["hiz"]), int(d["hiz"]))
				var nx := clampi(int(d["x"]) + dx, 0, genislik - 1)
				var ny := clampi(int(d["y"]) + dy, 0, yukseklik - 1)
				if karede_birim(nx, ny).is_empty() and (nx != int(d["x"]) or ny != int(d["y"])):
					yuru(int(d["id"]), nx, ny)
				else:
					break


func _bitis_denetle() -> void:
	var muhafiz_dustu := false
	var dost_ayakta := 0
	var dusman_ayakta := 0
	for b in birimler:
		if bool(b["muhafiz_mi"]) and bool(b["dustu"]):
			muhafiz_dustu = true
		elif String(b["taraf"]) == "dost" and not bool(b["dustu"]):
			dost_ayakta += 1
		elif String(b["taraf"]) == "dusman" and not bool(b["dustu"]):
			dusman_ayakta += 1
	if muhafiz_dustu or dost_ayakta == 0:
		bitti = true
		sonuc = "maglubiyet"  # K4: Muhafiz olmez, agir yarali hayatta kalir
		_yara_zarlarini_at()
	elif dusman_ayakta == 0:
		bitti = true
		sonuc = "zafer"
		_yara_zarlarini_at()


func _yara_zarlarini_at() -> void:
	yara_sonuclari.clear()
	for b in birimler:
		if String(b["taraf"]) != "dost" or not bool(b["dustu"]):
			continue
		if bool(b["muhafiz_mi"]):
			# K4: Muhafız asla ölmez; en kötü sonuç ağır yaradır.
			yara_sonuclari.append({"ad": String(b["ad"]), "durum": "agir_yara", "zar": 0})
			continue
		var z := rng.randi_range(1, 6)
		var d := "hafif_yara"
		if z == 1:
			d = "olum"
		elif z <= 3:
			d = "agir_yara"
		elif z == 4:
			d = "kalici_sakatlik"
		yara_sonuclari.append({"ad": String(b["ad"]), "durum": d, "zar": z})
