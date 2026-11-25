## Başlık 1: İlk 3 gün sıfır boş kapı, gün 1 sıra olayı ve gün 2 gizli astar garantisi testi.
extends Node

const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")

var _hata := 0


func _kontrol(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("ILK_UC_GUN_AKISI HATA: " + mesaj)


func _ready() -> void:
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()

	# 1. 30 farklı tohumda ilk 3 gün (0, 1, 2) hiç boş gün olmamalı
	for tohum in range(101, 131):
		var o := Oturum.new(kat, tohum)
		ACILIS.kur(o)
		for gun_no in [0, 1, 2]:
			o.gun = gun_no
			_kontrol(not GelenAkisi.bos_gun_mu(o), "Gun %d bos gun olmamali (tohum=%d)" % [gun_no, tohum])

	# 2. Gün 1'de kuyruk >= 3 ve garantili sıra olayı, Gün 2'de kuyruk >= 3 ve gizli astarlı heybe
	var o2 := Oturum.new(kat, 2026)
	ACILIS.kur(o2)
	o2.gun = 1
	var k1 := o2.gece_kuyrugu()
	_kontrol(k1.size() >= 3, "Gun 1 kuyruk en az 3 olmali (bulunan=%d)" % k1.size())
	var sira := o2.sira_olayi_sec(2)
	_kontrol(sira != null, "Gun 1'de ilk sira olayi garantili gelmeli")
	_kontrol(o2.bayraklar.has(&"ilk3_gun1_sira_olayi_goruldu"), "Gun 1 sira olayi bayragi islenmeli")

	o2.gun = 2
	var k2 := o2.gece_kuyrugu()
	_kontrol(k2.size() >= 3, "Gun 2 kuyruk en az 3 olmali (bulunan=%d)" % k2.size())
	var gizli_bulundu := false
	for g in k2:
		if g.heybe != null and g.heybe.yalan_var():
			gizli_bulundu = true
			break
	_kontrol(gizli_bulundu, "Gun 2 kuyrugunda en az 1 gizli astarli heybe bulunmali")

	print("ILK UC GUN AKISI: %s" % ("GEÇTİ" if _hata == 0 else "KALDI (%d hata)" % _hata))
	get_tree().quit(0 if _hata == 0 else 1)
