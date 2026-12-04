extends Node3D

const KARE := Vector2i(180, 260)
const HAREKETLER := ["yuru", "bekle", "konus", "sevinc", "ofke", "panik", "gergin"]
const DONGULU := ["yuru", "bekle", "konus", "gergin"]
const ZAMAN_ORANLARI := [0.0, 0.33, 0.66, 0.98]

var _kamera: Camera3D
var _cikti_klasor: String = ""
var _rapor: Dictionary = {"karakterler": {}, "bozuk_klipler": [], "ozet": {}}


func _ready() -> void:
	get_tree().create_timer(300.0).timeout.connect(func() -> void:
		printerr("ANIM_ONIZLEME: zaman aşımı")
		get_tree().quit(2)
	)
	call_deferred("_calistir")


func _calistir() -> void:
	var ciz := DisplayServer.get_name() != "headless"
	if ciz:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		DisplayServer.window_set_size(KARE)
		get_viewport().size = KARE
		_sahne_kur()

	var env_klasor := OS.get_environment("ANIM_KLASOR")
	if env_klasor.is_empty():
		var tarih := Time.get_date_string_from_system()
		env_klasor = "tests/oto/ekran/%s/animasyon_onizleme" % tarih
	_cikti_klasor = ProjectSettings.globalize_path("res://" + env_klasor) if not env_klasor.is_absolute_path() else env_klasor
	DirAccess.make_dir_recursive_absolute(_cikti_klasor)

	var karakterler := _karakter_listesi()
	var filtre := OS.get_environment("MODELLER")
	if not filtre.is_empty():
		var secilen := filtre.split(",")
		var suzulen: Array[String] = []
		for k in karakterler:
			if k in secilen:
				suzulen.append(k)
		karakterler = suzulen

	print("ANIM_ONIZLEME başlıyor: %d karakter (ciz=%s)" % [karakterler.size(), str(ciz)])
	var toplam_klip := 0
	var bozuk_sayisi := 0

	for ad in karakterler:
		var k_sonuc := await _karakter_denetle(ad, ciz)
		_rapor["karakterler"][ad] = k_sonuc
		for h in k_sonuc["klipler"]:
			toplam_klip += 1
			var kd: Dictionary = k_sonuc["klipler"][h]
			if not kd["sorunlar"].is_empty():
				bozuk_sayisi += 1
				_rapor["bozuk_klipler"].append({
					"karakter": ad,
					"klip": h,
					"dosya": kd["dosya"],
					"sure": kd["sure"],
					"sorunlar": kd["sorunlar"],
					"notlar": kd["notlar"],
				})

	_rapor["ozet"] = {
		"karakter_sayisi": karakterler.size(),
		"toplam_klip": toplam_klip,
		"bozuk_klip_sayisi": bozuk_sayisi,
	}
	var json_yol := _cikti_klasor.path_join("animasyon_denetimi.json")
	var f := FileAccess.open(json_yol, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_rapor, "  "))
		f.close()
	print("ANIM_ONIZLEME BİTTİ: karakter=%d klip=%d bozuk=%d -> %s" % [
		karakterler.size(), toplam_klip, bozuk_sayisi, json_yol
	])
	get_tree().quit(0)


func _sahne_kur() -> void:
	var ortam := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#2f3642")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.88, 0.88, 0.92)
	env.ambient_light_energy = 1.0
	ortam.environment = env
	add_child(ortam)
	var gunes := DirectionalLight3D.new()
	gunes.rotation_degrees = Vector3(-42, 32, 0)
	gunes.light_energy = 1.3
	add_child(gunes)
	var zemin := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(6, 6)
	zemin.mesh = pm
	var zm := StandardMaterial3D.new()
	zm.albedo_color = Color("#5a4d3c")
	zemin.material_override = zm
	add_child(zemin)
	_kamera = Camera3D.new()
	_kamera.fov = 34.0
	add_child(_kamera)
	_kamera.make_current()


func _karakter_listesi() -> Array[String]:
	var liste: Array[String] = []
	for d in DirAccess.get_files_at("res://assets/model/karakter"):
		var f := d.trim_suffix(".import").trim_suffix(".remap")
		if f.ends_with("_yuru.glb"):
			var ad := f.trim_suffix("_yuru.glb")
			if not ad in liste:
				liste.append(ad)
	liste.sort()
	return liste


