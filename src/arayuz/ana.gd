## Oyunun kök sahnesi: kataloğu ve ayarları kurar, ekranlar arasında geçer.
## Günlük döngü (design/gdd/koy-yonetimi.md, 14): Kapı (gündüz) → Köy yönetimi (akşam) → Gece hesaplaşması ve rapor
## → bir sonraki gün. Ağalık eşiğinde geçiş kartı; son ekranı istatistiklerle (16.5). Her faz geçişinde kayıt (13.4).
class_name Ana
extends Control

var katalog: Katalog
var ayarlar: Ayarlar
var yuvalar: KayitYuvalari
var aktif_yuva: int = 1
var kayit: GuvenliKayit
var oyuncu_izi := OyuncuIzi.new()
var oturum: Oturum
var _ekran: Control
var _kapi: KapiEkrani
var _ust: Control
var _kapi_yukleniyor := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if PerformansIzi.iz_acik():
		PerformansIzi.bagla(self)
	if AdminHud.arac_acik():
		var admin := AdminHud.new()
		admin.baglam = self
		add_child(admin)
	GuvenliMetin.kur()  # BUG-07: eksik metin anahtarı kilitlemez
	ayarlar = Ayarlar.new()
	ayarlar.yukle()
	AyarlarEk.bagla(ayarlar)  # AYR-02: bölümün ek anahtarları ayrı dosyadan kaydolur
	DilAyari.bagla(ayarlar)
	DilAyari.uygula(ayarlar)
	_eylemleri_kur()
	ayarlar.uygula()
	_odak_sesini_kur()
	var giris_kaynaklari := await VarlikYuklemePaneli.hazirla(self, GirisVarliklari.menu())
	ayarlar.degisti.connect(func(_a: StringName) -> void:
		theme = Tema.olustur(ayarlar)
		preload("res://src/arayuz/renk_paleti.gd").uygula(theme, ayarlar)
	)
	theme = Tema.olustur(ayarlar)
	preload("res://src/arayuz/renk_paleti.gd").uygula(theme, ayarlar)
	_imleci_kur()
	yuvalar = KayitYuvalari.new()
	aktif_yuva = yuvalar.en_son_dolu_yuva()
	kayit = GuvenliKayit.new(yuvalar.yuva_yolu(aktif_yuva))
	katalog = Katalog.new()
	if katalog.yukle() != Katalog.Durum.HAZIR:
		_hata_goster()
		return
	var denge_hatasi := _denge_hatasi()
	if not denge_hatasi.is_empty():
		var etiket := Label.new()
		etiket.text = tr("acilis.denge_hatasi") % denge_hatasi
		etiket.position = Vector2(80, 80)
		add_child(etiket)
		return
	ana_menu()
	await VarlikYuklemePaneli.bitir(self, giris_kaynaklari)
	Ses.dongu_baslat()
	preload("res://src/sistemler/canli_ses_koprusu.gd").kur(self)
	if OyuncuSurumu.kopru_istendi():
		preload("res://src/debug/oyun_koprusu.gd").bagla(self)


## Ana menüyü gösterir.
func _denge_hatasi() -> String:
	return preload("res://src/sistemler/denge_sinir_denetimi.gd").acilis_hatasi()


func ana_menu() -> void:
	var e := MenuEkrani.new()
	e.ayarlar = ayarlar
	e.ust_satir = tr("arayuz.menu.ust")
	e.baslik = tr("arayuz.menu.baslik")
	e.ipucu = tr("arayuz.menu.ipucu")
	e.metin_anahtarlari = PackedStringArray(["arayuz.menu.yeni", "arayuz.menu.devam", "arayuz.menu.ayarlar", "arayuz.menu.cik"])
	e.surum_metni = SurumKimligi.metin()
	e.daha_once = SurumKimligi.daha_once()
	e.dugmeler = PackedStringArray([tr("arayuz.menu.yeni"), tr("arayuz.menu.devam"), tr("arayuz.menu.ayarlar"), tr("arayuz.menu.cik")])
	if not kayit.var_mi():
		e.pasifler = [1]
	e.secildi.connect(func(i: int) -> void:
		match i:
			0: _yeni_oyun_ekrani()
			1: devam_et()
			2: _ayarlari_ac(ana_menu)
			3: Ses.cik()
	)
	_goster(e)


