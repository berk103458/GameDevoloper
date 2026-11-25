# res://src/koy/gorsel/koy_ses_alani.gd
# Kapı Muhafızı (GameDevoloper) — Adım 6 (v2 Denetlenmiş Sürüm):
# 3B Köy Ekranı LOD Ses Havuzu, Paylaşılan Animasyon Koruması, De-Flanging (ANI-12),
# Kamera İrtifa Miksajı ve 3B Konumsal Gece/Kriz Olayları
class_name KoySesAlani
extends Node3D

## RTX 3050 (4 GB VRAM) 60 FPS hedefinde 20-30 animasyonlu köylü, hayvanlar ve atölyeler için
## mesafe tabanlı (LOD) 3B ses havuzu, Mixamo/Blender AnimationPlayer kare senkronizasyonu,
## kamera irtifasına bağlı rüzgar/detay miksajı ve noktasal 3B kriz yayıcıları sağlar.

signal zanaat_mikro_gecikmeli_tetiklendi(ses_kodu: String, gecikme_sn: float)
signal kamera_irtifa_miksaji_degisti(irtifa_orani: float, ruzgar_db: float, detay_kisma_db: float)
signal olay_3b_basladi(olay_tipi: String, envanter_kodu: String, dunya_konumu: Vector3)
signal olay_3b_durduruldu(olay_tipi: String)

@export var ses_yoneticisi_yolu: NodePath = ^"/root/SesYoneticisi"
@export var aktif_kamera: Camera3D
@export var maks_duyma_mesafesi: float = 42.0
@export var lod_kontrol_araligi_sn: float = 0.25
@export var mikro_gecikme_etkin: bool = true
@export var irtifa_alt_sinir_m: float = 12.0
@export var irtifa_ust_sinir_m: float = 62.0

const MAKS_3B_SES_KAYNAGI: int = 8
const MAKS_OLAY_YAYICI: int = 6
const UZAK_FILTRE_HZ: float = 1800.0
const DE_FLANGING_MIN_GECIKME_SN: float = 0.0
const DE_FLANGING_MAKS_GECIKME_SN: float = 0.035
const CAKISMA_PENCERESI_MS: int = 15
const YIGILMA_SONUM_DB: float = -1.5
const ANAHTAR_ESIK_SN: float = 0.02

const YEDEK_CALISMA_KLIP_ADLARI: Array[String] = ["calis", "m_calis", "dov", "pisir"]
const YEDEK_YURUME_KLIP_ADLARI: Array[String] = ["yuru", "m_yuru", "walk"]

const DETAY_SES_KODLARI: Array[String] = [
	"SES-ADIM",
	"SES-INSAAT",
	"SES-HASAT",
	"SES-EKIM",
	"SES-FOLEY-METAL",
	"SES-FOLEY-KABZA",
	"SES-FOLEY-DERI",
	"SES-KOYUN",
	"SES-KECI",
	"SES-AT",
]

# ZanaatTuru (src/koy/zanaat_turu.gd) 21 uzmanlığı + yapı/rol takma adları
const ZANAAT_SES_ESLESMESI: Dictionary = {
	"oduncu": "SES-INSAAT",
	"marangoz": "SES-INSAAT",
	"insaatci": "SES-INSAAT",
	"tas_ustasi": "SES-INSAAT",
	"madenci": "SES-INSAAT",
	"demirci": "SES-FOLEY-METAL",
	"kalayci": "SES-FOLEY-METAL",
	"cebeci": "SES-FOLEY-METAL",
	"ciftci": "SES-HASAT",
	"bagci": "SES-HASAT",
	"bostanci": "SES-EKIM",
	"su_ustasi": "SES-EKIM",
	"su_tasiyici": "SES-EKIM",
	"coban": "SES-KOYUN",
	"kececi": "SES-KECI",
	"bezci": "SES-FOLEY-DERI",
	"sarac": "SES-FOLEY-DERI",
	"comlekci": "SES-INSAAT",
	"degirmenci": "SES-INSAAT",
	"cerrah": "SES-FOLEY-KAGIT",
	"otaci": "SES-FOLEY-KAGIT",
	"katip": "SES-FOLEY-KAGIT",
	"tellal": "SES-KALABALIK",
	"esnaf": "SES-FOLEY-SIKKE",
	"asker": "SES-FOLEY-KABZA",
	"muhafiz": "SES-FOLEY-KABZA",
	"kesif_eri": "SES-FOLEY-KABZA",
	"avci": "SES-OK",
	"davulcu": "SES-DUGUN",
	"kervanci": "SES-KERVAN",
	"at_bakicisi": "SES-AT",
}

