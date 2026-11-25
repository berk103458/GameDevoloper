## CIL-13 Kamera ızgara/arazi sınırı, yakınlaşma limiti ve HareketAzalt odaklanma testi.
extends SceneTree

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("CIL-13 HATA: " + mesaj)


func _initialize() -> void:
	call_deferred("_calistir")


func _calistir() -> void:
	var HareketAzaltScript := preload("res://src/sistemler/hareket_azalt.gd")
	var kat := Katalog.new()
	kat.yukle()
	var otr := Oturum.new(kat, 1313)
	var sahne := KoyYonetimSahnesi.new()
	sahne.yonetim = otr.yonetim
	root.add_child(sahne)
	await process_frame

	var sinir := KameraSurukleme.uzaklik_sinirlari_al()
	_dogrula(sinir.x >= 10.0 and sinir.y <= 90.0 and sinir.x < sinir.y, "uzaklik sinirlari gecerli: %s" % sinir)

	sahne.yakinlas(500.0)
	_dogrula(sahne.uzaklik >= sinir.x - 0.001, "en yakin limit asilmamali: %.2f" % sahne.uzaklik)
	sahne.yakinlas(-500.0)
	_dogrula(sahne.uzaklik <= sinir.y + 0.001, "en uzak limit asilmamali: %.2f" % sahne.uzaklik)

	var alt := sahne.hucre_kosesi(Vector2i.ZERO)
	var ust := sahne.hucre_kosesi(otr.yonetim.a.izgara_boyut)
	var kirpilmis := KameraSurukleme.odak_sinirla(sahne, Vector3(999.0, -50.0, -999.0))
	_dogrula(kirpilmis.x <= ust.x + 0.01 and kirpilmis.x >= alt.x - 0.01, "x ızgara sınırına kırpılmalı: %s" % kirpilmis)
	_dogrula(kirpilmis.z <= ust.z + 0.01 and kirpilmis.z >= alt.z - 0.01, "z ızgara sınırına kırpılmalı: %s" % kirpilmis)
	_dogrula(kirpilmis.y >= sahne.arazi.yukseklik_burada(kirpilmis.x, kirpilmis.z) - 0.001, "odak arazi altina inmemeli")

	var onceki_ha: bool = HareketAzaltScript.acik
	HareketAzaltScript.acik = true
	sahne.odaklan(Vector3(4.0, 0.0, -2.0), 0.5)
	_dogrula(sahne.hedef.distance_to(KameraSurukleme.odak_sinirla(sahne, Vector3(4.0, 0.0, -2.0))) < 0.01, "hareket_azalt acikken odaklan aninda gitmeli")

	var cam := Camera3D.new()
	root.add_child(cam)
	var gecis := KapiKameraGecisi.new()
	gecis.kamera = cam
	root.add_child(gecis)
	gecis.kaydir(0.78)
	_dogrula(is_equal_approx(cam.h_offset, 0.78), "KapiKameraGecisi hareket_azalt=true ile aninda h_offset vermeli")

	HareketAzaltScript.acik = onceki_ha
	gecis.free()
	cam.free()
	sahne.free()
	print("CIL-13 KAMERA SINIR & HAREKET AZALT: GEÇTİ" if _hata == 0 else "CIL-13 KAMERA SINIR: KALDI (%d hata)" % _hata)
	quit(0 if _hata == 0 else 1)
