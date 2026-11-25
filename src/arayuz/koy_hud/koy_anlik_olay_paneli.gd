## Başlık 2: Köy ekranında 3B konuma bağlı anlık uyarı balonu (!) ve hızlı müdahale kartı.
class_name KoyAnlikOlayPaneli
extends Control

const AD := "KoyAnlikOlayPaneli"

var _ekran: Control
var _bekleme_sayaci: float = 0.0
var _aktif_olay: Dictionary = {}
var _kalan_sure: float = 0.0
var _hedef_3b: Vector3 = Vector3.ZERO
var _balon: Button
var _mini_dugme: Button
var _istek_dugme: Button
var _karar_kutu: PanelContainer
var _sonuc_etiket: Label
var _sonuc_sure: float = 0.0
var _nabiz_tween: Tween = null


static func kur(ekran: Control) -> KoyAnlikOlayPaneli:
	if ekran == null:
		return null
	var mevcut := ekran.get_node_or_null(AD) as KoyAnlikOlayPaneli
	if mevcut != null and is_instance_valid(mevcut):
		return mevcut
	var p := KoyAnlikOlayPaneli.new()
	p.name = AD
	p._ekran = ekran
	ekran.add_child(p)
	return p


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 42

	_balon = Button.new()
	_balon.name = "AnlikOlayBalonu"
	_balon.visible = false
	_balon.custom_minimum_size = Vector2(240, 44)
	_balon.focus_mode = Control.FOCUS_ALL
	_balon.add_theme_font_size_override("font_size", maxi(16, Tema.KUCUK_PX - 2))
	_balon.pressed.connect(_balona_tiklandi)
	add_child(_balon)

	_mini_dugme = Button.new()
	_mini_dugme.name = "IlkGunlerMiniDugme"
	_mini_dugme.visible = false
	_mini_dugme.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_mini_dugme.position = Vector2(-260, 178)
	_mini_dugme.custom_minimum_size = Vector2(236, 42)
	_mini_dugme.focus_mode = Control.FOCUS_ALL
	_mini_dugme.add_theme_font_size_override("font_size", maxi(15, Tema.KUCUK_PX - 3))
	_mini_dugme.pressed.connect(_mini_gorev_baslat)
	add_child(_mini_dugme)

	_istek_dugme = Button.new()
	_istek_dugme.name = "KoyluSozuDugme"
	_istek_dugme.visible = false
	_istek_dugme.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_istek_dugme.position = Vector2(-260, 228)
	_istek_dugme.custom_minimum_size = Vector2(236, 40)
	_istek_dugme.focus_mode = Control.FOCUS_ALL
	_istek_dugme.add_theme_font_size_override("font_size", maxi(15, Tema.KUCUK_PX - 3))
	_istek_dugme.pressed.connect(_koylu_istek_ac)
	add_child(_istek_dugme)

	_sonuc_etiket = Label.new()
	_sonuc_etiket.name = "AnlikOlaySonuc"
	_sonuc_etiket.visible = false
	_sonuc_etiket.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_sonuc_etiket.position = Vector2(-280, 178)
	_sonuc_etiket.custom_minimum_size = Vector2(560, 36)
	_sonuc_etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sonuc_etiket.add_theme_font_size_override("font_size", maxi(17, Tema.KUCUK_PX - 1))
	_sonuc_etiket.add_theme_color_override("font_color", MenuSatiri.ALTIN)
	add_child(_sonuc_etiket)


func _exit_tree() -> void:
	if _nabiz_tween != null and _nabiz_tween.is_valid():
		_nabiz_tween.kill()
	_nabiz_tween = null
	_karar_kapat()