const OLAY_3B_SES_HARITASI: Dictionary = {
	"yangin": "SES-YANGIN",
	"ambar_yangin": "SES-YANGIN",
	"kitlik_arbedesi": "SES-KAVGA",
	"kitlik_arbede": "SES-KAVGA",
	"cekirge_surusu": "SES-CEKIRGE",
	"cekirge_istilasi": "SES-CEKIRGE",
	"koy_dugunu": "SES-DUGUN",
	"kurt_baskini": "SES-KURT",
	"yagmur": "SES-YAGMUR",
	"pazar": "SES-ORTAM-PAZAR",
	"kervan": "SES-KERVAN",
}

const OLAY_DONGULU_KODLAR: Array[String] = [
	"SES-YANGIN",
	"SES-CEKIRGE",
	"SES-DUGUN",
	"SES-YAGMUR",
	"SES-ORTAM-PAZAR",
	"SES-KALABALIK",
	"SES-RUZGAR",
	"SES-ORTAM-MESALE",
]

var ses_yoneticisi: SesYoneticisi = null

var _havuz_3b: Array[AudioStreamPlayer3D] = []
var _havuz_meta: Array[Dictionary] = []
var _havuz_indeksi: int = 0
var _meydan_calari: AudioStreamPlayer3D
var _ruzgar_irtifa_calari: AudioStreamPlayer
var _olay_yayicilar: Dictionary = {}
var _olay_kalan_sure: Dictionary = {}
var _atolye_yayicilar: Dictionary = {}
var _yerel_akis_onbellek: Dictionary = {}
var _dongu_akis_onbellek: Dictionary = {}
var _bekleyen_mikro_sesler: Array[Dictionary] = []
var _son_tetikleme_ms: Dictionary = {}
var _iz_eklenen_animasyonlar: Array[Dictionary] = []
var _zaman_sayaci: float = 0.0
var _mevcut_mevsim: String = "Ilkbahar"
var _mevcut_faz: String = "Gunduz"
var _aktif_tween: Tween = null

var son_hesaplanan_mikro_gecikme_sn: float = 0.0
var mevcut_irtifa_orani: float = 0.0
var mevcut_ruzgar_db: float = -30.0
var mevcut_detay_kisma_db: float = 0.0


func _ready() -> void:
	_uzak_bus_garanti_et()
	if aktif_kamera == null and get_viewport() != null:
		aktif_kamera = get_viewport().get_camera_3d()

	for i in range(MAKS_3B_SES_KAYNAGI):
		var p3d := _yeni_3b_oynatici(6.0, maks_duyma_mesafesi)
		add_child(p3d)
		_havuz_3b.append(p3d)
		_havuz_meta.append({
			"kod": "",
			"taban_db": 0.0,
			"zemin_ofset_db": 0.0,
		})

	_meydan_calari = _yeni_3b_oynatici(8.0, 35.0)
	add_child(_meydan_calari)

	_ruzgar_irtifa_calari = AudioStreamPlayer.new()
	_ruzgar_irtifa_calari.bus = SesYoneticisi.BUS_ORTAM_UZAK
	_ruzgar_irtifa_calari.volume_db = -30.0
	add_child(_ruzgar_irtifa_calari)

	kamera_irtifa_miksaji_uygula()


func _exit_tree() -> void:
	if _aktif_tween != null and _aktif_tween.is_valid():
		_aktif_tween.kill()
	_aktif_tween = null

	_bekleyen_mikro_sesler.clear()
	_olay_kalan_sure.clear()
	_havuz_meta.clear()
	_son_tetikleme_ms.clear()

	var tum_3b: Array = []
	tum_3b.append_array(_havuz_3b)
	if is_instance_valid(_meydan_calari):
		tum_3b.append(_meydan_calari)
	tum_3b.append_array(_olay_yayicilar.values())
	tum_3b.append_array(_atolye_yayicilar.values())

	for calar in tum_3b:
		if is_instance_valid(calar) and calar is AudioStreamPlayer3D:
			(calar as AudioStreamPlayer3D).stop()
			(calar as AudioStreamPlayer3D).stream = null

	if is_instance_valid(_ruzgar_irtifa_calari):
		_ruzgar_irtifa_calari.stop()
		_ruzgar_irtifa_calari.stream = null

	_havuz_3b.clear()
	_olay_yayicilar.clear()
	_atolye_yayicilar.clear()

	for kayit in _iz_eklenen_animasyonlar:
		var ref: WeakRef = kayit.get("anim_ref", null)
		var anim: Animation = ref.get_ref() as Animation if ref != null else null
		if anim != null:
			var iz_yolu: NodePath = kayit.get("iz_yolu", NodePath())
			var idx: int = anim.find_track(iz_yolu, Animation.TYPE_METHOD)
			if idx != -1:
				anim.remove_track(idx)
	_iz_eklenen_animasyonlar.clear()

	_yerel_akis_onbellek.clear()
	_dongu_akis_onbellek.clear()


