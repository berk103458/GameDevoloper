extends Node

const TripoEsyaAdaptoru = preload("res://src/dunya/tripo_esya_adaptoru.gd")
const TripoIceAktar = preload("res://src/dunya/tripo_ice_aktar.gd")
const TripoAnimasyonDogrulayici = preload("res://src/dunya/tripo_animasyon_dogrulayici.gd")
const TripoTezgahYerlesimi = preload("res://src/dunya/tripo_tezgah_yerlesimi.gd")

var _hata := 0


func _kontrol(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		printerr("KALDI: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(20.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	# 1. Eksik GLB durumunda hata vermeden kutu yer tutucu üretmeli
	var kutu := TripoEsyaAdaptoru.olustur("olmayan_esya_xyz", 0.25, true)
	_kontrol(kutu != null, "Eksik GLB için düğüm null dönmemeli")
	_kontrol(String(kutu.get_meta(&"tripo_kaynak", "")) == "yedek_kutu", "Eksik GLB kaynağı yedek_kutu olmalı")
	_kontrol(kutu.find_children("*", "MeshInstance3D", true, false).size() >= 1, "Yedek kutu mesh içermeli")
	kutu.free()

	# 2. Normalizasyon: ölçek + X/Z merkez + taban Y=0 + PBR ışık/gölge ayarları
	var sahte := Node3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.0, 4.0, 2.0)
	mi.mesh = bm
	mi.position = Vector3(5.0, 3.0, -4.0)
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.05
	mat.metallic = 1.0
	mi.material_override = mat
	sahte.add_child(mi)
	TripoIceAktar.normalize_et(sahte, "ekmek")
	var aabb := TripoIceAktar._aabb_hesapla(sahte)
	_kontrol(absf(aabb.position.y) < 0.02, "Taban Y=0'a oturmalı (y=%.3f)" % aabb.position.y)
	_kontrol(absf(aabb.get_center().x) < 0.02 and absf(aabb.get_center().z) < 0.02, "X/Z merkezlenmeli")
	_kontrol(aabb.size.y <= 0.16, "Ekmek hedef boyuta ölçeklenmeli (%.3f)" % aabb.size.y)
	var norm_mat := mi.material_override as StandardMaterial3D
	_kontrol(norm_mat.roughness >= 0.349 and norm_mat.metallic <= 0.851, "PBR roughness/metallic sınırlandırılmalı (r=%.3f m=%.3f)" % [norm_mat.roughness, norm_mat.metallic])
	sahte.free()

	# 3. Tripo animasyon iskelet doğrulama: aynı iskelet kabul, farklı iskelet ret
	var ref_sahne := _sahte_iskelet(["Hips", "Spine", "Head"], [-1, 0, 1], ["Hips", "Spine", "Head"])
	var ayni_sahne := _sahte_iskelet(["Hips", "Spine", "Head"], [-1, 0, 1], ["Hips", "Spine", "Head"])
	var farkli_sahne := _sahte_iskelet(["Root", "Spine", "Head"], [-1, 0, 1], ["Root", "Spine", "Head"])
	var r_ok := TripoAnimasyonDogrulayici.dogrula_sahne(ayni_sahne, ref_sahne)
	_kontrol(bool(r_ok.get("uyumlu", false)), "Aynı iskelet uyumlu sayılmalı: %s" % str(r_ok.get("hatalar", [])))
	var r_red := TripoAnimasyonDogrulayici.dogrula_sahne(farkli_sahne, ref_sahne)
	_kontrol(not bool(r_red.get("uyumlu", true)), "Farklı iskelet reddedilmeli")
	ref_sahne.free()
	ayni_sahne.free()
	farkli_sahne.free()

	# 4. Kapı masası + Heybe eşya dizilimi
	var cerceve := Node3D.new()
	var masa := TripoTezgahYerlesimi.kapi_masasi_kur(cerceve)
	_kontrol(masa != null, "Kapı masası kurulmalı")
	var esya_kok := masa.get_node_or_null(NodePath(TripoTezgahYerlesimi.MASA_ESYA_GRUP))
	_kontrol(esya_kok != null, "Kapı masası eşya grubu kurulmalı")
	cerceve.free()

	# 5. Gerçek 27 eşya GLB'si ve 12 Tripo çiftçi hareket GLB'si doğrulaması
	for glb_ad in ["ekmek", "balta", "kece", "yay", "demir", "civi", "tirpan", "yuzuk"]:
		var n := TripoEsyaAdaptoru.olustur(glb_ad)
		_kontrol(n != null and String(n.get_meta(&"tripo_kaynak", "")) == "glb", "%s gerçek GLB yüklenmeli" % glb_ad)
		if n != null:
			n.free()
	for kutu_ad in ["akce", "saman"]:
		var k := TripoEsyaAdaptoru.olustur(kutu_ad)
		_kontrol(k != null and String(k.get_meta(&"tripo_kaynak", "")) == "yedek_kutu", "%s kutu yedeğinde kalmalı" % kutu_ad)
		if k != null:
			k.free()
	var har_ozet := TripoAnimasyonDogrulayici.tumunu_dogrula()
	_kontrol(int(har_ozet.get("toplam", 0)) == 12, "12 Tripo çiftçi klibi bulunmalı (bulunan=%d)" % int(har_ozet.get("toplam", 0)))
	_kontrol(int(har_ozet.get("hatali", 1)) == 0, "Tüm Tripo çiftçi klipleri ciftci_iskelet.glb ile uyumlu olmalı: %s" % str(har_ozet))

	print("TRIPO HATTI TEST: %s" % ("GECTI" if _hata == 0 else "KALDI (%d)" % _hata))
	get_tree().quit(1 if _hata > 0 else 0)


func _sahte_iskelet(kemikler: Array, ebeveynler: Array, izler: Array) -> Node3D:
	var kok := Node3D.new()
	var sk := Skeleton3D.new()
	sk.name = "Skeleton3D"
	kok.add_child(sk)
	for i in kemikler.size():
		sk.add_bone(String(kemikler[i]))
		if int(ebeveynler[i]) >= 0:
			sk.set_bone_parent(i, int(ebeveynler[i]))
	var ap := AnimationPlayer.new()
	kok.add_child(ap)
	var lib := AnimationLibrary.new()
	var a := Animation.new()
	a.length = 1.0
	for b_ad in izler:
		var tr_i := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(tr_i, NodePath("Skeleton3D:" + String(b_ad)))
		a.rotation_track_insert_key(tr_i, 0.0, Quaternion.IDENTITY)
	lib.add_animation(&"klip", a)
	ap.add_animation_library(&"", lib)
	return kok
