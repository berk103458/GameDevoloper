## Karar masası: damga, kese, harç ve elkoy aynı karar kimliğiyle kapıya döner.
## Damga ve kese yolları yalnız data/karar_masasi.json içindedir. Çekmece ayrı model değildir.
class_name KararMasasi
extends Node3D

signal karar_kesinlesti(kimlik: String)
signal celiski_bulundu(soru: String, cevap: String)

const AYAR_YOLU := "res://data/karar_masasi.json"
const MARKERLAR: PackedStringArray = [
	"DefterYeri", "DamgaKabulYeri", "DamgaRetYeri", "DamgaKislaYeri",
	"CekmeceYeri", "EsyaAlani", "MuhafizTarafi", "ElBaslangic", "KameraMasa",
]
const YERLER := {
	"DefterYeri": Vector3(0.0, 0.04, 0.0),
	"DamgaKabulYeri": Vector3(-0.28, 0.04, 0.18),
	"DamgaRetYeri": Vector3(0.28, 0.04, 0.18),
	"DamgaKislaYeri": Vector3(0.0, 0.04, 0.28),
	"CekmeceYeri": Vector3(0.34, -0.02, 0.22),
	"EsyaAlani": Vector3(0.0, 0.04, -0.28),
	"MuhafizTarafi": Vector3(-0.34, 0.04, -0.05),
	"ElBaslangic": Vector3(0.45, 0.22, 0.35),
	"KameraMasa": Vector3(0.0, 0.95, 0.72),
}
const DAMGA_KIMLIK := {
	"DamgaKabulYeri": "kabul",
	"DamgaRetYeri": "ret",
	"DamgaKislaYeri": "kisla",
}
const CELISKI := {
	"çavdar": ["arpa", "bugday", "buğday"],
	"cavdar": ["arpa", "bugday", "buğday"],
	"arpa": ["cavdar", "çavdar", "bugday"],
	"buğday": ["arpa", "cavdar"],
	"bugday": ["arpa", "cavdar"],
}

var _ayar: Dictionary = {}
var _secenekler := PackedStringArray()
var _gelen: Gelen
var _kilitli := false
var _acik := false
var _cekmece: MeshInstance3D
var _cekmece_kapali := Vector3.ZERO
var _el: Node3D
var _el_bas := Vector3.ZERO
var _tasinan: Node3D
var _tasinan_tur := ""
var _tasinan_id := ""
var _tasinan_yeri := Vector3.ZERO
var _sayfa := 0
var _sayfalar: Array[String] = []
var _sol: Label3D
var _alt: Label3D
var _sayfa_yuz: MeshInstance3D
var _isaretli_satir := -1
var _isaretli_esya := ""
var _arandi := false


func _ready() -> void:
	_ayar = _ayari_oku()
	position = Vector3(1.15, 0.72, 0.15)
	_sahneyi_kur()
	_defteri_kur()
	_cekmeceyi_kur()
	_eli_kur()


func kur(gelen: Gelen, secenekler: PackedStringArray) -> void:
	_gelen = gelen
	_secenekler = secenekler
	_kilitli = false
	_arandi = false
	_isaretli_satir = -1
	_isaretli_esya = ""
	_sayfalari_yaz()
	_damgalari_kur()
	_esyayi_yay()
	_keseyi_kur()
	_akceyi_kur()


func acik_mi() -> bool:
	return _acik


func ac() -> void:
	_acik = true
	visible = true


func kapat() -> void:
	_acik = false


func kilitle() -> void:
	_kilitli = true


func kilitli_mi() -> bool:
	return _kilitli


func notlari_ekle(satirlar: PackedStringArray) -> void:
	for satir in satirlar:
		if not satir.is_empty():
			_sayfalar.append(satir)
	_sayfayi_goster()


func kamera_pozu() -> Dictionary:
	var yer := _marker("KameraMasa")
	var bakis := _marker("DefterYeri")
	return {"konum": yer.global_position, "bakis": bakis.global_position}


