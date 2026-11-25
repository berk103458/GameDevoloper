## İlk 3 gün (gun == 0, 1, 2) tempo garantisi:
## 0 boş gün, gün 1 ve gün 2'de en az 3 kapı ziyaretçisi, gün 1'de garantili sıra olayı ve gün 2'de gizli astarlı heybe.
class_name IlkUcGunAkisi
extends RefCounted

const VERI_YOLU := "res://data/ilk_uc_gun_akisi.json"
const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")

static var _veri_onbellek: Dictionary = {}


static func veri() -> Dictionary:
	if not _veri_onbellek.is_empty():
		return _veri_onbellek
	if FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_veri_onbellek = okunan
	return _veri_onbellek


static func etkin_mi(o: Oturum) -> bool:
	if o == null or o.perde != 1 or o.gun not in [0, 1, 2]:
		return false
	return ACILIS.durum(o).get("kuruldu", false) or bool(o.get_meta(&"ilk_uc_gun_zorla", false))


static func _rng(o: Oturum, tuz: int = 0) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	var h := hash([o.tohum, o.gun, tuz, "ilk_uc_gun_akisi"])
	r.seed = int(h) if h != 0 else 1
	return r


static func kuyrugu_zenginlestir(o: Oturum, kuyruk: Array[Gelen]) -> Array[Gelen]:
	if not etkin_mi(o) or o.gun not in [1, 2]:
		return kuyruk
	o.set_meta(&"bos_gun", false)
	var v := veri()
	var hedefler: Dictionary = v.get("hedef_ziyaretci", {})
	var hedef_sayi := int(hedefler.get("gun_%d" % o.gun, 3))
	var sablon_anahtari := "sablonlar_gun_%d" % o.gun
	var sablonlar: Array = v.get(sablon_anahtari, [])
	var r := _rng(o, 17)

	var kullanilan_idler := {}
	for g in kuyruk:
		if g != null and g.id != &"":
			kullanilan_idler[String(g.id)] = true

	var sira_idx := 0
	while kuyruk.size() < hedef_sayi and sira_idx < sablonlar.size():
		var s: Dictionary = sablonlar[sira_idx]
		sira_idx += 1
		var sid := String(s.get("id", ""))
		if sid.is_empty() or kullanilan_idler.has(sid):
			continue
		kullanilan_idler[sid] = true
		kuyruk.append(_sablondan_gelen(o, s, r))

	if o.gun == 2 and not kuyruk.is_empty():
		var gizli_var := false
		for g in kuyruk:
			if g != null and g.heybe != null and g.heybe.yalan_var():
				gizli_var = true
				g.set_meta(&"ilk3_gizli_astar_hedefi", true)
				break
		if not gizli_var:
			var hedef_g: Gelen = kuyruk[0]
			if hedef_g.heybe == null:
				hedef_g.heybe = o.heybe_uret(hedef_g.sinif)
			hedef_g.heybe.ekle("akce", "akce", 1, 8, true)
			hedef_g.heybe.teklif = maxi(hedef_g.heybe.teklif, 6)
			if not hedef_g.secenekler.has("rusvet"):
				var yeni_sec := hedef_g.secenekler.duplicate()
				yeni_sec.append("rusvet")
				hedef_g.secenekler = yeni_sec
			hedef_g.set_meta(&"ilk3_gizli_astar_hedefi", true)

	return kuyruk


static func garantili_sira_olayi(o: Oturum, kuyruk_sayisi: int) -> OlayVerisi:
	if not etkin_mi(o) or o.gun != 1 or kuyruk_sayisi < 2:
		return null
	if o.bayraklar.has(&"ilk3_gun1_sira_olayi_goruldu"):
		return null
	if o.katalog == null:
		return null
	var adaylar := o.katalog.sira_olaylari()
	if adaylar.is_empty():
		return null
	o.bayraklar[&"ilk3_gun1_sira_olayi_goruldu"] = true
	return adaylar[0]


static func _sablondan_gelen(o: Oturum, s: Dictionary, r: RandomNumberGenerator) -> Gelen:
	var g := Gelen.new()
	g.id = StringName(String(s.get("id", "")))
	g.adli = false
	g.ad_anahtari = String(s.get("ad", "Yolcu"))
	g.sinif = StringName(String(s.get("sinif", "ciftci")))
	g.portre = String(s.get("portre", "farmer_01"))
	g.stat = clampi(int(s.get("stat", 5)), 1, 10)
	g.giris_anahtari = String(s.get("giris", ""))
	g.acilis = String(s.get("acilis", ""))

	var sorular_ham: Array = s.get("sorular", [])
	for c in sorular_ham:
		if c is Array and c.size() >= 2:
			g.sorular.append(PackedStringArray([String(c[0]), String(c[1])]))
	var ust_ham: Array = s.get("soru_ust", [])
	for u in ust_ham:
		g.soru_ust.append(int(u))

	var sec_ham: Array = s.get("secenekler", ["kabul", "ret"])
	var sec_arr := PackedStringArray()
	for sc in sec_ham:
		sec_arr.append(String(sc))
	g.secenekler = sec_arr

	var esik_ham: Array = s.get("esikler", [])
	var esik_arr := PackedInt32Array()
	for e in esik_ham:
		esik_arr.append(int(e))
	g.esikler = esik_arr

	g.etkiler[&"kabul"] = _paket_int32(s.get("etki_kabul", [2, 1, 0, 0]))
	g.etkiler[&"ret"] = _paket_int32(s.get("etki_ret", [-1, 0, 0, 1]))
	if g.secenekler.has("harc"):
		g.etkiler[&"harc"] = g.etkiler[&"kabul"]
	if g.secenekler.has("kisla"):
		g.etkiler[&"kisla"] = g.etkiler[&"kabul"]
	if g.secenekler.has("rusvet"):
		g.etkiler[&"rusvet"] = _paket_int32([0, -2, 0, -1])

	g.heybe = o.heybe_uret(g.sinif)
	var gizli_akce := int(s.get("gizli_akce", 0))
	if gizli_akce > 0:
		g.heybe.ekle("akce", "akce", 1, gizli_akce, true)
		g.heybe.teklif = maxi(g.heybe.teklif, r.randi_range(6, 10))
		g.set_meta(&"ilk3_gizli_astar_hedefi", true)
	var gizli_esya := String(s.get("gizli_esya", ""))
	if not gizli_esya.is_empty():
		g.heybe.ekle(gizli_esya, "degerli", 8, 1, true)
	return g


static func _paket_int32(dizi: Array) -> PackedInt32Array:
	var p := PackedInt32Array()
	for x in dizi:
		p.append(int(x))
	return p
