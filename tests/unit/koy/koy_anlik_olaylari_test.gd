## Başlık 2: Canlı köy anlık olayları ve kayıt/yükleme uyumu testi.
extends Node

const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")

var _hata := 0


func _kontrol(kosul: bool, mesaj: String) -> void:
	if not kosul:
		_hata += 1
		push_error("KOY_ANLIK_OLAY HATA: " + mesaj)


func _ready() -> void:
	get_tree().create_timer(20.0).timeout.connect(func() -> void: get_tree().quit(1))
	call_deferred("_calistir")


func _calistir() -> void:
	var kat := Katalog.new()
	kat.yukle()
	var o := Oturum.new(kat, 303)
	ACILIS.kur(o)

	# Gün 0: 2 olay sırayla gelmeli ve uygulanmalı
	var o0_a := KoyAnlikOlaylari.siradaki_olay(o)
	_kontrol(String(o0_a.get("id", "")) == "ocak_ruzgari", "Gun 0 ilk olay ocak_ruzgari olmali")
	var r1 := KoyAnlikOlaylari.uygula(o, "ocak_ruzgari", 1)
	_kontrol(bool(r1.get("olur", false)), "ocak_ruzgari secenek 1 uygulanmali")
	_kontrol(o.bayraklar.has(&"ilk3_ocak_siper"), "ocak_ruzgari bayragi yazilmali")

	var o0_b := KoyAnlikOlaylari.siradaki_olay(o)
	_kontrol(String(o0_b.get("id", "")) == "tas_yatagi_halka", "Gun 0 ikinci olay tas_yatagi_halka olmali")
	var tas_once := o.yonetim.kaynaklar.miktar("tas")
	KoyAnlikOlaylari.uygula(o, "tas_yatagi_halka", 1)
	_kontrol(o.yonetim.kaynaklar.miktar("tas") == tas_once + 2, "tas_yatagi_halka +2 tas vermeli")
	_kontrol(KoyAnlikOlaylari.siradaki_olay(o).is_empty(), "Gun 0 tum olaylar bitince bos donmeli")

	# Gün 2: sur_disi_iz kesif ipucu bayrağı
	o.gun = 2
	KoyAnlikOlaylari.uygula(o, "ambar_karga", 0)
	KoyAnlikOlaylari.uygula(o, "sur_disi_iz", 0)
	_kontrol(o.bayraklar.has(&"ilk3_kesif_ipucu_gun2"), "Gun 2 sur_disi_iz kesif ipucu bayragi yazilmali")

	# Kayıt / Yükleme sonrası çözülen olay tekrar çıkmamalı
	var kayit_dict := o.kaydet()
	var o_yuk := Oturum.kayittan(kat, kayit_dict)
	_kontrol(o_yuk != null, "Oturum kayittan yuklenmeli")
	if o_yuk != null:
		_kontrol(KoyAnlikOlaylari.siradaki_olay(o_yuk).is_empty(), "Yukleme sonrasi cozulmus Gun 2 olaylari tekrar cikmamali")

	print("KOY ANLIK OLAYLARI: %s" % ("GEÇTİ" if _hata == 0 else "KALDI (%d hata)" % _hata))
	get_tree().quit(0 if _hata == 0 else 1)