func _unhandled_input(olay: InputEvent) -> void:
	if not _acik or _kilitli:
		return
	var kamera := get_viewport().get_camera_3d()
	if kamera == null:
		return
	if olay is InputEventMouseButton and olay.button_index == MOUSE_BUTTON_LEFT:
		var vurus := _isima(kamera, olay.position)
		if olay.pressed:
			_tut(vurus)
		else:
			_birak(vurus)
		if olay.pressed:
			get_viewport().set_input_as_handled()
	elif olay is InputEventMouseMotion and _tasinan != null:
		_surukle(kamera, olay.position)


func _sahneyi_kur() -> void:
	var yol := String(_ayar.get("sahne", ""))
	if not yol.is_empty() and ResourceLoader.exists(yol):
		var sahne := load(yol) as PackedScene
		if sahne != null:
			var ornek := sahne.instantiate()
			ornek.name = "masa_gorsel"
			add_child(ornek)
	for ad in MARKERLAR:
		if get_node_or_null(NodePath(ad)) != null:
			continue
		var yer := Marker3D.new()
		yer.name = ad
		yer.position = YERLER[ad]
		add_child(yer)
	if get_node_or_null(^"masa_govde") == null and get_node_or_null(^"masa_gorsel") == null:
		var govde := MeshInstance3D.new()
		govde.name = "masa_govde"
		var kutu := BoxMesh.new()
		kutu.size = Vector3(1.15, 0.08, 0.72)
		govde.mesh = kutu
		govde.material_override = Dunya3B.duz_malzeme(Color("#6a4a2c"))
		add_child(govde)


func _defteri_kur() -> void:
	var yer := _marker("DefterYeri")
	_sayfa_yuz = MeshInstance3D.new()
	var sayfa := BoxMesh.new()
	sayfa.size = Vector3(0.34, 0.01, 0.24)
	_sayfa_yuz.mesh = sayfa
	_sayfa_yuz.material_override = Dunya3B.duz_malzeme(Color("#efe6d2"))
	yer.add_child(_sayfa_yuz)
	_sol = _yazi(yer, Vector3(-0.08, 0.02, 0.0))
	_alt = _yazi(yer, Vector3(0.08, 0.02, 0.06))
	_alt.text = "Karar yeri"


func _yazi(yer: Node3D, konum: Vector3) -> Label3D:
	var yazi := Label3D.new()
	yazi.position = konum
	yazi.font_size = 24
	yazi.pixel_size = 0.0012
	yazi.width = 140.0
	yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yazi.modulate = Color("#2a2118")
	yazi.rotation_degrees.x = -70.0
	yer.add_child(yazi)
	return yazi


func _cekmeceyi_kur() -> void:
	var yer := _marker("CekmeceYeri")
	_cekmece = MeshInstance3D.new()
	_cekmece.name = "CekmeceKutu"
	var kutu := BoxMesh.new()
	kutu.size = Vector3(0.22, 0.06, 0.16)
	_cekmece.mesh = kutu
	_cekmece.material_override = Dunya3B.duz_malzeme(Color("#4e3422"))
	yer.add_child(_cekmece)
	_cekmece_kapali = _cekmece.position


func _eli_kur() -> void:
	var yer := _marker("ElBaslangic")
	_el = _model(String(_ayar.get("el", "")), Color("#d7b899"), Vector3(0.08, 0.04, 0.14))
	_el.name = "El"
	add_child(_el)
	_el.global_position = yer.global_position
	_el_bas = _el.position


func _damgalari_kur() -> void:
	for yer_ad in DAMGA_KIMLIK:
		var kimlik: String = DAMGA_KIMLIK[yer_ad]
		var eski := _marker(yer_ad).get_node_or_null(NodePath("damga_" + kimlik))
		if eski != null:
			eski.free()
		var karar_adi := kimlik
		if kimlik == "ret":
			karar_adi = ""
			for aday in ["ret", "gonullu_ret", "zorunlu_ret"]:
				if _secenekler.has(aday):
					karar_adi = aday
					break
		if karar_adi.is_empty() or (kimlik != "ret" and not _secenekler.has(kimlik)):
			continue
		var anahtar := "damga_" + kimlik
		var damga := _model(String(_ayar.get(anahtar, "")), _damga_rengi(kimlik), Vector3(0.06, 0.08, 0.06))
		damga.name = "damga_" + kimlik
		damga.set_meta(&"karar", karar_adi)
		damga.set_meta(&"tur", "damga")
		_marker(yer_ad).add_child(damga)
	_jetonlari_kur()


