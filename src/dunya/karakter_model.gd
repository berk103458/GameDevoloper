## Yürüyebilen karakter: Meshy iskeletli modeli, yürüme animasyonu ve durma animasyonu.
## Durma: dinlenme pozundan kurulan "bekle" animasyonu + DurusDuzeltici (nefes, ağırlık aktarma, bakış).
## DurusDuzeltici her iki durumda da kolları indirir, bileği düzeltir ve avucu bacağa çevirir.
## Kişisel hareket klibi önce aranır. Ortak klipler yalnız uyumlu iskelette ve istenince yüklenir.
## Üretim: tools/model/meshy_uret.py (hareket adları tools/model/chr_istemleri.py).
class_name KarakterModel
extends Node3D

const YURUME_HIZI := 1.9  # m/s (oyun temposu için gerçekten biraz hızlı)
const BEKLE := "bekle"
## Çocuk modelinin kısa adımlı yürüyüş klibinin referans hızı (m/s).
const COCUK_YURUYUS_TABAN_HIZI := 1.04
## Bekleme ve diğer hareketlere geçiş süresi (s).
const GECIS := 0.3
const HAREKETLER := ["bekle", "konus", "sevinc", "ofke", "panik", "gergin", "kos"]
const ORTAK_ISKELET_ACISI := deg_to_rad(45.0)
const ORTAK_KLIPLER := {
	"orak": "orak", "otur": "otur", "nobet": "nobet",
	"capa": "capa", "ek": "ek", "hasat": "orak", "tasi": "tasi", "kapi_bekle": "kapi_bekle",
	"cekic_vurma": "cekic_vurma", "firin_kuregi": "firin_kuregi", "kar_kureme": "kar_kureme",
	"isinma": "isinma", "buzulme": "buzulme", "dus": "dus", "kavga": "kavga", "saldir": "saldir",
	"idle_agirlik": "idle_agirlik", "idle_bakis": "idle_bakis", "idle_nefes": "idle_nefes",
	"sinsi_yuru": "sinsi_yuru", "temkinli_bekle": "temkinli_bekle", "yagmur_yuru": "yagmur_yuru",
	"heybe_uzat": "heybe_uzat", "aranma": "aranma", "rusvet_uzat": "rusvet_uzat",
	"bas_onde_don": "bas_onde_don", "ofkeli_don": "ofkeli_don",
}
## Bu iki klipte kalça yatayda yürür; Y (eğilme) kalır, dünyadaki adımı tween götürür.
const KALCA_XZ_SIFIR := ["bas_onde_don", "ofkeli_don"]
const IS_KLIPLERI := {"dov": "cekic_vurma", "pisir": "firin_kuregi", "isin": "isinma"}
const DONGULU := [
	"bekle", "konus", "gergin", "kos", "orak", "otur", "nobet", "capa", "ek", "hasat", "tasi",
	"kapi_bekle", "cekic_vurma", "firin_kuregi", "kar_kureme", "isinma", "buzulme", "idle_agirlik",
	"idle_bakis", "idle_nefes", "sinsi_yuru", "temkinli_bekle", "yagmur_yuru",
]
## Bir klip dosyasının izlerinin en az bu payı bu iskelette çözülmeli; yoksa klip alınmaz.
const IZ_ESIGI := 0.8
## Dönüş süresi (s): yürümeye başlarken ve bir şeye bakarken gövde bu sürede döner.
const DONUS_SURESI := 0.22

var _oynatici: AnimationPlayer
var _anim: String = ""
var _duzeltici: DurusDuzeltici
var _bekleme_hedef := 1.0
## Yüklenen Meshy hareketleri: hareket adı → kitaplıktaki animasyon adı (`m_<hareket>`).
var _klipler: Dictionary = {}
var _klip_aramalari: Dictionary = {}
var _klip_modeli := ""
var _iskelet: Skeleton3D
var _is_klibi := ""
var _duzeltici_hedef := 1.0
var _klip_sirasi := 0
## Süren yürüyüş: yeni bir yürüyüş eskisini keser (iki hareket aynı anda konumu çekiştirmez).
var _yurume: Tween
var _donus: Tween
var _donus_hedefi := 0.0
var _model_on_acisi := 0.0
var _sahneye_giris_karesi := -1
var _hareket_bandi := "dur"
var _hareket_klibi := ""
## Köyün gezinme aralığı için görsel kök adımını süzebilir.
var rota_adimi: Callable
var _rota_ilerlemesi := 0.0
## Görünürlük önbelleği (`gorunurluk`): boyanan parçalar ve fener ışıklarının taban güçleri.
var _parcalar: Array[GeometryInstance3D] = []
var _gorunurluk := 1.0
var _gorunurluk_tween: Tween
var _gorunurluk_hedefi := 1.0
var _taban_yuru_hizi := 1.35

## Klip dosyalarından çıkarılan animasyonlar (yol → Animation); aynı karakterin kopyaları paylaşır.
static var _klip_onbellek: Dictionary = {}


