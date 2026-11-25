extends Node

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("MESALE_ESKAL_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 404)
	o.gun = 0

	var ilan := SancakEskalPanosu.gunun_ilani(o)
	_dogrula(not ilan.is_empty(), "Gunun eskal ilani bos")

	var g := Gelen.new()
	g.id = &"CHR_005"
	g.adli = true
	g.sinif = &"asker"
	g.tehlikeli = true
	g.heybe = o.heybe_uret(g.sinif)
	g.set_meta(&"sancak_aranan", true)

	var bulgu := MesaleFizikselInceleme.bolge_sec(o, g, "omuz_sargi")
	_dogrula(bool(bulgu.get("bulundu", false)), "CHR_005 omuz sargi bulgusu bulunamadi")
	_dogrula(g.get_meta(&"fiziksel_kanit_bulundu", false), "Fiziksel kanit meta yazilmadi")

	var akce_once := o.akce
	var odul := SancakEskalPanosu.kisla_odulu_uygula(o, g)
	_dogrula(bool(odul.get("odullendi", false)), "Kisla odulu verilmedi")
	_dogrula(o.akce > akce_once, "Akce artmadi")
	var ikinci := SancakEskalPanosu.kisla_odulu_uygula(o, g)
	_dogrula(not bool(ikinci.get("odullendi", false)), "Ayni odul iki kez verildi")

	print("MESALE_VE_ESKAL_TEST: GECTI" if _hata == 0 else "MESALE_VE_ESKAL_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
