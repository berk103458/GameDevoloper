## CIL-12 Yapıların yola yönelimi, gece sıcak kandil/meşale ışıkları ve mevsimsel tonemap/sis testi.
extends SceneTree

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("CIL-12 HATA: " + mesaj)


func _initialize() -> void:
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var otr := Oturum.new(kat, 1212)
	var sahne := KoyYonetimSahnesi.new()
	sahne.yonetim = otr.yonetim
	root.add_child(sahne)
	await process_frame

	# Yol güneyde olduğunda demirhane (b.yon == 0) +Z (gorsel_yon == 0); doğuda yol olunca +X (gorsel_yon == 1).
	var b_guney := KoyBinasi.new()
	b_guney.id = 9001
	b_guney.tur = "demirhane"
	b_guney.hucre = Vector2i(2, 2)
	b_guney.yon = 0
	b_guney.insa_kalan = 0
	var b_dogu := KoyBinasi.new()
	b_dogu.id = 9002
	b_dogu.tur = "ev"
	b_dogu.hucre = Vector2i(14, 10)
	b_dogu.yon = 0
	b_dogu.insa_kalan = 0
	var b_elle := KoyBinasi.new()
	b_elle.id = 9003
	b_elle.tur = "kulube"
	b_elle.hucre = Vector2i(18, 10)
	b_elle.yon = 3
	b_elle.insa_kalan = 0

	otr.yonetim.izgara.yollar[Vector2i(3, 6)] = true
	otr.yonetim.izgara.yollar[Vector2i(17, 11)] = true
	otr.yonetim.binalar.append_array([b_guney, b_dogu, b_elle])
	sahne.yenile()
	await process_frame

	var n_guney: Node3D = null
	var n_dogu: Node3D = null
	var n_elle: Node3D = null
	for ch in sahne._yapilar.get_children():
		var bid := int(ch.get_meta("bina_id", -1))
		if bid == 9001:
			n_guney = ch as Node3D
		elif bid == 9002:
			n_dogu = ch as Node3D
		elif bid == 9003:
			n_elle = ch as Node3D

	_dogrula(n_guney != null and int(n_guney.get_meta("gorsel_yon", -1)) == 0, "guney yolu yon=0 olmali")
	_dogrula(n_dogu != null and int(n_dogu.get_meta("gorsel_yon", -1)) == 1, "dogu yolu yon=1 olmali, bulundu=%s" % [n_dogu.get_meta("gorsel_yon", -1) if n_dogu else -1])
	_dogrula(n_elle != null and int(n_elle.get_meta("gorsel_yon", -1)) == 3, "elle b.yon=3 korunmali")
	_dogrula(b_dogu.yon == 0, "kayitli b.yon verisi bozulmamali")

	# Gece ışıkları gündüz kapalı, akşam/gece #FF9A40 ile açık olmalı.
	sahne.faz(&"gunduz", 0.0)
	await process_frame
	var isiklar: Array[OmniLight3D] = []
	for ch in sahne._yapilar.find_children("*", "OmniLight3D", true, false):
		var l := ch as OmniLight3D
		if l != null and l.has_meta(&"gece_isigi"):
			isiklar.append(l)
			_dogrula(not l.visible and is_zero_approx(l.light_energy), "gunduz gece_isigi kapali olmali")
	_dogrula(isiklar.size() >= 3, "en az 3 gece_isigi bulunmali: %d" % isiklar.size())

	sahne.faz(&"gece", 0.0)
	await process_frame
	for l in isiklar:
		_dogrula(l.visible and l.light_energy > 1.0, "gece gece_isigi acik olmali")
		_dogrula(l.light_color.is_equal_approx(Color("#FF9A40")), "gece_isigi sicak #FF9A40 olmali")

	_dogrula(sahne.atmosfer.cevre.tonemap_mode == Environment.TONE_MAPPER_AGX, "AGX tonemap aktif olmali")
	sahne.free()
	print("CIL-12 YÖN & IŞIK (%d kandil): GEÇTİ" % isiklar.size() if _hata == 0 else "CIL-12 YÖN & IŞIK: KALDI (%d hata)" % _hata)
	quit(0 if _hata == 0 else 1)
