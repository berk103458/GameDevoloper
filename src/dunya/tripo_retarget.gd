## Tripo ciftci_ kliplerini Meshy iskeletine çalışma zamanında oturtur.
## BoneMap + SkeletonProfileHumanoid ad eşlemesi; poz, dinlenme farkının hedef dinlenmeye çarpımıdır.
class_name TripoRetarget
extends RefCounted

const ORNEK_HZ := 12.0
const KALCA_PROFIL := "Hips"

## Profil kemiği -> kaynak ve hedefte aranacak adlar (önce Tripo, sonra Meshy).
const ADLAR := {
	"Hips": ["Hip", "Hips", "Pelvis"],
	"Spine": ["Waist", "Spine"],
	"Chest": ["Spine01"],
	"UpperChest": ["Spine02"],
	"Neck": ["NeckTwist02", "neck", "Neck"],
	"Head": ["Head"],
	"LeftShoulder": ["L_Clavicle", "LeftShoulder"],
	"LeftUpperArm": ["L_Upperarm", "LeftArm"],
	"LeftLowerArm": ["L_Forearm", "LeftForeArm"],
	"LeftHand": ["L_Hand", "LeftHand"],
	"RightShoulder": ["R_Clavicle", "RightShoulder"],
	"RightUpperArm": ["R_Upperarm", "RightArm"],
	"RightLowerArm": ["R_Forearm", "RightForeArm"],
	"RightHand": ["R_Hand", "RightHand"],
	"LeftUpperLeg": ["L_Thigh", "LeftUpLeg"],
	"LeftLowerLeg": ["L_Calf", "LeftLeg"],
	"LeftFoot": ["L_Foot", "LeftFoot"],
	"LeftToes": ["L_ToeBase", "LeftToeBase"],
	"RightUpperLeg": ["R_Thigh", "RightUpLeg"],
	"RightLowerLeg": ["R_Calf", "RightLeg"],
	"RightFoot": ["R_Foot", "RightFoot"],
	"RightToes": ["R_ToeBase", "RightToeBase"],
}

static var _onbellek: Dictionary = {}


static func harita_kur(iskelet: Skeleton3D) -> BoneMap:
	var profil := SkeletonProfileHumanoid.new()
	var harita := BoneMap.new()
	harita.profile = profil
	for i in profil.bone_size:
		var profil_ad := String(profil.get_bone_name(i))
		var bulunan := _kemik_bul(iskelet, ADLAR.get(profil_ad, []))
		if bulunan != "":
			harita.set_skeleton_bone_name(profil_ad, bulunan)
	return harita


## Hedef iskelet yoluna basılmış klip. Eşik altı da döner; uyarı çağıranındır.
static func uygula(kaynak_yol: String, hedef: Skeleton3D, kok: Node, kalca_xz_sifirla: bool) -> Animation:
	if hedef == null or not ResourceLoader.exists(kaynak_yol):
		return null
	var kaynak_sahne := load(kaynak_yol) as PackedScene
	if kaynak_sahne == null:
		return null
	var kaynak := kaynak_sahne.instantiate()
	var kaynak_iskelet := _iskelet_bul(kaynak)
	var kaynak_anim := _animasyon_bul(kaynak)
	if kaynak_iskelet == null or kaynak_anim == null:
		kaynak.free()
		push_warning("Tripo klip iskelet veya animasyon taşımıyor: %s" % kaynak_yol)
		return null
	var kaynak_harita := harita_kur(kaynak_iskelet)
	var hedef_harita := harita_kur(hedef)
	var ciftler := _ciftler(kaynak_harita, hedef_harita, kaynak_iskelet, hedef)
	var imza := "%s|%s|%s" % [kaynak_yol, _imza(hedef), "1" if kalca_xz_sifirla else "0"]
	var govde: Animation = _onbellek.get(imza)
	if govde == null:
		govde = _pisir(kaynak_anim, kaynak_iskelet, hedef, ciftler, kalca_xz_sifirla)
		_onbellek[imza] = govde
	kaynak.free()
	var anim := govde.duplicate() as Animation
	_yollari_yaz(anim, kok, hedef)
	anim.set_meta(&"retarget", true)
	anim.set_meta(&"eslesen_kemik", ciftler.size())
	anim.set_meta(&"hedef_profil", _profil_say(hedef_harita))
	return anim