func yeni_oyun(tohum: int = 0, gecmis: String = "") -> void:
	var g = preload("res://src/sistemler/muhafiz_gecmisi.gd")
	if not g.VERI.has(gecmis):
		var adlar: Array = []
		for id in g.SIRA: adlar.append(String(g.VERI[id].ad))
		adlar.append("Ana menüye dön")
		var secim_arka := "secim_bg" if GeceKapisiCerceve.arka_plan_var_mi("secim_bg") else "kapi_gece"
		var e := _bilgi("Muhafızın geçmişi", "Geçmişini seç. Bu seçim oyun boyunca değişmez.", adlar, -1, secim_arka)
		e.secildi.connect(func(i: int) -> void:
			if i >= 0 and i < g.SIRA.size(): _gecmis_secildi(tohum, g.SIRA[i])
			else: ana_menu()
		)
		_goster(e)
		return
	kayit.sil()
	oturum = Oturum.new(katalog, tohum)
	g.sec(oturum, gecmis)
	var zorluk: Variant = ayarlar.al(&"zorluk") if ayarlar != null else null
	preload("res://src/sistemler/acilis_senaryosu.gd").kur(oturum, zorluk)
	var koy_yonetimi := oturum.yonetim
	var acilis_zorlugu := String(koy_yonetimi.get_meta(&"zorluk", "olagan"))
	var gecelik_erzak := int(TuketimDengesi.gerek(koy_yonetimi).gida)
	preload("res://src/sistemler/denge_tablosu.gd").acilis_erzagini_yaz(koy_yonetimi.kaynaklar, acilis_zorlugu, gecelik_erzak)
	_koye_git()


func devam_et() -> void:
	# Açık yükleme isteği oynanış aşamasını bitirir; göç ekranda çalışan oyun işi değildir.
	preload("res://src/sistemler/kayit_gocu_soz.gd").oynanis_isaretle(_ekran, false)
	if yuvalar != null and (kayit == null or not kayit.var_mi()):
		yuva_sec(yuvalar.en_son_dolu_yuva())
	var o = preload("res://src/sistemler/kayit_gocu_soz.gd").oturum_veya_yedek(katalog, kayit)
	if o == null:
		preload("res://src/arayuz/kayit_hata_paneli.gd").goster(self)
		return
	oturum = o
	var kayit_soz := kayit.oku()
	if kayit_soz.has("yuva"):
		aktif_yuva = clampi(int(kayit_soz.get("yuva", aktif_yuva)), 1, KayitYuvalari.YUVA_SAYISI)
	if preload("res://src/sistemler/oturum_fazi.gd").durum(o) == "koy":
		_koye_git()
	else:
		_kapiya_git()


func _kapiya_git(snapshot: Dictionary = {}) -> void:
	if preload("res://src/sistemler/acilis_senaryosu.gd").kapi_kapali(oturum):
		if not _ekran is KoyEkrani: _koye_git()
		return
	if _kapi_yukleniyor:
		return
	_kapi_yukleniyor = true
	var giris_kaynaklari := await VarlikYuklemePaneli.hazirla(self, GirisVarliklari.kapi())
	_kapi = KapiEkrani.new()
	_kapi.oturum = oturum
	_kapi.ayarlar = ayarlar
	_kapi.gece_bitti.connect(_koye_git)
	_kapi.oturum_bitti.connect(func(_k: int) -> void: _son_goster(&"halk_kirildi"))
	_kapi.duraklat_istendi.connect(_duraklat)
	_goster(_kapi)
	if snapshot.is_empty():
		_kapi.gece_baslat()
	else:
		await KapiAnlikGoruntusu.goster(_kapi, snapshot)
	await VarlikYuklemePaneli.bitir(self, giris_kaynaklari)
	_kapi_yukleniyor = false


## OGR-04: İlk kabulden önce köy ekranı düğmesi pasiftir.
func koy_acik_mi() -> bool: return IlkSaat.koy_acik(oturum)


