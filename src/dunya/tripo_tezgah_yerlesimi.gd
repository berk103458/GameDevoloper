## Tripo eşya modellerini köy tezgâhlarına, kervan tezgâhına, pazar/kervan panellerine
## ve kapı arama masasına yerleştirir. Çekirdek dosyalara dokunmadan çalışır.
class_name TripoTezgahYerlesimi
extends RefCounted

const TEZGAH_MALLARI: Array[String] = ["odun", "tas", "gida", "kereste", "kurk", "alet"]
const KERVAN_MALLARI: Array[String] = ["demir", "civi", "balta", "tirpan", "kece", "yay"]
const MASA_ADI := &"kapi_arama_masasi"
const MASA_ESYA_GRUP := &"masa_esyalar"
const MASA_YUKSEKLIK := 0.62
const EsyaAdaptoru = preload("res://src/dunya/tripo_esya_adaptoru.gd")
const IceAktar = preload("res://src/dunya/tripo_ice_aktar.gd")


static func pazar_tezgahina_yerlestir(tezgah: Node3D, y: KoyYonetimi) -> void:
	if tezgah == null:
		return
	var eski := tezgah.get_node_or_null(NodePath("tezgah_mallari"))
	if eski != null:
		eski.queue_free()
	var kok := Node3D.new()
	kok.name = &"tezgah_mallari"
	tezgah.add_child(kok)

	var kalemler: Array[String] = []
	for t in TEZGAH_MALLARI:
		if y == null or y.kaynaklar.miktar(t) > 0:
			kalemler.append(t)
	if kalemler.is_empty():
		kalemler = ["odun", "gida", "tas"]
	var raf_y := _tezgah_ust_y(tezgah)
	_siraya_diz(kok, kalemler.slice(0, 5), Vector3(0.0, raf_y, 0.14), 0.24, 0.18)


static func kervan_tezgahi_kur(ust: Node3D, y: KoyYonetimi, konum: Vector3, donus_derece: float = -120.0) -> Node3D:
	if ust == null:
		return null
	var eski := ust.get_node_or_null(NodePath("kervan_tezgahi"))
	if eski != null:
		eski.queue_free()
	var kok := Node3D.new()
	kok.name = &"kervan_tezgahi"
	kok.position = konum
	kok.rotation.y = deg_to_rad(donus_derece)
	ust.add_child(kok)

	_ahsap_masa_mesh_kur(kok, Vector3(1.35, 0.68, 0.56))
	var kalemler: Array[String] = KERVAN_MALLARI.duplicate()
	if y != null:
		for u in GezginTuccarStogu.urunler(y).keys():
			var us := String(u)
			if not us in kalemler:
				kalemler.append(us)
	var esya_kok := Node3D.new()
	esya_kok.name = &"kervan_mallari"
	kok.add_child(esya_kok)
	_siraya_diz(esya_kok, kalemler.slice(0, 5), Vector3(0.0, 0.68, 0.0), 0.24, 0.18)
	return kok


static func panel_rafi_ekle(ust: VBoxContainer, kalemler: Array, baslik: String) -> Control:
	if ust == null:
		return null
	var mevcut := ust.get_node_or_null(NodePath("TripoTezgahRafi")) as Control
	if mevcut != null:
		ust.remove_child(mevcut)
		mevcut.free()

	var cerceve := PanelContainer.new()
	cerceve.name = &"TripoTezgahRafi"
	cerceve.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(cerceve)

	var dikey := VBoxContainer.new()
	dikey.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dikey.add_theme_constant_override("separation", 4)
	cerceve.add_child(dikey)

	var lbl := Label.new()
	lbl.text = baslik
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 16)
	dikey.add_child(lbl)

	var kap := SubViewportContainer.new()
	kap.stretch = true
	kap.custom_minimum_size = Vector2(640, 124)
	kap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dikey.add_child(kap)

	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_2X
	kap.add_child(vp)

	var dunya := Node3D.new()
	vp.add_child(dunya)
	var isik := DirectionalLight3D.new()
	isik.rotation_degrees = Vector3(-40, 25, 0)
	isik.light_energy = 1.4
	dunya.add_child(isik)
	var dolgu := OmniLight3D.new()
	dolgu.position = Vector3(0.0, 1.2, 1.0)
	dolgu.light_color = Color("#ffcf8a")
	dolgu.light_energy = 1.1
	dolgu.omni_range = 4.0
	dunya.add_child(dolgu)

	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 0.96, 1.65)
	cam.fov = 36.0
	dunya.add_child(cam)
	cam.look_at(Vector3(0.0, 0.58, 0.0))

	_ahsap_masa_mesh_kur(dunya, Vector3(2.10, 0.50, 0.56))
	var esya_kok := Node3D.new()
	dunya.add_child(esya_kok)
	var adlar: Array[String] = []
	for k in kalemler:
		var ks := String(k)
		if not ks in adlar:
			adlar.append(ks)
	_siraya_diz(esya_kok, adlar.slice(0, 6), Vector3(0.0, 0.50, 0.0), 0.34, 0.20, true)
	return cerceve


