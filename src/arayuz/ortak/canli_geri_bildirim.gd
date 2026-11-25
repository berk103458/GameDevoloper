# res://src/arayuz/ortak/canli_geri_bildirim.gd
# Kapı Muhafızı — Yüzen Kaynak/Moral Rozetleri ve Vinyet/Sarsıntı Geri Bildirimi
class_name CanliGeriBildirim
extends RefCounted

const HAREKET_AZALT = preload("res://src/sistemler/hareket_azalt.gd")


static func yuzen_rozet(kok: Control, metin: String, renk: Color = Color(0.878, 0.639, 0.329, 1.000), konum: Vector2 = Vector2(-1, -1)) -> Label:
	if kok == null or not is_instance_valid(kok) or metin.is_empty():
		return null
	var lbl := Label.new()
	lbl.name = "yuzen_rozet"
	lbl.text = metin
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.z_index = 40
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", renk)
	var bas := konum if konum.x >= 0.0 else Vector2(kok.size.x * 0.5 - 60.0, 140.0)
	lbl.position = bas
	kok.add_child(lbl)

	var sure: float = HAREKET_AZALT.sure(0.95)
	if sure <= 0.01 or not kok.is_inside_tree():
		lbl.queue_free()
		return lbl
	var tw := lbl.create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", bas.y - 48.0, sure).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, sure).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(lbl.queue_free)
	return lbl


static func vinyet_ve_sarsinti(kok: Control, renk: Color = Color(0.620, 0.188, 0.141, 1.000)) -> void:
	if kok == null or not is_instance_valid(kok) or not kok.is_inside_tree():
		return
	var sure: float = HAREKET_AZALT.sure(0.32)
	if sure <= 0.01:
		return
	var flash := ColorRect.new()
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(renk.r, renk.g, renk.b, 0.22)
	flash.z_index = 35
	kok.add_child(flash)
	var tw := flash.create_tween()
	tw.tween_property(flash, "color:a", 0.0, sure)
	tw.tween_callback(flash.queue_free)

	var ilk_pos := kok.position
	var tw_s := kok.create_tween()
	tw_s.tween_property(kok, "position", ilk_pos + Vector2(5, 0), 0.05)
	tw_s.tween_property(kok, "position", ilk_pos - Vector2(5, 0), 0.05)
	tw_s.tween_property(kok, "position", ilk_pos, 0.05)