func _process(delta: float) -> void:
	_mikro_gecikme_kuyrugu_isle(delta)
	_olay_surelerini_isle(delta)

	_zaman_sayaci += delta
	if _zaman_sayaci < lod_kontrol_araligi_sn:
		return
	_zaman_sayaci = 0.0
	_uzak_sesleri_seyrelt()
	kamera_irtifa_miksaji_uygula()


func _uzak_bus_garanti_et() -> void:
	var uzak_idx: int = AudioServer.get_bus_index(SesYoneticisi.BUS_ORTAM_UZAK)
	if uzak_idx == -1:
		AudioServer.add_bus()
		uzak_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(uzak_idx, SesYoneticisi.BUS_ORTAM_UZAK)
		AudioServer.set_bus_send(uzak_idx, SesYoneticisi.BUS_MASTER)
	if AudioServer.get_bus_effect_count(uzak_idx) == 0:
		var lpf := AudioEffectLowPassFilter.new()
		lpf.cutoff_hz = UZAK_FILTRE_HZ
		lpf.resonance = 0.45
		AudioServer.add_bus_effect(uzak_idx, lpf)

		var reverb := AudioEffectReverb.new()
		reverb.room_size = 0.65
		reverb.damping = 0.75
		reverb.wet = 0.14
		reverb.dry = 0.86
		AudioServer.add_bus_effect(uzak_idx, reverb)


func _yeni_3b_oynatici(birim_boyut: float, maks_mesafe: float) -> AudioStreamPlayer3D:
	var p3d := AudioStreamPlayer3D.new()
	p3d.bus = SesYoneticisi.BUS_ORTAM_UZAK
	p3d.unit_size = birim_boyut
	p3d.max_distance = maks_mesafe
	p3d.attenuation_filter_cutoff_hz = UZAK_FILTRE_HZ
	p3d.attenuation_filter_db = -18.0
	p3d.panning_strength = 0.85
	return p3d


func _ses_yoneticisi_al() -> SesYoneticisi:
	if is_instance_valid(ses_yoneticisi):
		return ses_yoneticisi
	if has_node(ses_yoneticisi_yolu):
		ses_yoneticisi = get_node(ses_yoneticisi_yolu) as SesYoneticisi
		return ses_yoneticisi
	if is_inside_tree() and get_tree() != null and get_tree().root != null:
		if get_tree().root.has_node("SesYoneticisi"):
			ses_yoneticisi = get_tree().root.get_node("SesYoneticisi") as SesYoneticisi
			return ses_yoneticisi
	return null


func _akis_getir(envanter_kodu: String, dongu_mu: bool = false) -> AudioStream:
	if dongu_mu and _dongu_akis_onbellek.has(envanter_kodu):
		return _dongu_akis_onbellek[envanter_kodu]

	var yol: String = SesYoneticisi.SES_TABLOSU.get(envanter_kodu, "")
	if yol.is_empty():
		return null

	var akis: AudioStream = null
	var sy := _ses_yoneticisi_al()
	if sy != null and sy.has_method("_akis_yukle"):
		akis = sy._akis_yukle(yol)
	elif _yerel_akis_onbellek.has(yol):
		akis = _yerel_akis_onbellek[yol]
	elif ResourceLoader.exists(yol):
		akis = ResourceLoader.load(yol) as AudioStream
		if akis != null:
			_yerel_akis_onbellek[yol] = akis

	if akis == null or not dongu_mu:
		return akis

	var dongulu := _dongulu_akis_hazirla(akis)
	_dongu_akis_onbellek[envanter_kodu] = dongulu
	return dongulu


func _dongulu_akis_hazirla(kaynak: AudioStream) -> AudioStream:
	if kaynak is AudioStreamWAV:
		var wav := (kaynak as AudioStreamWAV).duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * float(wav.mix_rate))
		return wav
	if kaynak is AudioStreamOggVorbis:
		var ogg := kaynak.duplicate() as AudioStreamOggVorbis
		ogg.loop = true
		return ogg
	return kaynak


func _uzak_sesleri_seyrelt() -> void:
	if aktif_kamera == null and is_inside_tree() and get_viewport() != null:
		aktif_kamera = get_viewport().get_camera_3d()
	if not is_instance_valid(aktif_kamera):
		return

	var kamera_konumu: Vector3 = aktif_kamera.global_position
	for p3d in _havuz_3b:
		if is_instance_valid(p3d) and p3d.playing and p3d.global_position.distance_to(kamera_konumu) > maks_duyma_mesafesi:
			p3d.stop()