## Kapı nöbeti bitti (Faz 1 → Faz 2): kayıt, sonra köy yönetimi.
func _koye_git(_rapor: Dictionary = {}) -> void:
	preload("res://src/sistemler/oturum_fazi.gd").ayarla(oturum, "koy")
	var koy := KoyEkrani.new()
	koy.oturum = oturum
	koy.ayarlar = ayarlar
	koy.oturum_bitti.connect(_son_goster)
	koy.duraklat_istendi.connect(_duraklat)
	koy.devam_istendi.connect(func(rapor: Dictionary) -> void:
		# Gece çözüldü ve olay seçildi: kayıt, sonra yeni gün (Ağalıkta önce geçiş kartı).
		preload("res://src/sistemler/oturum_fazi.gd").ayarla(oturum, "kapi")
		_kayit_yaz()
		if rapor.get("perde_degisti", false):
			_perde_gecisi()
		else:
			_kapiya_git()
	)
	_goster(koy)
	IlkSaat.koy_hizi_ipucunu_goster(koy, oturum, ayarlar)
	_kayit_yaz()


func _son_goster(son: StringName) -> void:
	kayit.sil()
	Ses.cal(&"sfx_bar_kirildi" if son != &"zafer" else &"sfx_gece_bitti")
	var y := oturum.yonetim
	var istatistik := tr("arayuz.son.istatistik") % [y.gun, y.kabul_sayisi, y.ret_sayisi, y.nufus()]
	var baslik := tr("arayuz.perde.baslik")
	var metin := tr("arayuz.demo.bitti") + "\n\n" + istatistik
	var nihai_son := ""
	if son != &"demo":
		var son_metni := preload("res://src/sistemler/nihai_son.gd").son_metni(oturum, son, SancakTeftisi.son_metni(son))
		nihai_son = String(son_metni.get("nihai", ""))
		baslik = String(son_metni.baslik)
		metin = MuhafizEpilogu.metin(oturum, son, String(son_metni.metin)) + "\n\n" + istatistik
		if oturum != null:
			var kayit_paketi: Dictionary = son_metni.duplicate(true)
			if String(kayit_paketi.get("nihai", "")).strip_edges().is_empty():
				kayit_paketi["nihai"] = String(son)
			kayit_paketi["epilog"] = metin
			oturum.son_verisi_isle(kayit_paketi)
			SonKaydi.kayda_son_ekle(oturum.kaydet(), kayit_paketi)
	var son_arka := "3d_koy"
	if son == &"zafer" and not nihai_son.is_empty() and Sanat.doku("env", "son_" + nihai_son) != null:
		son_arka = "son_" + nihai_son
	elif son in [SancakTeftisi.SON_AZIL, SancakTeftisi.SON_IDAM] and Sanat.doku("env", "oda_epilog") != null:
		son_arka = "oda_epilog"
	elif son != &"demo" and Sanat.doku("env", "son_epilog") != null:
		son_arka = "son_epilog"
	var e := _bilgi(baslik, metin, [tr("arayuz.son.yeniden"), tr("arayuz.son.menu")],
		oturum.gun, son_arka)
	e.oturum = oturum
	e.secildi.connect(_son_secimi)
	_goster(e)
	OdaTeftisNotu.son_kur(e, son)
	MuhafizEpiloguSunumu.kur(e)
	preload("res://src/sistemler/sonuc_epilog_olusturucu.gd").kur(e, oturum, son)


func _perde_gecisi() -> void:
	if DemoKesiti.acik():
		_son_goster(&"demo")
		return
	var ozet := PerdeOzeti.oturumdan(oturum)
	var e := _bilgi(tr("arayuz.perde.baslik"), tr("arayuz.perde.metin") + "\n\n" + "\n".join(ozet), [tr("arayuz.perde.devam")], -1, "3d_koy")
	e.oturum = oturum
	e.secildi.connect(func(_i: int) -> void: _kapiya_git())
	_goster(e)
	await PerdeDefteriAnimasyonu.oynat(e, PackedStringArray(ozet))


func _son_secimi(i: int) -> void:
	if i == 0:
		yeni_oyun()
	else:
		ana_menu()