func _jetonlari_kur() -> void:
	var eskiler: Array[Node] = []
	for cocuk in get_children():
		if String(cocuk.name).begins_with("jeton_"):
			eskiler.append(cocuk)
	for cocuk in eskiler:
		cocuk.free()
	var sira := 0
	for kimlik in _secenekler:
		if kimlik in ["kabul", "ret", "gonullu_ret", "zorunlu_ret", "kisla", "rusvet", "harc", "elkoy"]:
			continue
		var jeton := _model("", Color("#d9c7a2"), Vector3(0.07, 0.015, 0.045))
		jeton.name = "jeton_%s" % kimlik
		jeton.position = _marker("DamgaKislaYeri").position + Vector3(-0.12 + float(sira) * 0.09, 0.08, 0.1)
		jeton.set_meta(&"tur", "jeton")
		jeton.set_meta(&"karar", kimlik)
		add_child(jeton)
		var yazi := Label3D.new()
		yazi.text = kimlik
		yazi.font_size = 18
		yazi.pixel_size = 0.001
		yazi.position.y = 0.02
		jeton.add_child(yazi)
		sira += 1


func _damga_rengi(kimlik: String) -> Color:
	match kimlik:
		"kabul": return Color("#2f6b3a")
		"kisla": return Color("#6b2f2f")
		_: return Color("#8a3a2a")


func _esyayi_yay() -> void:
	var alan := _marker("EsyaAlani")
	for cocuk in alan.get_children():
		if String(cocuk.name).begins_with("esya_"):
			cocuk.queue_free()
	if _gelen == null or _gelen.heybe == null:
		return
	var i := 0
	for e in _gelen.heybe.gorunenler():
		if i >= 5:
			break
		_esya_koy(alan, String(e.get("id", "")), i, bool(e.get("kesfedildi", false)))
		i += 1
	for e in _gelen.heybe.esyalar:
		if not bool(e.get("gizli", false)) or bool(e.get("kesfedildi", false)):
			continue
		var sis := MeshInstance3D.new()
		sis.name = "sislik_%s" % String(e.get("id", "gizli"))
		var kure := SphereMesh.new()
		kure.radius = 0.035
		sis.mesh = kure
		sis.position = Vector3(0.16, 0.04, -0.04 * float(i))
		sis.material_override = Dunya3B.duz_malzeme(Color("#7a6848"))
		sis.set_meta(&"tur", "sislik")
		sis.set_meta(&"esya", String(e.get("id", "")))
		alan.add_child(sis)


func _esya_koy(alan: Node3D, kimlik: String, sira: int, bulundu: bool) -> void:
	if kimlik.is_empty():
		return
	var esya := TripoEsyaAdaptoru.olustur(kimlik, 0.12, true)
	esya.name = "esya_%d" % sira
	esya.position = Vector3(-0.16 + float(sira) * 0.08, 0.05, 0.0)
	esya.set_meta(&"tur", "esya")
	esya.set_meta(&"esya", kimlik)
	esya.set_meta(&"bulundu", bulundu)
	alan.add_child(esya)
	_golge(esya)


func _keseyi_kur() -> void:
	var eski := get_node_or_null(^"Kese")
	if eski != null:
		eski.queue_free()
	if not _secenekler.has("rusvet"):
		return
	var kese := _model(String(_ayar.get("kese", "")), Color("#8d6a3a"), Vector3(0.09, 0.1, 0.07))
	kese.name = "Kese"
	kese.position = _marker("EsyaAlani").position + Vector3(0.22, 0.06, 0.0)
	kese.set_meta(&"tur", "kese")
	add_child(kese)
	_golge(kese)


