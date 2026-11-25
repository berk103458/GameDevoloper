# res://src/dunya/kapi_kuyruk_canliligi.gd
# Kapı Muhafızı — Dalga 9: Kapı Kuyruğu Hava Tepkisi ve Meşale Yönelimi
class_name KapiKuyrukCanliligi
extends RefCounted


static func uygula(
	kuyruk: Array[KarakterModel],
	zaman: float,
	soguk_veya_yagis: bool,
	mesale_noktasi: Vector3 = Vector3(-1.4, 1.2, -1.8)
) -> void:
	for i in kuyruk.size():
		var f: KarakterModel = kuyruk[i]
		if not is_instance_valid(f) or f.hareket_bandi() != "dur":
			continue
		if not f.has_meta(&"kuyruk_temel_rot_y"):
			f.set_meta(&"kuyruk_temel_rot_y", f.rotation.y)
		var temel_y := float(f.get_meta(&"kuyruk_temel_rot_y"))
		var faz := float(i) * 1.37
		if soguk_veya_yagis:
			# Soğukta hafif omuz büzme ve meşale yönüne hafifçe dönme (ayak zemini bozulmaz)
			var titreme := sin(zaman * 5.2 + faz) * 0.012 + sin(zaman * 1.9 + faz) * 0.014
			f.rotation.x = clampf(0.022 + titreme, -0.01, 0.038)
			var mesale_yon := mesale_noktasi - f.position
			var hedef_aci := atan2(mesale_yon.x, mesale_yon.z)
			var sapma := clampf(wrapf(hedef_aci - temel_y, -PI, PI) * 0.14, -0.10, 0.10)
			f.rotation.y = temel_y + sapma + sin(zaman * 0.8 + faz) * 0.025
		else:
			f.rotation.x = sin(zaman * 1.1 + faz) * 0.008
			f.rotation.y = temel_y + sin(zaman * 0.65 + faz) * 0.03
