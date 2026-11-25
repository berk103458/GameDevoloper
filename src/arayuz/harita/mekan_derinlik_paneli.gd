# res://src/arayuz/harita/mekan_derinlik_paneli.gd
# Kapı Muhafızı — Harita Sağ Kart Altı Yerel Şahsiyetler ve Etkileşimli Eylem Paneli
class_name MekanDerinlikPaneli
extends VBoxContainer

var _oturum: Oturum
var _bolge_id := ""
var _baslik: Label
var _kisiler: Label
var _eylem_kutusu: VBoxContainer
var _sonuc: Label


func _ready() -> void:
	name = "harita_mekan_derinlik_paneli"
	add_theme_constant_override("separation", 8)

	_baslik = Label.new()
	_baslik.text = "Yerel Şahsiyetler & Sınır Eylemleri"
	_baslik.add_theme_font_size_override("font_size", 22)
	add_child(_baslik)

	_kisiler = Label.new()
	_kisiler.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_kisiler)

	_eylem_kutusu = VBoxContainer.new()
	_eylem_kutusu.add_theme_constant_override("separation", 6)
	add_child(_eylem_kutusu)

	_sonuc = Label.new()
	_sonuc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_sonuc)


const DERINLIK := preload("res://src/sistemler/harita_mekan_derinligi.gd")

func guncelle(o: Oturum, bolge_id: String) -> void:
	_oturum = o
	_bolge_id = bolge_id
	for c in _eylem_kutusu.get_children():
		c.queue_free()
	_sonuc.text = ""

	if bolge_id.is_empty():
		visible = false
		return

	var derinlik: Dictionary = DERINLIK.bilgi(bolge_id)
	if derinlik.is_empty():
		visible = false
		return

	visible = true
	var kes := CevreHaritasi.kesfedildi_mi(o, bolge_id)
	if not kes:
		_kisiler.text = "Bölge henüz savaş sisi altında. Gözcü Kulesi ile keşfedildiğinde yerel şahsiyetler ve seferler açılır."
		return

	var satirlar: PackedStringArray = []
	for s in derinlik.get("sahsiyetler", []):
		if s is Dictionary:
			satirlar.append("• %s (%s): \"%s\"" % [String(s.get("ad", "")), String(s.get("unvan", "")), String(s.get("soz", ""))])
	_kisiler.text = "\n".join(satirlar)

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
		_sonuc.text = String(r.get("rapor", ""))
		guncelle(_oturum, _bolge_id)
		_sonuc.text = String(r.get("rapor", ""))
	else:
		_sonuc.text = "Uygulanamadı: " + String(r.get("sebep", ""))