static func eslesme_orani(anim: Animation) -> float:
	if anim == null or not anim.has_meta(&"hedef_profil"):
		return 0.0
	var beklenen := float(anim.get_meta(&"hedef_profil"))
	if beklenen <= 0.0:
		return 0.0
	return float(anim.get_meta(&"eslesen_kemik")) / beklenen


static func _ciftler(kaynak: BoneMap, hedef: BoneMap, kaynak_iskelet: Skeleton3D, hedef_iskelet: Skeleton3D) -> Array:
	var ciftler: Array = []
	var profil: SkeletonProfile = kaynak.profile
	if profil == null:
		return ciftler
	for i in profil.bone_size:
		var ad := String(profil.get_bone_name(i))
		var kaynak_ad := String(kaynak.get_skeleton_bone_name(ad))
		var hedef_ad := String(hedef.get_skeleton_bone_name(ad))
		if kaynak_ad == "" or hedef_ad == "":
			continue
		var kaynak_i := kaynak_iskelet.find_bone(kaynak_ad)
		var hedef_i := hedef_iskelet.find_bone(hedef_ad)
		if kaynak_i < 0 or hedef_i < 0:
			continue
		ciftler.append({"profil": ad, "kaynak": kaynak_i, "hedef": hedef_i, "hedef_ad": hedef_ad})
	return ciftler


static func _pisir(kaynak_anim: Animation, kaynak_iskelet: Skeleton3D, hedef: Skeleton3D, ciftler: Array, kalca_xz_sifirla: bool) -> Animation:
	var anim := Animation.new()
	anim.length = maxf(kaynak_anim.length, 0.05)
	var izler := {}
	for c in ciftler:
		var rot := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(rot, NodePath(":%s" % c["hedef_ad"]))
		anim.track_set_interpolation_type(rot, Animation.INTERPOLATION_LINEAR)
		izler[c["hedef"]] = {"rot": rot}
		if c["profil"] == KALCA_PROFIL:
			var pos := anim.add_track(Animation.TYPE_POSITION_3D)
			anim.track_set_path(pos, NodePath(":%s" % c["hedef_ad"]))
			anim.track_set_interpolation_type(pos, Animation.INTERPOLATION_LINEAR)
			izler[c["hedef"]]["pos"] = pos
	var adim := 1.0 / ORNEK_HZ
	var t := 0.0
	while t <= anim.length + 0.0001:
		var an := minf(t, kaynak_anim.length)
		_ornek_yaz(anim, hedef, ciftler, kaynak_iskelet, _yereller(kaynak_iskelet, kaynak_anim, an), izler, an, kalca_xz_sifirla)
		t += adim
	return anim


## Yerel fark: hedef dinlenme * (kaynak dinlenme^-1 * kaynak poz). Kalça Y korunur.
static func _ornek_yaz(anim: Animation, hedef: Skeleton3D, ciftler: Array, kaynak_iskelet: Skeleton3D, kaynak_yerel: Array, izler: Dictionary, zaman: float, kalca_xz_sifirla: bool) -> void:
	for c in ciftler:
		var hi: int = c["hedef"]
		var ki: int = c["kaynak"]
		var kaynak_dinlenme := kaynak_iskelet.get_bone_rest(ki)
		var hedef_dinlenme := hedef.get_bone_rest(hi)
		var kaynak_poz: Transform3D = kaynak_yerel[ki]
		var fark: Transform3D = kaynak_dinlenme.affine_inverse() * kaynak_poz
		var sonuc: Transform3D = hedef_dinlenme * fark
		if c["profil"] == KALCA_PROFIL:
			var kayma: Vector3 = (sonuc.origin - hedef_dinlenme.origin) * _kalca_orani(hedef, hi, kaynak_iskelet, ki)
			if kalca_xz_sifirla:
				kayma.x = 0.0
				kayma.z = 0.0
			sonuc.origin = hedef_dinlenme.origin + kayma
		else:
			sonuc.origin = hedef_dinlenme.origin
		var iz: Dictionary = izler[hi]
		anim.rotation_track_insert_key(iz["rot"], zaman, sonuc.basis.get_rotation_quaternion())
		if iz.has("pos"):
			anim.position_track_insert_key(iz["pos"], zaman, sonuc.origin)


