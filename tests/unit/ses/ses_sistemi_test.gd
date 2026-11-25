extends Node

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("SES_TEST HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var sy := SesYoneticisi.new()
	sy.name = "SesYoneticisi"
	get_tree().root.add_child(sy)
	await get_tree().process_frame

	for bus_ad in ["Master", "Muzik", "SFX_Kapi_Yakin", "Ortam_Koy_Uzak", "Vokal_Komut"]:
		_dogrula(AudioServer.get_bus_index(bus_ad) >= 0, "Audio Bus eksik: " + bus_ad)

	var uzak_idx := AudioServer.get_bus_index("Ortam_Koy_Uzak")
	var lp_var := false
	for i in AudioServer.get_bus_effect_count(uzak_idx):
		var ef := AudioServer.get_bus_effect(uzak_idx, i)
		if ef is AudioEffectLowPassFilter and is_equal_approx((ef as AudioEffectLowPassFilter).cutoff_hz, 1800.0):
			lp_var = true
	_dogrula(lp_var, "Ortam_Koy_Uzak 1800 Hz LowPass bulunamadi")

	var fazlar: Array[String] = []
	sy.tansiyon_muzigi_degisti.connect(func(_e: String, y: String) -> void: fazlar.append(y))
	sy.tansiyon_ayarla(2)
	sy.tansiyon_ayarla(5)
	sy.tansiyon_ayarla(9)
	_dogrula("gergin" in fazlar and "panik" in fazlar, "Tansiyon 2->5->9 faz gecisleri eksik")

	sy.ducking_tetikle(0.12)
	await get_tree().process_frame
	_dogrula(sy._ducking_ofset_muzik_db <= -1.0, "Sidechain ducking muzik kismadi")

	var dsa := DiyalogSesAdaptoru.new()
	dsa.ses_yoneticisi_yolu = sy.get_path()
	add_child(dsa)
	await get_tree().process_frame

	var maske_olaylari: Array[String] = []
	dsa.maske_dustu_ses_degisti.connect(func(cid: String, _eski: String, yeni: String) -> void: maske_olaylari.append(cid + ":" + yeni))
	for cid in ["CHR_004", "CHR_005", "CHR_006"]:
		dsa.yeni_yolcu_baslat(cid, "esnaf", 2)
		dsa.sorgu_butonu_tiklandi("Kimsin?", 7)
	_dogrula(maske_olaylari.size() == 3, "CHR_004/005/006 maske dususu tetiklenmedi: %d" % maske_olaylari.size())

	var es_modlari: Array[String] = []
	dsa.es_aksam_yorumu_basladi.connect(func(mod: String, _r: bool) -> void: es_modlari.append(mod))
	dsa.es_aksam_sohbeti_baslat(true, 0, false, false)
	dsa.es_aksam_sohbeti_baslat(false, 0, true, false)
	dsa.es_aksam_sohbeti_baslat(false, 2, false, false)
	dsa.es_aksam_sohbeti_baslat(false, 0, false, false)
	dsa.es_aksam_sohbeti_baslat(false, 0, false, true)
	_dogrula(es_modlari.size() == 5, "Es 5 aksam modu eksik")

	var eylemler: Array[String] = []
	dsa.muhafiz_eylem_sesi_calindi.connect(func(ek: String, _t: String) -> void: eylemler.append(ek))
	for eylem in ["selam", "ikram", "sorgu_1", "heybeden_soru", "susma_baskisi", "defter_yuzlesme", "yemin_ettir", "karar_komut", "kapi_kavgasi", "aksam_eve_giris"]:
		dsa.muhafiz_ozel_eylem_cal(eylem)
	_dogrula(eylemler.size() == 10, "Muhafiz 10 ozel eylem sesi eksik")

	var ksa := KoySesAlani.new()
	ksa.ses_yoneticisi_yolu = sy.get_path()
	add_child(ksa)
	await get_tree().process_frame
	ksa.kamera_irtifa_miksaji_uygula(12.0)
	ksa.kamera_irtifa_miksaji_uygula(60.0)
	_dogrula(ksa.has_method("_exit_tree"), "KoySesAlani temizlik eksik")

	ksa.queue_free()
	dsa.queue_free()
	sy.queue_free()
	await get_tree().process_frame
	print("SES_SISTEMI_TEST: GECTI" if _hata == 0 else "SES_SISTEMI_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
