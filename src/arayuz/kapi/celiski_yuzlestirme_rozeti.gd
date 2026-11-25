## Başlık 4: Yolcu beyanıyla ipucu/keşif çeliştiğinde açılan yüzleştirme eylemi.
class_name CeliskiYuzlestirmeRozeti
extends RefCounted

const ILK_GECE = preload("res://src/kapi/ilk_gece_kisiti.gd")


static func celiski_var_mi(o: Oturum, g: Gelen, sorulan: Array[int]) -> bool:
	if o == null or g == null or ILK_GECE.etkin(o, g):
		return false
	if bool(g.get_meta(&"celiski_yuzlestirildi", false)):
		return false
	if g.heybe != null and g.heybe.soruldu and g.heybe.yakalandi():
		return true
	if o.gun == 2 and o.bayraklar.has(&"ilk3_kesif_ipucu_gun2") and sorulan.size() >= 1 and g.heybe != null and g.heybe.yalan_var():
		return true
	if o.gun == 1 and o.bayraklar.has(&"ilk3_gun1_refleks_yakalandi") and sorulan.size() >= 1:
		return true
	return false


static func dugme_ekle(ekran: Control) -> Button:
	if ekran == null:
		return null
	var o: Oturum = ekran.get("oturum") as Oturum
	var g: Gelen = ekran.get("_gelen") as Gelen
	var sorulan_ham: Variant = ekran.get("_sorulan")
	var sorulan: Array[int] = []
	if sorulan_ham is Array:
		for x in (sorulan_ham as Array):
			sorulan.append(int(x))
	if not celiski_var_mi(o, g, sorulan):
		return null
	var eylemler: Container = ekran.get("_eylemler") as Container
	if eylemler == null:
		return null
	var b: Button = ekran.call("_dugme", "⚡ Çelişkiyi Yüzüne Vur", eylemler) as Button
	b.name = &"CeliskiYuzlestir"
	b.pressed.connect(func() -> void: yuzlestir(ekran))
	return b


static func yuzlestir(ekran: Control) -> bool:
	if ekran == null:
		return false
	var o: Oturum = ekran.get("oturum") as Oturum
	var g: Gelen = ekran.get("_gelen") as Gelen
	if o == null or g == null or bool(g.get_meta(&"celiski_yuzlestirildi", false)):
		return false
	g.set_meta(&"celiski_yuzlestirildi", true)
	o.muhafiz_tecrubesi += 1
	o.bayraklar[&"ilk3_celiski_yuzlestirildi"] = true
	for b in g.gizli_bayraklar:
		if not b in g.acik_bayraklar:
			g.acik_bayraklar.append(b)
	if ekran.has_method("_yaz"):
		var ad := TranslationServer.translate(g.ad_anahtari)
		ekran.call("_yaz", "[color=#C4843A][b]Sen:[/b] Sözünle izlerin birbirini tutmuyor! Doğruyu söyle![/color]")
		ekran.call("_yaz", "[b]%s:[/b] Dur beyim, acele hüküm verme... Sıkıştırınca dilim dolandı!" % ad)
	if ekran.get("sahne") != null:
		ekran.get("sahne").call("gelen_gergin")
	if ekran.has_node("/root/Ses"):
		ekran.get_node("/root/Ses").call("cal", &"sfx_olay", -3.0)
	if ekran.has_method("_sohbet_goster"):
		ekran.call("_sohbet_goster")
	return true
