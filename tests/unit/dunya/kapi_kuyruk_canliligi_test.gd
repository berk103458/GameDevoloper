extends Node

const KUYRUK_CANLILIK = preload("res://src/dunya/kapi_kuyruk_canliligi.gd")
const KOY_CANLILIK = preload("res://src/koy/gorsel/koy_gunluk_canlilik.gd")
const DURUM_BELIRTEC = preload("res://src/koy/gorsel/koylu_durum_belirteci.gd")

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("KUYRUK_CANLILIK_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var m := KarakterModel.new()
	m.position = Vector3(0.5, 0.0, -3.5)
	add_child(m)
	var dizi: Array[KarakterModel] = [m]
	KUYRUK_CANLILIK.uygula(dizi, 1.5, true)
	_dogrula(m.position.y == 0.0, "Ayak zemini Y degeri degismemeli")
	_dogrula(absf(m.rotation.x) <= 0.04, "Usume egimi sinirli olmali")

	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 901)
	preload("res://src/sistemler/acilis_senaryosu.gd").kur(o)
	var k := o.yonetim.koylular[0]
	k.is_yeri = KoyYonetimi.MUHAFIZ
	_dogrula(KOY_CANLILIK.meslek_etiketi(k, o.yonetim, &"gunduz") == "[Nobette]", "Muhafiz etiketi dogru olmali")
	_dogrula(KOY_CANLILIK.meslek_etiketi(k, o.yonetim, &"gece") == "[Gece Nobeti]", "Gece muhafiz etiketi dogru olmali")

	var fig := Node3D.new()
	add_child(fig)
	DURUM_BELIRTEC.guncelle(fig, k, false)
	KOY_CANLILIK.uygula(fig, k, o.yonetim, &"aksam", Vector3.ZERO)
	var lbl := fig.get_node_or_null("DurumBelirteci") as Label3D
	_dogrula(lbl != null and lbl.visible and lbl.text == "[Sur Nobeti]", "Aksam belirteci guncellenmeli")

	print("KUYRUK_CANLILIK_TEST: GECTI" if _hata == 0 else "KUYRUK_CANLILIK_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