## Kapı ön planında AABB çakışmasız arama masası kurar (KapiCercevesi._on_plan içinden çağrılır).
static func kapi_masasi_kur(cerceve: Node3D) -> Node3D:
	if cerceve == null:
		return null
	var mevcut := cerceve.get_node_or_null(NodePath(MASA_ADI)) as Node3D
	if mevcut != null:
		return mevcut
	var masa := Node3D.new()
	masa.name = MASA_ADI
	# Kapı eşiğinin hemen dış-sağ önü: gelenin (0, 0, -2.5) yanında, sur=0..3 yapılarıyla çakışmaz
	masa.position = Vector3(0.92, 0.08, -3.15)
	masa.rotation.y = -0.25
	cerceve.add_child(masa)
	_ahsap_masa_mesh_kur(masa, Vector3(0.66, MASA_YUKSEKLIK, 0.40))
	var esya_kok := Node3D.new()
	esya_kok.name = MASA_ESYA_GRUP
	masa.add_child(esya_kok)
	return masa


## HeybePaneli açıkken bulunan eşyaları kapıdaki masanın üstüne dizer; astar yoklanınca yeniler.
static func kapi_masasini_bagla(ekran: Control, panel: HeybePaneli) -> void:
	if ekran == null or panel == null or panel.heybe == null:
		return
	kapi_masasini_guncelle(ekran, panel.heybe)
	var cb := Callable(TripoTezgahYerlesimi, "kapi_masasini_guncelle").bind(ekran, panel.heybe)
	if not panel.degisti.is_connected(cb):
		panel.degisti.connect(cb)


static func kapi_masasini_guncelle(ekran: Control, heybe: Heybe) -> void:
	if not is_instance_valid(ekran) or heybe == null:
		return
	var sahne: Node = ekran.get("sahne")
	if sahne == null:
		return
	var cerceve: Node = sahne.get("cerceve")
	if cerceve == null:
		return
	var masa := cerceve.get_node_or_null(NodePath(MASA_ADI)) as Node3D
	if masa == null:
		masa = kapi_masasi_kur(cerceve as Node3D)
	if masa == null:
		return
	var esya_kok := masa.get_node_or_null(NodePath(MASA_ESYA_GRUP)) as Node3D
	if esya_kok == null:
		return
	for c in esya_kok.get_children():
		esya_kok.remove_child(c)
		c.queue_free()
	var kalemler: Array[String] = []
	for e in heybe.gorunenler():
		var id := String(e.get("id", ""))
		if not id.is_empty():
			kalemler.append(id)
	_siraya_diz(esya_kok, kalemler.slice(0, 5), Vector3(0.0, MASA_YUKSEKLIK, 0.0), 0.12, 0.14)


static func kapi_masasini_temizle(ekran: Control) -> void:
	if not is_instance_valid(ekran):
		return
	var sahne: Node = ekran.get("sahne")
	if sahne == null:
		return
	var cerceve: Node = sahne.get("cerceve")
	if cerceve == null:
		return
	var masa := cerceve.get_node_or_null(NodePath(MASA_ADI)) as Node3D
	if masa == null:
		return
	var esya_kok := masa.get_node_or_null(NodePath(MASA_ESYA_GRUP)) as Node3D
	if esya_kok != null:
		for c in esya_kok.get_children():
			esya_kok.remove_child(c)
			c.queue_free()


static func _siraya_diz(kok: Node3D, kalemler: Array[String], merkez: Vector3, aralik: float, max_boy: float, etiket: bool = false) -> void:
	var n := kalemler.size()
	if n == 0:
		return
	var bas_x := -0.5 * float(n - 1) * aralik
	for i in n:
		var node := EsyaAdaptoru.olustur(kalemler[i], max_boy, etiket)
		node.position = merkez + Vector3(bas_x + float(i) * aralik, 0.0, 0.0)
		kok.add_child(node)


static func _tezgah_ust_y(tezgah: Node3D) -> float:
	var kutu := IceAktar._aabb_hesapla(tezgah)
	if kutu.size.y > 0.2:
		return clampf(kutu.end.y * 0.45, 0.55, 0.95)
	return 0.78


static func _ahsap_masa_mesh_kur(kok: Node3D, boyut: Vector3) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#7c5333")
	mat.roughness = 0.88

	var tabla := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(boyut.x, 0.05, boyut.z)
	tabla.mesh = tb
	tabla.position = Vector3(0.0, boyut.y - 0.025, 0.0)
	tabla.material_override = mat
	kok.add_child(tabla)

	var ayak_boy := boyut.y - 0.05
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var ayak := MeshInstance3D.new()
			var ab := BoxMesh.new()
			ab.size = Vector3(0.05, ayak_boy, 0.05)
			ayak.mesh = ab
			ayak.position = Vector3(sx * (boyut.x * 0.5 - 0.04), ayak_boy * 0.5, sz * (boyut.z * 0.5 - 0.04))
			ayak.material_override = mat
			kok.add_child(ayak)