func _process(delta: float) -> void:
	if _sonuc_sure > 0.0:
		_sonuc_sure -= delta
		if _sonuc_sure <= 0.0 and is_instance_valid(_sonuc_etiket):
			_sonuc_etiket.visible = false

	if _ekran == null or not is_instance_valid(_ekran):
		return
	var o: Oturum = _ekran.get("oturum") as Oturum
	if o == null or o.gun < 0 or o.gun > 2:
		_balonu_gizle()
		if is_instance_valid(_mini_dugme):
			_mini_dugme.visible = false
		if is_instance_valid(_istek_dugme):
			_istek_dugme.visible = false
		return

	_mini_dugme_guncelle(o)
	_istek_dugme_guncelle(o)

	if _ekran_mesgul_mu():
		return

	if _aktif_olay.is_empty():
		var aday := KoyAnlikOlaylari.siradaki_olay(o)
		if aday.is_empty():
			return
		_bekleme_sayaci += delta
		var hedef_gecikme := float(aday.get("gecikme_sn", 6.5))
		if _bekleme_sayaci >= hedef_gecikme:
			_olay_baslat(aday)
		return

	if _karar_kutu != null and is_instance_valid(_karar_kutu):
		return

	_kalan_sure -= delta
	if _kalan_sure <= 0.0:
		var oid := String(_aktif_olay.get("id", ""))
		KoyAnlikOlaylari.zaman_asimi_uygula(o, oid)
		_olay_temizle()
		if _ekran.has_method("_yenile"):
			_ekran.call("_yenile")
		return

	_balon.text = "! %s (%d sn)" % [String(_aktif_olay.get("baslik", "Olay")), ceili(_kalan_sure)]
	_balon_konumla()


func _ekran_mesgul_mu() -> bool:
	if int(_ekran.get("_son_hiz")) == 0:
		return true
	if _ekran.get("_ust_kart") != null:
		return true
	if _ekran.get("mini_oyun") != null:
		return true
	if not String(_ekran.get("kip")).is_empty():
		return true
	return false


func _olay_baslat(olay: Dictionary) -> void:
	_aktif_olay = olay
	_kalan_sure = float(olay.get("sure_sn", 28.0))
	_bekleme_sayaci = 0.0
	_hedef_3b = _hedef_konumu(String(olay.get("konum_tipi", "meydan")))
	_balon.visible = true
	_balon.text = "! %s (%d sn)" % [String(olay.get("baslik", "Olay")), ceili(_kalan_sure)]
	_balon_konumla()
	var ses_adi := String(olay.get("ses", "sfx_olay"))
	if has_node("/root/Ses"):
		get_node("/root/Ses").call("cal", StringName(ses_adi), -6.0)
	if _nabiz_tween != null and _nabiz_tween.is_valid():
		_nabiz_tween.kill()
	_nabiz_tween = create_tween().set_loops(4)
	_nabiz_tween.tween_property(_balon, "modulate", Color(1.0, 0.9, 0.65, 1.0), 0.35)
	_nabiz_tween.tween_property(_balon, "modulate", Color.WHITE, 0.35)


func _hedef_konumu(tip: String) -> Vector3:
	var sahne := _ekran.get("sahne3b") as KoyYonetimSahnesi
	if sahne == null or sahne.yonetim == null:
		return Vector3.ZERO
	match tip:
		"ocak":
			return AtesBasiRutini.konum(sahne)
		"kuyu":
			return SulamaRutini.kuyu_konumu(sahne)
		"tas_yatagi":
			if sahne.yonetim.tas_yatagi != null:
				return sahne.alan_merkezi(sahne.yonetim.tas_yatagi.hucre, Vector2i.ONE)
		"kapi":
			var kp := sahne.kapi_noktasi()
			return Vector3(kp.x, 0.0, kp.y)
	var m := sahne.yonetim.a.meydan
	return sahne.alan_merkezi(m.position, m.size)


