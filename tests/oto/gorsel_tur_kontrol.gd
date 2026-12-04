extends Node

const PENCERE := Vector2i(1920, 1080)

var _ana: Ana
var _kopru: OyunKoprusu
var _klasor: String = ""
var _satirlar: PackedStringArray = []
var _json_kayit: Array[Dictionary] = []
var _hata := 0


func _ready() -> void:
	get_tree().create_timer(150.0).timeout.connect(func() -> void:
		printerr("GORSEL_TUR: zaman aşımı")
		get_tree().quit(2)
	)
	call_deferred("_calistir")


func _calistir() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("GORSEL_TUR: OyunKoprusu screenshot komutu pencereli mod gerektirir.")
		get_tree().quit(2)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(PENCERE)
	get_viewport().size = PENCERE

	_klasor = OS.get_environment("TUR_KLASOR")
	if _klasor.is_empty():
		var tarih := Time.get_date_string_from_system()
		_klasor = "tests/oto/ekran/%s" % tarih
	var tam_klasor := ProjectSettings.globalize_path("res://" + _klasor) if not _klasor.is_absolute_path() else _klasor
	DirAccess.make_dir_recursive_absolute(tam_klasor)

	_ana = preload("res://src/arayuz/ana.tscn").instantiate() as Ana
	add_child(_ana)
	print("TUR: Ana eklendi, katalog bekleniyor...")
	for _i in 240:
		if _ana.katalog != null and _ana._ekran != null:
			break
		await get_tree().process_frame
	print("TUR: Katalog hazir=%s ekran=%s" % [str(_ana.katalog != null), str(_ana._ekran)])
	if _ana.katalog == null:
		printerr("GORSEL_TUR: Ana katalog yüklenemedi.")
		get_tree().quit(1)
		return

	_kopru = OyunKoprusu.new()
	_kopru.ana = _ana
	_ana.add_child(_kopru)
	await get_tree().process_frame
	print("TUR: OyunKoprusu baglandi.")

	# Tutarlı başlangıç oturumu kur (köylüler + hazır yapılar + kervan günü)
	var ot := Oturum.new(_ana.katalog, 42)
	var y := ot.yonetim
	y.gun = maxi(3, y.a.kervan_araligi - 1) # Kervan günü aktif olsun
	y.akce = 250
	y.kaynaklar.ekle("odun", 30)
	y.kaynaklar.ekle("tas", 25)
	y.kaynaklar.ekle("gida", 40)
	y.kaynaklar.ekle("kereste", 15)
	y.kaynaklar.ekle("kurk", 8)
	_hazir_bina_ekle(y, "kulube", Vector2i(10, 6))
	_hazir_bina_ekle(y, "tarla", Vector2i(6, 10))
	_hazir_bina_ekle(y, "demirhane", Vector2i(14, 10))
	_hazir_bina_ekle(y, "firin", Vector2i(14, 6))
	_hazir_bina_ekle(y, "ambar", Vector2i(6, 6))
	_hazir_bina_ekle(y, "han", Vector2i(10, 14))
	_ek_koylu_ve_ata(y)

	_ana.oturum = ot
	_ana._koye_git()
	print("TUR: _koye_git cagrildi, bekleniyor...")
	for _i in 240:
		if _ana._ekran is KoyEkrani and (_ana._ekran as KoyEkrani).sahne3b != null:
			break
		await get_tree().process_frame
	await _bekle_kare(8)
	print("TUR: KoyEkrani hazir=%s" % str(_ana._ekran))

	var koy := _ana._ekran as KoyEkrani
	if koy == null or koy.sahne3b == null:
		printerr("GORSEL_TUR: KoyEkrani kurulamadı.")
		get_tree().quit(1)
		return

	# Açılış sabah/rehber kartı açıksa kapat ki köy sahnesi görünsün
	if koy._ust_kart != null:
		koy._kart_kapat()
		await _bekle_kare(3)

	# 1a. Köy açılış belirme (pop-in kontrolü)
	koy.sahne3b.faz(&"gunduz", 0.0)
	koy._sahne_arkasi_ayarla("koy_gunduz")
	koy.sahne3b.uzaklik = 13.5
	koy.sahne3b._kamera_yerlestir()
	await _bekle_saniye(0.35)
	await _kare_al("koy_acilis_belirme", "01a_koy_acilis_belirme.png", koy)

	# 1. Köy Sabah (yürüyen köylüler yakın kadraj)
	print("TUR: 01_koy_sabah aliniyor...")
	await _bekle_saniye(1.9)
	await _kare_al("koy_sabah", "01_koy_sabah.png", koy)
	await _bekle_saniye(1.5)
	await _kare_al("koy_sabah_akis", "01b_koy_sabah_akis.png", koy)

	# 2. Köy Akşam
	koy.sahne3b.faz(&"aksam", 0.0)
	await _bekle_saniye(2.2)
	await _kare_al("koy_aksam", "02_koy_aksam.png", koy)

	# 3. Köy Gece
	koy.sahne3b.faz(&"gece", 0.0)
	koy._sahne_arkasi_ayarla("koy_gece")
	await _bekle_saniye(2.2)
	await _kare_al("koy_gece", "03_koy_gece.png", koy)

	# 5. Kervan (2D Ticaret Sekansı + 3B Konak Yeri yakın plan tezgah)
	koy.sahne3b.faz(&"gunduz", 0.0)
	koy._sahne_arkasi_ayarla("koy_gunduz")
	await _bekle_kare(4)
	TuccarAlisverisSekansi.ac(koy)
	await _bekle_kare(6)
	await _kare_al("kervan_ekrani", "05_kervan.png", koy)
	if koy._ust_kart != null:
		koy._kart_kapat()
	await _bekle_kare(3)
	var kervan_node := koy.sahne3b.find_child("kervan_tezgahi", true, false) as Node3D
	var kervan_odak := kervan_node.global_position + Vector3(0.0, 0.72, 0.0) if kervan_node != null else Vector3(3.2, 0.7, 29.2)
	koy.sahne3b.odaklan(kervan_odak, 0.0)
	koy.sahne3b.uzaklik = 3.8
	koy.sahne3b._kamera_yerlestir()
	await _bekle_kare(5)
	await _kare_al("kervan_3b", "05b_kervan_3b_sahne.png", koy)

	# 6. Tezgah (2D Pazar + 3B Tezgah üstü eşyalar yakın plan)
	koy._pazar_ac()
	await _bekle_kare(6)
	await _kare_al("tezgah_ekrani", "06_tezgah.png", koy)
	if koy._ust_kart != null:
		koy._kart_kapat()
	await _bekle_kare(3)
	var tezgah_mallar := koy.sahne3b.find_child("tezgah_mallari", true, false) as Node3D
	var tezgah_odak := tezgah_mallar.global_position + Vector3(0.0, 0.8, 0.0) if tezgah_mallar != null else OlayYapilari._pazar_yeri(koy.sahne3b)
	koy.sahne3b.odaklan(tezgah_odak, 0.0)
	koy.sahne3b.uzaklik = 3.6
	koy.sahne3b._kamera_yerlestir()
	await _bekle_kare(5)
	await _kare_al("tezgah_3b", "06b_tezgah_3b_sahne.png", koy)

	# 4. Kapı Kuyruğu ve Heybe Arama (çoklu ziyaretçi kuyruğu için gün=1)
	y.gun = 1
	_ana._kapiya_git()
	for _i in 300:
		if _ana._ekran is KapiEkrani:
			var ke := _ana._ekran as KapiEkrani
			if not _ana._kapi_yukleniyor and ke.evre in [&"sohbet", &"karar"] and ke.sahne != null and ke.sahne._gelen != null:
				break
		await get_tree().process_frame
	await _bekle_saniye(0.8)
	var kapi := _ana._ekran as KapiEkrani
	if kapi != null:
		await _kare_al("kapi_kuyrugu", "04_kapi_kuyrugu.png", kapi)
		if kapi._gelen != null:
			var ornek_h := Heybe.new()
			ornek_h.ekle("akce", "akce", 1, 6, false)
			ornek_h.ekle("ekmek", "gida", 2, 2, false)
			ornek_h.ekle("bakir", "mal", 5, 1, false)
			ornek_h.ekle("hancer", "mal", 12, 1, true)
			ornek_h.ekle("yuzuk", "mal", 18, 1, true)
			ornek_h.astar_yokla()
			var panel := HeybePaneli.new()
			panel.heybe = ornek_h
			panel.ayarlar = kapi.ayarlar
			panel.gelen_adi = kapi._ad.text
			panel.beyan_metni = "6 akçe, 2 ekmek, 1 bakır"
			panel.position = kapi._dunya.position
			kapi.add_child(panel)
			HeybeKadraji.ac(kapi, panel)
			await _bekle_saniye(1.2)
			await _kare_al("kapi_heybe_arama", "04b_kapi_heybe_arama.png", kapi)
			HeybeKadraji.kapat(kapi, KapiEkrani.KAMERA_KAYMA)
			panel.queue_free()
			await _bekle_kare(4)
	else:
		_hata += 1
		_satirlar.append("HATA: KapiEkrani açılamadı.")

	# Çıktıları yaz
	var txt_yol := tam_klasor.path_join("koylu_durumu.txt")
	var f_txt := FileAccess.open(txt_yol, FileAccess.WRITE)
	if f_txt != null:
		f_txt.store_string("\n".join(_satirlar) + "\n")
		f_txt.close()
	var json_yol := tam_klasor.path_join("koylu_durumu.json")
	var f_json := FileAccess.open(json_yol, FileAccess.WRITE)
	if f_json != null:
		f_json.store_string(JSON.stringify({"kareler": _json_kayit}, "  "))
		f_json.close()

	print("GORSEL_TUR_TAMAM: klasor=%s kare=%d hata=%d" % [tam_klasor, _json_kayit.size(), _hata])
	get_tree().quit(1 if _hata > 0 else 0)


