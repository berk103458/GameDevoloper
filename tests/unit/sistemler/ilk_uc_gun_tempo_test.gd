## Başlık 7: İlk 3 gün (15-20 dk hedef) tüm 7 başlık uçtan uca tempo, etkileşim yoğunluğu ve kayıt korunumu testi.
extends Node

const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")
const KAPI = preload("res://src/sistemler/kapi_acilis_olayi.gd")

var _hata := 0


func _kontrol(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("ILK_UC_GUN_TEMPO_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(20.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 2026)
	ACILIS.kur(o)

	var etkilesim_sayisi := 0
	var toplam_ziyaretci := 0

	# --- GÜN 0 ---
	_kontrol(not GelenAkisi.bos_gun_mu(o), "Gun 0 bos gun olmamali")
	var o0_a := KoyAnlikOlaylari.siradaki_olay(o)
	_kontrol(not o0_a.is_empty(), "Gun 0 canli olay 1 gelmeli")
	KoyAnlikOlaylari.uygula(o, String(o0_a.get("id", "")), 1)
	etkilesim_sayisi += 1

	var o0_b := KoyAnlikOlaylari.siradaki_olay(o)
	_kontrol(not o0_b.is_empty(), "Gun 0 canli olay 2 gelmeli")
	KoyAnlikOlaylari.uygula(o, String(o0_b.get("id", "")), 0)
	etkilesim_sayisi += 1

	var m0 := IlkGunlerMiniGorevleri.gunluk_gorev(o)
	_kontrol(StringName(m0.get("tur", &"")) == &"kazik", "Gun 0 mini gorev kazik olmali")
	IlkGunlerMiniGorevleri.odul_uygula(o, 0, 4, 4)
	etkilesim_sayisi += 1

	KAPI.baslat(o)
	KAPI.ulak_bitir(o)
	var k0 := o.gece_kuyrugu()
	toplam_ziyaretci += k0.size()
	_kontrol(k0.size() >= 1, "Gun 0 ilk aile gelmeli")
	if not k0.is_empty():
		o.karar_ver(k0[0], &"kabul")
		etkilesim_sayisi += 1

	var sohbet0 := o.aksam_sohbeti_hazirla({"otomatik_hikaye": true})
	_kontrol(not sohbet0.is_empty(), "Gun 0 aksam sohbeti acilmali")
	o.aksam_sohbeti_uygula(String(sohbet0.get("konu_id", "")), "kabul_etmek")
	etkilesim_sayisi += 1
	o.gece_sonu()

	# --- GÜN 1 ---
	_kontrol(o.gun == 1, "Gun 1'e gecilmeli")
	_kontrol(not GelenAkisi.bos_gun_mu(o), "Gun 1 bos gun olmamali")
	var istek1 := IlkGunlerIstekZinciri.gunluk_istek(o)
	_kontrol(String(istek1.get("id", "")) == "gun_1_kabul", "Gun 1 koylu istegi kabul dali olmali")
	IlkGunlerIstekZinciri.istek_uygula(o, 0)
	etkilesim_sayisi += 1

	for _i in range(2):
		var ev1 := KoyAnlikOlaylari.siradaki_olay(o)
		_kontrol(not ev1.is_empty(), "Gun 1 canli koy olayi gelmeli")
		KoyAnlikOlaylari.uygula(o, String(ev1.get("id", "")), 0)
		etkilesim_sayisi += 1

	IlkGunlerMiniGorevleri.odul_uygula(o, 1, 3, 4)
	etkilesim_sayisi += 1

	var k1 := o.gece_kuyrugu()
	toplam_ziyaretci += k1.size()
	_kontrol(k1.size() >= 3, "Gun 1 kuyruk >= 3 olmali")
	_kontrol(o.sira_olayi_sec(2) != null, "Gun 1 garantili sira olayi gelmeli")
	etkilesim_sayisi += 1
	for g in k1:
		o.karar_ver(g, &"kabul")
		etkilesim_sayisi += 1

	var sohbet1 := o.aksam_sohbeti_hazirla({"otomatik_hikaye": true})
	if not sohbet1.is_empty():
		o.aksam_sohbeti_uygula(String(sohbet1.get("konu_id", "")), "savunmak")
		etkilesim_sayisi += 1
	o.gece_sonu()

	# --- GÜN 2 ---
	_kontrol(o.gun == 2, "Gun 2'ye gecilmeli")
	_kontrol(not GelenAkisi.bos_gun_mu(o), "Gun 2 bos gun olmamali")
	var istek2 := IlkGunlerIstekZinciri.gunluk_istek(o)
	_kontrol(String(istek2.get("id", "")) == "gun_2_istihbarat", "Gun 2 koylu istihbarati gelmeli")
	IlkGunlerIstekZinciri.istek_uygula(o, 0)
	etkilesim_sayisi += 1

	for _i in range(2):
		var ev2 := KoyAnlikOlaylari.siradaki_olay(o)
		_kontrol(not ev2.is_empty(), "Gun 2 canli koy olayi gelmeli")
		KoyAnlikOlaylari.uygula(o, String(ev2.get("id", "")), 0)
		etkilesim_sayisi += 1

	IlkGunlerMiniGorevleri.odul_uygula(o, 2, 3, 4)
	etkilesim_sayisi += 1

	var k2 := o.gece_kuyrugu()
	toplam_ziyaretci += k2.size()
	_kontrol(k2.size() >= 3, "Gun 2 kuyruk >= 3 olmali")
	var astar_yakalandi := false
	for g in k2:
		if g.heybe != null and g.heybe.yalan_var():
			g.heybe.soruldu = true
			g.heybe.astar_yokla()
			astar_yakalandi = g.heybe.yakalandi()
			etkilesim_sayisi += 1
		o.karar_ver(g, &"ret" if (g.heybe != null and g.heybe.yakalandi()) else &"kabul")
		etkilesim_sayisi += 1
	_kontrol(astar_yakalandi, "Gun 2 gizli astarli heybe yakalanmali")

	var sohbet2 := o.aksam_sohbeti_hazirla({"otomatik_hikaye": true})
	if not sohbet2.is_empty():
		o.aksam_sohbeti_uygula(String(sohbet2.get("konu_id", "")), "kabul_etmek")
		etkilesim_sayisi += 1
	o.gece_sonu()

	# --- 3. GECE ŞAFAK KANCASI (gun == 3) ---
	_kontrol(o.gun == 3, "3. gece sonu gun 3 olmali")
	_kontrol(UcuncuGunKancasi.hazir_mi(o), "Gun 3 safak kancasi hazir olmali")
	var kanca_res := UcuncuGunKancasi.secim_uygula(o, 0)
	_kontrol(bool(kanca_res.get("olur", false)), "Safak kancasi secimi uygulanmali")
	_kontrol(not UcuncuGunKancasi.hazir_mi(o), "Safak kancasi ikinci kez acilmamali")
	etkilesim_sayisi += 1

	# Kayıt / Yükleme bütünlüğü
	var kayit_dict := o.kaydet()
	var o_yuk := Oturum.kayittan(kat, kayit_dict)
	_kontrol(o_yuk != null, "Oturum kayittan yuklenmeli")
	if o_yuk != null:
		_kontrol(not UcuncuGunKancasi.hazir_mi(o_yuk), "Yuklenen kayitta safak kancasi gorulmus kalmali")
		_kontrol(o_yuk.bayraklar.has(&"ilk3_safak_gozcu"), "Safak secim bayragi kayittan korunmali")

	_kontrol(toplam_ziyaretci >= 7, "Ilk 3 gunde toplam ziyaretci >= 7 olmali (bulunan=%d)" % toplam_ziyaretci)
	_kontrol(etkilesim_sayisi >= 18, "Ilk 3 gunde toplam etkilesim >= 18 olmali (bulunan=%d)" % etkilesim_sayisi)

	print("ILK UC GUN TEMPO (ziyaretci=%d, etkilesim=%d): %s" % [toplam_ziyaretci, etkilesim_sayisi, ("GEÇTİ" if _hata == 0 else "KALDI (%d hata)" % _hata)])
	get_tree().quit(0 if _hata == 0 else 1)