## Kamera irtifası (Zoom/Tilt) yükseldikçe bozkır rüzgarını (SES-RUZGAR) belirginleştirir,
## yerdeki tekil adım/çekiç detay seslerini yumuşakça kısar.
func kamera_irtifa_miksaji_uygula(kamera_y_gecersizse_aktif: float = -1.0) -> Dictionary:
	var y: float = kamera_y_gecersizse_aktif
	if y < 0.0:
		if not is_instance_valid(aktif_kamera) and is_inside_tree() and get_viewport() != null:
			aktif_kamera = get_viewport().get_camera_3d()
		if is_instance_valid(aktif_kamera):
			y = aktif_kamera.global_position.y
		else:
			y = irtifa_alt_sinir_m

	var aralik: float = maxf(irtifa_ust_sinir_m - irtifa_alt_sinir_m, 1.0)
	mevcut_irtifa_orani = clampf((y - irtifa_alt_sinir_m) / aralik, 0.0, 1.0)

	var mevsim_ek_db: float = 2.0 if _mevcut_mevsim.to_lower() in ["kis", "kış", "sonbahar"] else 0.0
	mevcut_ruzgar_db = lerpf(-30.0, -5.5, mevcut_irtifa_orani) + mevsim_ek_db
	mevcut_ruzgar_db = clampf(mevcut_ruzgar_db, -36.0, -2.0)
	mevcut_detay_kisma_db = lerpf(0.0, -14.0, mevcut_irtifa_orani)

	if is_instance_valid(_ruzgar_irtifa_calari):
		if mevcut_irtifa_orani < 0.03:
			if _ruzgar_irtifa_calari.playing:
				_ruzgar_irtifa_calari.stop()
		else:
			if not _ruzgar_irtifa_calari.playing:
				var ruzgar_akisi := _akis_getir("SES-RUZGAR", true)
				if ruzgar_akisi != null:
					_ruzgar_irtifa_calari.stream = ruzgar_akisi
					_ruzgar_irtifa_calari.play()
			_ruzgar_irtifa_calari.volume_db = mevcut_ruzgar_db

	for i in range(_havuz_3b.size()):
		var p3d: AudioStreamPlayer3D = _havuz_3b[i]
		if is_instance_valid(p3d) and p3d.playing and i < _havuz_meta.size():
			var meta: Dictionary = _havuz_meta[i]
			var kod: String = str(meta.get("kod", ""))
			if kod in DETAY_SES_KODLARI:
				var adim_ek_kisma: float = -4.0 if (kod == "SES-ADIM" and mevcut_irtifa_orani > 0.75) else 0.0
				p3d.volume_db = float(meta.get("taban_db", 0.0)) + float(meta.get("zemin_ofset_db", 0.0)) + mevcut_detay_kisma_db + adim_ek_kisma

	kamera_irtifa_miksaji_degisti.emit(mevcut_irtifa_orani, mevcut_ruzgar_db, mevcut_detay_kisma_db)
	return {
		"irtifa_orani": mevcut_irtifa_orani,
		"ruzgar_db": mevcut_ruzgar_db,
		"detay_kisma_db": mevcut_detay_kisma_db,
	}


## Gündüz/Akşam/Gece fazı veya mevsim (İlkbahar, Yaz, Sonbahar, Kış) değiştiğinde köy ambiyansını günceller
func mevsim_ve_faz_guncelle(mevsim_adi: String, faz_adi: String) -> void:
	_mevcut_mevsim = mevsim_adi
	_mevcut_faz = faz_adi
	kamera_irtifa_miksaji_uygula()

	var sy := _ses_yoneticisi_al()
	if sy == null:
		return

	if mevsim_adi.to_lower() in ["kis", "kış"]:
		sy.ortam_dongusu_gecis("SES-ORTAM-KIS", 2.5)
	elif faz_adi.to_lower() == "gece":
		sy.ortam_dongusu_gecis("SES-KOY-GECE", 2.0)
	else:
		sy.ortam_dongusu_gecis("SES-KOY-GUNDUZ", 2.0)


## 3B dünya koordinatında kamera mesafesi içindeyse mekansal ses çalar
func konumda_3b_ses_cal(
	envanter_kodu: String,
	dunya_konumu: Vector3,
	ek_db: float = 0.0,
	ozel_pitch: float = -1.0
) -> void:
	if is_instance_valid(aktif_kamera) and aktif_kamera.global_position.distance_to(dunya_konumu) > maks_duyma_mesafesi:
		return

	var akis: AudioStream = _akis_getir(envanter_kodu, false)
	if akis == null or _havuz_3b.is_empty():
		return

	var secilen_idx: int = _uygun_3b_calar_sec()
	var p3d: AudioStreamPlayer3D = _havuz_3b[secilen_idx]
	var detay_ofset: float = mevcut_detay_kisma_db if envanter_kodu in DETAY_SES_KODLARI else 0.0
	if envanter_kodu == "SES-ADIM" and mevcut_irtifa_orani > 0.75:
		detay_ofset -= 4.0

	p3d.stop()
	p3d.global_position = dunya_konumu
	p3d.stream = akis
	p3d.volume_db = ek_db + detay_ofset
	p3d.pitch_scale = ozel_pitch if ozel_pitch > 0.0 else randf_range(0.93, 1.07)
	p3d.play()

	if secilen_idx < _havuz_meta.size():
		_havuz_meta[secilen_idx] = {
			"kod": envanter_kodu,
			"taban_db": ek_db,
			"zemin_ofset_db": 0.0,
		}