func _hazir_bina_ekle(y: KoyYonetimi, tur: String, _tercih: Vector2i) -> void:
	for b in y.binalar:
		if b.tur == tur:
			b.insa_kalan = 0
			return
	var boy := y.katalog.boyut(tur)
	var secilen_hucre := Vector2i(-1, -1)
	var secilen_dizi: Array[Vector2i] = []
	for yy in y.izgara.boyut.y:
		for xx in y.izgara.boyut.x:
			var aday := Vector2i(xx, yy)
			var dizi: Array[Vector2i] = []
			for dy in boy.y:
				for dx in boy.x:
					dizi.append(aday + Vector2i(dx, dy))
			if bool(y.izgara.yerlesebilir(dizi).get("olur", false)):
				secilen_hucre = aday
				secilen_dizi = dizi
				break
		if secilen_hucre.x >= 0:
			break
	if secilen_hucre.x < 0:
		return
	var nb := KoyBinasi.new()
	nb.id = y.binalar.size() + 10
	nb.tur = tur
	nb.hucre = secilen_hucre
	nb.insa_kalan = 0
	y.binalar.append(nb)
	y.izgara.yerlestir(nb.id, secilen_dizi)


func _ek_koylu_ve_ata(y: KoyYonetimi) -> void:
	var siniflar := [&"ciftci", &"esnaf", &"asker", &"ciftci", &"esnaf"]
	var adlar := ["Demirci Ali", "Tarlacı Veli", "Nöbetçi Kaya", "Fırıncı Ayşe", "Gezgin Hasan"]
	for i in siniflar.size():
		if y.koylular.size() >= 7:
			break
		var k := Koylu.new()
		k.id = 200 + i
		k.ad = adlar[i]
		k.sinif = siniflar[i]
		k.yas_grubu = &"yetiskin"
		k.saglik = 100
		k.moral = 80
		y.koylular.append(k)
	for k in y.koylular:
		if k.is_yeri >= 0:
			continue
		if k.sinif == &"asker":
			k.is_yeri = KoyYonetimi.MUHAFIZ
			continue
		for b in y.binalar:
			if b.hazir() and y.katalog.slot(b.tur) > y.calisanlar(b.id).size() and YasRolleri.atanabilir(k, b.tur):
				k.is_yeri = b.id
				break


