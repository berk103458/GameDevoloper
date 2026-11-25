extends Node

const DERINLIK := preload("res://src/sistemler/harita_mekan_derinligi.gd")

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("BOLGE_ZINCIR_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	for b in ["kervansaray", "dergah", "tuzla", "gecit", "kizil_vadi"]:
		var doku: Texture2D = DERINLIK.bolge_armasi(b)
		_dogrula(doku != null and doku.get_width() == 160, "Bolge armasi 160px yuklenmeli: " + b)

	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 1010)
	preload("res://src/sistemler/acilis_senaryosu.gd").kur(o)
	o.akce = 200
	o.yonetim.kaynaklar.kapasite = 1000
	o.yonetim.kaynaklar.ekle("odun", 50)
	o.yonetim.kaynaklar.ekle("tas", 50)
	var gozcu := o.yonetim.kabul({"sinif": "asker"})
	gozcu.saglik = 100
	var kule := KoyBinasi.new()
	kule.id = 999
	kule.tur = "nobetci_kulesi"
	kule.hucre = Vector2i(2, 2)
	kule.insa_kalan = 0
	o.yonetim.binalar.append(kule)
	gozcu.is_yeri = kule.id

	var r1: Dictionary = DERINLIK.zincir_ilerlet(o, "kervansaray")
	_dogrula(bool(r1.get("olur", false)) and DERINLIK.zincir_asama(o, "kervansaray") == 1, "Kervansaray 1. asama tamamlanmali")
	o.gun += 1
	var r2: Dictionary = DERINLIK.zincir_ilerlet(o, "kervansaray")
	_dogrula(bool(r2.get("olur", false)) and DERINLIK.zincir_asama(o, "kervansaray") == 2, "Kervansaray 2. asama tamamlanmali")

	# Kayit / Yukleme kalicilik kontrolu
	var kayit_veri: Variant = JSON.parse_string(JSON.stringify(o.kaydet()))
	var geri := Oturum.kayittan(kat, kayit_veri)
	_dogrula(DERINLIK.zincir_asama(geri, "kervansaray") == 2, "Zincir asamasi kayit/yuklemeden geri gelmeli")

	# Kizil Vadi 2. asama taktik savas tetikleyicisi
	var kv1: Dictionary = DERINLIK.zincir_ilerlet(o, "kizil_vadi")
	_dogrula(bool(kv1.get("olur", false)) and DERINLIK.zincir_asama(o, "kizil_vadi") == 1, "Kizil Vadi 1. asama tamamlanmali")
	o.gun += 1
	var kv2: Dictionary = DERINLIK.zincir_ilerlet(o, "kizil_vadi")
	_dogrula(bool(kv2.get("olur", false)) and bool(kv2.get("savas_gerekli", false)), "Kizil Vadi 2. asama taktik savas acmali")
	o.yonetim.asayis_riski = 45
	_dogrula(DERINLIK.gece_baskini_gerekli_mi(o), "Yuksek asayis riski gece baskini uyarisi vermeli")
	var sres: Dictionary = DERINLIK.savas_sonucu_uygula(o, "kervan_kurtarma_pususu", {"sonuc": "zafer"}, "kizil_vadi")
	_dogrula(bool(sres.get("zafer", false)) and DERINLIK.zincir_asama(o, "kizil_vadi") == 2 and o.yonetim.asayis_riski == 25, "Zafer sonrasi zincir ve asayis guncellenmeli")

	print("BOLGE_ZINCIR_TEST: GECTI" if _hata == 0 else "BOLGE_ZINCIR_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