func _uygun_3b_calar_sec() -> int:
	for i in range(_havuz_3b.size()):
		var aday_idx: int = (_havuz_indeksi + i) % _havuz_3b.size()
		if is_instance_valid(_havuz_3b[aday_idx]) and not _havuz_3b[aday_idx].playing:
			_havuz_indeksi = (aday_idx + 1) % _havuz_3b.size()
			return aday_idx

	if is_instance_valid(aktif_kamera):
		var cam_pos: Vector3 = aktif_kamera.global_position
		var en_uzak_adim_idx: int = -1
		var en_uzak_adim_d2: float = -1.0
		var en_uzak_idx: int = 0
		var en_uzak_d2: float = -1.0
		for i in range(_havuz_3b.size()):
			var p3d: AudioStreamPlayer3D = _havuz_3b[i]
			var d2: float = p3d.global_position.distance_squared_to(cam_pos)
			if i < _havuz_meta.size() and str(_havuz_meta[i].get("kod", "")) == "SES-ADIM" and d2 > en_uzak_adim_d2:
				en_uzak_adim_d2 = d2
				en_uzak_adim_idx = i
			if d2 > en_uzak_d2:
				en_uzak_d2 = d2
				en_uzak_idx = i
		var secilen: int = en_uzak_adim_idx if en_uzak_adim_idx != -1 else en_uzak_idx
		_havuz_indeksi = (secilen + 1) % _havuz_3b.size()
		return secilen

	var fallback: int = _havuz_indeksi
	_havuz_indeksi = (_havuz_indeksi + 1) % _havuz_3b.size()
	return fallback


## Zemin türüne ("tas", "toprak", "camur", "kar") göre adım foley'si çalar
func zemin_adim_sesi_cal(dunya_konumu: Vector3, zemin_tipi: String = "toprak") -> void:
	var pitch: float = randf_range(0.92, 1.08)
	var db: float = -3.0
	match zemin_tipi.to_lower():
		"tas", "taş", "meydan":
			pitch = randf_range(1.06, 1.18)
			db = -2.0
		"camur", "çamur", "yagmur":
			pitch = randf_range(0.78, 0.90)
			db = -3.5
		"kar", "kis", "kış":
			pitch = randf_range(0.72, 0.84)
			db = -4.5
	konumda_3b_ses_cal("SES-ADIM", dunya_konumu, db, pitch)


## Aynı atölyede çalışan köylülerin çekiç/balta vuruşlarında faz çakışmasını (flanging) önlemek için
## 0.0 - 0.035 sn arası mikro-gecikme uygular ve gecikme süresini döndürür.
func zanaat_vurusu_cal(ses_kodu: String, dunya_konumu: Vector3, ek_db: float = -2.5) -> float:
	if is_instance_valid(aktif_kamera) and aktif_kamera.global_position.distance_to(dunya_konumu) > maks_duyma_mesafesi:
		son_hesaplanan_mikro_gecikme_sn = 0.0
		return 0.0

	var simdi_ms: int = Time.get_ticks_msec()
	var son_ms: int = int(_son_tetikleme_ms.get(ses_kodu, -99999))
	var yakin_cakisma: bool = (simdi_ms - son_ms) < CAKISMA_PENCERESI_MS
	_son_tetikleme_ms[ses_kodu] = simdi_ms

	var gecikme: float = 0.0
	var son_db: float = ek_db
	if mikro_gecikme_etkin:
		var alt_sinir: float = 0.015 if yakin_cakisma else DE_FLANGING_MIN_GECIKME_SN
		gecikme = randf_range(alt_sinir, DE_FLANGING_MAKS_GECIKME_SN)
		if yakin_cakisma:
			son_db += YIGILMA_SONUM_DB

	son_hesaplanan_mikro_gecikme_sn = gecikme
	if gecikme <= 0.001:
		konumda_3b_ses_cal(ses_kodu, dunya_konumu, son_db)
	else:
		_bekleyen_mikro_sesler.append({
			"kalan": gecikme,
			"kod": ses_kodu,
			"konum": dunya_konumu,
			"db": son_db,
		})

	zanaat_mikro_gecikmeli_tetiklendi.emit(ses_kodu, gecikme)
	return gecikme