## `ad`: model adı; `<ad>_<hareket>.glb` dosyaları bununla aranır.
func kur(model: Node3D, ad: String = "") -> void:
	if model == null:
		var m := MeshInstance3D.new()
		var c := CapsuleMesh.new()
		c.radius = 0.28
		c.height = 1.7
		m.mesh = c
		m.position.y = 0.85
		m.material_override = Dunya3B.duz_malzeme(Renkler.SOGUK_MAVI)
		add_child(m)
		return
	add_child(model)
	var ap := model.find_children("*", "AnimationPlayer", true, false)
	if ap.is_empty():
		return
	_oynatici = ap[0]
	_anim = preload("res://src/dunya/guvenli_karakter_animasyonu.gd").ilk(_oynatici)
	if _anim.is_empty():
		return
	var sk := model.find_children("*", "Skeleton3D", true, false)
	var iskelet: Skeleton3D = sk[0] as Skeleton3D if not sk.is_empty() else null
	_iskelet = iskelet
	_klip_modeli = ad
	if iskelet != null:
		_model_on_acisi = _model_onunu_bul(iskelet)
	var yuru_anim := _oynatici.get_animation(_anim)
	yuru_anim.loop_mode = Animation.LOOP_LINEAR
	if not yuru_anim.has_meta(&"yuru_temiz"):
		_yuru_animasyonu_temizle(yuru_anim, iskelet)
		yuru_anim.set_meta(&"yuru_temiz", true)
	if iskelet != null:
		_bekle_animasyonu_kur(iskelet)
		_duzeltici = DurusDuzeltici.new()
		_duzeltici.faz = randf() * 20.0
		_duzeltici.bekleme = 1.0
		_duzeltici.influence = 1.0
		iskelet.add_child(_duzeltici)
		AyakZemini.kur(self, model, iskelet)
		_taban_yuru_hizi = _yuruyus_hizini_kalibre_et(yuru_anim, iskelet)
	if ad != "":
		_klipleri_yukle(ad)
	dur()


func _enter_tree() -> void:
	_sahneye_giris_karesi = Engine.get_process_frames()


func _process(delta: float) -> void:
	if _duzeltici != null:
		_duzeltici.bekleme = move_toward(_duzeltici.bekleme, _bekleme_hedef, delta / GECIS)
		_duzeltici.influence = move_toward(_duzeltici.influence, _duzeltici_hedef, delta / GECIS)


## Hedefe yürür (dünya konumu), yüzünü yürüdüğü yöne çevirir.
func yuru(hedef: Vector3, hiz: float = YURUME_HIZI, durum: StringName = &"") -> void:
	await _yuru(hedef, hiz, durum, true)


## Köy rotasında ara parçalar animasyonu kesmez. Son varışı rota sahibi durdurur.
func rota_parcasina_yuru(hedef: Vector3, hiz: float, durum: StringName) -> void:
	_yuru(hedef, hiz, durum, false)


func _yuru(hedef: Vector3, hiz: float, durum: StringName, varista_dur: bool) -> void:
	hiz = absf(hiz)
	var band := HareketGecisi.tablo_bandi(hiz)
	if band == "dur":
		yurumeyi_durdur()
		return
	var fark := hedef - position
	fark.y = 0.0
	if fark.length() < 0.01:
		return
	if _yurume != null and _yurume.is_valid():
		_yurume.kill()
	var rotali := rota_adimi.is_valid()
	var kok_hizi := _rotada_yatay_hiz(hedef, hiz) if rotali else hiz
	_hareket_bandi = "kos" if band == "kos" and HareketGecisi.kosu_izni(durum) else "yuru"
	_hareket_klibi = ""
	if is_instance_valid(_oynatici):
		var gercek_klip: String = _klipler.get(_hareket_bandi, HareketGecisi.tablo_klibi(_hareket_bandi))
		var guvenli := preload("res://src/dunya/guvenli_karakter_animasyonu.gd")
		var gercek_kosu := _hareket_bandi == "kos" and guvenli.var_mi(_oynatici, gercek_klip)
		if not guvenli.var_mi(_oynatici, gercek_klip):
			gercek_klip = HareketGecisi.tablo_klibi("yuru")
			if not guvenli.var_mi(_oynatici, gercek_klip):
				gercek_klip = _anim
		if guvenli.var_mi(_oynatici, gercek_klip):
			var taban_hiz := HareketGecisi.kosu_taban_hizi() if gercek_kosu else _yuruyus_taban_hizi()
			if not gercek_kosu and get_meta(&"model_adi", "") == "cocuk":
				taban_hiz = COCUK_YURUYUS_TABAN_HIZI
			_hareket_klibi = gercek_klip
			var ayni_klip := _oynatici.current_animation == gercek_klip and _oynatici.is_playing()
			# Rota parçası aynı klibi başa sarmaz; tween durmuşken bile yürüyüş klibi sürer.
			if not (ayni_klip and not varista_dur):
				_oynatici.speed_scale = 1.0
				var gecis_sn := minf(HareketGecisi.yuruyus_gecisi_suresi(), 0.04) if (_hareket_bandi == "yuru" and hiz >= 1.7) else HareketGecisi.yuruyus_gecisi_suresi()
				_oynatici.play(gercek_klip, gecis_sn, kok_hizi / (taban_hiz * maxf(absf(scale.z), 0.001)))
		else:
			guvenli.dur(_oynatici, _anim, 0.0)
	_bekleme_hedef = 0.0
	_duzeltici_hedef = 1.0
	_klip_sirasi += 1
	# Gövde yürüyüş yönüne yumuşakça döner (yerinde fırıldak gibi değil); yürüyüşün ilk adımlarıyla birlikte.
	_yone_don(fark)
	var t := create_tween()
	if rotali:
		_rota_ilerlemesi = 0.0
		t.tween_method(_rota_ilerlet.bind(hedef), 0.0, fark.length(), fark.length() / kok_hizi)
	else:
		t.tween_property(self, "position", hedef, fark.length() / hiz)
	_yurume = t
	await t.finished
	if is_inside_tree() and _yurume == t:
		_yurume = null
		if varista_dur:
			dur()


