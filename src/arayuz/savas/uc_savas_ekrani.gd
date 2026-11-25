# res://src/arayuz/savas/uc_savas_ekrani.gd
# Kapı Muhafızı — ROADMAP 3 Sıra Tabanlı Uç Savaşı Taktik Arayüzü (K10: Otomatik Çözüm Yok)
class_name UcSavasEkrani
extends Control

signal savas_bitti(sonuc_ozeti: Dictionary)

const MOTOR := preload("res://src/savas/uc_savas_motoru.gd")

var motor: RefCounted
var _secili_id := -1
var _kip := "sec"  # sec, yuru, saldir, mesale
var _izgara_kutusu: GridContainer
var _kare_dugmeleri: Dictionary = {}
var _baslik: Label
var _durum_yazi: Label
var _gunluk_yazi: RichTextLabel


static func ac(ebeveyn: Node, senaryo_id: String, tohum: int = 1243) -> Control:
	var e: Control = load("res://src/arayuz/savas/uc_savas_ekrani.gd").new()
	e.motor = MOTOR.yeni(senaryo_id, tohum)
	ebeveyn.add_child(e)
	return e


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var arka := ColorRect.new()
	arka.color = Color(0.063, 0.090, 0.110, 0.92)
	arka.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(arka)

	var kenar := MarginContainer.new()
	kenar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for a in ["left", "right", "top", "bottom"]:
		kenar.add_theme_constant_override("margin_" + a, 28)
	add_child(kenar)

	var ana := HBoxContainer.new()
	ana.add_theme_constant_override("separation", 20)
	kenar.add_child(ana)

	var sol := VBoxContainer.new()
	sol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sol.add_theme_constant_override("separation", 12)
	ana.add_child(sol)

	_baslik = Label.new()
	_baslik.add_theme_font_size_override("font_size", 28)
	sol.add_child(_baslik)

	_izgara_kutusu = GridContainer.new()
	_izgara_kutusu.columns = motor.genislik if motor != null else 10
	_izgara_kutusu.add_theme_constant_override("h_separation", 4)
	_izgara_kutusu.add_theme_constant_override("v_separation", 4)
	sol.add_child(_izgara_kutusu)

	var eylem_bar := HBoxContainer.new()
	eylem_bar.add_theme_constant_override("separation", 8)
	sol.add_child(eylem_bar)
	for item in [["yuru", "Yürü"], ["saldir", "Saldır (d12)"], ["siper", "Kalkan Siperi"], ["mesale", "Meşale At"], ["tur", "Turu Bitir"]]:
		var b := Button.new()
		b.name = "btn_savas_" + String(item[0])
		b.text = String(item[1])
		b.custom_minimum_size = Vector2(120, 42)
		b.pressed.connect(_eylem_sec.bind(String(item[0])))
		eylem_bar.add_child(b)

	var sag := VBoxContainer.new()
	sag.custom_minimum_size.x = 420
	sag.add_theme_constant_override("separation", 10)
	ana.add_child(sag)

	_durum_yazi = Label.new()
	_durum_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sag.add_child(_durum_yazi)

	_gunluk_yazi = RichTextLabel.new()
	_gunluk_yazi.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_gunluk_yazi.scroll_following = true
	sag.add_child(_gunluk_yazi)

	_izgarayi_kur()
	_yenile()


func _izgarayi_kur() -> void:
	if motor == null:
		return
	for y in motor.yukseklik:
		for x in motor.genislik:
			var b := Button.new()
			b.custom_minimum_size = Vector2(68, 56)
			b.pressed.connect(_kare_tiklandi.bind(x, y))
			_izgara_kutusu.add_child(b)
			_kare_dugmeleri[Vector2i(x, y)] = b


func _yenile() -> void:
	if motor == null:
		return
	_baslik.text = "%s · Tur %d" % [motor.senaryo_adi, motor.tur]
	for y in motor.yukseklik:
		for x in motor.genislik:
			var k := Vector2i(x, y)
			var btn: Button = _kare_dugmeleri[k]
			var b: Dictionary = motor.karede_birim(x, y)
			if b.is_empty():
				btn.text = "*" if motor.aydinlik_kareler.has(k) else "·"
			else:
				var taraf_isaret := "[D]" if String(b["taraf"]) == "dost" else "[X]"
				btn.text = "%s %d\n(%s)" % [taraf_isaret, int(b["can"]), String(b["ad"]).left(6)]
	var sec: Dictionary = motor.birim_bul(_secili_id)
	if not sec.is_empty():
		_durum_yazi.text = "Seçili: %s | HP %d/%d | Eylem %d/2 | Silah: %s" % [
			String(sec["ad"]), int(sec["can"]), int(sec["max_can"]), int(sec["eylem"]), String(sec["silah_ad"])
		]
	else:
		_durum_yazi.text = "Bir dost birim seçin (Kip: %s)." % _kip
	_gunluk_yazi.text = "\n".join(motor.gunluk)
	if motor.bitti:
		savas_bitti.emit({"sonuc": motor.sonuc, "yara_sonuclari": motor.yara_sonuclari, "tur": motor.tur})


func _eylem_sec(ad: String) -> void:
	if motor == null or motor.bitti:
		return
	if ad == "siper" and _secili_id > 0:
		motor.kalkan_siperi(_secili_id)
	elif ad == "tur":
		motor.turu_bitir()
	else:
		_kip = ad
	_yenile()


func _kare_tiklandi(x: int, y: int) -> void:
	if motor == null or motor.bitti:
		return
	var b: Dictionary = motor.karede_birim(x, y)
	if _kip == "mesale" and _secili_id > 0:
		motor.mesale_at(_secili_id, x, y)
		_kip = "sec"
	elif _kip == "yuru" and _secili_id > 0 and b.is_empty():
		motor.birim_ilerlet(_secili_id, x, y)
		_kip = "sec"
	elif _kip == "saldir" and _secili_id > 0 and not b.is_empty() and String(b["taraf"]) == "dusman":
		motor.saldir(_secili_id, int(b["id"]))
		_kip = "sec"
	elif not b.is_empty() and String(b["taraf"]) == "dost":
		_secili_id = int(b["id"])
	_yenile()