func _karakter_denetle(ad: String, ciz: bool) -> Dictionary:
	var yuru_yol := "res://assets/model/karakter/%s_yuru.glb" % ad
	var sonuc := {
		"yuru_glb": yuru_yol,
		"kemik_sayisi": 0,
		"boy_m": 0.0,
		"klipler": {},
	}
	var sahne_res := load(yuru_yol) as PackedScene
	if sahne_res == null:
		sonuc["klipler"]["yuru"] = {
			"dosya": yuru_yol,
			"sure": 0.0,
			"sorunlar": ["yuklenemedi"],
			"notlar": ["_yuru.glb yüklenemedi"],
		}
		return sonuc

	var model := sahne_res.instantiate() as Node3D
	add_child(model)
	await get_tree().process_frame

	var sks := model.find_children("*", "Skeleton3D", true, false)
	var sk: Skeleton3D = sks[0] as Skeleton3D if not sks.is_empty() else null
	var aps := model.find_children("*", "AnimationPlayer", true, false)
	var ap: AnimationPlayer = aps[0] as AnimationPlayer if not aps.is_empty() else null

	if sk == null or ap == null:
		sonuc["klipler"]["yuru"] = {
			"dosya": yuru_yol,
			"sure": 0.0,
			"sorunlar": ["yanlis_iskelet"],
			"notlar": ["Skeleton3D veya AnimationPlayer eksik"],
		}
		model.queue_free()
		await get_tree().process_frame
		return sonuc

	sonuc["kemik_sayisi"] = sk.get_bone_count()
	var kok := ap.get_node_or_null(ap.root_node)
	var yuru_liste := ap.get_animation_list()
	var yuru_anim: Animation = ap.get_animation(yuru_liste[0]) if not yuru_liste.is_empty() else null

	var mevcut_klipler: Array[Dictionary] = []
	if yuru_anim != null:
		mevcut_klipler.append({"hareket": "yuru", "dosya": yuru_yol, "anim": yuru_anim})
	for h in HAREKETLER:
		if h == "yuru":
			continue
		var res_yol := "res://assets/model/hareket/%s_%s.res" % [ad, h]
		if ResourceLoader.exists(res_yol):
			var anim := load(res_yol) as Animation
			if anim != null:
				mevcut_klipler.append({"hareket": h, "dosya": res_yol, "anim": anim})

	var kitap: AnimationLibrary = ap.get_animation_library(&"") if ap.has_animation_library(&"") else AnimationLibrary.new()
	if not ap.has_animation_library(&""):
		ap.add_animation_library(&"", kitap)

	var sayfa: Image = null
	if ciz and not mevcut_klipler.is_empty():
		sayfa = Image.create(KARE.x * ZAMAN_ORANLARI.size() * 2, KARE.y * mevcut_klipler.size(), false, Image.FORMAT_RGB8)
		sayfa.fill(Color.BLACK)

	for row in mevcut_klipler.size():
		var item: Dictionary = mevcut_klipler[row]
		var h: String = item["hareket"]
		var dosya: String = item["dosya"]
		var anim: Animation = (item["anim"] as Animation).duplicate()
		var klip_adi := "denetim_" + h
		if kitap.has_animation(klip_adi):
			kitap.remove_animation(klip_adi)
		kitap.add_animation(klip_adi, anim)

		var analiz := _klip_analiz_et(ap, sk, kok, anim, klip_adi, h)
		sonuc["boy_m"] = maxf(float(sonuc["boy_m"]), float(analiz.get("boy_m", 0.0)))
		sonuc["klipler"][h] = {
			"dosya": dosya,
			"sure": snappedf(anim.length, 0.01),
			"sorunlar": analiz["sorunlar"],
			"notlar": analiz["notlar"],
			"olcum": analiz["olcum"],
		}

		if ciz and sayfa != null:
			var boy_m := clampf(float(analiz.get("boy_m", 1.7)), 0.9, 2.5)
			for yan in 2:
				_kamera_ayarla(yan == 1, boy_m)
				for col in ZAMAN_ORANLARI.size():
					var t: float = anim.length * float(ZAMAN_ORANLARI[col])
					ap.play(klip_adi, 0.0, 1.0)
					ap.seek(t, true)
					sk.force_update_all_bone_transforms()
					await RenderingServer.frame_post_draw
					var img := get_viewport().get_texture().get_image()
					img.resize(KARE.x, KARE.y)
					img.convert(Image.FORMAT_RGB8)
					sayfa.blit_rect(img, Rect2i(Vector2i.ZERO, KARE), Vector2i((yan * ZAMAN_ORANLARI.size() + col) * KARE.x, row * KARE.y))

	if ciz and sayfa != null:
		sayfa.save_jpg(_cikti_klasor.path_join(ad + ".jpg"), 0.82)

	model.queue_free()
	await get_tree().process_frame
	return sonuc