func hareket_bandi() -> String:
	return _hareket_bandi


func _rotada_yatay_hiz(hedef: Vector3, hiz: float) -> float:
	var ayak := get_node_or_null("AyakZemini") as AyakZemini
	var zemin := ayak.zemin_olcer() if ayak != null else Callable()
	if not zemin.is_valid():
		return hiz
	var ust := get_parent_node_3d()
	var bas := global_position
	var son := ust.to_global(hedef) if ust != null else hedef
	var yatay := Vector2(son.x - bas.x, son.z - bas.z).length()
	var yukselti := float(zemin.call(son)) - float(zemin.call(bas))
	return hiz * HareketGecisi.yokus_carpani(rad_to_deg(atan2(yukselti, yatay)))


func _rota_ilerlet(ilerleme: float, hedef: Vector3) -> void:
	var metre := ilerleme - _rota_ilerlemesi
	_rota_ilerlemesi = ilerleme
	if metre <= 0.0:
		return
	var onceki := position
	position = rota_adimi.call(hedef, metre)
	if is_instance_valid(_oynatici) and _oynatici.current_animation == _hareket_klibi:
		# Tween'in istediği adımla yolun gerçekten izin verdiği yatay adımı karşılaştır.
		var fark := position - onceki
		_oynatici.speed_scale = clampf(Vector2(fark.x, fark.z).length() / metre, 0.0, 1.0)


func _yuruyus_taban_hizi() -> float:
	return _taban_yuru_hizi


func _yuruyus_hizini_kalibre_et(yuru_anim: Animation, iskelet: Skeleton3D) -> float:
	if yuru_anim == null or iskelet == null or _oynatici == null:
		return 1.35
	if yuru_anim.has_meta(&"taban_yuru_hizi"):
		return float(yuru_anim.get_meta(&"taban_yuru_hizi"))
	var ayak_idx := -1
	for i in iskelet.get_bone_count():
		var b_ad := iskelet.get_bone_name(i).to_lower()
		if b_ad.ends_with("leftfoot") or b_ad.ends_with("rightfoot"):
			ayak_idx = i
			break
	if yuru_anim.length <= 0.1:
		return 1.35
	if ayak_idx < 0:
		return _yuruyus_yedek_hizi(yuru_anim, iskelet)
	_oynatici.play(_anim, 0.0, 1.0)
	var yerel_tr := Transform3D.IDENTITY
	var cur: Node = iskelet
	while cur != null and cur != self:
		if cur is Node3D:
			yerel_tr = (cur as Node3D).transform * yerel_tr
		cur = cur.get_parent()
	var min_z := 1e9
	var max_z := -1e9
	var ornek := 24
	for s in ornek:
		_oynatici.seek(yuru_anim.length * float(s) / float(ornek), true)
		iskelet.force_update_all_bone_transforms()
		var p := yerel_tr * iskelet.get_bone_global_pose(ayak_idx).origin
		min_z = minf(min_z, p.z)
		max_z = maxf(max_z, p.z)
	var aciklik := maxf(0.15, max_z - min_z)
	var hiz_sonuc := clampf((aciklik * 2.05) / yuru_anim.length, 0.85, 1.85)
	yuru_anim.set_meta(&"taban_yuru_hizi", hiz_sonuc)
	return hiz_sonuc


## Ayak kemiği yoksa kalça salınımı, o da yoksa klip süresi (1.07 sn ≈ 1.45 m/s).
func _yuruyus_yedek_hizi(yuru_anim: Animation, iskelet: Skeleton3D) -> float:
	var kalca := -1
	for ad in ["Hips", "Pelvis", "Hip", "Root"]:
		kalca = iskelet.find_bone(ad)
		if kalca >= 0:
			break
	if kalca >= 0 and is_instance_valid(_oynatici):
		_oynatici.play(_anim, 0.0, 1.0)
		var min_y := 1e9
		var max_y := -1e9
		var ornek := 24
		for s in ornek:
			_oynatici.seek(yuru_anim.length * float(s) / float(ornek), true)
			iskelet.force_update_all_bone_transforms()
			var y := iskelet.get_bone_global_pose(kalca).origin.y
			min_y = minf(min_y, y)
			max_y = maxf(max_y, y)
		var salinim := max_y - min_y
		if salinim > 0.015:
			var sonuc := clampf((salinim / 0.06) * 1.35, 0.85, 1.85)
			yuru_anim.set_meta(&"taban_yuru_hizi", sonuc)
			return sonuc
	var sureden := clampf(1.45 * (1.07 / yuru_anim.length), 0.85, 1.85)
	yuru_anim.set_meta(&"taban_yuru_hizi", sureden)
	return sureden


