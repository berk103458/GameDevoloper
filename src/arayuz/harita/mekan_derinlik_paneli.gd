# res://src/arayuz/harita/mekan_derinlik_paneli.gd
# Kapı Muhafızı — Harita Sağ Kart Altı Yerel Şahsiyetler, Arma ve Çok Aşamalı Sınır Zincirleri
class_name MekanDerinlikPaneli
extends VBoxContainer

const DERINLIK := preload("res://src/sistemler/harita_mekan_derinligi.gd")
const SAVAS_EKRANI := preload("res://src/arayuz/savas/uc_savas_ekrani.gd")

var _oturum: Oturum
var _bolge_id := ""
var _arma: TextureRect
var _baslik: Label
var _kisiler: Label
var _zincir_bilgi: Label
var _eylem_kutusu: VBoxContainer
var _sonuc: Label


func _ready() -> void:
	name = "harita_mekan_derinlik_paneli"
	add_theme_constant_override("separation", 8)

	var ust := HBoxContainer.new()
	ust.add_theme_constant_override("separation", 10)
	add_child(ust)

	_arma = TextureRect.new()
	_arma.custom_minimum_size = Vector2(56, 56)
	_arma.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_arma.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_arma.visible = false
	ust.add_child(_arma)

	_baslik = Label.new()
	_baslik.text = "Yerel Şahsiyetler & Sınır Eylemleri"
	_baslik.add_theme_font_size_override("font_size", 22)
	ust.add_child(_baslik)

	_kisiler = Label.new()
	_kisiler.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_kisiler)

	_zincir_bilgi = Label.new()
	_zincir_bilgi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_zincir_bilgi.add_theme_color_override("font_color", Color(0.878, 0.639, 0.329, 1.0))
	add_child(_zincir_bilgi)

	_eylem_kutusu = VBoxContainer.new()
	_eylem_kutusu.add_theme_constant_override("separation", 6)
	add_child(_eylem_kutusu)

	_sonuc = Label.new()
	_sonuc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_sonuc)


func guncelle(o: Oturum, bolge_id: String) -> void:
	_oturum = o
	_bolge_id = bolge_id
	for c in _eylem_kutusu.get_children():
		c.queue_free()
	_sonuc.text = ""
	_zincir_bilgi.text = ""

	if bolge_id.is_empty():
		visible = false
		return

	var derinlik: Dictionary = DERINLIK.bilgi(bolge_id)
	if derinlik.is_empty():
		visible = false
		return

	visible = true
	var arma_doku: Texture2D = DERINLIK.bolge_armasi(bolge_id)
	_arma.texture = arma_doku
	_arma.visible = arma_doku != null

	var kes := CevreHaritasi.kesfedildi_mi(o, bolge_id)
	if not kes:
		_kisiler.text = "Bölge henüz savaş sisi altında. Gözcü Kulesi ile keşfedildiğinde yerel şahsiyetler ve seferler açılır."
		return

	var satirlar: PackedStringArray = []
	for s in derinlik.get("sahsiyetler", []):
		if s is Dictionary:
			satirlar.append("• %s (%s): \"%s\"" % [String(s.get("ad", "")), String(s.get("unvan", "")), String(s.get("soz", ""))])
	_kisiler.text = "\n".join(satirlar)

	var zincir_dizi: Array = derinlik.get("zincir", [])
	if not zincir_dizi.is_empty():
		var asama: int = DERINLIK.zincir_asama(o, bolge_id)
		var adim: Dictionary = DERINLIK.zincir_adimi_bilgisi(o, bolge_id)
		if adim.is_empty():
			_zincir_bilgi.text = "Bölge Hikâyesi Tamamlandı (3/3)"
		else:
			_zincir_bilgi.text = "Aşama %d/3 — %s: %s" % [asama + 1, String(adim.get("baslik", "")), String(adim.get("metin", ""))]
			var z_btn := Button.new()
			z_btn.name = "btn_zincir_ilerlet"
			var zm := int(adim.get("maliyet_akce", 0))
			z_btn.text = "Bölge Seferi: %s (%d Akçe)" % [String(adim.get("baslik", "")), zm]
			z_btn.pressed.connect(_zincir_tiklandi)
			_eylem_kutusu.add_child(z_btn)

	for e in derinlik.get("eylemler", []):
		if not e is Dictionary:
			continue
		var eid := String(e.get("id", ""))
		var btn := Button.new()
		btn.name = "btn_mekan_" + eid
		var m_akce := int(e.get("maliyet_akce", 0))
		var m_erzak := int(e.get("maliyet_erzak", 0))
		var bedel := ""
		if m_akce > 0:
			bedel += "%d Akçe" % m_akce
		if m_erzak > 0:
			bedel += (", " if not bedel.is_empty() else "") + "%d Erzak" % m_erzak
		var yapildi: bool = DERINLIK.eylem_yapildi_mi(o, bolge_id, eid)
		btn.text = "%s (%s)%s" % [String(e.get("ad", eid)), bedel if not bedel.is_empty() else "Ücretsiz", " [Gönderildi]" if yapildi else ""]
		btn.disabled = yapildi
		btn.pressed.connect(_eylem_tiklandi.bind(eid))
		_eylem_kutusu.add_child(btn)


func _eylem_tiklandi(eid: String) -> void:
	if _oturum == null or _bolge_id.is_empty():
		return
	var r: Dictionary = DERINLIK.eylem_uygula(_oturum, _bolge_id, eid)
	if bool(r.get("olur", false)):
		var rapor := String(r.get("rapor", ""))
		guncelle(_oturum, _bolge_id)
		_sonuc.text = rapor
	else:
		_sonuc.text = "Uygulanamadı: " + String(r.get("sebep", ""))


func _zincir_tiklandi() -> void:
	if _oturum == null or _bolge_id.is_empty():
		return
	var r: Dictionary = DERINLIK.zincir_ilerlet(_oturum, _bolge_id)
	if not bool(r.get("olur", false)):
		_sonuc.text = "Sefer başlatılamadı: " + String(r.get("sebep", ""))
		return
	if bool(r.get("savas_gerekli", false)):
		var senaryo := String(r.get("savas_senaryo", "kervan_kurtarma_pususu"))
		var hedef_ebeveyn := get_tree().current_scene if get_tree() != null and get_tree().current_scene != null else self
		var ekran := SAVAS_EKRANI.ac(hedef_ebeveyn, senaryo, _oturum.gun + 1243)
		ekran.savas_bitti.connect(func(ozet: Dictionary) -> void:
			var s_res := DERINLIK.savas_sonucu_uygula(_oturum, senaryo, ozet, _bolge_id)
			ekran.queue_free()
			guncelle(_oturum, _bolge_id)
			_sonuc.text = String(s_res.get("rapor", ""))
		)
		return
	var rapor := String(r.get("rapor", ""))
	guncelle(_oturum, _bolge_id)
	_sonuc.text = rapor