func _mikro_gecikme_kuyrugu_isle(delta: float) -> void:
	if _bekleyen_mikro_sesler.is_empty():
		return
	var kalanlar: Array[Dictionary] = []
	for kayit in _bekleyen_mikro_sesler:
		var kalan_sn: float = float(kayit.get("kalan", 0.0)) - delta
		if kalan_sn <= 0.0:
			konumda_3b_ses_cal(str(kayit.get("kod", "")), kayit.get("konum", Vector3.ZERO), float(kayit.get("db", -2.5)))
		else:
			kayit["kalan"] = kalan_sn
			kalanlar.append(kayit)
	_bekleyen_mikro_sesler = kalanlar


## Meydanda toplanan köylü sayısına göre meydan mırıltısını açar veya kısar (Bölüm B Madde 9)
func meydan_kalabalik_guncelle(meydan_konumu: Vector3, oturan_koylu_sayisi: int) -> void:
	if not is_instance_valid(_meydan_calari):
		return
	_meydan_calari.global_position = meydan_konumu
	if oturan_koylu_sayisi < 3:
		if _meydan_calari.playing:
			_meydan_calari.stop()
		return

	if not _meydan_calari.playing:
		var akis := _akis_getir("SES-KALABALIK", true)
		if akis != null:
			_meydan_calari.stream = akis
			_meydan_calari.play()
	_meydan_calari.volume_db = clampf(-12.0 + (oturan_koylu_sayisi - 3) * 1.5, -12.0, 0.0)


## 3B konumsal gece/kriz veya şenlik olayı başlatır
func kriz_veya_olay_3b_baslat(
	olay_tipi: String,
	dunya_konumu: Vector3,
	sure_sn: float = 0.0,
	ek_db: float = 0.0
) -> bool:
	var anahtar: String = olay_tipi.to_lower()
	var envanter_kodu: String = OLAY_3B_SES_HARITASI.get(anahtar, olay_tipi.to_upper())
	var dongu_mu: bool = envanter_kodu in OLAY_DONGULU_KODLAR
	var akis := _akis_getir(envanter_kodu, dongu_mu)
	if akis == null:
		return false

	var calar: AudioStreamPlayer3D = _olay_yayicilar.get(anahtar, null)
	if not is_instance_valid(calar):
		if _olay_yayicilar.size() >= MAKS_OLAY_YAYICI:
			var en_eski_anahtar: String = str(_olay_yayicilar.keys()[0])
			kriz_veya_olay_3b_durdur(en_eski_anahtar)
		calar = _yeni_3b_oynatici(10.0, maks_duyma_mesafesi * 1.45)
		add_child(calar)
		_olay_yayicilar[anahtar] = calar

	calar.stop()
	calar.global_position = dunya_konumu
	calar.stream = akis
	calar.volume_db = ek_db
	calar.pitch_scale = 1.0
	calar.play()

	if sure_sn > 0.0:
		_olay_kalan_sure[anahtar] = sure_sn
	else:
		_olay_kalan_sure.erase(anahtar)

	olay_3b_basladi.emit(anahtar, envanter_kodu, dunya_konumu)
	return true


func kriz_veya_olay_3b_durdur(olay_tipi: String) -> void:
	var anahtar: String = olay_tipi.to_lower()
	_olay_kalan_sure.erase(anahtar)
	var calar: AudioStreamPlayer3D = _olay_yayicilar.get(anahtar, null)
	if is_instance_valid(calar):
		calar.stop()
		calar.stream = null
		olay_3b_durduruldu.emit(anahtar)


func tum_olay_yayicilarini_durdur() -> void:
	for anahtar in _olay_yayicilar.keys():
		kriz_veya_olay_3b_durdur(str(anahtar))


func _olay_surelerini_isle(delta: float) -> void:
	if _olay_kalan_sure.is_empty():
		return
	var bitecekler: Array[String] = []
	for anahtar in _olay_kalan_sure.keys():
		var kalan: float = float(_olay_kalan_sure[anahtar]) - delta
		if kalan <= 0.0:
			bitecekler.append(str(anahtar))
		else:
			_olay_kalan_sure[anahtar] = kalan
	for anahtar in bitecekler:
		kriz_veya_olay_3b_durdur(anahtar)


## Ambar veya köy yangını (SES-YANGIN) 3B konumsal yayıcı
func yangin_3b_ayarla(aktif_mi: bool, dunya_konumu: Vector3 = Vector3.ZERO, sure_sn: float = 0.0) -> bool:
	if aktif_mi:
		var sy := _ses_yoneticisi_al()
		if sy != null:
			sy.ducking_tetikle(1.1)
		return kriz_veya_olay_3b_baslat("yangin", dunya_konumu, sure_sn, -1.5)
	kriz_veya_olay_3b_durdur("yangin")
	return true


