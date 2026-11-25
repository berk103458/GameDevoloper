# res://src/koy/gorsel/koy_gunluk_canlilik.gd
# Kapı Muhafızı — Dalga 9: Köy Meydanı Gündüz Zanaat / Nöbet / Akşam Ateş Başı Canlılığı
class_name KoyGunlukCanlilik
extends RefCounted


static func meslek_etiketi(k: Koylu, y: KoyYonetimi, faz: StringName) -> String:
	if k == null or y == null:
		return ""
	if faz == &"gece":
		return "[Dinlenme]" if k.is_yeri != KoyYonetimi.MUHAFIZ else "[Gece Nobeti]"
	if faz == &"aksam":
		return "[Ates Basi]" if k.is_yeri != KoyYonetimi.MUHAFIZ else "[Sur Nobeti]"
	if k.is_yeri == KoyYonetimi.MUHAFIZ:
		return "[Nobette]"
	if k.is_yeri >= 0:
		var b := y.bina(k.is_yeri)
		if b != null:
			match b.tur:
				"demirci", "demir_ocagi", "kirec_kuyusu":
					return "[Ocak Basinda]"
				"tarla", "bostan", "degirmen", "firin":
					return "[Harmanda]"
				"sifahane":
					return "[Sifahanede]"
				"agil", "ahir":
					return "[Surude]"
				"nobetci_kulesi", "muhafiz_kislasi":
					return "[Kulede]"
				_:
					return "[Tezgahta]"
	return ""


static func uygula(figur: Node3D, k: Koylu, y: KoyYonetimi, faz: StringName, ates_merkezi: Vector3) -> void:
	if not is_instance_valid(figur) or k == null or y == null:
		return
	var etiket := meslek_etiketi(k, y, faz)
	var lbl := figur.get_node_or_null("DurumBelirteci") as Label3D
	if etiket != "":
		if lbl == null:
			lbl = Label3D.new()
			lbl.name = &"DurumBelirteci"
			lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lbl.no_depth_test = true
			lbl.font_size = 36
			lbl.position = Vector3(0.0, 2.05, 0.0)
			figur.add_child(lbl)
			lbl.visible = false
		if not lbl.visible or lbl.text.begins_with("["):
			lbl.text = etiket
			lbl.modulate = Color(0.90, 0.86, 0.78, 0.85)
			lbl.visible = true
	if faz == &"aksam" and figur.has_method("hareket_bandi") and String(figur.call("hareket_bandi")) == "dur":
		var yon := ates_merkezi - figur.position
		yon.y = 0.0
		if yon.length() > 0.2:
			figur.rotation.y = lerp_angle(figur.rotation.y, atan2(yon.x, yon.z), 0.25)