## Konum tween'ini keser; yürüyüş klibini ve duruşu olduğu gibi bırakır.
func yurume_tweenini_kes() -> void:
	if _yurume != null and _yurume.is_valid():
		_yurume.kill()
	_yurume = null


## Yeni rota veya iptal için konum tween'ini durdurur ve bekleme pozuna geçer.
func yurumeyi_durdur(karisimi_kes: bool = false) -> void:
	if _yurume != null and _yurume.is_valid():
		_yurume.kill()
	_yurume = null
	if karisimi_kes and is_instance_valid(_oynatici):
		_oynatici.stop()
	dur()


## Durur: "bekle" animasyonuna yumuşak geçiş; nefes ve kıpırtıyı DurusDuzeltici verir.
func dur() -> void:
	_hareket_bandi = "dur"
	_bekleme_hedef = 1.0
	if not is_instance_valid(_oynatici):
		return
	_oynatici.speed_scale = 1.0
	var bekle := HareketGecisi.tablo_klibi("dur")
	if hareket_var(bekle):
		_klip_oynat(bekle)
		return
	_duzeltici_hedef = 1.0
	if _oynatici.has_animation(bekle):
		_oynatici.play(bekle, GECIS)
	else:
		preload("res://src/dunya/guvenli_karakter_animasyonu.gd").dur(_oynatici, _anim, GECIS)


## Sürekli hareket isteği. Uygun klip yoksa mevcut prosedürel hareketi korur.
func calis(ad: StringName) -> void:
	if _duzeltici != null:
		_duzeltici.surekli = &"calis" if ad == &"hasat" else ad
		if ad == &"":
			_duzeltici.duygu = &""
	var klip: String = IS_KLIPLERI.get(String(ad), String(ad))
	if klip in DONGULU and hareket_var(klip):
		_is_klibi = _klipler[klip]
		_klip_oynat(klip)
		return
	if not _is_klibi.is_empty():
		if is_instance_valid(_oynatici) and _oynatici.current_animation == _is_klibi:
			dur()
		_is_klibi = ""


## Anlık duygu hareketi (&"sevinc" / &"ofke" / &"panik"); süresi kadar bekler.
## Meshy klibi varsa o oynar. Eksik klipte çağıran beklemeyi seçebilir, varsayılan prosedürel tepkidir.
func duygu(ad: StringName, eksikte_bekle: bool = false) -> void:
	if hareket_var(String(ad)):
		var sira := _klip_oynat(String(ad))
		var uzunluk := _oynatici.get_animation(_klipler[String(ad)]).length
		await get_tree().create_timer(clampf(uzunluk * 0.9, 0.6, 3.0)).timeout
		if is_inside_tree() and sira == _klip_sirasi:
			dur()
		return
	if _duzeltici == null:
		dur()
		return
	if eksikte_bekle:
		_duzeltici.duygu = &""
		dur()
	else:
		_duzeltici.duygu_baslat(&"ofke" if ad == &"panik" else ad)
	await get_tree().create_timer(_duzeltici.duygu_suresi * 0.8).timeout


## Konuşma hareketi `sure` saniye (klip yoksa bir şey yapmaz); sonra beklemeye döner.
func konus(sure: float) -> void:
	if not hareket_var("konus"):
		dur()
		return
	var sira := _klip_oynat("konus")
	await get_tree().create_timer(sure).timeout
	if is_inside_tree() and sira == _klip_sirasi:
		dur()


## Gerginlik (sorgu sıkıştıkça): döngülü klip; yoksa bir şey yapmaz. Bekleme yerine geçer.
func gergin() -> void:
	if hareket_var("gergin"):
		_klip_oynat("gergin")
	else:
		dur()


## Bu hareketin Meshy klibi yüklü mü.
func hareket_var(ad: String) -> bool:
	if ORTAK_KLIPLER.has(ad) and not _klip_aramalari.has(ad):
		_hareketi_yukle(_klip_modeli, ad)
	return is_instance_valid(_oynatici) and _klipler.has(ad) and preload("res://src/dunya/guvenli_karakter_animasyonu.gd").var_mi(_oynatici, _klipler[ad])


func _klip_oynat(ad: String) -> int:
	_klip_sirasi += 1
	if not hareket_var(ad):
		dur()
		return _klip_sirasi
	# Meshy'nin bekleme klibi kolları A-pozundan açık bırakır: DurusDuzeltici kolları indirip eli düzeltir.
	# Diğer kliplerde (konuşma, eğilme, öfke, diz çökme) kolları klip belirler.
	_duzeltici_hedef = 1.0 if ad == "bekle" else 0.0
	_oynatici.speed_scale = 1.0
	_oynatici.play(_klipler[ad], GECIS)
	return _klip_sirasi