static func _kalca_orani(hedef: Skeleton3D, hedef_i: int, kaynak: Skeleton3D, kaynak_i: int) -> float:
	var hedef_y := absf(hedef.get_bone_global_rest(hedef_i).origin.y)
	var kaynak_y := absf(kaynak.get_bone_global_rest(kaynak_i).origin.y)
	if hedef_y < 0.05 or kaynak_y < 0.05:
		return 1.0
	return clampf(hedef_y / kaynak_y, 0.4, 2.5)


static func _yereller(iskelet: Skeleton3D, anim: Animation, zaman: float) -> Array[Transform3D]:
	var n := iskelet.get_bone_count()
	var yerel: Array[Transform3D] = []
	yerel.resize(n)
	for i in n:
		yerel[i] = iskelet.get_bone_rest(i)
	for iz in anim.get_track_count():
		var yol := anim.track_get_path(iz)
		var ad := String(yol.get_concatenated_subnames())
		if ad == "":
			ad = String(yol.get_name(yol.get_name_count() - 1)) if yol.get_name_count() > 0 else ""
		var i := iskelet.find_bone(ad)
		if i < 0:
			continue
		var deger: Variant = _ornek_deger(anim, iz, zaman)
		if deger == null:
			continue
		var tip := anim.track_get_type(iz)
		if tip == Animation.TYPE_ROTATION_3D:
			yerel[i].basis = Basis(deger as Quaternion)
		elif tip == Animation.TYPE_POSITION_3D:
			yerel[i].origin = deger as Vector3
	return yerel


static func _ornek_deger(anim: Animation, iz: int, zaman: float) -> Variant:
	var sayi := anim.track_get_key_count(iz)
	if sayi <= 0:
		return null
	if zaman <= anim.track_get_key_time(iz, 0):
		return anim.track_get_key_value(iz, 0)
	for i in sayi - 1:
		var t0 := anim.track_get_key_time(iz, i)
		var t1 := anim.track_get_key_time(iz, i + 1)
		if zaman > t1:
			continue
		var pay := t1 - t0
		var w := 0.0 if pay <= 0.00001 else (zaman - t0) / pay
		var a: Variant = anim.track_get_key_value(iz, i)
		var b: Variant = anim.track_get_key_value(iz, i + 1)
		if anim.track_get_type(iz) == Animation.TYPE_ROTATION_3D:
			return (a as Quaternion).slerp(b as Quaternion, w)
		return (a as Vector3).lerp(b as Vector3, w)
	return anim.track_get_key_value(iz, sayi - 1)


static func _yollari_yaz(anim: Animation, kok: Node, hedef: Skeleton3D) -> void:
	var onek := ""
	if kok != null and kok != hedef:
		onek = str(kok.get_path_to(hedef))
	for iz in anim.get_track_count():
		var yol := anim.track_get_path(iz)
		var ad := String(yol.get_concatenated_subnames())
		anim.track_set_path(iz, NodePath("%s:%s" % [onek, ad]))


static func _iskelet_bul(kok: Node) -> Skeleton3D:
	if kok is Skeleton3D:
		return kok
	var bulunan := kok.find_children("*", "Skeleton3D", true, false)
	if bulunan.is_empty():
		return null
	return bulunan[0] as Skeleton3D


static func _animasyon_bul(kok: Node) -> Animation:
	var bulunan := kok.find_children("*", "AnimationPlayer", true, false)
	if bulunan.is_empty():
		return null
	var oynatici := bulunan[0] as AnimationPlayer
	if oynatici == null:
		return null
	var liste := oynatici.get_animation_list()
	if liste.is_empty():
		return null
	return oynatici.get_animation(liste[0])


static func _kemik_bul(iskelet: Skeleton3D, adaylar: Array) -> String:
	for aday in adaylar:
		if iskelet.find_bone(String(aday)) >= 0:
			return String(aday)
	return ""


static func _profil_say(harita: BoneMap) -> int:
	var profil: SkeletonProfile = harita.profile
	if profil == null:
		return 0
	var n := 0
	for i in profil.bone_size:
		if String(harita.get_skeleton_bone_name(profil.get_bone_name(i))) != "":
			n += 1
	return n


static func _imza(iskelet: Skeleton3D) -> String:
	var parcalar: PackedStringArray = []
	for i in iskelet.get_bone_count():
		parcalar.append(iskelet.get_bone_name(i))
	return "|".join(parcalar)
