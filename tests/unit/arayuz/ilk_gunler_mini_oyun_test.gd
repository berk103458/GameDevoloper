## Başlık 5: KazikCakmaOyunu ve ilk 3 gün mini görev ödülleri testi.
extends Node

const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")

var _hata := 0
var _bitti_geldi := false
var _gelen_puan := -1
var _gelen_azami := -1


func _kontrol(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("ILK_GUNLER_MINI_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(20.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 707)
	ACILIS.kur(o)
	var ayarlar := Ayarlar.new("user://unused_b5.cfg")

	var mini := MiniOyun.olustur(&"kazik", ayarlar, o.ayarlar)
	_kontrol(mini != null, "MiniOyun.olustur(&'kazik') null donmemeli")
	if mini != null:
		mini.bitti.connect(func(p: int, a: int) -> void:
			_bitti_geldi = true
			_gelen_puan = p
			_gelen_azami = a
		)
		add_child(mini)
		await get_tree().process_frame
		for _i in range(4):
			mini.bas()
		await get_tree().create_timer(1.5).timeout
		_kontrol(_bitti_geldi, "KazikCakmaOyunu 4 vurus sonrasi bitti sinyali yaymali")
		_kontrol(_gelen_azami == 4 and _gelen_puan >= 0, "KazikCakmaOyunu azami 4 olmali")
		mini.queue_free()
		await get_tree().process_frame

	# Ödül uygulaması
	var odun_once := o.yonetim.kaynaklar.miktar("odun")
	var r0 := IlkGunlerMiniGorevleri.odul_uygula(o, 0, 4, 4)
	_kontrol(bool(r0.get("olur", false)), "Gun 0 odul_uygula basarili olmali")
	_kontrol(o.yonetim.kaynaklar.miktar("odun") == odun_once + 2, "Kusursuz kazikta +2 odun verilmeli")
	_kontrol(IlkGunlerMiniGorevleri.gunluk_gorev(o).is_empty(), "Yapilan gorev ayni gun tekrar acilmamali")

	o.gun = 1
	var gida_once := o.yonetim.kaynaklar.miktar("gida")
	IlkGunlerMiniGorevleri.odul_uygula(o, 1, 3, 4)
	_kontrol(o.yonetim.kaynaklar.miktar("gida") > gida_once, "Gun 1 harman +gida vermeli")

	o.gun = 2
	var tec_once := o.muhafiz_tecrubesi
	IlkGunlerMiniGorevleri.odul_uygula(o, 2, 2, 4)
	_kontrol(o.muhafiz_tecrubesi == tec_once + 1, "Gun 2 okculuk +1 tecrube vermeli")

	print("ILK GUNLER MINI OYUN: %s" % ("GEÇTİ" if _hata == 0 else "KALDI (%d hata)" % _hata))
	get_tree().quit(0 if _hata == 0 else 1)
