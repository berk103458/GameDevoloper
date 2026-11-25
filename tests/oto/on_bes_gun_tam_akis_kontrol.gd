extends Node

const ILK_UC_GUN := preload("res://src/sistemler/ilk_uc_gun_akisi.gd")
const KOY_OLAYLARI := preload("res://src/koy/koy_anlik_olaylari.gd")
const MINI_GOREV := preload("res://src/koy/ilk_gunler_mini_gorevleri.gd")
const UCUNCU_GUN := preload("res://src/sistemler/ucuncu_gun_kancasi.gd")
const ILK_HAFTA := preload("res://src/sistemler/ilk_hafta_akisi.gd")
const ESKAL := preload("res://src/kapi/sancak_eskal_panosu.gd")
const MESALE := preload("res://src/kapi/mesale_fiziksel_inceleme.gd")
const HARITA_DERIN := preload("res://src/sistemler/harita_mekan_derinligi.gd")
const SAVAS_MOTOR := preload("res://src/savas/uc_savas_motoru.gd")

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("ON_BES_GUN_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(15.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 1515)
	preload("res://src/sistemler/acilis_senaryosu.gd").kur(o)
	o.akce = 250
	o.yonetim.kaynaklar.kapasite = 2000
	o.yonetim.kaynaklar.ekle("gida", 250)
	o.yonetim.kaynaklar.ekle("odun", 100)
	o.yonetim.kaynaklar.ekle("tas", 100)

	for _tur in range(15):
		var gun: int = o.gun
		if gun <= 2:
			_dogrula(ILK_UC_GUN.etkin_mi(o), "Ilk 3 gun etkin olmali: g%d" % gun)
			var k_olay: Dictionary = KOY_OLAYLARI.siradaki_olay(o)
			if not k_olay.is_empty():
				KOY_OLAYLARI.uygula(o, String(k_olay.get("id", "")), 0)
			MINI_GOREV.gunluk_gorev(o)
			if gun == 2:
				_dogrula(not UCUNCU_GUN.paket_hazirla(o).is_empty(), "3. gun safak kancasi dolu olmali")
		elif gun <= 6:
			var h_olay: Dictionary = ILK_HAFTA.hazir_olay(o)
			if not h_olay.is_empty():
				ILK_HAFTA.secim_uygula(o, 0)
		var kuyruk := o.gece_kuyrugu()
		var kapi_kapali: bool = preload("res://src/sistemler/acilis_senaryosu.gd").kapi_kapali(o)
		var gecis_gecesi: bool = GecisGecesi.gecis_gecesi_mi(o.yonetim)
		_dogrula(not kuyruk.is_empty() or kapi_kapali or gecis_gecesi, "Gun %d kuyrugu bos olmamali" % gun)
		for idx in mini(kuyruk.size(), 2):
			var g: Gelen = kuyruk[idx]
			MESALE.bolge_sec(o, g, "muhur")
			ESKAL.eskal_uyuyor_mu(o, g)
			o.karar_ver(g, &"kabul")
		if gun < 3:
			HARITA_DERIN.zincir_ilerlet(o, "kervansaray")
		var onceki_gun: int = o.gun
		o.gece_sonu()
		if o.gun == onceki_gun:
			# Eger acilis olayi/gece engeli nedeniyle gun ilerlemediyse sonraki gune gec
			o.yonetim.gun += 1
		_dogrula(o.akce >= 0, "Akce negatife dusmemeli: g%d" % gun)
		if gun % 3 == 2:
			var ham := JSON.stringify(o.kaydet())
			var geri := Oturum.kayittan(kat, JSON.parse_string(ham))
			_dogrula(geri != null and geri.gun == o.gun, "Kayit/yukleme gun tutmali: g%d" % gun)
			o = geri

	var motor: RefCounted = SAVAS_MOTOR.yeni("gece_baskini_koy_meydani", 42)
	_dogrula(motor != null and not motor.birimler.is_empty(), "Uc savas motoru baslatilmali")
	var sres: Dictionary = HARITA_DERIN.savas_sonucu_uygula(o, "gece_baskini_koy_meydani", {"sonuc": "zafer"})
	_dogrula(bool(sres.get("zafer", false)), "Savas sonucu oturuma islenmeli")
	_dogrula(HARITA_DERIN.zincir_asama(o, "kervansaray") == 3, "Kervansaray 3/3 zinciri kayitlar arasinda korunmali")

	print("ON_BES_GUN_AKIS_TEST: GECTI" if _hata == 0 else "ON_BES_GUN_AKIS_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