func _kare_al(ad: String, dosya_adi: String, ekran: Control) -> void:
	var goreceli := _klasor.path_join(dosya_adi)
	var sonuc := await _kopru.run_command("screenshot", {"yol": goreceli})
	if not sonuc.get("ok", false):
		_hata += 1
		_satirlar.append("HATA screenshot (%s): %s" % [ad, String(sonuc.get("error", ""))])
	var kayit := _telemetri_topla(ad, dosya_adi, ekran)
	_json_kayit.append(kayit)
	_metne_yaz(kayit)


func _telemetri_topla(ad: String, dosya_adi: String, ekran: Control) -> Dictionary:
	var koyluler: Array[Dictionary] = []
	var simulasyon_nufus := _ana.oturum.yonetim.nufus() if _ana.oturum != null else 0
	if ekran is KoyEkrani and (ekran as KoyEkrani).sahne3b != null and (ekran as KoyEkrani).sahne3b.halk_hareketi != null:
		var koy_e := ekran as KoyEkrani
		var hh: KoyHalkHareketi = koy_e.sahne3b.halk_hareketi
		for id in hh.modeller:
			var m: KarakterModel = hh.modeller[id]
			if not is_instance_valid(m):
				continue
			var d: Dictionary = hh._durum.get(id, {})
			var kisi := _ana.oturum.yonetim.koylu(id)
			var k_ad := kisi.ad if kisi != null else str(id)
			var bak_hedef: Vector3 = d.get("bak", m.position + Vector3.FORWARD)
			koyluler.append(_model_ozeti(str(id), k_ad, m, koy_e.sahne3b, bak_hedef))
	elif ekran is KapiEkrani and (ekran as KapiEkrani).sahne != null:
		var kapi_e := ekran as KapiEkrani
		var ks: KapiSahnesi = kapi_e.sahne
		if is_instance_valid(ks._gelen):
			koyluler.append(_model_ozeti("gelen", kapi_e._ad.text, ks._gelen, ks, ks.kamera.position))
		for i in ks._kuyruktakiler.size():
			var q: KarakterModel = ks._kuyruktakiler[i]
			if is_instance_valid(q):
				var hedef: Vector3 = ks.kuyruk_yeri(i - 1) if i > 0 else KapiSahnesi.DURMA
				koyluler.append(_model_ozeti("kuyruk_%d" % i, "Kuyruk %d" % i, q, ks, hedef))

	var tasmalar: Array[Dictionary] = []
	_tasma_tara(ekran, tasmalar)
	var tripo_esya: Array[String] = []
	for tn in get_tree().root.find_children("tripo_*", "Node3D", true, false):
		var nd := tn as Node3D
		if nd.has_meta(&"esya_kimlik") and nd.is_visible_in_tree():
			tripo_esya.append("%s:%s" % [String(nd.get_meta(&"esya_kimlik")), String(nd.get_meta(&"tripo_kaynak", "?"))])
	return {
		"kare": ad,
		"dosya": dosya_adi,
		"simulasyon_nufus": simulasyon_nufus,
		"gorunen_karakter_sayisi": koyluler.size(),
		"koyluler": koyluler,
		"tripo_esya_durumu": tripo_esya,
		"arayuz_tasmalari": tasmalar,
	}


