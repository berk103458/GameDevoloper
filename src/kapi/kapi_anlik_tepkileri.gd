## Başlık 3: Kapı ekranında ziyaret açılışı ve sorgu sırasındaki anlık tepki yöneticisi.
class_name KapiAnlikTepkileri
extends Node

const VERI_YOLU := "res://data/kapi/kapi_anlik_tepkileri.json"

static var _veri_onbellek: Dictionary = {}

var _ekran: Control
var _serit: AnlikTepkiSeridi
var _aktif_veri: Dictionary = {}


static func veri() -> Dictionary:
	if not _veri_onbellek.is_empty():
		return _veri_onbellek
	if FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_veri_onbellek = okunan
	return _veri_onbellek


static func bagla(ekran: Control) -> KapiAnlikTepkileri:
	if ekran == null:
		return null
	var mevcut := ekran.get_node_or_null("KapiAnlikTepkileri") as KapiAnlikTepkileri
	if mevcut != null and is_instance_valid(mevcut):
		return mevcut
	var n := KapiAnlikTepkileri.new()
	n.name = "KapiAnlikTepkileri"
	n._ekran = ekran
	ekran.add_child(n)
	return n


func _exit_tree() -> void:
	_seridi_kapat()


func ziyaret_acildi(gelen: Gelen) -> void:
	if _ekran == null or gelen == null:
		return
	var o: Oturum = _ekran.get("oturum") as Oturum
	if o == null or o.gun < 0 or o.gun > 2:
		return
	for t in veri().get("tepkiler", []):
		if not (t is Dictionary):
			continue
		var d: Dictionary = t
		if int(d.get("gun", -1)) != o.gun:
			continue
		var tetik := String(d.get("tetik", ""))
		if tetik == "ziyaret_acilis":
			_baslat(o, d)
			return
		if tetik == "ziyaret_acilis_gizli_astar" and gelen.heybe != null and gelen.heybe.yalan_var():
			_baslat(o, d)
			return


func soru_soruldu(gelen: Gelen, sorulan_sayisi: int) -> void:
	if _ekran == null or gelen == null or sorulan_sayisi < 1:
		return
	var o: Oturum = _ekran.get("oturum") as Oturum
	if o == null or o.gun < 0 or o.gun > 2:
		return
	for t in veri().get("tepkiler", []):
		if not (t is Dictionary):
			continue
		var d: Dictionary = t
		if int(d.get("gun", -1)) == o.gun and String(d.get("tetik", "")) == "ilk_soru_sonrasi":
			_baslat(o, d)
			return


func _baslat(o: Oturum, d: Dictionary) -> void:
	var tid := String(d.get("id", ""))
	if tid.is_empty():
		return
	var goruldu_bayrak := StringName("ilk3_tepki_%s_goruldu" % tid)
	if o.bayraklar.has(goruldu_bayrak):
		return
	o.bayraklar[goruldu_bayrak] = true
	_seridi_kapat()
	_aktif_veri = d

	var ses_adi := String(d.get("ses", ""))
	if not ses_adi.is_empty() and has_node("/root/Ses"):
		get_node("/root/Ses").call("cal", StringName(ses_adi), -6.0)

	_serit = AnlikTepkiSeridi.new()
	_serit.kur(_ekran, d)
	_serit.tepki_secildi.connect(_tepki_uygula.bind(o, d), CONNECT_ONE_SHOT)
	_ekran.add_child(_serit)


func _tepki_uygula(indeks: int, o: Oturum, d: Dictionary) -> void:
	_seridi_kapat()
	if o == null or _ekran == null or not is_instance_valid(_ekran):
		return
	var secenekler: Array = d.get("secenekler", [])
	if indeks < 0 or indeks >= secenekler.size():
		var za := String(d.get("zaman_asimi_anlati", ""))
		if not za.is_empty() and _ekran.has_method("_yaz"):
			_ekran.call("_yaz", za)
		return

	var sec: Dictionary = secenekler[indeks]
	var bayrak := String(sec.get("bayrak", ""))
	if not bayrak.is_empty():
		o.bayraklar[StringName(bayrak)] = true
	var moral_ek := int(sec.get("moral_ek", 0))
	if moral_ek != 0 and o.yonetim != null:
		for k in o.yonetim.koylular:
			k.moral = clampi(k.moral + moral_ek, 0, 100)
	var adalet_ek := int(sec.get("adalet_ek", 0))
	if adalet_ek != 0 and o.yonetim != null:
		o.yonetim.adalet = clampi(o.yonetim.adalet + adalet_ek, 0, 100)
	var tecrube_ek := int(sec.get("tecrube_ek", 0))
	if tecrube_ek != 0:
		o.muhafiz_tecrubesi += tecrube_ek

	if has_node("/root/Ses"):
		get_node("/root/Ses").call("cal", &"sfx_onay", -4.0)
	var anlati := String(sec.get("anlati", ""))
	if not anlati.is_empty() and _ekran.has_method("_yaz"):
		_ekran.call("_yaz", anlati)


func _seridi_kapat() -> void:
	if _serit != null and is_instance_valid(_serit):
		_serit.queue_free()
	_serit = null
	_aktif_veri = {}
