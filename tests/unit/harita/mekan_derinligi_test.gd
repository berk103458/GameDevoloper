extends Node

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("MEKAN_DERINLIK_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 7711)
	o.akce = 40

	# 1) 14 bölge haritada mevcut olmalı
	var bolgeler := CevreHaritasi.bolgeler()
	_dogrula(bolgeler.size() == 14, "Toplam bolge 14 olmali (bulunan=%d)" % bolgeler.size())
	for yeni_id in ["kervansaray", "dergah", "tuzla", "gecit", "kizil_vadi"]:
		var kayit := CevreHaritasi.kayit(yeni_id)
		_dogrula(not kayit.is_empty(), "Bolge eksik: " + yeni_id)
		var derin := HaritaMekanDerinligi.bilgi(yeni_id)
		_dogrula((derin.get("sahsiyetler", []) as Array).size() >= 2, "2 sahsiyet eksik: " + yeni_id)

	# 2) Etkileşimli eylem + ertesi gün kapı elçisi yansıması
	var r := HaritaMekanDerinligi.eylem_uygula(o, "kervansaray", "kervansaray_ticaret")
	_dogrula(bool(r.get("olur", false)), "Kervansaray ticaret eylemi calismali")
	_dogrula(o.akce == 30, "Akce dusmeli (beklenen 30, bulunan %d)" % o.akce)
	var kuyruk: Array[Gelen] = []
	HaritaMekanDerinligi.bekleyen_elcileri_ekle(o, kuyruk)
	_dogrula(kuyruk.size() == 1 and String(kuyruk[0].id) == "harita_kervan_sungur", "Kervanci Sungur kapi kuyruguna eklenmedi")

	print("MEKAN_DERINLIGI_TEST: GECTI" if _hata == 0 else "MEKAN_DERINLIGI_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
