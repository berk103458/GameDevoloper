extends Node

var _hata := 0


func _dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("CANLI_GERI_BILDIRIM_HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(25.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kok := Control.new()
	kok.size = Vector2(1280, 720)
	add_child(kok)
	await get_tree().process_frame

	var r := CanliGeriBildirim.yuzen_rozet(kok, "+4 Moral", Color("#E0A354"))
	_dogrula(r != null, "Yuzen rozet olusturulmali")
	CanliGeriBildirim.vinyet_ve_sarsinti(kok)
	await get_tree().process_frame

	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 303)
	preload("res://src/sistemler/acilis_senaryosu.gd").kur(o)
	var k := o.yonetim.koylular[0]
	k.moral = 20
	var figur := Node3D.new()
	add_child(figur)
	var lbl := KoyluDurumBelirteci.guncelle(figur, k, false)
	_dogrula(lbl != null and lbl.visible and lbl.text == "...", "Dusuk moral belirteci gorunmeli")

	print("CANLI_GERI_BILDIRIM_TEST: GECTI" if _hata == 0 else "CANLI_GERI_BILDIRIM_TEST: KALDI (%d)" % _hata)
	get_tree().quit(0 if _hata == 0 else 1)
