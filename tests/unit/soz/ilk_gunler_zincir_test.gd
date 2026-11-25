## Başlık 6: Köylü mikro-istekleri ve Eş akşam sohbeti eylem yankısı testi.
extends Node

const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")

var _hata := 0


func _kontrol(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("ILK_GUNLER_ZINCIR_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(20.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()

	# 1. Kabul kararı sonrası Gün 1 isteği "gun_1_kabul" olmalı
	var o1 := Oturum.new(kat, 801)
	ACILIS.kur(o1)
	o1.bayraklar[&"acl04_aile_karari"] = "kabul"
	o1.gun = 1
	var istek_k := IlkGunlerIstekZinciri.gunluk_istek(o1)
	_kontrol(String(istek_k.get("id", "")) == "gun_1_kabul", "Kabul sonrasi Gun 1 istegi gun_1_kabul olmali")
	var r1 := IlkGunlerIstekZinciri.istek_uygula(o1, 0)
	_kontrol(bool(r1.get("olur", false)), "Gun 1 istegi uygulanmali")
	_kontrol(IlkGunlerIstekZinciri.gunluk_istek(o1).is_empty(), "Cozulen istek ayni gun tekrar gelmemeli")

	# 2. Ret kararı sonrası Gün 1 isteği "gun_1_ret" olmalı
	var o2 := Oturum.new(kat, 802)
	ACILIS.kur(o2)
	o2.bayraklar[&"acl04_aile_karari"] = "ret"
	o2.gun = 1
	var istek_r := IlkGunlerIstekZinciri.gunluk_istek(o2)
	_kontrol(String(istek_r.get("id", "")) == "gun_1_ret", "Ret sonrasi Gun 1 istegi gun_1_ret olmali")

	# 3. Eş akşam sohbetinde eylem yankısı
	o1.gun = 2
	o1.bayraklar[&"ilk3_celiski_yuzlestirildi"] = true
	var sohbet := o1.aksam_sohbeti_hazirla({"otomatik_hikaye": true})
	_kontrol(not sohbet.is_empty(), "Gun 2 aksam sohbeti acilmali")
	var replikler: Array = sohbet.get("es_replikleri", [])
	var yanki_var := false
	for sat in replikler:
		if String(sat).contains("yalancının yüzüne"):
			yanki_var = true
			break
	_kontrol(yanki_var, "Aksam sohbetinde celiski yuzlestirme yankisi yer almali")

	print("ILK GUNLER ZINCIR: %s" % ("GEÇTİ" if _hata == 0 else "KALDI (%d hata)" % _hata))
	get_tree().quit(0 if _hata == 0 else 1)
