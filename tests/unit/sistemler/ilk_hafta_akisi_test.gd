extends Node

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("ILK_HAFTA_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 5505)
	o.akce = 40
	o.yonetim.kaynaklar.ekle(&"erzak", 20)

	for g in [3, 4, 5, 6]:
		o.gun = g
		var olay := IlkHaftaAkisi.hazir_olay(o)
		_dogrula(not olay.is_empty(), "Gun %d olayi hazir olmali" % g)
		if g == 6:
			_dogrula(olay.has("karne"), "7. gun meclisinde karne olmali")
		var res := IlkHaftaAkisi.secim_uygula(o, 0)
		_dogrula(bool(res.get("olur", false)), "Gun %d secimi uygulanmali" % g)
		_dogrula(IlkHaftaAkisi.hazir_olay(o).is_empty(), "Ayni gun ikinci kez acilmamali")

	var kayit := o.kaydet()
	var o2 := Oturum.kayittan(kat, kayit)
	_dogrula(o2 != null and o2.bayraklar.has(&"ilkhafta_gun7_ferman_adalet"), "Meclis fermani kayittan korunmali")

	print("ILK_HAFTA_AKISI_TEST: GECTI" if _hata == 0 else "ILK_HAFTA_AKISI_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
