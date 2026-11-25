## Başlık 7: 3. Gece Raporu sonrası 4. güne köprü kuran büyük şafak kancası kartı.
class_name UcuncuGunKancasi
extends RefCounted

const VERI_YOLU := "res://data/olaylar/ucuncu_gun_safak_kancasi.json"
const ACILIS = preload("res://src/sistemler/acilis_senaryosu.gd")
const GORULDU_BAYRAGI := &"ilk3_safak_kancasi_goruldu"

static var _veri_onbellek: Dictionary = {}


static func veri() -> Dictionary:
	if not _veri_onbellek.is_empty():
		return _veri_onbellek
	if FileAccess.file_exists(VERI_YOLU):
		var okunan: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERI_YOLU))
		if okunan is Dictionary:
			_veri_onbellek = okunan
	return _veri_onbellek


static func hazir_mi(o: Oturum) -> bool:
	if o == null or o.gun != 3:
		return false
	if o.bayraklar.has(GORULDU_BAYRAGI):
		return false
	return ACILIS.durum(o).get("kuruldu", false) or bool(o.get_meta(&"ilk_uc_gun_zorla", false))


static func paket_hazirla(o: Oturum) -> Dictionary:
	var v := veri()
	var profiller: Dictionary = v.get("profiller", {})
	var profil_anahtari := "adil_kurucu"
	if o != null:
		if int(o.bayraklar.get(&"rusvet_sayisi", 0)) > 0:
			profil_anahtari = "gizli_kese"
		elif o.yonetim != null and o.yonetim.ret_sayisi > o.yonetim.kabul_sayisi:
			profil_anahtari = "sert_muhafiz"
	return {
		"baslik": String(v.get("baslik", "3. Gece Şafağı")),
		"ozet": String(profiller.get(profil_anahtari, "")),
		"mujdeler": v.get("mujdeler", []),
		"secenekler": v.get("secenekler", []),
	}


static func secim_uygula(o: Oturum, secenek_idx: int) -> Dictionary:
	if o == null or o.yonetim == null:
		return {"olur": false}
	var secenekler: Array = veri().get("secenekler", [])
	if secenek_idx < 0 or secenek_idx >= secenekler.size():
		return {"olur": false}
	var sec: Dictionary = secenekler[secenek_idx]
	var etkiler: Dictionary = sec.get("etkiler", {})
	var y := o.yonetim
	for k in etkiler.keys():
		var ad := String(k)
		var val: Variant = etkiler[k]
		if ad == "bayrak":
			o.bayraklar[StringName(String(val))] = true
		elif ad == "akce":
			y.akce = maxi(0, y.akce + int(val))
		elif ad == "asayis_riski":
			y.asayis_riski = clampi(y.asayis_riski + int(val), 0, 100)
		elif ad == "tecrube":
			o.muhafiz_tecrubesi += int(val)
		else:
			var d := int(val)
			if d > 0:
				y.kaynaklar.ekle(ad, d)
	o.bayraklar[GORULDU_BAYRAGI] = true
	return {"olur": true, "sonuc_metni": String(sec.get("sonuc", ""))}


static func kart_goster(koy: Control, devam_cb: Callable) -> bool:
	if koy == null:
		return false
	var o: Oturum = koy.get("oturum") as Oturum
	if not hazir_mi(o):
		return false
	var paket := paket_hazirla(o)
	var v: VBoxContainer = koy.call("_kart_ac", String(paket.get("baslik", "3. Gece Şafağı"))) as VBoxContainer
	if v == null:
		return false
	if koy.has_method("_kart_arkasi_koy"):
		koy.call("_kart_arkasi_koy", "gun_sonu")

	var ozet_l := koy.call("_etiket", v, String(paket.get("ozet", "")), Tema.GOVDE_PX) as Label
	ozet_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ozet_l.custom_minimum_size.x = 860

	for m in paket.get("mujdeler", []):
		var ml := koy.call("_etiket", v, String(m), Tema.KUCUK_PX) as Label
		ml.add_theme_color_override("font_color", Kabuk.BAR_DOLU)
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ml.custom_minimum_size.x = 860

	var ilk: Button = null
	var secenekler: Array = paket.get("secenekler", [])
	for i in range(secenekler.size()):
		var sec: Dictionary = secenekler[i]
		var b := koy.call("_dugme", "— " + String(sec.get("etiket", "")), v) as Button
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func() -> void:
			secim_uygula(o, i)
			if koy.has_node("/root/Ses"):
				koy.get_node("/root/Ses").call("cal", &"sfx_onay", -4.0)
			koy.call("_kart_kapat")
			if devam_cb.is_valid():
				devam_cb.call()
		)
		if ilk == null:
			ilk = b
	if ilk != null:
		ilk.grab_focus.call_deferred()
	return true
