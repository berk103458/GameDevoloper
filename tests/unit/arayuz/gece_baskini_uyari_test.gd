extends Node

const SERIT := preload("res://src/arayuz/koy_hud/gece_baskini_uyari_seridi.gd")
const HARITA_DERIN := preload("res://src/sistemler/harita_mekan_derinligi.gd")

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("GECE_BASKIN_UYARI_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(15.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 1212)
	preload("res://src/sistemler/acilis_senaryosu.gd").kur(o)

	var ctrl := Control.new()
	ctrl.size = Vector2(1280, 720)
	add_child(ctrl)

	o.yonetim.asayis_riski = 10
	_dogrula(not HARITA_DERIN.gece_baskini_gerekli_mi(o), "Dusuk asayiste baskin uyarisi olmamali")
	o.yonetim.asayis_riski = 45
	_dogrula(HARITA_DERIN.gece_baskini_gerekli_mi(o), "Yuksek asayiste baskin uyarisi olmali")
	var p := SERIT.kur(ctrl)
	_dogrula(p != null, "Uyari seridi olusturulmali")
	HARITA_DERIN.savas_sonucu_uygula(o, "gece_baskini_koy_meydani", {"sonuc": "zafer"})
	_dogrula(not HARITA_DERIN.gece_baskini_gerekli_mi(o), "Zafer sonrasi ayni gun uyari kapanmali")

	print("GECE_BASKIN_UYARI_TEST: GECTI" if _hata == 0 else "GECE_BASKIN_UYARI_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