func _kamera_ayarla(yan: bool, boy_m: float) -> void:
	var orta_y := boy_m * 0.5
	var mesafe := maxf(2.6, boy_m * 1.9)
	_kamera.position = Vector3(mesafe, orta_y + 0.1, 0.0) if yan else Vector3(0.0, orta_y + 0.1, mesafe)
	_kamera.look_at(Vector3(0.0, orta_y, 0.0))


func _klip_analiz_et(ap: AnimationPlayer, sk: Skeleton3D, kok: Node, anim: Animation, klip_adi: String, hareket: String) -> Dictionary:
	var sorunlar: Array[String] = []
	var notlar: Array[String] = []

	if anim.length < 0.45:
		sorunlar.append("cok_kisa")
		notlar.append("Süre çok kısa: %.2f sn" % anim.length)

	# 1) İskelet ve iz çözünürlüğü kontrolü
	var toplam_iz := anim.get_track_count()
	var cozulen := 0
	var ilk_sapma_hatasi := false
	for i in toplam_iz:
		var yol := anim.track_get_path(i)
		var dugum := kok.get_node_or_null(NodePath(String(yol.get_concatenated_names()))) if kok != null else null
		if dugum is Skeleton3D:
			var kemik_ad := String(yol.get_concatenated_subnames())
			var kemik := (dugum as Skeleton3D).find_bone(kemik_ad)
			if kemik < 0:
				continue
			cozulen += 1
			if anim.track_get_key_count(i) > 0 and anim.track_get_type(i) == Animation.TYPE_ROTATION_3D:
				var q0 := (anim.track_get_key_value(i, 0) as Quaternion).normalized()
				var qr := (dugum as Skeleton3D).get_bone_rest(kemik).basis.orthonormalized().get_rotation_quaternion()
				var aci := q0.angle_to(qr)
				if (kemik_ad == "Hips" and aci > deg_to_rad(55.0)) or (kemik_ad in ["Spine", "Spine01", "Spine02"] and aci > deg_to_rad(30.0)) or (kemik_ad in ["neck", "Head"] and aci > deg_to_rad(40.0)) or (kemik_ad in ["LeftShoulder", "RightShoulder"] and aci > deg_to_rad(46.0)):
					ilk_sapma_hatasi = true
					notlar.append("İlk kare %s dinlenme sapması %.1f°" % [kemik_ad, rad_to_deg(aci)])
		elif dugum != null:
			cozulen += 1

	var cozulme_orani := float(cozulen) / float(maxi(1, toplam_iz))
	if toplam_iz == 0 or cozulme_orani < 0.80 or ilk_sapma_hatasi:
		sorunlar.append("yanlis_iskelet")
		if cozulme_orani < 0.80:
			notlar.append("İz çözüm oranı düşük: %d/%d (%.0f%%)" % [cozulen, toplam_iz, cozulme_orani * 100.0])

	# 2) Kare örneklemesi (t = 0 .. length)
	var ornek_say := 12
	var boy_m := 1.7
	var min_ayak_y := INF
	var max_ayak_y := -INF
	var min_kalca_xz := Vector2(INF, INF)
	var max_kalca_xz := Vector2(-INF, -INF)
	var min_ayak_z := INF
	var max_ayak_z := -INF
	var min_el_aci := INF
	var max_el_govde_ic := false
	var asiri_uzuv_bukulme := false
	var kemik_donus_degisimi := 0.0
	var bas_poz: Dictionary = {}
	var son_poz: Dictionary = {}
	var onceki_poz: Dictionary = {}

	var bas_idx := _kemik_bul(sk, ["head"])
	var kalca_idx := _kemik_bul(sk, ["hips", "pelvis"])
	var sol_ayak_idx := _kemik_bul(sk, ["leftfoot", "lefttoe"])
	var sag_ayak_idx := _kemik_bul(sk, ["rightfoot", "righttoe"])
	var sol_el_idx := _kemik_bul(sk, ["lefthand"])
	var sag_el_idx := _kemik_bul(sk, ["righthand"])
	var sol_omuz_idx := _kemik_bul(sk, ["leftarm", "leftupperarm"])
	var sag_omuz_idx := _kemik_bul(sk, ["rightarm", "rightupperarm"])
	var bacak_kemikler := _kemikler_bul(sk, ["upleg", "leg", "foot", "forearm", "arm"])

	for s in ornek_say:
		var t := anim.length * float(s) / float(ornek_say - 1)
		ap.play(klip_adi, 0.0, 1.0)
		ap.seek(t, true)
		sk.force_update_all_bone_transforms()

		var bas_p := _kemik_dunya(sk, bas_idx) if bas_idx >= 0 else Vector3(0, 1.7, 0)
		if bas_idx >= 0 and s == 0:
			boy_m = clampf(bas_p.y + 0.12, 0.8, 2.5)
		var kalca_p := _kemik_dunya(sk, kalca_idx) if kalca_idx >= 0 else Vector3(0, 0.9, 0)
		min_kalca_xz = Vector2(minf(min_kalca_xz.x, kalca_p.x), minf(min_kalca_xz.y, kalca_p.z))
		max_kalca_xz = Vector2(maxf(max_kalca_xz.x, kalca_p.x), maxf(max_kalca_xz.y, kalca_p.z))

		for a_idx in [sol_ayak_idx, sag_ayak_idx]:
			if a_idx >= 0:
				var ap_dunya := _kemik_dunya(sk, a_idx)
				min_ayak_y = minf(min_ayak_y, ap_dunya.y)
				max_ayak_y = maxf(max_ayak_y, ap_dunya.y)
				min_ayak_z = minf(min_ayak_z, ap_dunya.z)
				max_ayak_z = maxf(max_ayak_z, ap_dunya.z)

		if sol_el_idx >= 0 and sag_el_idx >= 0:
			var le := _kemik_dunya(sk, sol_el_idx)
			var re := _kemik_dunya(sk, sag_el_idx)
			var aci_oran := le.distance_to(re) / maxf(0.5, boy_m)
			min_el_aci = minf(min_el_aci, aci_oran)
			# Eller gövde merkezine aşırı girmiş mi (kol kırık / içe gömük)
			if Vector2(le.x - kalca_p.x, le.z - kalca_p.z).length() < 0.04 * boy_m and le.y > kalca_p.y + 0.05 and le.y < bas_p.y - 0.1:
				max_el_govde_ic = true
			if Vector2(re.x - kalca_p.x, re.z - kalca_p.z).length() < 0.04 * boy_m and re.y > kalca_p.y + 0.05 and re.y < bas_p.y - 0.1:
				max_el_govde_ic = true

		# Dinlenme pozuna göre aşırı uzuv kırılması
		for b_i in bacak_kemikler:
			var q_pose := sk.get_bone_pose_rotation(b_i).normalized()
			var q_rest := sk.get_bone_rest(b_i).basis.orthonormalized().get_rotation_quaternion()
			var sapma := rad_to_deg(q_pose.angle_to(q_rest))
			if sapma > 142.0:
				asiri_uzuv_bukulme = true

		var anlik_poz := {}
		for b_i in sk.get_bone_count():
			anlik_poz[b_i] = sk.get_bone_pose_rotation(b_i).normalized()
		if s == 0:
			bas_poz = anlik_poz
		if s == ornek_say - 1:
			son_poz = anlik_poz
		if not onceki_poz.is_empty():
			for b_i in anlik_poz:
				kemik_donus_degisimi = maxf(kemik_donus_degisimi, rad_to_deg((anlik_poz[b_i] as Quaternion).angle_to(onceki_poz[b_i])))
		onceki_poz = anlik_poz

	# T-poz kontrolü: kollar hep yanlara açık veya hareket yok
	var t_poz_aci := min_el_aci if is_finite(min_el_aci) else 0.0
	if t_poz_aci > 0.62 or (hareket != "bekle" and kemik_donus_degisimi < 1.2):
		sorunlar.append("t_poz")
		notlar.append("El açıklığı=%.2f*boy, maks kare değişim=%.1f°" % [t_poz_aci, kemik_donus_degisimi])

	# Kol/bacak kırık kontrolü
	if asiri_uzuv_bukulme or max_el_govde_ic:
		sorunlar.append("uzuv_kirik")
		if asiri_uzuv_bukulme:
			notlar.append("Uzuv kemiğinde >142° aşırı bükülme")
		if max_el_govde_ic:
			notlar.append("El/kol gövde ekseni içine giriyor")

	# Kayan kontrolü
	var kalca_kayma := (max_kalca_xz - min_kalca_xz).length()
	var ayak_adim := (max_ayak_z - min_ayak_z) if is_finite(min_ayak_z) else 0.0
	if is_finite(min_ayak_y) and (min_ayak_y > 0.12 or min_ayak_y < -0.12):
		sorunlar.append("kayan")
		notlar.append("Ayak yüksekliği zemin dışı: %.2f m" % min_ayak_y)
	elif hareket != "yuru" and kalca_kayma > 0.22 * boy_m:
		sorunlar.append("kayan")
		notlar.append("Yerinde klipte kök XZ kayması: %.2f m" % kalca_kayma)
	elif hareket == "yuru" and ayak_adim < 0.14:
		sorunlar.append("kayan")
		notlar.append("Yürüme adım açıklığı çok dar: %.2f m" % ayak_adim)

	# Döngü atlama kontrolü
	if hareket in DONGULU and not bas_poz.is_empty() and not son_poz.is_empty():
		var maks_sicrama := 0.0
		for b_i in bas_poz:
			var b_ad := sk.get_bone_name(b_i).to_lower()
			if "finger" in b_ad or "thumb" in b_ad or "index" in b_ad or "middle" in b_ad or "ring" in b_ad or "pinky" in b_ad:
				continue
			maks_sicrama = maxf(maks_sicrama, rad_to_deg((bas_poz[b_i] as Quaternion).angle_to(son_poz[b_i])))
		if maks_sicrama > 24.0:
			sorunlar.append("dongu_atliyor")
			notlar.append("Baş-son döngü sıçraması %.1f°" % maks_sicrama)

	# Tekilleştir
	var tekil_sorun: Array[String] = []
	for s_ad in sorunlar:
		if not s_ad in tekil_sorun:
			tekil_sorun.append(s_ad)

	return {
		"boy_m": boy_m,
		"sorunlar": tekil_sorun,
		"notlar": notlar,
		"olcum": {
			"cozulme": snappedf(cozulme_orani, 0.01),
			"min_ayak_y": snappedf(min_ayak_y, 0.01) if is_finite(min_ayak_y) else null,
			"kalca_kayma": snappedf(kalca_kayma, 0.01),
			"ayak_adim": snappedf(ayak_adim, 0.01),
			"min_el_aci": snappedf(t_poz_aci, 0.01),
		},
	}


func _kemik_bul(sk: Skeleton3D, adaylar: Array[String]) -> int:
	for p in adaylar:
		for i in sk.get_bone_count():
			if p in sk.get_bone_name(i).to_lower():
				return i
	return -1


func _kemikler_bul(sk: Skeleton3D, adaylar: Array[String]) -> Array[int]:
	var s: Array[int] = []
	for i in sk.get_bone_count():
		var ad := sk.get_bone_name(i).to_lower()
		for p in adaylar:
			if ad.ends_with(p):
				s.append(i)
				break
	return s


func _kemik_dunya(sk: Skeleton3D, idx: int) -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(idx).origin