func _klipleri_yukle(ad: String) -> void:
	for hareket: String in HAREKETLER:
		_hareketi_yukle(ad, hareket)


func _hareketi_yukle(ad: String, hareket: String) -> void:
	_klip_aramalari[hareket] = true
	if not is_instance_valid(_oynatici):
		return
	var kok := _oynatici.get_node_or_null(_oynatici.root_node)
	if kok == null:
		return
	var anim: Animation
	var iskelete_uyarla := false
	if not ad.is_empty():
		var kisisel_yol := Dunya3B.hareket_yolu(ad, hareket)
		if not kisisel_yol.is_empty():
			anim = _klip_al(kisisel_yol)
			if anim != null and not _izler_cozulur(anim, kok, hareket in HAREKETLER and hareket != "kos"):
				anim = null
		if anim == null:
			anim = _tripo_klip_al("%s%s_%s.glb" % [TripoAnimasyonDogrulayici.TRIPO_HAREKET_KOK, ad, hareket], kok, hareket)
			iskelete_uyarla = anim != null and not anim.has_meta(&"retarget")
	if anim == null and ORTAK_KLIPLER.has(hareket):
		var adlar: Array[String] = [hareket]
		var yedek: String = ORTAK_KLIPLER[hareket]
		if yedek != hareket:
			adlar.append(yedek)
		for ortak_ad in adlar:
			anim = _tripo_klip_al("%sciftci_%s.glb" % [TripoAnimasyonDogrulayici.TRIPO_HAREKET_KOK, ortak_ad], kok, ortak_ad)
			if anim == null:
				anim = _uyumlu_klip_al("res://assets/model/karakter/muhafiz_%s.glb" % ortak_ad, kok)
				iskelete_uyarla = anim != null
			else:
				iskelete_uyarla = not anim.has_meta(&"retarget")
			if anim != null:
				break
	if anim == null:
		return

	# İçe aktarılan kitaplık paylaşılıyor. Oyuncuya özel, ortak ve yedek klipleri oraya yazma.
	var kitap: AnimationLibrary
	if _oynatici.has_animation_library(&"karakter_hareketleri"):
		kitap = _oynatici.get_animation_library(&"karakter_hareketleri")
	else:
		kitap = AnimationLibrary.new()
		_oynatici.add_animation_library(&"karakter_hareketleri", kitap)
	anim = anim.duplicate()
	if hareket in ["kos", "sinsi_yuru", "yagmur_yuru"]:
		_yuru_animasyonu_temizle(anim, _iskelet)
	else:
		_uzuv_konumlarini_temizle(anim)
	if hareket in KALCA_XZ_SIFIR and not anim.has_meta(&"retarget"):
		_kalca_xz_sifirla(anim)
	if iskelete_uyarla and not anim.has_meta(&"retarget"):
		_ortak_klibi_uyarla(anim)
	if hareket == "bekle":
		_sakin_bekle_yatistir(anim)
	anim.loop_mode = Animation.LOOP_LINEAR if hareket in DONGULU else Animation.LOOP_NONE
	var klip_adi := "m_" + hareket
	kitap.add_animation(klip_adi, anim)
	_klipler[hareket] = "karakter_hareketleri/" + klip_adi


## Tripo klibi kemik haritasıyla bu iskelete basılır. %80 altı uyarıdır, klip düşmez.
func _tripo_klip_al(yol: String, kok: Node, hareket: String) -> Animation:
	if not ResourceLoader.exists(yol) or _iskelet == null:
		return null
	var anim := TripoRetarget.uygula(yol, _iskelet, kok, hareket in KALCA_XZ_SIFIR)
	if anim == null:
		return null
	var oran := TripoRetarget.eslesme_orani(anim)
	var cozulen := _izler_cozulur(anim, kok, false)
	if oran < IZ_ESIGI or not cozulen:
		push_warning("Tripo klip eşiğin altında (eşleşme %.0f%%, iz %s): %s" % [oran * 100.0, "tamam" if cozulen else "eksik", yol])
	return anim


func _uyumlu_klip_al(yol: String, kok: Node) -> Animation:
	if ResourceLoader.exists(yol):
		var anim := _klip_al(yol)
		if anim != null and _ortak_iskelet_uyumlu(anim) and _izler_cozulur(anim, kok, false):
			return anim
	return null


## Aynı isimler tek başına yeterli değil: hiyerarşi ve dinlenme eksenleri de eşleşmeli.
func _ortak_iskelet_uyumlu(anim: Animation) -> bool:
	if _iskelet == null:
		return false
	var kaynak: Dictionary = anim.get_meta(&"klip_iskeleti", {})
	if kaynak.size() != _iskelet.get_bone_count():
		return false
	for i in _iskelet.get_bone_count():
		var ad := _iskelet.get_bone_name(i)
		if not kaynak.has(ad):
			return false
		var ust := _iskelet.get_bone_parent(i)
		var ust_ad: String = _iskelet.get_bone_name(ust) if ust >= 0 else ""
		var kayit: Array = kaynak[ad]
		var dinlenme := _iskelet.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion()
		if kayit[0] != ust_ad or dinlenme.angle_to(kayit[1]) > ORTAK_ISKELET_ACISI:
			return false
	return true


