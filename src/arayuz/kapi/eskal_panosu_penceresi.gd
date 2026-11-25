# res://src/arayuz/kapi/eskal_panosu_penceresi.gd
# Kapı Muhafızı — Sancak Arananlar & Eşkal İlan Panosu Penceresi
class_name EskalPanosuPenceresi
extends Control

const PANOSU_RESIM := "res://assets/ui/kapi/eskal_ilan_panosu.png"
const MUHUR_RESIM := "res://assets/ui/kapi/muhur_aranan_damga.png"

var _ekran: Control
var _kart: PanelContainer
var _baslik: Label
var _metin: Label
var _odul: Label


static func kur(ekran: Control) -> Control:
	if ekran == null:
		return null
	var mevcut := ekran.get_node_or_null("EskalPanosuPenceresi") as Control
	if mevcut != null:
		return mevcut
	var p: Control = load("res://src/arayuz/kapi/eskal_panosu_penceresi.gd").new()
	p.name = "EskalPanosuPenceresi"
	p._ekran = ekran
	ekran.add_child(p)
	return p


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var ac_btn := Button.new()
	ac_btn.name = "eskal_ac_btn"
	ac_btn.text = "Sancak Eşkal Panosu"
	ac_btn.position = Vector2(36, 132)
	ac_btn.custom_minimum_size = Vector2(210, 40)
	ac_btn.pressed.connect(_panoyu_ac_kapa)
	add_child(ac_btn)

	_kart = PanelContainer.new()
	_kart.name = "eskal_kart"
	_kart.visible = false
	_kart.position = Vector2(36, 180)
	_kart.custom_minimum_size = Vector2(360, 320)
	if ResourceLoader.exists(PANOSU_RESIM):
		var st := StyleBoxTexture.new()
		st.texture = load(PANOSU_RESIM)
		st.texture_margin_left = 48
		st.texture_margin_top = 48
		st.texture_margin_right = 48
		st.texture_margin_bottom = 48
		st.content_margin_left = 36
		st.content_margin_top = 36
		st.content_margin_right = 36
		st.content_margin_bottom = 36
		_kart.add_theme_stylebox_override("panel", st)
	add_child(_kart)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_kart.add_child(vb)

	var ust := HBoxContainer.new()
	vb.add_child(ust)
	_baslik = Label.new()
	_baslik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_baslik.add_theme_font_size_override("font_size", 22)
	ust.add_child(_baslik)
	if ResourceLoader.exists(MUHUR_RESIM):
		var muhur := TextureRect.new()
		muhur.texture = load(MUHUR_RESIM)
		muhur.custom_minimum_size = Vector2(48, 48)
		muhur.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		muhur.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ust.add_child(muhur)

	_metin = Label.new()
	_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_metin)

	_odul = Label.new()
	_odul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_odul)

	var kapat := Button.new()
	kapat.text = "Panoyu Kapat"
	kapat.pressed.connect(func() -> void: _kart.visible = false)
	vb.add_child(kapat)
	guncelle()


func _panoyu_ac_kapa() -> void:
	guncelle()
	_kart.visible = not _kart.visible


func guncelle() -> void:
	if _ekran == null or _ekran.oturum == null:
		return
	var ilan := preload("res://src/kapi/sancak_eskal_panosu.gd").gunun_ilani(_ekran.oturum)
	if ilan.is_empty():
		_baslik.text = "Aranan Yok"
		_metin.text = "Sancak subaşısından yeni eşkal gelmedi."
		_odul.text = ""
		return
	_baslik.text = String(ilan.get("baslik", "Aranan"))
	_metin.text = "Eşkal: %s\nBölge: %s" % [String(ilan.get("iz_ipucu", "")), String(ilan.get("hedef_bolge", ""))]
	_odul.text = "Ödül (Kışla): +%d Akçe · +%d Asker İtibarı" % [int(ilan.get("odul_akce", 0)), int(ilan.get("odul_itibar_asker", 0))]