func _duraklat() -> void:
	if _ust != null:
		return
	var duraklat_arka := ""
	if _ekran is KapiEkrani:
		duraklat_arka = "kapi_gece"
	elif _ekran is KoyEkrani:
		var koy_ek := _ekran as KoyEkrani
		var gece_mi := koy_ek.sahne3b != null and koy_ek.sahne3b.atmosfer != null and koy_ek.sahne3b.atmosfer.faz_adi == &"gece"
		duraklat_arka = "koy_gece" if gece_mi else "koy_gunduz"
	var e := _bilgi(tr("arayuz.duraklat.baslik"), "", [tr("arayuz.duraklat.devam"), tr("arayuz.menu.ayarlar"), tr("arayuz.duraklat.menu"), tr("arayuz.duraklat.defter"), tr("arayuz.duraklat.kapi_usulu")], -1, duraklat_arka)
	e.secildi.connect(func(i: int) -> void:
		_ust_kapat()
		match i:
			1: _ayarlari_ac(_duraklat, true)
			2: ana_menu()
			3: HafizaDefteriBaglantisi.duraklatdan_ac(self)
			4:
				var sayfa := preload("res://src/arayuz/kapi_usulu_sayfasi.gd").new()
				sayfa.kapandi.connect(func() -> void:
					_ust_kapat()
					_duraklat()
				)
				_ust_ac(sayfa)
	)
	_ust_ac(e)


func yuva_sec(no: int) -> void:
	aktif_yuva = clampi(no, 1, KayitYuvalari.YUVA_SAYISI)
	if yuvalar == null:
		yuvalar = KayitYuvalari.new()
	kayit = GuvenliKayit.new(yuvalar.yuva_yolu(aktif_yuva))


func _yeni_oyun_ekrani() -> void:
	var e := preload("res://src/arayuz/yeni_oyun_ekrani.gd").new()
	e.ayarlar = ayarlar
	e.iz = oyuncu_izi
	if yuvalar != null:
		e.yuvalar = yuvalar
		e.yuva_sec(aktif_yuva)
	e.baslatildi.connect(func(tohum: int, gecmis: String) -> void:
		if yuvalar != null:
			yuva_sec(e.secilen_yuva())
		_gecmis_secildi(tohum, gecmis)
	)
	e.vazgecildi.connect(ana_menu)
	_goster(e)


func _gecmis_secildi(tohum: int, gecmis: String) -> void:
	if not oyuncu_izi.kadraj_gosterilmeli_mi():
		yeni_oyun(tohum, gecmis)
		return
	var satirlar := PackedStringArray()
	for konu in ["muhafiz", "koy", "kapi"]:
		satirlar.append(tr("acilis.kadraj." + konu))
	satirlar.append("")
	satirlar.append(_giris_hikayesi_ozeti(gecmis))
	var e := _bilgi(tr("arayuz.menu.baslik"), "\n".join(satirlar), [tr("arayuz.menu.devam")], -1, "3d_kapi")
	e.name = "IlkSaatKadraci"
	e.secildi.connect(func(_indeks: int) -> void:
		if _ekran == e: yeni_oyun(tohum, gecmis)
	)
	_goster(e)


func _giris_hikayesi_ozeti(gecmis: String) -> String:
	var rol := "Sancak tarafından uç kapısına tayin edildin; geçmişinin gölgesi bu taş duvarların ardında da seninle."
	if gecmis.contains("nefer") or gecmis.contains("asker"):
		rol = "Eski bir sınır neferi olarak dağılmış garnizonun son kılıç artığı sorumluluğu senin omuzlarında."
	elif gecmis.contains("katip"):
		rol = "Eski bir sancak kâtibi olarak mühürleri ve defterleri iyi tanırsın; fakat burada yazılmamış hesaplar hüküm sürer."
	elif gecmis.contains("subasi") or gecmis.contains("bey"):
		rol = "Sert düzenin içinden geldin; dağılmak üzere olan bir uç köyünü yeniden ayağa kaldırman bekleniyor."
	return rol + "\n\nİlk gün günbatımına dek köylüleri Taş Yatağı'na ve üretime yerleştir. Akşam sancak ulağı atını sürüp uzaklaşınca kapı ilk kez Ali ile Zeynep'e aralanacak; vereceğin kararların bedeli 2. günün şafağında ve 2. gecenin kapısında karşına çıkacak."


func _kayit_yaz() -> void:
	var veri := oturum.kaydet()
	veri["yuva"] = aktif_yuva
	kayit.yaz(veri)
	KayitMuhuruAnimasyonu.oynat(_ekran if _ekran is Control else self)