func _ortak_klibi_uyarla(anim: Animation) -> void:
	var kaynak: Dictionary = anim.get_meta(&"klip_iskeleti", {})
	for i in anim.get_track_count():
		var ad := String(anim.track_get_path(i).get_concatenated_subnames())
		var kemik := _iskelet.find_bone(ad)
		if kemik < 0 or not kaynak.has(ad):
			continue
		var kayit: Array = kaynak[ad]
		var hedef := _iskelet.get_bone_rest(kemik)
		match anim.track_get_type(i):
			Animation.TYPE_ROTATION_3D:
				var kaynak_donus: Quaternion = kayit[1]
				var fark := hedef.basis.orthonormalized().get_rotation_quaternion() * kaynak_donus.inverse()
				for k in anim.track_get_key_count(i):
					var donus: Quaternion = anim.track_get_key_value(i, k)
					anim.track_set_key_value(i, k, (fark * donus).normalized())
			Animation.TYPE_POSITION_3D:
				var kok: Vector3 = kayit[2]
				var oran := hedef.origin.length() / kok.length() if kok.length_squared() > 0.0001 else 1.0
				for k in anim.track_get_key_count(i):
					var konum: Vector3 = anim.track_get_key_value(i, k)
					anim.track_set_key_value(i, k, hedef.origin + (konum - kok) * oran)


static func _skelet_olcegi(sk: Skeleton3D) -> float:
	if sk == null:
		return 1.0
	var kalca_idx := sk.find_bone("Hips")
	if kalca_idx < 0:
		kalca_idx = sk.find_bone("Pelvis")
	if kalca_idx >= 0:
		return maxf(0.5, absf(sk.get_bone_rest(kalca_idx).origin.y))
	return 1.0


static func _yuru_animasyonu_temizle(anim: Animation, sk: Skeleton3D) -> void:
	_uzuv_konumlarini_temizle(anim)
	var esik := 0.15 * _skelet_olcegi(sk)
	for i in anim.get_track_count():
		if anim.track_get_type(i) != Animation.TYPE_POSITION_3D:
			continue
		var sub := String(anim.track_get_path(i).get_concatenated_subnames())
		if not sub in ["Hips", "Pelvis", "Root", "Hip"]:
			continue
		var k_say := anim.track_get_key_count(i)
		if k_say <= 1:
			continue
		var minx := 1e9
		var maxx := -1e9
		var minz := 1e9
		var maxz := -1e9
		for k in k_say:
			var v: Vector3 = anim.track_get_key_value(i, k)
			minx = minf(minx, v.x)
			maxx = maxf(maxx, v.x)
			minz = minf(minz, v.z)
			maxz = maxf(maxz, v.z)
		if Vector2(maxx - minx, maxz - minz).length() > esik:
			var p0: Vector3 = anim.track_get_key_value(i, 0)
			for k in k_say:
				var vk: Vector3 = anim.track_get_key_value(i, k)
				anim.track_set_key_value(i, k, Vector3(p0.x, vk.y, p0.z))


static func _kalca_xz_sifirla(anim: Animation) -> void:
	for i in anim.get_track_count():
		if anim.track_get_type(i) != Animation.TYPE_POSITION_3D:
			continue
		var sub := String(anim.track_get_path(i).get_concatenated_subnames())
		if not sub in ["Hips", "Pelvis", "Root", "Hip"]:
			continue
		for k in anim.track_get_key_count(i):
			var v: Vector3 = anim.track_get_key_value(i, k)
			anim.track_set_key_value(i, k, Vector3(0.0, v.y, 0.0))


static func _uzuv_konumlarini_temizle(anim: Animation) -> void:
	for i in range(anim.get_track_count() - 1, -1, -1):
		if anim.track_get_type(i) == Animation.TYPE_POSITION_3D:
			var sub := String(anim.track_get_path(i).get_concatenated_subnames())
			if not sub in ["Hips", "Pelvis", "Root", "Hip"]:
				anim.remove_track(i)


## CIL-23: Boşta kalça/kök salınımını bastırır (`<= 2 cm / sn`), canlı nefes ve yavaş bakışı DurusDuzeltici'ya bırakır.
static func _sakin_bekle_yatistir(anim: Animation) -> void:
	for i in anim.get_track_count():
		var tur := anim.track_get_type(i)
		var sub := String(anim.track_get_path(i).get_concatenated_subnames())
		var k_say := anim.track_get_key_count(i)
		if k_say <= 1:
			continue
		if tur == Animation.TYPE_POSITION_3D and sub in ["Hips", "Pelvis", "Root", "Hip"]:
			var p0: Vector3 = anim.track_get_key_value(i, 0)
			for k in k_say:
				anim.track_set_key_value(i, k, p0)
		elif tur == Animation.TYPE_ROTATION_3D and sub in ["Hips", "Spine", "Spine01", "Spine02", "neck", "Head", "LeftUpLeg", "RightUpLeg"]:
			var r0: Quaternion = anim.track_get_key_value(i, 0)
			for k in k_say:
				var rk: Quaternion = anim.track_get_key_value(i, k)
				anim.track_set_key_value(i, k, rk.slerp(r0, 0.92))