func _balon_konumla() -> void:
	var sahne := _ekran.get("sahne3b") as KoyYonetimSahnesi
	var ekran_p := Vector2(size.x * 0.5 - 120.0, 210.0)
	if sahne != null and sahne.kamera != null and not sahne.kamera.is_position_behind(_hedef_3b):
		var izd := sahne.kamera.unproject_position(_hedef_3b + Vector3(0.0, 2.2, 0.0))
		ekran_p = izd - _balon.size * 0.5
	ekran_p.x = clampf(ekran_p.x, 200.0, maxf(210.0, size.x - 460.0))
	ekran_p.y = clampf(ekran_p.y, 175.0, maxf(185.0, size.y - 340.0))
	_balon.position = ekran_p


func _balona_tiklandi() -> void:
	if _aktif_olay.is_empty():
		return
	var sahne := _ekran.get("sahne3b") as KoyYonetimSahnesi
	if sahne != null:
		sahne.odaklan(_hedef_3b, 0.35)
	_karar_ac()


func _karar_ac() -> void:
	_karar_kapat()
	var o: Oturum = _ekran.get("oturum") as Oturum
	if o == null:
		return
	_karar_kutu = PanelContainer.new()
	_karar_kutu.name = "AnlikOlayKarti"
	_karar_kutu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_karar_kutu.custom_minimum_size = Vector2(540, 0)
	add_child(_karar_kutu)

	var kenar := MarginContainer.new()
	for ken in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		kenar.add_theme_constant_override(ken, 20)
	_karar_kutu.add_child(kenar)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	kenar.add_child(v)

	var baslik := Label.new()
	baslik.text = String(_aktif_olay.get("baslik", "Köy Olayı"))
	baslik.add_theme_font_size_override("font_size", Tema.BASLIK_PX)
	baslik.add_theme_color_override("font_color", MenuSatiri.ALTIN)
	v.add_child(baslik)

	var acik := Label.new()
	acik.text = String(_aktif_olay.get("aciklama", ""))
	acik.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	acik.add_theme_font_size_override("font_size", Tema.KUCUK_PX)
	v.add_child(acik)

	var secenekler: Array = _aktif_olay.get("secenekler", [])
	for i in range(secenekler.size()):
		var sec: Dictionary = secenekler[i]
		var b := Button.new()
		b.text = "— " + String(sec.get("etiket", ""))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = not KoyAnlikOlaylari.secenek_uygun_mu(o, sec)
		b.add_theme_font_size_override("font_size", Tema.KUCUK_PX)
		b.pressed.connect(_secenek_secildi.bind(i))
		v.add_child(b)

	var kapat := Button.new()
	kapat.text = "Sonra bak"
	kapat.add_theme_font_size_override("font_size", maxi(15, Tema.KUCUK_PX - 3))
	kapat.pressed.connect(_karar_kapat)
	v.add_child(kapat)


func _secenek_secildi(idx: int) -> void:
	var o: Oturum = _ekran.get("oturum") as Oturum
	var oid := String(_aktif_olay.get("id", ""))
	var res := KoyAnlikOlaylari.uygula(o, oid, idx)
	if not bool(res.get("olur", false)):
		return
	if has_node("/root/Ses"):
		get_node("/root/Ses").call("cal", &"sfx_onay", -4.0)
	_sonuc_goster(String(res.get("sonuc_metni", "")))
	_karar_kapat()
	_olay_temizle()
	if _ekran.has_method("_yenile"):
		_ekran.call("_yenile")


func _sonuc_goster(metin: String) -> void:
	if metin.is_empty() or not is_instance_valid(_sonuc_etiket):
		return
	_sonuc_etiket.text = metin
	_sonuc_etiket.visible = true
	_sonuc_sure = 4.5


func _karar_kapat() -> void:
	if _karar_kutu != null and is_instance_valid(_karar_kutu):
		_karar_kutu.queue_free()
	_karar_kutu = null


func _olay_temizle() -> void:
	_aktif_olay = {}
	_kalan_sure = 0.0
	_balonu_gizle()


func _balonu_gizle() -> void:
	if is_instance_valid(_balon):
		_balon.visible = false


