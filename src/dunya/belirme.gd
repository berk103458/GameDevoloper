## Hayvan ve kutu yer tutucular köylü gibi görünmez başlar, kısa bir tween ile belirir.
class_name Belirme
extends RefCounted

const SURE := 0.55


static func solarak(kok: Node, sure: float = SURE) -> void:
	if kok == null or not kok.is_inside_tree():
		return
	var parcalar: Array[GeometryInstance3D] = []
	if kok is GeometryInstance3D:
		parcalar.append(kok)
	for c in kok.find_children("*", "GeometryInstance3D", true, false):
		parcalar.append(c)
	if parcalar.is_empty():
		return
	for p in parcalar:
		p.transparency = 1.0
	var tween := kok.create_tween()
	tween.tween_method(func(gorunen: float) -> void:
		for p in parcalar:
			if is_instance_valid(p):
				p.transparency = 1.0 - gorunen
	, 0.0, 1.0, sure).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