static func _klip_al(yol: String) -> Animation:
	if _klip_onbellek.has(yol):
		var kayit: Variant = _klip_onbellek[yol]
		return kayit if kayit is Animation else null
	if not ResourceLoader.exists(yol):
		_klip_onbellek[yol] = null
		return null
	var anim: Animation = null
	var kaynak := load(yol)
	if kaynak is Animation:
		_klip_onbellek[yol] = kaynak
		return kaynak
	var sahne := kaynak as PackedScene
	if sahne != null:
		var n := sahne.instantiate()
		var ap := n.find_children("*", "AnimationPlayer", true, false)
		if not ap.is_empty():
			var o := ap[0] as AnimationPlayer
			var ad := preload("res://src/dunya/guvenli_karakter_animasyonu.gd").ilk(o)
			if not ad.is_empty():
				anim = o.get_animation(ad)
				var iskeletler := n.find_children("*", "Skeleton3D", true, false)
				if not iskeletler.is_empty():
					var kaynak_iskelet := iskeletler[0] as Skeleton3D
					var imza := {}
					for i in kaynak_iskelet.get_bone_count():
						var ust := kaynak_iskelet.get_bone_parent(i)
						var dinlenme := kaynak_iskelet.get_bone_rest(i)
						imza[kaynak_iskelet.get_bone_name(i)] = [kaynak_iskelet.get_bone_name(ust) if ust >= 0 else "",
							dinlenme.basis.orthonormalized().get_rotation_quaternion(), dinlenme.origin]
					anim.set_meta(&"klip_iskeleti", imza)
		n.free()
	_klip_onbellek[yol] = anim
	return anim


func _izler_cozulur(anim: Animation, kok: Node, ilk_pozu_denetle: bool = true) -> bool:
	var toplam := 0
	var cozulen := 0
	for i in anim.get_track_count():
		var yol := anim.track_get_path(i)
		toplam += 1
		var dugum := kok.get_node_or_null(NodePath(String(yol.get_concatenated_names())))
		if dugum is Skeleton3D:
			var iskelet := dugum as Skeleton3D
			var kemik_ad := String(yol.get_concatenated_subnames())
			var kemik := iskelet.find_bone(kemik_ad)
			if kemik < 0:
				continue
			if ilk_pozu_denetle and anim.track_get_key_count(i) > 0:
				var tur := anim.track_get_type(i)
				var dinlenme := iskelet.get_bone_rest(kemik)
				if tur == Animation.TYPE_ROTATION_3D:
					var q0 := (anim.track_get_key_value(i, 0) as Quaternion).normalized()
					var qr := dinlenme.basis.orthonormalized().get_rotation_quaternion()
					var aci := q0.angle_to(qr)
					if kemik_ad == "Hips" and aci > deg_to_rad(55.0):
						return false
					if kemik_ad in ["Spine", "Spine01", "Spine02"] and aci > deg_to_rad(30.0):
						return false
					if kemik_ad in ["neck", "Head"] and aci > deg_to_rad(40.0):
						return false
					if kemik_ad in ["LeftShoulder", "RightShoulder"] and aci > deg_to_rad(46.0):
						return false
			cozulen += 1
		elif dugum != null:
			cozulen += 1
	return toplam > 0 and float(cozulen) / toplam >= IZ_ESIGI


## Duruş düzelticisi (avuç ölçüsü için); iskeletsiz modelde null.
func duzeltici() -> DurusDuzeltici:
	return _duzeltici


## Nokta, yuru() hedefi gibi karakterin üst düğümünün koordinatlarındadır.
## İlk yerleştirmede yön hazırdır; sahnedeki sonraki bakışlar yumuşak döner.
func bak(nokta: Vector3) -> void:
	_yone_don(nokta - position, _sahneye_giris_karesi == Engine.get_process_frames())


func don(nokta: Vector3) -> void:
	var t := _yone_don(nokta - position)
	if t != null:
		await t.finished


func donuyor_mu() -> bool:
	return _donus != null and _donus.is_running()


func _yone_don(yon: Vector3, kurulum: bool = false) -> Tween:
	if Vector2(yon.x, yon.z).length_squared() <= 0.0001:
		return null
	var aci := atan2(yon.x, yon.z) - _model_on_acisi
	if _donus != null and _donus.is_running():
		if is_zero_approx(wrapf(aci - _donus_hedefi, -PI, PI)):
			return _donus
		_donus.kill()
	_donus_hedefi = aci
	var hedef := rotation.y + wrapf(aci - rotation.y, -PI, PI)
	if kurulum or not is_inside_tree():
		rotation.y = hedef
		return null
	if is_equal_approx(rotation.y, hedef):
		return null
	_donus = create_tween()
	_donus.tween_property(self, "rotation:y", hedef, DONUS_SURESI).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return _donus


