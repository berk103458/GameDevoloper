## Başlık 5: 1. Gün barınak kazıklarını pekiştirme mini oyunu (prosedürel 2B çizim, tek tuş/tık ritmi).
class_name KazikCakmaOyunu
extends MiniOyun

const HEDEF_ESIK := 0.35

var _vurus_sayisi: int = 0
var _ibre: float = 0.0
var _hiz: float = 2.6
var _parilti: float = 0.0
var _parilti_renk: Color = Color.WHITE


func _ready() -> void:
	super._ready()
	for cocuk in get_children():
		if cocuk is Label:
			var l := cocuk as Label
			if l.position == PANO.position + Vector2(40, 26):
				l.text = "Barınak Kazıklarını Pekiştir"
			elif l.position == PANO.position + Vector2(40, 84):
				l.text = "Gösterge orta hedef dilimine girdiğinde Boşluk veya Sol Tık ile balyozu indir."


func _tur() -> String:
	return "kazik"


func _baslat() -> void:
	azami = 4
	puan = 0
	_vurus_sayisi = 0
	_ibre = 0.0


func _ilerle(delta: float) -> void:
	_ibre = sin(_t * _hiz)
	_parilti = maxf(0.0, _parilti - delta * 2.5)


func _bas() -> void:
	if _vurus_sayisi >= azami:
		return
	_vurus_sayisi += 1
	if absf(_ibre) <= HEDEF_ESIK:
		puan += 1
		_parilti = 1.0
		_parilti_renk = MenuSatiri.ALTIN
		if has_node("/root/Ses"):
			get_node("/root/Ses").call("cal", &"sfx_insaat", -3.0)
		_bildir("Tam İsabette!", MenuSatiri.ALTIN)
	else:
		_parilti = 0.6
		_parilti_renk = Hud.UYARI
		if has_node("/root/Ses"):
			get_node("/root/Ses").call("cal", &"sfx_bar_catlak", -8.0)
		_bildir("Kaydı!", Hud.UYARI)
	_durum_yaz()
	if _vurus_sayisi >= azami:
		_bitir()


func _durum_yaz() -> void:
	if _durum != null:
		_durum.text = "Hamle: %d / %d    ·    Puan: %d / %d" % [_vurus_sayisi, azami, puan, azami]


func _alan_ciz(c: Control, m: Vector2) -> void:
	# Kazık ve çubuk çizimi
	var cizgi_en := 460.0
	var sol := m.x - cizgi_en * 0.5
	var y_cubuk := m.y + 80.0
	c.draw_rect(Rect2(sol, y_cubuk - 14.0, cizgi_en, 28.0), Renkler.AHSAP)
	var hedef_en := cizgi_en * HEDEF_ESIK
	var hedef_renk := Kabuk.MORAL.lerp(_parilti_renk, _parilti * 0.5)
	c.draw_rect(Rect2(m.x - hedef_en * 0.5, y_cubuk - 14.0, hedef_en, 28.0), hedef_renk)

	var ibre_x := m.x + _ibre * (cizgi_en * 0.5 - 10.0)
	c.draw_rect(Rect2(ibre_x - 6.0, y_cubuk - 26.0, 12.0, 52.0), MenuSatiri.ALTIN)

	# 4 kazık görseli (çakıldıkça aşağı iner)
	for i in range(azami):
		var kx := m.x - 150.0 + i * 100.0
		var inis := 34.0 if i < puan else 0.0
		c.draw_rect(Rect2(kx - 16.0, m.y - 90.0 + inis, 32.0, 80.0 - inis * 0.5), Kabuk.vurgu() if i < puan else Renkler.KUL)
