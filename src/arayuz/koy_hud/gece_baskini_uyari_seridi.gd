# res://src/arayuz/koy_hud/gece_baskini_uyari_seridi.gd
# Kapı Muhafızı — Dalga 12: Köy Ekranı Gece Baskını Savunma Alarm Şeridi
class_name GeceBaskiniUyariSeridi
extends PanelContainer

const HARITA_DERIN := preload("res://src/sistemler/harita_mekan_derinligi.gd")
const SAVAS_EKRANI := preload("res://src/arayuz/savas/uc_savas_ekrani.gd")
const GERI_BILDIRIM := preload("res://src/arayuz/ortak/canli_geri_bildirim.gd")

var _ekran: Control
var _buton: Button
var _sayac := 0.0


static func kur(ekran: Control) -> PanelContainer:
	if ekran == null:
		return null
	var mevcut := ekran.get_node_or_null("GeceBaskiniUyariSeridi") as PanelContainer
	if mevcut != null:
		return mevcut
	var p: PanelContainer = load("res://src/arayuz/koy_hud/gece_baskini_uyari_seridi.gd").new()
	p.name = "GeceBaskiniUyariSeridi"
	p.set("_ekran", ekran)
	ekran.add_child(p)
	return p


func _ready() -> void:
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	offset_left = -360.0
	offset_right = 360.0
	offset_top = 86.0
	offset_bottom = 144.0
	visible = false

	var stil := StyleBoxFlat.new()
	stil.bg_color = Color(0.24, 0.08, 0.07, 0.92)
	stil.border_color = Color(0.878, 0.639, 0.329, 0.95)
	stil.set_border_width_all(2)
	stil.set_corner_radius_all(6)
	stil.set_content_margin_all(8)
	add_theme_stylebox_override("panel", stil)

	_buton = Button.new()
	_buton.name = "btn_gece_baskini_savun"
	_buton.text = "Uç İzcileri: Gece Baskını Tehlikesi Yüksek! Meydan Savunmasına Çık"
	_buton.add_theme_font_size_override("font_size", 22)
	_buton.pressed.connect(_savasa_cik)
	add_child(_buton)
	guncelle()


func _process(delta: float) -> void:
	_sayac += delta
	if _sayac >= 0.5:
		_sayac = 0.0
		guncelle()


func guncelle() -> void:
	if _ekran == null:
		visible = false
		return
	var o: Variant = _ekran.get("oturum")
	visible = (o is Oturum) and HARITA_DERIN.gece_baskini_gerekli_mi(o as Oturum)


func _savasa_cik() -> void:
	if _ekran == null:
		return
	var o: Oturum = _ekran.get("oturum") as Oturum
	if o == null:
		return
	var savas := SAVAS_EKRANI.ac(_ekran, "gece_baskini_koy_meydani", o.gun + 700)
	savas.savas_bitti.connect(func(ozet: Dictionary) -> void:
		var res := HARITA_DERIN.savas_sonucu_uygula(o, "gece_baskini_koy_meydani", ozet)
		savas.queue_free()
		guncelle()
		var hud: Variant = _ekran.get("hud")
		if hud != null and hud.has_method("guncelle"):
			hud.call("guncelle")
		var rozet_metin := "Meydan Savunması Zafer! (+18 Akçe)" if bool(res.get("zafer", false)) else "Baskın Hasarı (-3 Erzak)"
		var rozet_renk := Color(0.878, 0.639, 0.329, 1.0) if bool(res.get("zafer", false)) else Color(0.85, 0.29, 0.22, 1.0)
		GERI_BILDIRIM.yuzen_rozet(_ekran, rozet_metin, rozet_renk)
	)
