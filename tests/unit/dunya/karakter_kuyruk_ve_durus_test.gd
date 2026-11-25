extends Node

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("KUYRUK_DURUS HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 9123)

	# 1) 6 kişilik kuyrukta ardışık klon olmama ve model önbellek tutarlılığı
	var gelenler: Array[Gelen] = []
	var adlar: Array[String] = []
	var onceki := ""
	for i in 6:
		var g := Gelen.new()
		g.id = StringName("test_yolcu_%d" % i)
		g.adli = false
		g.ad_anahtari = "Yolcu %d" % i
		g.sinif = &"ciftci"
		g.portre = "farmer_01"
		var m := KarakterGorunumCesitliligi.kapi_modeli(g, onceki, i)
		_dogrula(m != onceki, "Ardisik klon model cikti (%d): %s" % [i, m])
		_dogrula(KarakterGorunumCesitliligi.kapi_modeli(g, "baska", 99) == m, "Onbellekli model degisti: %s" % m)
		onceki = m
		gelenler.append(g)
		adlar.append(m)

	# 2) KapiSahnesi anti-popping ve kuyruk görünürlük testi
	var ks := KapiSahnesi.new()
	ks.gunduz = true
	add_child(ks)
	await get_tree().process_frame
	ks.kuyruk_doldur(adlar)
	await get_tree().process_frame
	for k in ks._kuyruktakiler:
		_dogrula(k.mevcut_gorunurluk() >= 0.99, "Kuyruk figuru gorunmez basladi")
		var zemin_y := ks.ayak_zemini_yuksekligi(k.position)
		_dogrula(k.position.y >= zemin_y - 0.15, "Figur zemin altina batti: %.2f < %.2f" % [k.position.y, zemin_y])

	# gorunurluk_gecis sıfırdan bire sorunsuz geçiş
	var test_f := ks._kuyruktakiler[0]
	test_f.gorunurluk(0.0)
	await test_f.gorunurluk_gecis(1.0, 0.08)
	_dogrula(test_f.mevcut_gorunurluk() >= 0.98, "gorunurluk_gecis hedefe ulasmadi: %.2f" % test_f.mevcut_gorunurluk())

	ks.queue_free()
	await get_tree().process_frame
	print("KARAKTER_KUYRUK_DURUS_TEST: GECTI" if _hata == 0 else "KARAKTER_KUYRUK_DURUS_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
