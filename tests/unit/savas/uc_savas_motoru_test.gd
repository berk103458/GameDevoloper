extends Node

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("UC_SAVAS_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var m := UcSavasMotoru.yeni("gece_harami_baskini", 1243)
	_dogrula(m.birimler.size() == 6 and m.birimler.size() <= UcSavasMotoru.AZAMI_BIRIM, "Birim sayisi hatali")
	_dogrula(not m.niyetler.is_empty(), "Into the Breach tarzı dusman niyetleri bos")

	# 2 eylem kuralı (K2): Muhafız hareket + meşale atışı
	var muhafiz := m.birimler[0]
	var yuru_r := m.yuru(int(muhafiz["id"]), 4, 3)
	_dogrula(bool(yuru_r.get("olur", false)) and int(muhafiz["eylem"]) == 1, "Muhafiz 1. eylem dusmeli")
	var mesale_r := m.mesale_at(int(muhafiz["id"]), 7, 3)
	_dogrula(bool(mesale_r.get("olur", false)) and int(muhafiz["eylem"]) == 0, "Muhafiz 2. eylem dusmeli")

	# K4: Muhafız HP=0 olunca mağlubiyet, ama Muhafız ölmez (agir_yara)
	var m2 := UcSavasMotoru.yeni("kapi_duellosu", 99)
	var m2_muhafiz := m2.birimler[0]
	m2_muhafiz["can"] = 1
	var dusman := m2.birimler[1]
	dusman["x"] = 2
	dusman["y"] = 2
	m2.turu_bitir()
	# Eğer ıskaladıysa doğrudan Muhafız düşüşünü simüle et
	if not m2.bitti:
		m2_muhafiz["can"] = 0
		m2_muhafiz["dustu"] = true
		m2._bitis_denetle()
	_dogrula(m2.bitti and m2.sonuc == "maglubiyet", "K4: Muhafiz dusunce maglubiyet olmali")
	_dogrula(m2.yara_sonuclari.size() == 1 and String(m2.yara_sonuclari[0]["durum"]) == "agir_yara", "K4: Muhafiz olmez, agir_yara alir")

	print("UC_SAVAS_MOTORU_TEST: GECTI" if _hata == 0 else "UC_SAVAS_MOTORU_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
