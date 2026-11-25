# res://src/sistemler/canli_ses_koprusu.gd
# Kapı Muhafızı — SesYoneticisi, DiyalogSesAdaptoru ve KoySesAlani Canlı Sahne Köprüsü
class_name CanliSesKoprusu
extends Node

const CESIT_SCRIPT = preload("res://src/sistemler/ses_yoneticisi.gd")
const KOPRU_YOLU := "res://src/sistemler/canli_ses_koprusu.gd"
const SES_YONETICISI_YOL := &"SesYoneticisi"
const KOPRU_AD := &"CanliSesKoprusu"

static var _ornek: Node


static func kur(kok: Node) -> Node:
	if _ornek != null and is_instance_valid(_ornek):
		return _ornek
	if kok == null or kok.get_tree() == null:
		return null
	var tree_root := kok.get_tree().root
	var mevcut := tree_root.get_node_or_null(NodePath(KOPRU_AD))
	if mevcut != null:
		_ornek = mevcut
		return _ornek
	_ornek = load(KOPRU_YOLU).new()
	_ornek.name = KOPRU_AD
	tree_root.call_deferred("add_child", _ornek)
	return _ornek


static func al() -> Node:
	if _ornek != null and is_instance_valid(_ornek):
		return _ornek
	return null


var _sy: SesYoneticisi
var _dsa: DiyalogSesAdaptoru
var _koy_ses: KoySesAlani


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_sy = get_tree().root.get_node_or_null(NodePath(SES_YONETICISI_YOL)) as SesYoneticisi
	if _sy == null:
		_sy = SesYoneticisi.new()
		_sy.name = SES_YONETICISI_YOL
		get_tree().root.add_child(_sy)
	_dsa = DiyalogSesAdaptoru.new()
	_dsa.name = &"DiyalogSesAdaptoru"
	_dsa.ses_yoneticisi_yolu = _sy.get_path()
	add_child(_dsa)


func ses_yoneticisi() -> SesYoneticisi:
	return _sy


func diyalog_adaptoru() -> DiyalogSesAdaptoru:
	return _dsa


func kapi_ekrani_bagla(ekran: Variant) -> void:
	if not is_instance_valid(ekran) or not (ekran is Control) or _dsa == null:
		return
	var e := ekran as Control
	if e.has_meta(&"canli_ses_bagli"):
		return
	e.set_meta(&"canli_ses_bagli", true)
	var ot: Variant = e.get("oturum")
	if _sy != null:
		_sy.perde_ayarla(ot.perde if ot != null else 1)
		_sy.ortam_dongusu_gecis("SES-ORTAM-MESALE")
		_sy.mesale_ambiyansi_ayarla(true)
	_dsa.butonlari_otomatik_bagla(e)


func kapi_ziyaretci_sesi(g: Gelen, tansiyon: int = 2) -> void:
	if g == null or _dsa == null:
		return
	var kimlik := String(g.id) if g.adli else ""
	if kimlik.is_empty():
		kimlik = String(g.sinif)
	_dsa.yeni_yolcu_baslat(kimlik, String(g.sinif), tansiyon)


func kapi_eylem_sesi(eylem: String) -> void:
	if _dsa != null:
		_dsa.muhafiz_ozel_eylem_cal(eylem)


func es_aksam_sesi(oturum: Oturum) -> void:
	if _dsa == null or oturum == null or oturum.yonetim == null:
		return
	var y := oturum.yonetim
	var ilk_aksam := oturum.gun == 0
	var rusvet := int(oturum.bayraklar.get(&"rusvet_sayisi", 0))
	var kritik := y.husumet.puan >= y.a.sizma_esigi or y.asayis_riski >= 40 or y.kaynaklar.miktar(&"erzak") < 5
	var kusatma := y.savusturulan > 0 and oturum.perde >= 2
	_dsa.es_aksam_sohbeti_baslat(ilk_aksam, rusvet, kritik, kusatma)


func koy_ekrani_bagla(ekran: Variant) -> void:
	if not is_instance_valid(ekran) or not (ekran is Control):
		return
	var e := ekran as Control
	var sahne: Node3D = e.get("sahne3b") as Node3D
	if sahne == null:
		return
	if e.has_meta(&"canli_ses_bagli"):
		return
	e.set_meta(&"canli_ses_bagli", true)
	var alan := sahne.get_node_or_null("KoySesAlani") as KoySesAlani
	if alan == null:
		alan = KoySesAlani.new()
		alan.name = "KoySesAlani"
		alan.ses_yoneticisi_yolu = _sy.get_path() if _sy != null else NodePath("/root/SesYoneticisi")
		sahne.add_child(alan)
	_koy_ses = alan
	var ot: Variant = e.get("oturum")
	if _sy != null and ot != null:
		_sy.perde_ayarla(ot.perde)


func koy_irtifa_guncelle(kamera: Camera3D) -> void:
	if _koy_ses != null and is_instance_valid(_koy_ses) and kamera != null:
		_koy_ses.kamera_irtifa_miksaji_uygula(kamera.global_position.y)


func sustur() -> void:
	if _sy != null and is_instance_valid(_sy):
		_sy.tansiyon_ayarla(0)
	if _dsa != null and is_instance_valid(_dsa):
		_dsa.otomatik_akis_modu = true
	if _koy_ses != null and is_instance_valid(_koy_ses):
		_koy_ses.queue_free()
		_koy_ses = null
