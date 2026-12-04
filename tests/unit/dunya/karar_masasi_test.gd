extends Node

var _hata := 0


func _ready() -> void:
	_retarget()
	_masa()
	_belirme()
	_karakter()
	if _hata == 0:
		print("KARAR_MASA_TAMAM")
	get_tree().quit(1 if _hata > 0 else 0)


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("KARAR_MASA_HATA: " + mesaj)


func _iskelet() -> Skeleton3D:
	var sk := Skeleton3D.new()
	var adlar := ["Hips", "Spine", "Spine01", "Spine02", "neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]
	var ebeveyn := [-1, 0, 1, 2, 3, 4, 3, 6, 7, 8, 3, 10, 11, 12, 0, 14, 15, 16, 0, 18, 19, 20]
	for i in adlar.size():
		sk.add_bone(adlar[i])
		sk.set_bone_parent(i, ebeveyn[i])
		var dinlenme := Transform3D.IDENTITY
		dinlenme.origin = Vector3(0, 0.9 if adlar[i] == "Hips" else 0.1, 0)
		sk.set_bone_rest(i, dinlenme)
	return sk


func _retarget() -> void:
	var sk := _iskelet()
	add_child(sk)
	var heybe := TripoRetarget.uygula("res://assets/model/hareket_tripo/ciftci_heybe_uzat.glb", sk, sk, false)
	_dogrula(heybe != null, "heybe_uzat retarget döndü")
	if heybe != null:
		_dogrula(heybe.has_meta(&"retarget"), "retarget işareti")
		_dogrula(TripoRetarget.eslesme_orani(heybe) >= 0.8, "eşleşme en az %80")
		var kalca := false
		var kol := false
		for i in heybe.get_track_count():
			var ad := String(heybe.track_get_path(i).get_concatenated_subnames())
			if ad == "Hips":
				kalca = true
			if ad == "LeftArm":
				kol = true
		_dogrula(kalca and kol, "Hips ve LeftArm izi var")
	var don := TripoRetarget.uygula("res://assets/model/hareket_tripo/ciftci_bas_onde_don.glb", sk, sk, true)
	_dogrula(don != null, "bas_onde_don retarget döndü")
	if don != null:
		for i in don.get_track_count():
			if don.track_get_type(i) != Animation.TYPE_POSITION_3D:
				continue
			if String(don.track_get_path(i).get_concatenated_subnames()) != "Hips":
				continue
			for k in don.track_get_key_count(i):
				var v: Vector3 = don.track_get_key_value(i, k)
				_dogrula(absf(v.x) < 0.02 and absf(v.z) < 0.02, "bas_onde_don kalça XZ sıfır")
				break
	sk.queue_free()


func _masa() -> void:
	var masa := KararMasasi.new()
	add_child(masa)
	for ad in ["DefterYeri", "DamgaKabulYeri", "DamgaRetYeri", "DamgaKislaYeri", "CekmeceYeri", "EsyaAlani", "MuhafizTarafi", "ElBaslangic", "KameraMasa"]:
		_dogrula(masa.get_node_or_null(NodePath(ad)) is Marker3D, ad + " marker")
	_dogrula(masa.get_node_or_null(^"CekmeceYeri/CekmeceKutu") != null, "çekmece kutusu")
	var gelen := Gelen.new()
	gelen.ad_anahtari = "deneme"
	gelen.acilis = "çavdar getirdim"
	gelen.heybe = Heybe.new()
	gelen.heybe.ekle("arpa", "tahil", 1, 1, false)
	gelen.heybe.ekle("yuzuk", "esya", 4, 1, true)
	masa.kur(gelen, PackedStringArray(["kabul", "ret", "rusvet", "ulak_levent"]))
	_dogrula(masa.get_node_or_null(^"DamgaKabulYeri/damga_kabul") != null, "kabul damgası")
	_dogrula(masa.get_node_or_null(^"DamgaKislaYeri/damga_kisla") == null, "olmayan kışla damgası yok")
	_dogrula(masa.get_node_or_null(^"Kese") != null, "rüşvet kesesi")
	_dogrula(masa.get_node_or_null(^"jeton_ulak_levent") != null, "özel karar jetonu")
	masa._isaretli_esya = "arpa"
	masa._satir_isaretle()


func _karakter() -> void:
	if not Dunya3B.model_var_mi("muhafiz_yuru", "karakter"):
		return
	var kisi := Dunya3B.karakter("muhafiz")
	add_child(kisi)
	_dogrula(kisi.hareket_var("heybe_uzat"), "muhafız heybe_uzat klibini taşır")
	_dogrula(kisi.hareket_var("bas_onde_don"), "muhafız bas_onde_don klibini taşır")
	_dogrula(kisi.hareket_var("kavga"), "muhafız kavga klibini taşır")
	kisi.queue_free()


func _belirme() -> void:
	var kutu := MeshInstance3D.new()
	kutu.mesh = BoxMesh.new()
	add_child(kutu)
	Belirme.solarak(kutu, 0.05)
	_dogrula(is_equal_approx(kutu.transparency, 1.0), "hayvan belirmeden önce görünmez")
