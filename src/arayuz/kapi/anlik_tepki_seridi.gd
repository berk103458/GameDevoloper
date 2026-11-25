## Başlık 3: Kapı ekranında konuşma kutusunun üstünde açılan zaman çubuklu anlık tepki şeridi.
class_name AnlikTepkiSeridi
extends PanelContainer

signal tepki_secildi(indeks: int)

const HAREKET_AZALT = preload("res://src/sistemler/hareket_azalt.gd")

var _ekran: Control
var _kalan_sn: float = 0.0
var _toplam_sn: float = 1.0
var _aktif := false
var _etiket: Label
var _cubuk: ProgressBar
var _dugmeler: Array[Button] = []


func kur(ekran: Control, veri: Dictionary) -> void:
	_ekran = ekran
	name = "AnlikTepkiSeridi"
	position = Vector2(36, 694)
	custom_minimum_size = Vector2(1128, 70)
	z_index = 35

	var sure := float(veri.get("sure_sn", 6.5))
	if HAREKET_AZALT.acik:
		sure *= 2.0
	_toplam_sn = maxf(1.0, sure)
	_kalan_sn = _toplam_sn
	_aktif = true

	for c in get_children():
		c.queue_free()
	_dugmeler.clear()

	var kenar := MarginContainer.new()
	for ken in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		kenar.add_theme_constant_override(ken, 12)
	add_child(kenar)

	var yatay := HBoxContainer.new()
	yatay.add_theme_constant_override("separation", 12)
	kenar.add_child(yatay)

	var sol := VBoxContainer.new()
	sol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sol.add_theme_constant_override("separation", 4)
	yatay.add_child(sol)

	_etiket = Label.new()
	_etiket.text = String(veri.get("uyari", ""))
	_etiket.add_theme_font_size_override("font_size", maxi(17, Tema.KUCUK_PX - 1))
	_etiket.add_theme_color_override("font_color", MenuSatiri.ALTIN)
	sol.add_child(_etiket)

	_cubuk = ProgressBar.new()
	_cubuk.min_value = 0.0
	_cubuk.max_value = _toplam_sn
	_cubuk.value = _kalan_sn
	_cubuk.show_percentage = false
	_cubuk.custom_minimum_size = Vector2(0, 8)
	sol.add_child(_cubuk)

	var secenekler: Array = veri.get("secenekler", [])
	for i in range(secenekler.size()):
		var sec: Dictionary = secenekler[i]
		var b := Button.new()
		b.text = String(sec.get("etiket", ""))
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Vector2(210, 44)
		b.add_theme_font_size_override("font_size", maxi(15, Tema.KUCUK_PX - 3))
		b.pressed.connect(_secim_yapildi.bind(i))
		yatay.add_child(b)
		_dugmeler.append(b)


func _process(delta: float) -> void:
	if not _aktif:
		return
	if _ekran != null and is_instance_valid(_ekran):
		var heybe_acik := bool(_ekran.call("heybe_acik_mi")) if _ekran.has_method("heybe_acik_mi") else false
		var sohbet_mi := StringName(_ekran.get("evre")) == &"sohbet"
		visible = (not heybe_acik) and sohbet_mi
		if not visible:
			return
	_kalan_sn -= delta
	if is_instance_valid(_cubuk):
		_cubuk.value = maxf(0.0, _kalan_sn)
	if _kalan_sn <= 0.0:
		_aktif = false
		tepki_secildi.emit(-1)


func _secim_yapildi(indeks: int) -> void:
	if not _aktif:
		return
	_aktif = false
	tepki_secildi.emit(indeks)