func _model_ozeti(id_str: String, ad_str: String, m: KarakterModel, sahne: Node3D, hedef_bak: Vector3) -> Dictionary:
	var klip := ""
	if is_instance_valid(m._oynatici):
		klip = String(m._oynatici.current_animation)
	var surekli := String(m._duzeltici.surekli) if m._duzeltici != null else ""
	var ileri := (m.global_transform.basis * Vector3.FORWARD).normalized()
	var fark := Vector3(hedef_bak.x - m.global_position.x, 0.0, hedef_bak.z - m.global_position.z)
	var bakis_fark_deg := 0.0
	if fark.length() > 0.05:
		var h_dir := fark.normalized()
		bakis_fark_deg = rad_to_deg(acos(clampf(ileri.x * h_dir.x + ileri.z * h_dir.z, -1.0, 1.0)))
	var ayak_y := _ayak_farki(m, sahne)
	return {
		"id": id_str,
		"ad": ad_str,
		"model": String(m.get_meta("model_adi", m.name)),
		"klip": klip,
		"band": m.hareket_bandi(),
		"surekli": surekli,
		"yaw_deg": snappedf(m.rotation_degrees.y, 0.1),
		"ileri_xz": [snappedf(ileri.x, 0.01), snappedf(ileri.z, 0.01)],
		"bakis_fark_deg": snappedf(bakis_fark_deg, 0.1),
		"konum": [snappedf(m.global_position.x, 0.02), snappedf(m.global_position.y, 0.02), snappedf(m.global_position.z, 0.02)],
		"ayak_y": snappedf(ayak_y, 0.001) if is_finite(ayak_y) else null,
		"gorunurluk": snappedf(m.mevcut_gorunurluk(), 0.02),
	}