func _akceyi_kur() -> void:
	var eski := get_node_or_null(^"Akce")
	if eski != null:
		eski.queue_free()
	if not _secenekler.has("harc") or _gelen == null or _gelen.heybe == null:
		return
	if _gelen.heybe.beyan_akce() <= 0:
		return
	var akce := _model("", Color("#e0b44a"), Vector3(0.06, 0.02, 0.06))
	akce.name = "Akce"
	akce.position = _marker("EsyaAlani").position + Vector3(0.22, 0.05, 0.12)
	akce.set_meta(&"tur", "akce")
	add_child(akce)
	_golge(akce)


func _sayfalari_yaz() -> void:
	_sayfalar = []
	if _gelen == null:
		_sayfalar.append("Bu sayfa boş. Notu Muharrir yazacak.")
	else:
		var ad := _gelen.ad_anahtari if not _gelen.ad_anahtari.is_empty() else String(_gelen.id)
		_sayfalar.append("Ad: %s\nKöken: %s\nSöz: %s" % [ad, String(_gelen.sinif), _gelen.acilis if not _gelen.acilis.is_empty() else _gelen.giris_anahtari])
		var profil := _gelen.chr_sorgusu() as ChrSorgusu
		var notu := ""
		if profil != null and profil.karakter != null:
			notu = profil.karakter.defter_notu
		if notu.is_empty():
			notu = "Bu sayfa boş. Notu Muharrir yazacak."
		_sayfalar.append(notu)
		if profil != null and profil.karakter != null:
			for satir in profil.karakter.celiski_satirlari:
				_sayfalar.append(String(satir))
	_sayfa = 0
	_sayfayi_goster()


func _sayfayi_goster() -> void:
	if _sayfalar.is_empty() or _sol == null:
		return
	_sol.text = _sayfalar[_sayfa]


