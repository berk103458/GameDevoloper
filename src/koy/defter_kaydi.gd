## Muhafız defterinin sonradan eklenen satırları. Oturum metasındadır; sayfa metnini Muharrir yazar.
class_name DefterKaydi
extends RefCounted


static func ekle(oturum: Oturum, kimlik: String, metin: String) -> void:
	if oturum == null or kimlik.strip_edges().is_empty() or metin.strip_edges().is_empty():
		return
	var defter: Dictionary = oturum.get_meta(&"defter_kaydi", {})
	var sayfa: Array = defter.get(kimlik, [])
	sayfa.append(metin)
	defter[kimlik] = sayfa
	oturum.set_meta(&"defter_kaydi", defter)


static func sayfa(oturum: Oturum, kimlik: String) -> PackedStringArray:
	var satirlar := PackedStringArray()
	if oturum == null:
		return satirlar
	var defter: Dictionary = oturum.get_meta(&"defter_kaydi", {})
	for satir in defter.get(kimlik, []):
		satirlar.append(String(satir))
	return satirlar


## Olayın koşulunda kişi kimliği varsa o sayfaya not düşer.
static func olaydan(oturum: Oturum, olay: OlayVerisi) -> void:
	if olay == null:
		return
	var kimlik := ""
	if olay.kosullar.has("karakter"):
		kimlik = String(olay.kosullar["karakter"])
	elif olay.kosullar.has("kimlik"):
		kimlik = String(olay.kosullar["kimlik"])
	if kimlik.is_empty():
		return
	ekle(oturum, kimlik, "Olay notu: %s" % String(olay.id))
