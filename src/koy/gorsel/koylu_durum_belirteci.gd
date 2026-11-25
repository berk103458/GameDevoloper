# res://src/koy/gorsel/koylu_durum_belirteci.gd
# Kapı Muhafızı — Köydeki Hasta, Aç veya Yorgun Köylüler İçin Baş Üstü 3B Durum Belirteci
class_name KoyluDurumBelirteci
extends RefCounted

const NODE_ADI := &"DurumBelirteci"


static func guncelle(figur: Node3D, koylu: Koylu, gece_mi: bool = false) -> Label3D:
	if figur == null or not is_instance_valid(figur) or koylu == null:
		return null
	var mevcut := figur.get_node_or_null(NodePath(NODE_ADI)) as Label3D
	var metin := ""
	var renk := Color("#E0A354")
	if not gece_mi:
		if KisHastaligi.hasta(koylu):
			metin = "!"
			renk = Color("#D94A38")
		elif koylu.moral <= 30:
			metin = "..."
			renk = Color("#C88A43")
	if metin.is_empty():
		if mevcut != null:
			mevcut.visible = false
		return mevcut
	if mevcut == null:
		mevcut = Label3D.new()
		mevcut.name = NODE_ADI
		mevcut.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		mevcut.no_depth_test = true
		mevcut.font_size = 42
		mevcut.position = Vector3(0.0, 2.05, 0.0)
		figur.add_child(mevcut)
	mevcut.text = metin
	mevcut.modulate = renk
	mevcut.visible = true
	return mevcut