func _sayfa_cevir(yon: int) -> void:
	if _sayfalar.size() < 2:
		return
	_sayfa = posmod(_sayfa + yon, _sayfalar.size())
	if _sayfa_yuz != null:
		var tween := create_tween()
		tween.tween_property(_sayfa_yuz, "rotation:y", deg_to_rad(18.0 * float(yon)), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(_sayfayi_goster)
		tween.tween_property(_sayfa_yuz, "rotation:y", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		_sayfayi_goster()


func _tut(vurus: Dictionary) -> void:
	var hedef: Node3D = vurus.get("dugum")
	if hedef == null:
		return
	var tur := String(hedef.get_meta(&"tur", ""))
	if tur == "sislik":
		_sislik_ac(hedef)
		return
	if tur == "damga" or tur == "kese" or tur == "akce" or tur == "esya" or tur == "jeton":
		_tasinan = hedef
		_tasinan_tur = tur
		_tasinan_id = String(hedef.get_meta(&"esya", hedef.get_meta(&"karar", "")))
		_tasinan_yeri = hedef.global_position
		return
	if hedef == _marker("DefterYeri") or hedef.get_parent() == _marker("DefterYeri"):
		_satir_isaretle()
		_sayfa_cevir(1 if vurus.get("konum", Vector3.ZERO).x > _marker("DefterYeri").global_position.x else -1)


func _sislik_ac(sis: Node3D) -> void:
	if _gelen == null or _gelen.heybe == null or _arandi:
		return
	_arandi = true
	var cikan := _gelen.heybe.astar_yokla()
	sis.queue_free()
	var alan := _marker("EsyaAlani")
	var i := 0
	for e in cikan:
		_esya_koy(alan, String(e.get("id", "")), 6 + i, true)
		var yeni := alan.get_node_or_null(NodePath("esya_%d" % (6 + i))) as Node3D
		if yeni != null:
			_yerles(yeni, yeni.position)
		i += 1


func _surukle(kamera: Camera3D, fare: Vector2) -> void:
	if _tasinan == null:
		return
	var duzlem := Plane(Vector3.UP, _marker("DefterYeri").global_position.y)
	var vurus: Variant = duzlem.intersects_ray(kamera.project_ray_origin(fare), kamera.project_ray_normal(fare))
	if vurus == null:
		return
	_tasinan.global_position = vurus


func _birak(vurus: Dictionary) -> void:
	if _tasinan == null:
		return
	var hedef: Node3D = vurus.get("dugum")
	var karar := ""
	if _tasinan_tur == "damga":
		var defterde := hedef == _marker("DefterYeri") or (hedef != null and _marker("DefterYeri").is_ancestor_of(hedef))
		if defterde:
			karar = String(_tasinan.get_meta(&"karar", ""))
	elif _tasinan_tur == "kese" and _yakin("CekmeceYeri"):
		_cekmece_ac()
		karar = "rusvet" if _secenekler.has("rusvet") else ""
	elif _tasinan_tur == "akce" and _yakin("MuhafizTarafi") and _secenekler.has("harc"):
		karar = "harc"
	elif _tasinan_tur == "jeton":
		var defterde := hedef == _marker("DefterYeri") or (hedef != null and _marker("DefterYeri").is_ancestor_of(hedef))
		if defterde:
			karar = String(_tasinan.get_meta(&"karar", ""))
	elif _tasinan_tur == "esya":
		_isaretli_esya = _tasinan_id
		_celiski_dene()
		if _yakin("MuhafizTarafi") and _secenekler.has("elkoy"):
			karar = "elkoy"
	var birakilan := _tasinan
	_tasinan = null
	if karar.is_empty():
		_yerles(birakilan, _tasinan_yeri)
		return
	if _tasinan_tur == "damga":
		_damga_vur(birakilan, karar)
	else:
		_yerles(birakilan, birakilan.global_position)
		_kesinlestir(karar)


func _damga_vur(damga: Node3D, karar: String) -> void:
	_kilitli = true
	var yer := _marker("DefterYeri")
	var el_yukari: Vector3 = _el_bas + Vector3(0.0, 0.22, -0.08)
	var vurus: Vector3 = to_local(yer.global_position) + Vector3(0.06, 0.08, 0.0)
	var olcek := damga.scale
	var tween := create_tween()
	tween.tween_property(_el, "position", el_yukari, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.1)
	tween.tween_property(_el, "position", vurus, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_vurus_izi.bind(damga, yer))
	tween.tween_property(damga, "scale", olcek * Vector3(1.12, 0.72, 1.12), 0.05)
	tween.tween_property(damga, "scale", olcek, 0.1)
	tween.tween_property(_el, "position", _el_bas, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_kesinlestir.bind(karar))


func _vurus_izi(damga: Node3D, yer: Node3D) -> void:
	var iz := MeshInstance3D.new()
	var pul := BoxMesh.new()
	pul.size = Vector3(0.05, 0.002, 0.05)
	iz.mesh = pul
	iz.position = yer.to_local(damga.global_position)
	iz.position.y = 0.02
	iz.rotation.y = randf_range(-0.2, 0.2)
	iz.material_override = Dunya3B.duz_malzeme(Color("#1a1a1a"))
	yer.add_child(iz)
	_ses()
	var kamera := get_viewport().get_camera_3d()
	if kamera == null:
		return
	var eski := kamera.position
	var sars := create_tween()
	sars.tween_property(kamera, "position", eski + Vector3(0.015, -0.01, 0.01), 0.04)
	sars.tween_property(kamera, "position", eski, 0.08)


func _cekmece_ac() -> void:
	if _cekmece == null:
		return
	var tween := create_tween()
	tween.tween_property(_cekmece, "position", _cekmece_kapali + Vector3(0.0, 0.0, 0.12), 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _kesinlestir(karar: String) -> void:
	if karar.is_empty():
		return
	_kilitli = true
	karar_kesinlesti.emit(karar)


func _yerles(dugum: Node3D, konum: Vector3) -> void:
	if not is_instance_valid(dugum):
		return
	var tween := create_tween()
	tween.tween_property(dugum, "global_position", konum + Vector3(0.0, 0.03, 0.0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(dugum, "global_position", konum, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _satir_isaretle() -> void:
	_isaretli_satir = _sayfa
	if _sol != null:
		_sol.modulate = Color("#6b2a1a")
	_celiski_dene()


func _celiski_dene() -> void:
	if _isaretli_satir < 0 or _isaretli_esya.is_empty() or _isaretli_satir >= _sayfalar.size():
		return
	var satir := _sayfalar[_isaretli_satir].to_lower()
	for soz in CELISKI:
		if not satir.contains(soz):
			continue
		var karsitler: Array = CELISKI[soz]
		if _isaretli_esya in karsitler:
			celiski_bulundu.emit("Çavdar demiştin, önümde başka tahıl duruyor. Hangisi doğru?", "Susuyor.")
			return


func _yakin(marker: String) -> bool:
	if _tasinan == null:
		return false
	return _tasinan.global_position.distance_to(_marker(marker).global_position) < 0.22


func _isima(kamera: Camera3D, fare: Vector2) -> Dictionary:
	var bas := kamera.project_ray_origin(fare)
	var yon := kamera.project_ray_normal(fare)
	var en_yakin: Node3D = null
	var en := 0.28
	var nokta := Vector3.ZERO
	for ad in MARKERLAR:
		var yer := _marker(ad)
		var duzlem := Plane(Vector3.UP, yer.global_position.y)
		var vurus: Variant = duzlem.intersects_ray(bas, yon)
		if vurus == null:
			continue
		var mesafe := yer.global_position.distance_to(vurus)
		if mesafe < en:
			en = mesafe
			en_yakin = yer
			nokta = vurus
		for cocuk in yer.get_children():
			if cocuk is Node3D and (cocuk as Node3D).global_position.distance_to(vurus) < en:
				en = (cocuk as Node3D).global_position.distance_to(vurus)
				en_yakin = cocuk
				nokta = vurus
	for dugum in find_children("*", "Node3D", true, false):
		if not dugum.has_meta(&"tur"):
			continue
		var govde := dugum as Node3D
		var duzlem2 := Plane(Vector3.UP, govde.global_position.y)
		var vurus2: Variant = duzlem2.intersects_ray(bas, yon)
		if vurus2 != null and govde.global_position.distance_to(vurus2) < en:
			en = govde.global_position.distance_to(vurus2)
			en_yakin = govde
			nokta = vurus2
	return {"dugum": en_yakin, "konum": nokta}


func _ses() -> void:
	var yol := String(_ayar.get("ses_damga", ""))
	if yol.is_empty() or not ResourceLoader.exists(yol):
		return
	var calar := AudioStreamPlayer3D.new()
	calar.stream = load(yol)
	add_child(calar)
	calar.play()
	calar.finished.connect(calar.queue_free)


func _golge(dugum: Node3D) -> void:
	var golge := MeshInstance3D.new()
	var pul := BoxMesh.new()
	pul.size = Vector3(0.08, 0.004, 0.08)
	golge.mesh = pul
	golge.position.y = -0.03
	golge.material_override = Dunya3B.duz_malzeme(Color(0, 0, 0, 0.35))
	dugum.add_child(golge)


func _model(yol: String, renk: Color, boyut: Vector3) -> Node3D:
	if not yol.is_empty() and ResourceLoader.exists(yol):
		var sahne := load(yol) as PackedScene
		if sahne != null:
			return sahne.instantiate()
	var kutu := MeshInstance3D.new()
	var govde := BoxMesh.new()
	govde.size = boyut
	kutu.mesh = govde
	kutu.material_override = Dunya3B.duz_malzeme(renk)
	return kutu


func _marker(ad: String) -> Marker3D:
	return get_node(NodePath(ad)) as Marker3D


func _ayari_oku() -> Dictionary:
	if not FileAccess.file_exists(AYAR_YOLU):
		return {}
	var dosya := FileAccess.open(AYAR_YOLU, FileAccess.READ)
	if dosya == null:
		return {}
	var okunan: Variant = JSON.parse_string(dosya.get_as_text())
	return okunan if okunan is Dictionary else {}