## KRI-14 Ambar önü kıtlık arbedesi (SES-KAVGA) 3B konumsal yayıcı
func kitlik_arbedesi_3b_cal(ambar_konumu: Vector3, sure_sn: float = 4.0) -> bool:
	var sy := _ses_yoneticisi_al()
	if sy != null:
		sy.ducking_tetikle(1.2)
	return kriz_veya_olay_3b_baslat("kitlik_arbedesi", ambar_konumu, sure_sn, -1.0)


## Çekirge sürüsü (SES-CEKIRGE) 3B konumsal yayıcı
func cekirge_surusu_3b_ayarla(aktif_mi: bool, tarla_konumu: Vector3 = Vector3.ZERO, sure_sn: float = 0.0) -> bool:
	if aktif_mi:
		return kriz_veya_olay_3b_baslat("cekirge_surusu", tarla_konumu, sure_sn, -2.5)
	kriz_veya_olay_3b_durdur("cekirge_surusu")
	return true


## Köy düğünü (SES-DUGUN — davul-zurna) 3B konumsal yayıcı
func koy_dugunu_3b_ayarla(aktif_mi: bool, meydan_konumu: Vector3 = Vector3.ZERO, sure_sn: float = 0.0) -> bool:
	if aktif_mi:
		return kriz_veya_olay_3b_baslat("koy_dugunu", meydan_konumu, sure_sn, -3.5)
	kriz_veya_olay_3b_durdur("koy_dugunu")
	return true


## Yağmur iklimi (SES-YAGMUR) 3B konumsal yayıcı
func yagmur_ambiyansi_ayarla(aktif_mi: bool, merkez_konum: Vector3 = Vector3.ZERO) -> bool:
	if aktif_mi:
		return kriz_veya_olay_3b_baslat("yagmur", merkez_konum, 0.0, -5.0)
	kriz_veya_olay_3b_durdur("yagmur")
	return true


## Su değirmeni / demirci ocağı gibi sürekli çalışan atölyeler için 3B konumsal ambiyans
func atolye_ambiyansi_guncelle(
	atolye_kimligi: String,
	atolye_tipi: String,
	dunya_konumu: Vector3,
	calisiyor_mu: bool
) -> bool:
	var calar: AudioStreamPlayer3D = _atolye_yayicilar.get(atolye_kimligi, null)
	if not calisiyor_mu:
		if is_instance_valid(calar):
			calar.stop()
		return true

	var tip: String = atolye_tipi.to_lower()
	var ses_kodu: String = "SES-ORTAM-MESALE" if tip in ["demirci", "demirhane", "firin", "ocak"] else "SES-YAGMUR"
	var pitch: float = 0.85 if ses_kodu == "SES-ORTAM-MESALE" else 0.68
	var db: float = -6.0 if ses_kodu == "SES-ORTAM-MESALE" else -10.0

	var akis := _akis_getir(ses_kodu, true)
	if akis == null:
		return false

	if not is_instance_valid(calar):
		calar = _yeni_3b_oynatici(5.0, 26.0)
		add_child(calar)
		_atolye_yayicilar[atolye_kimligi] = calar

	calar.global_position = dunya_konumu
	if not calar.playing or calar.stream != akis:
		calar.stream = akis
		calar.volume_db = db
		calar.pitch_scale = pitch
		calar.play()
	return true


## Su değirmeni (DegirmenHareketi) 3B çark & su akışı sesi
func su_degirmeni_3b_ayarla(aktif_mi: bool, degirmen_konumu: Vector3 = Vector3.ZERO, bina_id: int = 0) -> bool:
	return atolye_ambiyansi_guncelle("degirmen_%d" % bina_id, "degirmen", degirmen_konumu, aktif_mi)


## Demirci ocağı 3B körük/ateş çıtırtısı
func demirci_ocagi_3b_ayarla(aktif_mi: bool, ocak_konumu: Vector3 = Vector3.ZERO, bina_id: int = 0) -> bool:
	return atolye_ambiyansi_guncelle("demirci_%d" % bina_id, "demirci", ocak_konumu, aktif_mi)