func _mini_dugme_guncelle(o: Oturum) -> void:
	if not is_instance_valid(_mini_dugme):
		return
	var gorev := IlkGunlerMiniGorevleri.gunluk_gorev(o)
	var goster := (not gorev.is_empty()) and (not _ekran_mesgul_mu())
	_mini_dugme.visible = goster
	if goster:
		_mini_dugme.text = String(gorev.get("etiket", "Bizzat El At"))


func _mini_gorev_baslat() -> void:
	if _ekran == null or not is_instance_valid(_ekran) or _ekran_mesgul_mu():
		return
	var o: Oturum = _ekran.get("oturum") as Oturum
	var gorev := IlkGunlerMiniGorevleri.gunluk_gorev(o)
	if gorev.is_empty():
		return
	var ayarlar: Ayarlar = _ekran.get("ayarlar") as Ayarlar
	var mini := MiniOyun.olustur(StringName(gorev.get("tur", &"kazik")), ayarlar, o.ayarlar)
	if mini == null:
		return
	_ekran.set("mini_oyun", mini)
	_ekran.add_child(mini)
	var sonuc: Array = await mini.bitti
	if is_instance_valid(mini):
		mini.queue_free()
	if is_instance_valid(_ekran):
		_ekran.set("mini_oyun", null)
		var odul := IlkGunlerMiniGorevleri.odul_uygula(o, int(gorev.get("gun", 0)), int(sonuc[0]), int(sonuc[1]))
		_sonuc_goster(String(odul.get("sonuc_metni", "")))
		if _ekran.has_method("_yenile"):
			_ekran.call("_yenile")


func _istek_dugme_guncelle(o: Oturum) -> void:
	if not is_instance_valid(_istek_dugme):
		return
	var istek := IlkGunlerIstekZinciri.gunluk_istek(o)
	var goster := (not istek.is_empty()) and (not _ekran_mesgul_mu())
	_istek_dugme.visible = goster
	if goster:
		_istek_dugme.text = "💬 %s" % String(istek.get("koylu", "Köylü Sözü"))


func _koylu_istek_ac() -> void:
	if _ekran == null or not is_instance_valid(_ekran) or _ekran_mesgul_mu():
		return
	var o: Oturum = _ekran.get("oturum") as Oturum
	var istek := IlkGunlerIstekZinciri.gunluk_istek(o)
	if istek.is_empty():
		return
	_karar_kapat()
	_karar_kutu = PanelContainer.new()
	_karar_kutu.name = "KoyluIstekKarti"
	_karar_kutu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_karar_kutu.custom_minimum_size = Vector2(540, 0)
	add_child(_karar_kutu)
	var kenar := MarginContainer.new()
	for ken in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		kenar.add_theme_constant_override(ken, 20)
	_karar_kutu.add_child(kenar)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	kenar.add_child(v)
	var baslik := Label.new()
	baslik.text = String(istek.get("baslik", "Köylü Sözü"))
	baslik.add_theme_font_size_override("font_size", Tema.BASLIK_PX)
	baslik.add_theme_color_override("font_color", MenuSatiri.ALTIN)
	v.add_child(baslik)
	var metin := Label.new()
	metin.text = String(istek.get("metin", ""))
	metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	metin.add_theme_font_size_override("font_size", Tema.KUCUK_PX)
	v.add_child(metin)
	var secenekler: Array = istek.get("secenekler", [])
	for i in range(secenekler.size()):
		var b := Button.new()
		b.text = "— " + String((secenekler[i] as Dictionary).get("etiket", ""))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", Tema.KUCUK_PX)
		b.pressed.connect(func() -> void:
			var r := IlkGunlerIstekZinciri.istek_uygula(o, i)
			_karar_kapat()
			_sonuc_goster(String(r.get("sonuc_metni", "")))
			if _ekran.has_method("_yenile"):
				_ekran.call("_yenile")
		)
		v.add_child(b)
	var kapat := Button.new()
	kapat.text = "Sonra"
	kapat.pressed.connect(_karar_kapat)
	v.add_child(kapat)
