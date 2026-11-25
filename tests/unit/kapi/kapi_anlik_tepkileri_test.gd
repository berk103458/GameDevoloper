## Başlık 3: Kapı anlık tepki şeridi (gün 0, 1, 2 tetikleri, heybe kilidi ve süre aşımı) testi.
extends Node

const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")

var _hata := 0


func _kontrol(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("KAPI_ANLIK_TEP_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(20.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 505)
	ACILIS.kur(o)

	var ke := KapiEkrani.new()
	ke.oturum = o
	ke.ayarlar = Ayarlar.new("user://unused_b3.cfg")
	add_child(ke)
	await get_tree().process_frame

	var kat_tepki := ke.get_node_or_null("KapiAnlikTepkileri") as KapiAnlikTepkileri
	_kontrol(kat_tepki != null, "KapiAnlikTepkileri bagli olmali")

	# Gün 0: ziyaret açılışı tepkisi
	var g0 := o._figur_sablon()
	ke._gelen = g0
	ke._sohbet_goster()
	kat_tepki.ziyaret_acildi(g0)
	var serit := ke.get_node_or_null("AnlikTepkiSeridi") as AnlikTepkiSeridi
	_kontrol(serit != null, "Gun 0 ziyaret acilisinda AnlikTepkiSeridi acilmali")
	if serit != null:
		serit._secim_yapildi(0)
	await get_tree().process_frame
	_kontrol(o.bayraklar.has(&"ilk3_ali_sicak_karsilama"), "Gun 0 secim 0 bayragi yazilmali")

	# Gün 1: ilk soru sonrası tepki ve tecrübe artışı
	o.gun = 1
	var g1 := o._figur_sablon()
	ke._gelen = g1
	ke._sohbet_goster()
	var tec_once := o.muhafiz_tecrubesi
	kat_tepki.soru_soruldu(g1, 1)
	serit = ke.get_node_or_null("AnlikTepkiSeridi") as AnlikTepkiSeridi
	_kontrol(serit != null, "Gun 1 soru sonrasi tepki acilmali")
	if serit != null:
		serit._secim_yapildi(0)
	await get_tree().process_frame
	_kontrol(o.bayraklar.has(&"ilk3_gun1_refleks_yakalandi"), "Gun 1 refleks bayragi yazilmali")
	_kontrol(o.muhafiz_tecrubesi == tec_once + 1, "Gun 1 refleks +1 tecrube vermeli")

	# Gün 2: gizli astarlı heybede şangırtı uyarısı ve süre aşımı güvenli kapanışı
	o.gun = 2
	var g2 := o._figur_sablon()
	g2.heybe = o.heybe_uret(g2.sinif)
	g2.heybe.ekle("akce", "akce", 1, 7, true)
	ke._gelen = g2
	ke._sohbet_goster()
	kat_tepki.ziyaret_acildi(g2)
	serit = ke.get_node_or_null("AnlikTepkiSeridi") as AnlikTepkiSeridi
	_kontrol(serit != null, "Gun 2 gizli astarli heybede tepki acilmali")
	if serit != null:
		serit._kalan_sn = 0.01
	await get_tree().process_frame
	await get_tree().process_frame
	_kontrol(ke.get_node_or_null("AnlikTepkiSeridi") == null, "Sure asiminda serit temizlenmeli")

	ke.queue_free()
	await get_tree().process_frame
	print("KAPI ANLIK TEPKILERI: %s" % ("GEÇTİ" if _hata == 0 else "KALDI (%d hata)" % _hata))
	get_tree().quit(0 if _hata == 0 else 1)