## Mixamo / Blender kaynaklı köylü AnimationPlayer'ına yürüme ve çalışma darbe karesi ses kancalarını bağlar.
## Paylaşılan Animation kaynaklarında mükerrer anahtar eklememek için track_find_key() koruması içerir.
func animasyon_ses_kancasi_bagla(
	anim_player: AnimationPlayer,
	koylu_dugumu: Node3D,
	meslek_tipi: String,
	calisma_anim_adi: String = "calisiyor",
	yurume_anim_adi: String = "yuruyor"
) -> void:
	if anim_player == null or koylu_dugumu == null:
		return

	var calisma_klip: String = _klip_cozumle(anim_player, calisma_anim_adi, YEDEK_CALISMA_KLIP_ADLARI)
	if not calisma_klip.is_empty():
		var anim: Animation = anim_player.get_animation(calisma_klip)
		if anim != null and anim.length > 0.0:
			var darbe_zamani: float = anim.length * 0.45
			var zanaat_kodu: String = ZANAAT_SES_ESLESMESI.get(meslek_tipi.to_lower(), "SES-INSAAT")
			_metot_izi_garanti_et(anim, koylu_dugumu, darbe_zamani, zanaat_kodu)

	var yurume_klip: String = _klip_cozumle(anim_player, yurume_anim_adi, YEDEK_YURUME_KLIP_ADLARI)
	if not yurume_klip.is_empty():
		var y_anim: Animation = anim_player.get_animation(yurume_klip)
		if y_anim != null and y_anim.length > 0.0:
			_metot_izi_garanti_et(y_anim, koylu_dugumu, y_anim.length * 0.20, "SES-ADIM")
			_metot_izi_garanti_et(y_anim, koylu_dugumu, y_anim.length * 0.70, "SES-ADIM")


func _klip_cozumle(anim_player: AnimationPlayer, birincil: String, yedekler: Array[String]) -> String:
	if not birincil.is_empty() and anim_player.has_animation(birincil):
		return birincil
	for aday in yedekler:
		if anim_player.has_animation(aday):
			return aday
	return ""


func _metot_izi_garanti_et(anim: Animation, hedef_koylu: Node3D, zaman_sn: float, ses_kodu: String) -> void:
	var iz_yolu := NodePath(get_path()) if is_inside_tree() else NodePath(".")
	var iz_idx: int = anim.find_track(iz_yolu, Animation.TYPE_METHOD)
	if iz_idx == -1:
		iz_idx = anim.add_track(Animation.TYPE_METHOD)
		anim.track_set_path(iz_idx, iz_yolu)
		_iz_eklenen_animasyonlar.append({
			"anim_ref": weakref(anim),
			"iz_yolu": iz_yolu,
		})

	# Paylaşılan Animation kaynağı koruması: aynı karede anahtar varsa yeniden ekleme
	if anim.track_find_key(iz_idx, zaman_sn, Animation.FIND_MODE_APPROX) != -1:
		return
	var en_yakin_idx: int = anim.track_find_key(iz_idx, zaman_sn, Animation.FIND_MODE_NEAREST)
	if en_yakin_idx != -1 and absf(anim.track_get_key_time(iz_idx, en_yakin_idx) - zaman_sn) <= ANAHTAR_ESIK_SN:
		return

	anim.track_insert_key(
		iz_idx,
		zaman_sn,
		{
			"method": &"_animasyon_kare_sesi_tetikle",
			"args": [ses_kodu, hedef_koylu],
		}
	)


func _animasyon_kare_sesi_tetikle(ses_kodu: String, kaynak_dugum: Node3D) -> void:
	if not is_instance_valid(kaynak_dugum):
		return
	if ses_kodu == "SES-ADIM":
		var p: Vector3 = kaynak_dugum.global_position
		var zemin: String = "kis" if _mevcut_mevsim.to_lower() in ["kis", "kış"] else ("tas" if absf(p.x) <= 4.0 and absf(p.z) <= 4.0 else "toprak")
		zemin_adim_sesi_cal(p, zemin)
		return
	zanaat_vurusu_cal(ses_kodu, kaynak_dugum.global_position, -2.5)


## Korumalı KoyYonetimSahnesi'ne dokunmadan dışarıdan sahneyi ve kamerayı bağlayan ince adaptör
func sahneye_otomatik_bagla(sahne: Node3D) -> void:
	if sahne == null:
		return
	if "kamera" in sahne and sahne.get("kamera") is Camera3D:
		aktif_kamera = sahne.get("kamera") as Camera3D
	kamera_irtifa_miksaji_uygula()


## ADM-15 Admin HUD ve birim testler için anlık telemetri özeti döndürür
func durum_ozeti() -> Dictionary:
	var aktif_3b: int = 0
	for p3d in _havuz_3b:
		if is_instance_valid(p3d) and p3d.playing:
			aktif_3b += 1
	return {
		"havuz_boyutu": _havuz_3b.size(),
		"aktif_3b_sayisi": aktif_3b,
		"olay_yayici_sayisi": _olay_yayicilar.size(),
		"atolye_yayici_sayisi": _atolye_yayicilar.size(),
		"bekleyen_mikro_ses_sayisi": _bekleyen_mikro_sesler.size(),
		"irtifa_orani": mevcut_irtifa_orani,
		"ruzgar_db": mevcut_ruzgar_db,
		"detay_kisma_db": mevcut_detay_kisma_db,
		"son_mikro_gecikme_sn": son_hesaplanan_mikro_gecikme_sn,
		"mevsim": _mevcut_mevsim,
		"faz": _mevcut_faz,
	}