func _ayak_farki(m: KarakterModel, sahne: Node3D) -> float:
	var sks := m.find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return INF
	var sk := sks[0] as Skeleton3D
	var en_alt := INF
	for i in sk.get_bone_count():
		var bn := sk.get_bone_name(i).to_lower()
		if "foot" in bn or "toe" in bn:
			var p := sk.global_transform * sk.get_bone_global_pose(i).origin
			var zemin := 0.0
			if sahne.has_method("ayak_zemini_yuksekligi"):
				zemin = float(sahne.call("ayak_zemini_yuksekligi", p))
			en_alt = minf(en_alt, p.y - zemin)
	return en_alt


func _tasma_tara(kok: Node, sonuc: Array[Dictionary]) -> void:
	if not is_instance_valid(kok):
		return
	for c in kok.find_children("*", "Control", true, false):
		var ctrl := c as Control
		if not ctrl.is_visible_in_tree():
			continue
		if ctrl is SubViewportContainer or ctrl.name == &"Ana":
			continue
		var r := ctrl.get_global_rect()
		if r.size.x < 4.0 or r.size.y < 4.0:
			continue
		if r.position.x < -2.0 or r.position.y < -2.0 or r.end.x > float(PENCERE.x) + 2.0 or r.end.y > float(PENCERE.y) + 2.0:
			if sonuc.size() < 20:
				sonuc.append({
					"yol": String(ctrl.get_path()),
					"sinif": ctrl.get_class(),
					"rect": [snappedf(r.position.x, 1), snappedf(r.position.y, 1), snappedf(r.end.x, 1), snappedf(r.end.y, 1)],
				})


func _metne_yaz(kayit: Dictionary) -> void:
	_satirlar.append("=== KARE: %s (%s) ===" % [kayit["kare"], kayit["dosya"]])
	_satirlar.append("Simülasyon nüfusu: %d | Görünen köylü/karakter sayısı: %d" % [kayit["simulasyon_nufus"], kayit["gorunen_karakter_sayisi"]])
	for k in kayit["koyluler"]:
		_satirlar.append("  - [%s] %s (%s) | klip='%s' band='%s' surekli='%s' | yaw=%.1f° ileri=(%.2f, %.2f) bakis_fark=%.1f° | konum=%s | ayak_y=%s | gor=%.2f" % [
			k["id"], k["ad"], k["model"], k["klip"], k["band"], k["surekli"],
			k["yaw_deg"], k["ileri_xz"][0], k["ileri_xz"][1], k["bakis_fark_deg"],
			str(k["konum"]), str(k["ayak_y"]), k["gorunurluk"],
		])
	var esya_listesi: Array = kayit.get("tripo_esya_durumu", [])
	if not esya_listesi.is_empty():
		_satirlar.append("  TRİPO EŞYALAR (%d): %s" % [esya_listesi.size(), ", ".join(esya_listesi)])
	var tasmalar: Array = kayit["arayuz_tasmalari"]
	if not tasmalar.is_empty():
		_satirlar.append("  ARAYÜZ TAŞMALARI (%d):" % tasmalar.size())
		for t in tasmalar:
			_satirlar.append("    * %s (%s): %s" % [t["sinif"], t["yol"], str(t["rect"])])
	_satirlar.append("")


func _bekle_kare(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _bekle_saniye(s: float) -> void:
	await get_tree().create_timer(s).timeout
