## Başlık 4: Heybe dikiş/astar yoklama ve çelişki yüzleştirme rozeti testi.
extends Node

const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")

var _hata := 0


func _kontrol(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("DOKUNSAL_SORGU_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(20.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 606)
	ACILIS.kur(o)
	o.gun = 2

	var ke := KapiEkrani.new()
	ke.oturum = o
	ke.ayarlar = Ayarlar.new("user://unused_b4.cfg")
	add_child(ke)
	await get_tree().process_frame

	var g := o._figur_sablon()
	g.heybe = o.heybe_uret(g.sinif)
	g.heybe.ekle("akce", "akce", 1, 9, true)
	g.heybe.soruldu = true
	ke._gelen = g
	ke._sorulan = [0]

	# HeybeAstarYoklama testi
	var hp := HeybePaneli.new()
	hp.heybe = g.heybe
	hp.ayarlar = ke.ayarlar
	hp.set_meta(&"tikirti_ipucu", true)
	add_child(hp)
	await get_tree().process_frame
	while hp._mesgul:
		await get_tree().process_frame

	var yoklama := hp.get_node_or_null("HeybeAstarYoklama") as HeybeAstarYoklama
	_kontrol(yoklama != null, "HeybeAstarYoklama bagli olmali")
	if yoklama != null:
		_kontrol(yoklama._hedef_indeks >= 0, "Gizli esyada hedef dikis indeksi secilmeli")
		yoklama._nokta_tiklandi(yoklama._hedef_indeks)
	await get_tree().process_frame
	while hp._mesgul:
		await get_tree().process_frame
	_kontrol(g.heybe.yakalandi(), "Hedef dikise basinca astar yoklanip yalan yakalanmali")
	_kontrol(hp.get_meta(&"ustalikli_yoklama", false), "Ustalikli yoklama meta isareti yazilmali")
	hp.queue_free()
	await get_tree().process_frame

	# Çelişki yüzleştirme rozeti testi
	_kontrol(CeliskiYuzlestirmeRozeti.celiski_var_mi(o, g, [0]), "Astar yakalaninca celiski_var_mi true olmali")
	ke._sohbet_goster()
	var dugme := ke._eylemler.get_node_or_null("CeliskiYuzlestir") as Button
	_kontrol(dugme != null, "Sohbette CeliskiYuzlestir dugmesi gorunmeli")
	var tec_once := o.muhafiz_tecrubesi
	if dugme != null:
		dugme.pressed.emit()
	_kontrol(o.bayraklar.has(&"ilk3_celiski_yuzlestirildi"), "Celiski yuzlestirme bayragi yazilmali")
	_kontrol(o.muhafiz_tecrubesi == tec_once + 1, "Celiski yuzlestirme +1 tecrube vermeli")

	ke.queue_free()
	await get_tree().process_frame
	print("DOKUNSAL SORGU: %s" % ("GEÇTİ" if _hata == 0 else "KALDI (%d hata)" % _hata))
	get_tree().quit(0 if _hata == 0 else 1)
