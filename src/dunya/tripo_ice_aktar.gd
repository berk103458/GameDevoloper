@tool
## Tripo GLB varlıkları için içe aktarma ve çalışma zamanı normalizasyon ayarları (ölçek, merkez, ışık).
class_name TripoIceAktar
extends EditorScenePostImport

const AYAR_YOLU := "res://data/tripo_esya_ayarlari.json"
static var _ayar_onbellek: Dictionary = {}


func _post_import(scene: Node) -> Object:
	if scene is Node3D:
		var kimlik := get_source_file().get_file().get_basename()
		normalize_et(scene as Node3D, kimlik, 0.0, scene)
	return scene


static func ayarlar() -> Dictionary:
	if _ayar_onbellek.is_empty():
		var metin := FileAccess.get_file_as_string(AYAR_YOLU)
		var veri: Variant = JSON.parse_string(metin)
		_ayar_onbellek = veri if veri is Dictionary else {}
	return _ayar_onbellek


static func esya_ayari(kimlik: String) -> Dictionary:
	var esyalar: Dictionary = ayarlar().get("esyalar", {})
	var kayit: Variant = esyalar.get(kimlik, {})
	return kayit if kayit is Dictionary else {}


## Ölçek, X/Z merkezleme, taban Y=0 oturtma ve PBR ışık/gölge ayarlarını uygular.
static func normalize_et(kok: Node3D, kimlik: String = "", hedef_boy_ust: float = 0.0, sahip: Node = null) -> void:
	if kok == null:
		return
	if kok.get_node_or_null(NodePath("TripoPivot")) != null:
		return
	var kayit := esya_ayari(kimlik)
	var isik_ayari: Dictionary = ayarlar().get("isik_ve_malzeme", {})
	var min_rough := float(isik_ayari.get("min_roughness", 0.35))
	var max_metal := float(isik_ayari.get("max_metallic", 0.85))
	var golge_at := bool(isik_ayari.get("golge_at", true))

	for n in kok.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if golge_at else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat: Material = mi.material_override if mi.material_override != null else mi.get_active_material(0)
		if mat is StandardMaterial3D:
			var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			sm.roughness = clampf(sm.roughness, min_rough, 1.0)
			sm.metallic = clampf(sm.metallic, 0.0, max_metal)
			mi.material_override = sm

	var kutu := _aabb_hesapla(kok)
	if kutu.size.length_squared() < 0.000001:
		return

	var hedef_y := hedef_boy_ust if hedef_boy_ust > 0.0 else float(kayit.get("hedef_boy_m", 0.25))
	var olcek := 1.0
	if hedef_y > 0.0 and kutu.size.y > 0.0001:
		olcek = hedef_y / kutu.size.y
	var ayak: Array = kayit.get("azami_ayak_m", [])
	if ayak.size() >= 2:
		var max_x := float(ayak[0])
		var max_z := float(ayak[1])
		if max_x > 0.0 and kutu.size.x > 0.0001:
			olcek = minf(olcek, max_x / kutu.size.x)
		if max_z > 0.0 and kutu.size.z > 0.0001:
			olcek = minf(olcek, max_z / kutu.size.z)

	var pivot := Node3D.new()
	pivot.name = "TripoPivot"
	var cocuklar := kok.get_children()
	for c in cocuklar:
		kok.remove_child(c)
		if sahip == null:
			c.owner = null
		pivot.add_child(c)
	kok.add_child(pivot)
	if sahip != null:
		pivot.owner = sahip
		for c in cocuklar:
			c.owner = sahip
	pivot.scale = Vector3.ONE * olcek
	pivot.position = Vector3(
		-(kutu.position.x + kutu.size.x * 0.5) * olcek,
		-kutu.position.y * olcek,
		-(kutu.position.z + kutu.size.z * 0.5) * olcek
	)


static func _aabb_hesapla(kok: Node3D) -> AABB:
	var birlesik := AABB()
	var ilk := true
	for n in kok.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var t := _goreceli_transform(mi, kok)
		var a := t * mi.get_aabb()
		birlesik = a if ilk else birlesik.merge(a)
		ilk = false
	return birlesik


static func _goreceli_transform(dugum: Node, kok: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var p: Node = dugum
	while p != null and p != kok and p is Node3D:
		t = (p as Node3D).transform * t
		p = p.get_parent()
	return t
