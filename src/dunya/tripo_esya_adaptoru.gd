## Tripo GLB eşyalarını kimlik üzerinden yükler; dosya yoksa hata vermeden kutu/ikon yedeği döner.
class_name TripoEsyaAdaptoru
extends RefCounted

const GLB_KOK := "res://assets/model/esya/"
const KUTU_OLCEK_VARSAYILAN := Vector3(0.24, 0.20, 0.20)
const IceAktar = preload("res://src/dunya/tripo_ice_aktar.gd")

static var _sahne_onbellek: Dictionary = {}


static func glb_yolu(kimlik: String) -> String:
	var temiz := kimlik.strip_edges().to_lower()
	if temiz.is_empty():
		return ""
	return "%s%s.glb" % [GLB_KOK, temiz]


static func glb_var_mi(kimlik: String) -> bool:
	var yol := glb_yolu(kimlik)
	return not yol.is_empty() and ResourceLoader.exists(yol)


## Eşya kimliği için 3B düğüm kurar. GLB varsa yükler ve normalize eder; yoksa renkli/etiketli kutu döner.
static func olustur(kimlik: String, hedef_boy_ust: float = 0.0, etiket_goster: bool = false) -> Node3D:
	var temiz := kimlik.strip_edges().to_lower()
	var kap := Node3D.new()
	kap.name = "tripo_" + (temiz if not temiz.is_empty() else "esya")
	kap.set_meta(&"esya_kimlik", temiz)

	var yol := glb_yolu(temiz)
	if not yol.is_empty() and ResourceLoader.exists(yol):
		var sahne := _sahne_yukle(yol)
		if sahne != null:
			var model := sahne.instantiate()
			if model is Node3D:
				kap.add_child(model)
				IceAktar.normalize_et(model as Node3D, temiz, hedef_boy_ust)
				kap.set_meta(&"tripo_kaynak", "glb")
				return kap
			if model != null:
				model.queue_free()

	# Dosya yoksa veya yüklenemezse hata vermeden ölçülü kutu yer tutucu üret.
	var ayar := IceAktar.esya_ayari(temiz)
	var boy_y := hedef_boy_ust if hedef_boy_ust > 0.0 else float(ayar.get("hedef_boy_m", KUTU_OLCEK_VARSAYILAN.y))
	var ayak: Array = ayar.get("azami_ayak_m", [])
	var en_x := float(ayak[0]) * 0.72 if ayak.size() >= 2 else KUTU_OLCEK_VARSAYILAN.x
	var derin_z := float(ayak[1]) * 0.72 if ayak.size() >= 2 else KUTU_OLCEK_VARSAYILAN.z
	var renk := Color(String(ayar.get("renk", "#8a6e50")))

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(maxf(0.08, en_x), maxf(0.06, boy_y), maxf(0.08, derin_z))
	mi.mesh = bm
	mi.position.y = bm.size.y * 0.5
	var mat := StandardMaterial3D.new()
	mat.albedo_color = renk
	mat.roughness = 0.85
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	kap.add_child(mi)
	if etiket_goster and not temiz.is_empty():
		var lbl := Label3D.new()
		lbl.text = temiz
		lbl.pixel_size = 0.0026
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.position.y = bm.size.y + 0.08
		kap.add_child(lbl)
	kap.set_meta(&"tripo_kaynak", "yedek_kutu")
	return kap


static func _sahne_yukle(yol: String) -> PackedScene:
	if _sahne_onbellek.has(yol):
		return _sahne_onbellek[yol] as PackedScene
	var res := load(yol) as PackedScene
	_sahne_onbellek[yol] = res
	return res
