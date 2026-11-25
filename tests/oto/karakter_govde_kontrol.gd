## CIL-24 Karakter gövde, omuz, kol ve el eşyası oranı doğrulaması.
extends SceneTree

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("CIL-24 HATA: " + mesaj)


func _initialize() -> void:
	call_deferred("_denetle")


func _denetle() -> void:
	_dogrula(Dunya3B.karakter_adi(&"chr_006", "chr_006", &"koylu") == "cocuk", "chr_006 cocuk'a yonlenmeli")
	_dogrula(Dunya3B.karakter_adi(&"chr_011", "chr_011", &"koylu") == "esnaf", "chr_011 esnaf'a yonlenmeli")
	_dogrula(Dunya3B.karakter_adi(&"haberci", "haberci", &"koylu") == "turkmen_bey_adami", "haberci turkmen_bey_adami'na yonlenmeli")

	var odun := ElEsyasi.olustur("odun")
	_dogrula(odun != null, "el_odun olusturulamadi")
	if odun != null:
		var ob := Dunya3B.boyut(odun)
		_dogrula(ob.x <= 0.41 and ob.y <= 0.36 and ob.z <= 0.27, "el_odun olcusu asimi: %s" % ob)
		odun.free()

	var adlar: Array[String] = []
	for i in range(1, 31):
		var c := "chr_%03d" % i
		if c in ["chr_006", "chr_011"]:
			continue
		adlar.append(c)
	for ek in ["ciftci", "asker", "esnaf", "yasli", "cocuk", "dervis", "turkmen_bey_adami",
			"aydogdu", "ayse_baci", "karaca_usta", "hasan_celebi", "muhafiz", "muhafiz_esi",
			"usta", "denetci", "yusuf", "nogay", "saruca_hatun", "sorhan", "thessra", "miraen",
			"bey", "celep", "cavus", "aktar", "kumasci", "nalbur", "silah_tuccari", "tahsildar",
			"erkek_cirak", "kiz_cirak"]:
		if ResourceLoader.exists("res://assets/model/karakter/%s_yuru.glb" % ek) or ResourceLoader.exists("res://assets/model/karakter/%s.glb" % ek):
			adlar.append(ek)

	var denetlenen := 0
	for ad in adlar:
		var k := Dunya3B.karakter(ad)
		var sks := k.find_children("*", "Skeleton3D", true, false)
		var sk := sks[0] as Skeleton3D if not sks.is_empty() else null
		var dd_arr := k.find_children("*", "DurusDuzeltici", true, false)
		var dd := dd_arr[0] as DurusDuzeltici if not dd_arr.is_empty() else null
		var durum := {"done": false}
		if sk != null and dd != null:
			sk.skeleton_updated.connect(func() -> void:
				if durum.done:
					return
				durum.done = true
				var min_x := float(dd._el_sekli.get("_govde_min_x", 0.0))
				var max_x := float(dd._el_sekli.get("_govde_max_x", 0.0))
				var sk_boy := maxf(0.1, float(dd._el_sekli.get("_boy_sk", 1.0)))
				var ls := sk.get_bone_global_pose(dd._k["LeftArm"])
				var lf := sk.get_bone_global_pose(dd._k["LeftForeArm"])
				var lh := sk.get_bone_global_pose(dd._k["LeftHand"])
				var rs := sk.get_bone_global_pose(dd._k["RightArm"])
				var rf := sk.get_bone_global_pose(dd._k["RightForeArm"])
				var rh := sk.get_bone_global_pose(dd._k["RightHand"])
				var kol_l := (ls.origin.distance_to(lf.origin) + lf.origin.distance_to(lh.origin)) / sk_boy
				var kol_r := (rs.origin.distance_to(rf.origin) + rf.origin.distance_to(rh.origin)) / sk_boy
				var plf := sk.global_transform * lf.origin
				var plh := sk.global_transform * lh.origin
				var prf := sk.global_transform * rf.origin
				var prh := sk.global_transform * rh.origin
				var gap_l := minf(plf.x, plh.x) - (sk.global_transform * Vector3(max_x, 0, 0)).x
				var gap_r := (sk.global_transform * Vector3(min_x, 0, 0)).x - maxf(prf.x, prh.x)
				_dogrula(gap_l >= 0.005, "%s L kol govdeyle kesisiyor: %.3f" % [ad, gap_l])
				_dogrula(gap_r >= 0.005, "%s R kol govdeyle kesisiyor: %.3f" % [ad, gap_r])
				_dogrula(kol_l >= 0.190 and kol_l <= 0.340, "%s L kol orani sinir disi: %.3f" % [ad, kol_l])
				_dogrula(kol_r >= 0.190 and kol_r <= 0.340, "%s R kol orani sinir disi: %.3f" % [ad, kol_r])
			)
		root.add_child(k)
		await process_frame
		await process_frame
		if durum.done:
			denetlenen += 1
		else:
			_dogrula(false, "%s skeleton_updated tetiklenmedi" % ad)
		k.free()

	_dogrula(denetlenen == adlar.size(), "Eksik denetim: %d/%d" % [denetlenen, adlar.size()])
	print("CIL-24 KARAKTER GÖVDE (%d model): GEÇTİ" % denetlenen if _hata == 0 else "CIL-24 KARAKTER GÖVDE: KALDI (%d hata)" % _hata)
	quit(0 if _hata == 0 else 1)
