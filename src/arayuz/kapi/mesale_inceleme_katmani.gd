# res://src/arayuz/kapi/mesale_inceleme_katmani.gd
# Kapı Muhafızı — 3B Ziyaretçi Üzerinde Meşale Odağı ve Fiziksel Bulgu Katmanı
class_name MesaleIncelemeKatmani
extends Control

const MERCEK_RESIM := "res://assets/ui/kapi/mesale_mercek_halka.png"

var _ekran: Control
var _acik := false
var _spot: SpotLight3D
var _mercek: TextureRect
var _bilgi_panel: PanelContainer
var _bilgi_yazi: Label


static func kur(ekran: Control) -> Control:
	if ekran == null:
		return null
	var mevcut := ekran.get_node_or_null("MesaleIncelemeKatmani") as Control
	if mevcut != null:
		return mevcut
	var m: Control = load("res://src/arayuz/kapi/mesale_inceleme_katmani.gd").new()
	m.name = "MesaleIncelemeKatmani"
	m._ekran = ekran
	ekran.add_child(m)
	return m


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var btn := Button.new()
	btn.name = "mesale_incele_btn"
	btn.text = "Meşale Tut (İncele)"
	btn.position = Vector2(260, 132)
	btn.custom_minimum_size = Vector2(190, 40)
	btn.pressed.connect(toggle)
	add_child(btn)

	_mercek = TextureRect.new()
	_mercek.visible = false
	_mercek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mercek.custom_minimum_size = Vector2(96, 96)
	_mercek.size = Vector2(96, 96)
	if ResourceLoader.exists(MERCEK_RESIM):
		_mercek.texture = load(MERCEK_RESIM)
		_mercek.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_mercek.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_mercek)

	_bilgi_panel = PanelContainer.new()
	_bilgi_panel.visible = false
	_bilgi_panel.position = Vector2(36, 520)
	_bilgi_panel.custom_minimum_size = Vector2(360, 140)
	add_child(_bilgi_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_bilgi_panel.add_child(vb)

	_bilgi_yazi = Label.new()
	_bilgi_yazi.text = "Meşaleyi ziyaretçinin Baş, Omuz, Kuşak veya Çizme hizasına tut."
	_bilgi_yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_bilgi_yazi)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	vb.add_child(hb)
	for b_bilgi in [["bas_yuz", "Baş"], ["omuz_sargi", "Omuz"], ["kusak_el", "Kuşak"], ["cizme_etek", "Çizme"]]:
		var bb := Button.new()
		bb.name = "mesale_bolge_" + String(b_bilgi[0])
		bb.text = String(b_bilgi[1])
		bb.pressed.connect(bolge_incele.bind(String(b_bilgi[0])))
		hb.add_child(bb)


func toggle() -> void:
	_acik = not _acik
	_mercek.visible = _acik
	_bilgi_panel.visible = _acik
	_spot_guncelle(_acik)


func _spot_guncelle(etkin: bool) -> void:
	if _ekran == null or _ekran.sahne == null:
		return
	if etkin:
		if _spot == null or not is_instance_valid(_spot):
			_spot = SpotLight3D.new()
			_spot.light_color = Color(1.000, 0.702, 0.361, 1.000)
			_spot.light_energy = 4.2
			_spot.spot_range = 10.0
			_spot.spot_angle = 18.0
			_spot.position = Vector3(0.0, 1.5, 0.8)
			_ekran.sahne.add_child(_spot)
		_spot.visible = true
	elif _spot != null and is_instance_valid(_spot):
		_spot.visible = false


func _process(_delta: float) -> void:
	if not _acik:
		return
	var mp := get_global_mouse_position()
	_mercek.global_position = mp - _mercek.size * 0.5
	if _spot != null and is_instance_valid(_spot) and _ekran != null and _ekran.sahne != null:
		var hedef := Vector3(clampf((mp.x / 1920.0 - 0.35) * 1.4, -0.6, 0.6), clampf(1.75 - (mp.y / 1080.0) * 1.5, 0.15, 1.75), -2.5)
		_spot.look_at(hedef)


func bolge_incele(bolge: String) -> Dictionary:
	if _ekran == null:
		return {}
	var r := preload("res://src/kapi/mesale_fiziksel_inceleme.gd").bolge_sec(_ekran.oturum, _ekran._gelen, bolge)
	_bilgi_yazi.text = String(r.get("metin", ""))
	if bool(r.get("bulundu", false)):
		_ekran._yaz("[color=#E0A354][Meşale] %s[/color]" % String(r.get("metin", "")))
	return r
