# res://src/arayuz/koy_hud/ilk_hafta_meclis_paneli.gd
# Kapı Muhafızı — Gün 4..7 Olay ve İlk Hafta Çınar Altı Meclisi Paneli
class_name IlkHaftaMeclisPaneli
extends Control

var _ekran: Control
var _kart: PanelContainer
var _baslik: Label
var _aciklama: Label
var _karne: Label
var _secenekler: VBoxContainer


static func kur(ekran: Control) -> Control:
	if ekran == null:
		return null
	var mevcut := ekran.get_node_or_null("IlkHaftaMeclisPaneli") as Control
	if mevcut != null:
		return mevcut
	var p: Control = load("res://src/arayuz/koy_hud/ilk_hafta_meclis_paneli.gd").new()
	p.name = "IlkHaftaMeclisPaneli"
	p._ekran = ekran
	ekran.add_child(p)
	return p


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kart = PanelContainer.new()
	_kart.name = "ilk_hafta_kart"
	_kart.custom_minimum_size = Vector2(540, 320)
	_kart.set_anchors_preset(Control.PRESET_CENTER)
	_kart.offset_left = -270
	_kart.offset_right = 270
	_kart.offset_top = -170
	_kart.offset_bottom = 170
	add_child(_kart)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_kart.add_child(vb)

	_baslik = Label.new()
	_baslik.add_theme_font_size_override("font_size", 24)
	vb.add_child(_baslik)

	_karne = Label.new()
	_karne.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_karne)

	_aciklama = Label.new()
	_aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_aciklama)

	_secenekler = VBoxContainer.new()
	_secenekler.add_theme_constant_override("separation", 6)
	vb.add_child(_secenekler)
	guncelle()


const AKIS := preload("res://src/sistemler/ilk_hafta_akisi.gd")

func guncelle() -> void:
	var ot: Variant = _ekran.get("oturum") if _ekran != null else null
	if ot == null:
		visible = false
		return
	var olay: Dictionary = AKIS.hazir_olay(ot)
	if olay.is_empty():
		visible = false
		return
	visible = true
	_baslik.text = String(olay.get("baslik", ""))
	_aciklama.text = String(olay.get("aciklama", ""))
	var karne: Dictionary = olay.get("karne", {})
	_karne.visible = not karne.is_empty()
	_karne.text = String(karne.get("ozet", ""))

	for c in _secenekler.get_children():
		c.queue_free()
	var liste: Array = olay.get("secenekler", [])
	for i in liste.size():
		var sec: Dictionary = liste[i]
		var btn := Button.new()
		btn.text = String(sec.get("etiket", ""))
		btn.pressed.connect(_secildi.bind(i))
		_secenekler.add_child(btn)


func _secildi(i: int) -> void:
	var ot: Variant = _ekran.get("oturum") if _ekran != null else null
	if ot == null:
		return
	var r: Dictionary = AKIS.secim_uygula(ot, i)
	if bool(r.get("olur", false)):
		if _ekran.has_method("_yenile"):
			_ekran.call("_yenile")
		var hud: Variant = _ekran.get("hud")
		if hud != null and hud.has_method("guncelle"):
			hud.call("guncelle")
		guncelle()