func _ayarlari_ac(sonra: Callable, ustte: bool = false) -> void:
	var a := AyarlarEkrani.new()
	a.ayarlar = ayarlar
	if oturum != null:
		a.set_meta(&"ipucu_kaydi", oturum.ipucu_kaydi)
	if ustte:
		a.kapandi.connect(func() -> void:
			_ust_kapat()
			sonra.call()
		)
		_ust_ac(a)
	else:
		a.kapandi.connect(func() -> void: sonra.call())
		_goster(a)


func _ust_ac(e: Control) -> void:
	preload("res://src/kapi/siddet_korkusu_adaptoru.gd").menu(oturum, true)
	_ust = e
	add_child(e)
	if _ekran != null:
		_ekran.process_mode = Node.PROCESS_MODE_DISABLED


func _ust_kapat() -> void:
	preload("res://src/kapi/siddet_korkusu_adaptoru.gd").menu(oturum, false)
	if _ust != null:
		_ust.queue_free()
		_ust = null
	if _ekran != null:
		_ekran.process_mode = Node.PROCESS_MODE_INHERIT


func _bilgi(baslik: String, metin: String, dugmeler: Array, sayi: int = -1, arka: String = "3d_kapi") -> BilgiEkrani:
	var e := BilgiEkrani.new()
	e.ayarlar = ayarlar
	e.baslik = baslik
	e.metin = metin
	e.dugmeler = PackedStringArray(dugmeler)
	e.sayi = sayi
	e.sayi_etiketi = tr("arayuz.son.gun")
	e.arka_plan = arka
	return e


func _goster(e: Control) -> void:
	var _iz_bas := Time.get_ticks_usec() if PerformansIzi.iz_acik() else 0
	Ses.efektleri_temizle()
	_ust_kapat()
	if _ekran != null:
		preload("res://src/sistemler/kayit_gocu_soz.gd").oynanis_isaretle(_ekran, false)
		_ekran.queue_free()
	preload("res://src/sistemler/kayit_gocu_soz.gd").oynanis_isaretle(e, e is KoyEkrani or e is KapiEkrani)
	_ekran = e
	add_child(e)
	if (e is KoyEkrani or e is KapiEkrani) and OyuncuSurumu.perf_istendi():
		preload("res://src/debug/performans_gunlugu.gd").bagla(self, oturum)
	var grafik := GrafikProfiliAdaptoru.new()
	grafik.ayarlar = ayarlar
	grafik.hedef = e
	e.add_child(grafik)
	# Köyde gece ortamı (cırcır, rüzgâr, uzak köpek); başka her yerde kapı meşalesi. Olay müziği ekranla biter.
	if e is KoyEkrani:
		e.ortam_baslat()
	else:
		Ses.ortam_cal(&"")
	Ses.muzik_cal(&"")
	if _iz_bas > 0:
		PerformansIzi.bagla(self).ekran_degisti(e, (Time.get_ticks_usec() - _iz_bas) / 1000.0)


func _hata_goster() -> void:
	# Tablo bozuk olabileceği için bu metin koddadır (İçerik veri hattı, Open Question 2).
	var l := Label.new()
	l.text = "Oyun içeriği yüklenemedi.\n\n" + "\n".join(katalog.hatalar)
	l.position = Vector2(80, 80)
	add_child(l)


func _imleci_kur() -> void:
	var t := Sanat.doku("ui", "ui_cursor_arrow_32")
	var el := Sanat.doku("ui", "ui_cursor_hand_32")
	if t != null:
		Input.set_custom_mouse_cursor(t, Input.CURSOR_ARROW)
		Input.set_custom_mouse_cursor(el if el != null else t, Input.CURSOR_POINTING_HAND)


func _odak_sesini_kur() -> void:
	var mevcut := get_node_or_null("OdakSesi") as OdakSesi
	if mevcut != null:
		mevcut.ayarlar = ayarlar
		return
	var odak := OdakSesi.new(ayarlar)
	odak.name = "OdakSesi"
	add_child(odak)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		var odak := get_node_or_null("OdakSesi") as OdakSesi
		if odak != null:
			odak._notification(what)


## Girdi eylemleri (GIR-04). Gezinme ve onay Godot'un ui_* eylemleridir; atama girdi bölümündedir.
func _eylemleri_kur() -> void:
	GirdiEylemleri.kur(ayarlar.yol if ayarlar != null else "user://ayarlar.cfg")
	preload("res://src/sistemler/hizli_kayit.gd").eylem_kur()