## Ayak bileğinden parmak ucuna baktığımızda Meshy modelleri +Z'ye bakar.
## Aynı kemikleri olan farklı yönlü içe aktarmalarda model uzayındaki önü ölç.
func _model_onunu_bul(iskelet: Skeleton3D) -> float:
	var yon := Vector3.ZERO
	for taraf in ["Left", "Right"]:
		var ayak := iskelet.find_bone(taraf + "Foot")
		var parmak := iskelet.find_bone(taraf + "ToeBase")
		if ayak >= 0 and parmak >= 0:
			yon += iskelet.get_bone_global_rest(parmak).origin - iskelet.get_bone_global_rest(ayak).origin
	var dugum: Node3D = iskelet
	while dugum != self:
		yon = dugum.basis * yon
		dugum = dugum.get_parent_node_3d()
		if dugum == null:
			return 0.0
	var yatay := Vector2(yon.x, yon.z)
	if yatay.length_squared() < 0.000001:
		return 0.0
	# İki ayaktaki doğal dışa basış modelin gövde yönünü saptırmasın.
	if absf(yon.z) >= absf(yon.x):
		return PI if yon.z < 0.0 else 0.0
	return signf(yon.x) * PI / 2.0


func mevcut_gorunurluk() -> float:
	return _gorunurluk


## Önceki solma sürüyorsa güncel görünürlükten başlar.
func gorunurluk_gecis(hedef: float, sure: float = 1.6) -> void:
	hedef = clampf(hedef, 0.0, 1.0)
	if not is_inside_tree() or sure <= 0.01:
		if _gorunurluk_tween != null and _gorunurluk_tween.is_valid():
			_gorunurluk_tween.kill()
		gorunurluk(hedef)
		return
	if _gorunurluk_tween != null and _gorunurluk_tween.is_running():
		if is_equal_approx(hedef, _gorunurluk_hedefi):
			await _gorunurluk_tween.finished
			return
		_gorunurluk_tween.kill()
	if is_equal_approx(hedef, _gorunurluk):
		return
	_gorunurluk_hedefi = hedef
	_parcalar.clear()
	_gorunurluk_tween = create_tween()
	_gorunurluk_tween.tween_method(gorunurluk, _gorunurluk, hedef, sure)
	await _gorunurluk_tween.finished


func solarak_sil(sure: float) -> void:
	await gorunurluk_gecis(0.0, sure)
	queue_free()


## Görünürlük 0..1: uzakta sise karışan ya da sisten çıkan kişi ani belirmez, yavaşça görünür olur.
func gorunurluk(deger: float) -> void:
	deger = clampf(deger, 0.0, 1.0)
	if is_equal_approx(deger, _gorunurluk):
		return
	_gorunurluk = deger
	if _parcalar.is_empty():
		for n in find_children("*", "GeometryInstance3D", true, false):
			_parcalar.append(n as GeometryInstance3D)
		for n in find_children("*", "OmniLight3D", true, false):
			if not n.has_meta(&"solma_taban_enerjisi"):
				n.set_meta(&"solma_taban_enerjisi", (n as OmniLight3D).light_energy)
	for p in _parcalar:
		if is_instance_valid(p):
			p.transparency = 1.0 - deger
			p.visible = deger > 0.01
	for n in find_children("*", "OmniLight3D", true, false):
		(n as OmniLight3D).light_energy = float(n.get_meta(&"solma_taban_enerjisi", 1.0)) * deger


## Yürüme animasyonunun izlerini kullanarak dinlenme pozunda duran döngülü "bekle" animasyonu kurar.
## Aynı modelin kopyaları kitaplığı paylaşır; bir kez kurulur.
func _bekle_animasyonu_kur(sk: Skeleton3D) -> void:
	if _oynatici.has_animation(BEKLE):
		return
	var yuru_anim := _oynatici.get_animation(_anim)
	var a := Animation.new()
	a.length = 2.0
	a.loop_mode = Animation.LOOP_LINEAR
	for i in yuru_anim.get_track_count():
		var tur := yuru_anim.track_get_type(i)
		if tur != Animation.TYPE_ROTATION_3D and tur != Animation.TYPE_POSITION_3D:
			continue
		var yol := yuru_anim.track_get_path(i)
		var kemik := sk.find_bone(String(yol.get_concatenated_subnames()))
		if kemik < 0:
			continue
		var dinlenme := sk.get_bone_rest(kemik)
		var iz := a.add_track(tur)
		a.track_set_path(iz, yol)
		if tur == Animation.TYPE_ROTATION_3D:
			a.rotation_track_insert_key(iz, 0.0, dinlenme.basis.get_rotation_quaternion())
		else:
			a.position_track_insert_key(iz, 0.0, dinlenme.origin)
	var kitap: AnimationLibrary = _oynatici.get_animation_library(&"") if _oynatici.has_animation_library(&"") else null
	if kitap == null:
		kitap = AnimationLibrary.new()
		_oynatici.add_animation_library(&"", kitap)
	kitap.add_animation(BEKLE, a)
