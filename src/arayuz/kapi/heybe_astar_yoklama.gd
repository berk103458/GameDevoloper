## Başlık 4: HeybePaneli içinde dikiş/astar yoklama noktaları ve şişkinlik hissi geri bildirimi.
class_name HeybeAstarYoklama
extends Control

const DIKIS_ADLARI: Array[String] = ["Sol Dikiş", "Taban Astarı", "Sağ Toka"]

var _panel: Control
var _ipucu_var: bool = false
var _his_etiketi: Label
var _dugmeler: Array[Button] = []
var _hedef_indeks: int = -1


static func bagla(panel: Control, ipucu_var: bool = false) -> HeybeAstarYoklama:
	if panel == null:
		return null
	var mevcut := panel.get_node_or_null("HeybeAstarYoklama") as HeybeAstarYoklama
	if mevcut != null and is_instance_valid(mevcut):
		return mevcut
	var n := HeybeAstarYoklama.new()
	n.name = "HeybeAstarYoklama"
	n._panel = panel
	n._ipucu_var = ipucu_var
	panel.add_child(n)
	return n


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var h: Heybe = _panel.get("heybe") as Heybe if _panel != null else null
	if h == null or h.astar_yoklandi:
		visible = false
		return

	if h.yalan_var():
		_hedef_indeks = h.esyalar.size() % 3

	_his_etiketi = Label.new()
	_his_etiketi.name = "AstarHisEtiketi"
	_his_etiketi.position = Vector2(70, 662)
	_his_etiketi.size = Vector2(560, 28)
	_his_etiketi.add_theme_font_size_override("font_size", maxi(15, Tema.KUCUK_PX - 3))
	_his_etiketi.add_theme_color_override("font_color", MenuSatiri.ALTIN if _ipucu_var else Renkler.SOGUK_MAVI)
	_his_etiketi.text = "İpucu: Bir dikiş noktasında metal şişkinlik var!" if (_ipucu_var and _hedef_indeks >= 0) else "Dikişlere dokunarak astarı yokla:"
	add_child(_his_etiketi)

	for i in range(3):
		var b := Button.new()
		b.name = "DikisNokta_%d" % i
		b.text = ("* " + DIKIS_ADLARI[i]) if (_ipucu_var and i == _hedef_indeks) else DIKIS_ADLARI[i]
		b.position = Vector2(70 + i * 185, 695)
		b.size = Vector2(170, 46)
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_size_override("font_size", maxi(15, Tema.KUCUK_PX - 3))
		b.mouse_entered.connect(_nokta_yokla_hissi.bind(i))
		b.focus_entered.connect(_nokta_yokla_hissi.bind(i))
		b.pressed.connect(_nokta_tiklandi.bind(i))
		add_child(b)
		_dugmeler.append(b)

	if _panel.has_signal("degisti"):
		_panel.connect("degisti", _panel_degisti)


func _nokta_yokla_hissi(indeks: int) -> void:
	if _panel == null or not is_instance_valid(_panel):
		return
	var h: Heybe = _panel.get("heybe") as Heybe
	if h == null or h.astar_yoklandi:
		return
	if indeks == _hedef_indeks and h.yalan_var():
		if has_node("/root/Ses"):
			get_node("/root/Ses").call("cal", &"sfx_kese", -14.0)
		_his_etiketi.text = "%s: Astarda sert bir şişkinlik hissediliyor!" % DIKIS_ADLARI[indeks]
		_his_etiketi.add_theme_color_override("font_color", MenuSatiri.ALTIN)
	else:
		_his_etiketi.text = "%s: Dikiş boş görünüyor." % DIKIS_ADLARI[indeks]
		_his_etiketi.add_theme_color_override("font_color", Renkler.SOGUK_MAVI)


func _nokta_tiklandi(indeks: int) -> void:
	if _panel == null or not is_instance_valid(_panel):
		return
	var h: Heybe = _panel.get("heybe") as Heybe
	if h == null or h.astar_yoklandi:
		return
	if indeks == _hedef_indeks and h.yalan_var():
		_panel.set_meta(&"ustalikli_yoklama", true)
		_panel.call("_astar_yokla")
	else:
		_his_etiketi.text = "%s boş çıktı, diğer dikişlere bak." % DIKIS_ADLARI[indeks]
		if indeks < _dugmeler.size():
			_dugmeler[indeks].disabled = true


func _panel_degisti() -> void:
	if _panel == null or not is_instance_valid(_panel):
		return
	var h: Heybe = _panel.get("heybe") as Heybe
	if h != null and h.astar_yoklandi:
		visible = false
