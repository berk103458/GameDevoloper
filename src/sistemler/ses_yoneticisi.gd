# res://src/sistemler/ses_yoneticisi.gd
# Kapı Muhafızı (GameDevoloper) — Adım 4 (v2 Denetlenmiş Sürüm):
# Godot 4.7 Psikoakustik Audio Bus, Otomatik Sidechain Ducking, 2. Perde Geçişi ve Bellek Korumalı Ses Yöneticisi
# Autoload Adı: SesYoneticisi
class_name SesYoneticisi
extends Node

## Psikoakustik tasarım kuralları (Oyun Ses Envanteri Araştırması):
## 1. Kulübe içi yakın objeler (kese, parşömen, kapı sürgüsü, ahşap UI): SFX_Kapi_Yakin (kuru, close-mic, sıfır reverb)
## 2. Sur ve köy dışı sesler (rüzgar, kurt, çekiç, koyun): Ortam_Koy_Uzak (1800 Hz Low-Pass Filter + hafif açık bozkır yankısı)
## 3. Muhafız komutları ve NPC tepkileri: Vokal_Komut (85 Hz High-Pass Filter + dinamik kompresör + otomatik Sidechain Ducking)
## 4. Hicaz/Uşşak makam müzikleri ve tansiyona bağlı (0-3 Sakin, 4-7 Gergin, 8-10 Panik) kesintisiz crossfade: Muzik
## 5. Kapanışta PagedAllocator sızıntısını önlemek için _exit_tree() içinde tüm akış, Tween ve önbellek referansları temizlenir.

signal tansiyon_muzigi_degisti(eski_faz: String, yeni_faz: String)
signal perde_muzigi_degisti(aktif_perde: int, muzik_kodu: String)
signal ses_ayarlari_guncellendi(ayarlar: Dictionary)
signal ses_hatasi_kaydedildi(dosya_yolu: String)

const BUS_MASTER: String = "Master"
const BUS_MUZIK: String = "Muzik"
const BUS_SFX_YAKIN: String = "SFX_Kapi_Yakin"
const BUS_ORTAM_UZAK: String = "Ortam_Koy_Uzak"
const BUS_VOKAL: String = "Vokal_Komut"

const AYAR_KAYIT_YOLU: String = "user://ses_ayarlari.json"
const UZAK_KESIM_FREKANSI_HZ: float = 1800.0
const VOKAL_ALT_KESIM_HZ: float = 85.0
const VARSAYILAN_CROSSFADE_SN: float = 1.25

# Sidechain Ducking (Muhafız konuşurken veya kritik olayda müziği ve dış ortamı geçici eğme)
const DUCKING_MUZIK_DB: float = -6.5
const DUCKING_ORTAM_DB: float = -4.5
const DUCKING_INIS_SN: float = 0.08
const DUCKING_CIKIS_SN: float = 0.45

# SES_MUZIK_ENVANTERI.md içindeki 49 kalemin (5 oyun sonu ayrı dosya olarak 53 dosya) tam tablosu
const SES_TABLOSU: Dictionary = {
	"SES-MUZIK-GECE": "res://assets/ses/muzik_gece_dongu.wav",
	"SES-ORTAM-MESALE": "res://assets/ses/ortam_mesale_dongu.wav",
	"SES-MUZIK-SAKIN": "res://assets/ses/muzik_chr_sakin.wav",
	"SES-MUZIK-GERGIN": "res://assets/ses/muzik_chr_gergin.wav",
	"SES-MUZIK-PANIK": "res://assets/ses/muzik_chr_panik.wav",
	"SES-KAPI-AC": "res://assets/ses/sfx_kapi_acilir.wav",
	"SES-KAPI-KAPA": "res://assets/ses/sfx_kapi_kapanir.wav",
	"SES-KESE": "res://assets/ses/sfx_kese.wav",
	"SES-ADIM": "res://assets/ses/sfx_adim.wav",
	"SES-SECIM": "res://assets/ses/sfx_secim.wav",
	"SES-ONAY": "res://assets/ses/sfx_onay.wav",
	"SES-OLAY": "res://assets/ses/sfx_olay.wav",
	"SES-FOLEY-KABZA": "res://assets/ses/sfx_chr_kabza.wav",
	"SES-FOLEY-BEBEK": "res://assets/ses/sfx_chr_bebek.wav",
	"SES-FOLEY-KAGIT": "res://assets/ses/sfx_chr_kagit.wav",
	"SES-FOLEY-METAL": "res://assets/ses/sfx_chr_metal.wav",
	"SES-FOLEY-SIKKE": "res://assets/ses/sfx_chr_sikke.wav",
	"SES-FOLEY-DERI": "res://assets/ses/sfx_chr_deri.wav",
	"SES-KOY-GUNDUZ": "res://assets/ses/ortam_koy_gunduz.wav",
	"SES-KOY-GECE": "res://assets/ses/ortam_koy_gece.wav",
	"SES-KOY-ESKI": "res://assets/ses/ortam_koy_dongu.wav",
	"SES-DUGUN": "res://assets/ses/muzik_dugun_dongu.wav",
	"SES-INSAAT": "res://assets/ses/sfx_insaat.wav",
	"SES-HASAT": "res://assets/ses/sfx_hasat.wav",
	"SES-EKIM": "res://assets/ses/sfx_ekim.wav",
	"SES-KURT": "res://assets/ses/sfx_kurt.wav",
	"SES-YAGMUR": "res://assets/ses/sfx_yagmur.wav",
	"SES-RUZGAR": "res://assets/ses/sfx_ruzgar.wav",
	"SES-KERVAN": "res://assets/ses/sfx_kervan.wav",
	"SES-OK": "res://assets/ses/sfx_ok.wav",
	"SES-OKSURUK": "res://assets/ses/sfx_oksuruk.wav",
	"SES-CEKIRGE": "res://assets/ses/sfx_cekirge.wav",
	"SES-KAVGA": "res://assets/ses/sfx_kavga.wav",
	"SES-KALABALIK": "res://assets/ses/sfx_kalabalik.wav",
	"SES-SALDIRI": "res://assets/ses/sfx_saldiri.wav",
	"SES-GECE-BITTI": "res://assets/ses/sfx_gece_bitti.wav",
	"SES-BAR-CATLAK": "res://assets/ses/sfx_bar_catlak.wav",
	"SES-BAR-KIRILDI": "res://assets/ses/sfx_bar_kirildi.wav",
	"SES-AT": "res://assets/ses/sfx_at_nali.wav",
	"SES-MUZIK-MENU": "res://assets/ses/muzik_menu.wav",
	"SES-MUZIK-PERDE2": "res://assets/ses/muzik_perde2_dongu.wav",
	"SES-MUZIK-SALDIRI": "res://assets/ses/muzik_saldiri.wav",
	"SES-MUZIK-SON-1": "res://assets/ses/muzik_son_1.wav",
	"SES-MUZIK-SON-2": "res://assets/ses/muzik_son_2.wav",
	"SES-MUZIK-SON-3": "res://assets/ses/muzik_son_3.wav",
	"SES-MUZIK-SON-4": "res://assets/ses/muzik_son_4.wav",
	"SES-MUZIK-SON-5": "res://assets/ses/muzik_son_5.wav",
	"SES-ORTAM-KIS": "res://assets/ses/ortam_kis_dongu.wav",
	"SES-ORTAM-PAZAR": "res://assets/ses/ortam_pazar.wav",
	"SES-YANGIN": "res://assets/ses/sfx_yangin.wav",
	"SES-KECI": "res://assets/ses/sfx_keci.wav",
	"SES-KOYUN": "res://assets/ses/sfx_koyun.wav",
	"SES-TEKFUR-BORU": "res://assets/ses/sfx_tekfur_boru.wav",
}

# Gece ve kriz olaylarının (Bölüm 10 HAR ve Bölüm 11 KRI) doğrudan ses eşleştirmesi
const OLAY_SES_HARITASI: Dictionary = {
	"kurt_baskini": "SES-KURT",
	"tekfur_harac": "SES-TEKFUR-BORU",
	"kusatma_saldiri": "SES-SALDIRI",
	"barikat_catlak": "SES-BAR-CATLAK",
	"barikat_yikildi": "SES-BAR-KIRILDI",
	"ambar_yangin": "SES-YANGIN",
	"kitlik_arbede": "SES-KAVGA",
	"cekirge_istilasi": "SES-CEKIRGE",
	"salgin_oksuruk": "SES-OKSURUK",
	"koy_dugunu": "SES-DUGUN",
	"kervan_geldi": "SES-KERVAN",
	"ok_atisi": "SES-OK",
}

var _akis_onbellek: Dictionary = {}
var _randomizer_onbellek: Dictionary = {}

var _muzik_calar_a: AudioStreamPlayer
var _muzik_calar_b: AudioStreamPlayer
var _aktif_muzik_a_mi: bool = true
var _aktif_muzik_kodu: String = ""
var _aktif_muzik_tween: Tween

var _ortam_calar_a: AudioStreamPlayer
var _ortam_calar_b: AudioStreamPlayer
var _aktif_ortam_a_mi: bool = true
var _aktif_ortam_kodu: String = ""
var _aktif_ortam_tween: Tween

var _ducking_tween: Tween
var _ducking_ofset_muzik_db: float = 0.0
var _ducking_ofset_ortam_db: float = 0.0

var _mesale_calar: AudioStreamPlayer
var _vokal_calar: AudioStreamPlayer
var _sfx_havuzu: Array[AudioStreamPlayer] = []
var _sfx_havuz_indeksi: int = 0
const SFX_HAVUZ_BOYUTU: int = 8

# Kullanıcı ses ayarları (user://ses_ayarlari.json ile kalıcı)
var _kullanici_bus_db: Dictionary = {
	BUS_MASTER: 0.0,
	BUS_MUZIK: -3.5,
	BUS_SFX_YAKIN: 0.0,
	BUS_ORTAM_UZAK: -4.0,
	BUS_VOKAL: -1.0,
}
var _bus_sessiz_durumu: Dictionary = {
	BUS_MASTER: false,
	BUS_MUZIK: false,
	BUS_SFX_YAKIN: false,
	BUS_ORTAM_UZAK: false,
	BUS_VOKAL: false,
}

var mevcut_tansiyon: int = 0
var mevcut_tansiyon_fazi: String = "sakin"
var aktif_perde: int = 1


func _ready() -> void:
	_psikoakustik_bus_kur()
	_calarlari_olustur()
	_temel_randomizerlari_hazirla()
	ayarlari_yukle()


func _exit_tree() -> void:
	# GitHub Issue #11 PagedAllocator sızıntı koruması: tüm Tween ve AudioStream referanslarını serbest bırak
	if _aktif_muzik_tween != null and _aktif_muzik_tween.is_valid():
		_aktif_muzik_tween.kill()
	if _aktif_ortam_tween != null and _aktif_ortam_tween.is_valid():
		_aktif_ortam_tween.kill()
	if _ducking_tween != null and _ducking_tween.is_valid():
		_ducking_tween.kill()

	var tum_calarlar: Array[AudioStreamPlayer] = [
		_muzik_calar_a,
		_muzik_calar_b,
		_ortam_calar_a,
		_ortam_calar_b,
		_mesale_calar,
		_vokal_calar,
	]
	tum_calarlar.append_array(_sfx_havuzu)
	for calar in tum_calarlar:
		if is_instance_valid(calar):
			calar.stop()
			calar.stream = null

	for rnd in _randomizer_onbellek.values():
		if rnd is AudioStreamRandomizer and rnd.streams_count > 0:
			rnd.remove_stream(0)
	_randomizer_onbellek.clear()
	_akis_onbellek.clear()


func _psikoakustik_bus_kur() -> void:
	_bus_garanti_et(BUS_MUZIK, _kullanici_bus_db[BUS_MUZIK])
	_bus_garanti_et(BUS_SFX_YAKIN, _kullanici_bus_db[BUS_SFX_YAKIN])

	var uzak_idx: int = _bus_garanti_et(BUS_ORTAM_UZAK, _kullanici_bus_db[BUS_ORTAM_UZAK])
	if AudioServer.get_bus_effect_count(uzak_idx) == 0:
		var lpf := AudioEffectLowPassFilter.new()
		lpf.cutoff_hz = UZAK_KESIM_FREKANSI_HZ
		lpf.resonance = 0.45
		AudioServer.add_bus_effect(uzak_idx, lpf)

		var reverb := AudioEffectReverb.new()
		reverb.room_size = 0.65
		reverb.damping = 0.75
		reverb.wet = 0.14
		reverb.dry = 0.86
		AudioServer.add_bus_effect(uzak_idx, reverb)

	var vokal_idx: int = _bus_garanti_et(BUS_VOKAL, _kullanici_bus_db[BUS_VOKAL])
	if AudioServer.get_bus_effect_count(vokal_idx) == 0:
		var hpf := AudioEffectHighPassFilter.new()
		hpf.cutoff_hz = VOKAL_ALT_KESIM_HZ
		AudioServer.add_bus_effect(vokal_idx, hpf)

		var komp := AudioEffectCompressor.new()
		komp.threshold = -14.0
		komp.ratio = 3.0
		komp.attack_us = 15000.0
		komp.release_ms = 120.0
		AudioServer.add_bus_effect(vokal_idx, komp)


func _bus_garanti_et(bus_adi: String, baslangic_db: float) -> int:
	var idx: int = AudioServer.get_bus_index(bus_adi)
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_adi)
		AudioServer.set_bus_send(idx, BUS_MASTER)
	AudioServer.set_bus_volume_db(idx, baslangic_db)
	return idx


func _calarlari_olustur() -> void:
	_muzik_calar_a = AudioStreamPlayer.new()
	_muzik_calar_a.bus = BUS_MUZIK
	add_child(_muzik_calar_a)

	_muzik_calar_b = AudioStreamPlayer.new()
	_muzik_calar_b.bus = BUS_MUZIK
	add_child(_muzik_calar_b)

	_ortam_calar_a = AudioStreamPlayer.new()
	_ortam_calar_a.bus = BUS_ORTAM_UZAK
	add_child(_ortam_calar_a)

	_ortam_calar_b = AudioStreamPlayer.new()
	_ortam_calar_b.bus = BUS_ORTAM_UZAK
	add_child(_ortam_calar_b)

	_mesale_calar = AudioStreamPlayer.new()
	_mesale_calar.bus = BUS_SFX_YAKIN
	_mesale_calar.volume_db = -8.0
	add_child(_mesale_calar)

	_vokal_calar = AudioStreamPlayer.new()
	_vokal_calar.bus = BUS_VOKAL
	_vokal_calar.finished.connect(_vokal_bitti_ducking_kaldir)
	add_child(_vokal_calar)

	for i in range(SFX_HAVUZ_BOYUTU):
		var p := AudioStreamPlayer.new()
		p.bus = BUS_SFX_YAKIN
		add_child(p)
		_sfx_havuzu.append(p)


func _temel_randomizerlari_hazirla() -> void:
	var rastgele_kodlar: Dictionary = {
		"SES-SECIM": Vector2(1.06, 1.2),
		"SES-ONAY": Vector2(1.04, 1.0),
		"SES-ADIM": Vector2(1.10, 2.0),
		"SES-INSAAT": Vector2(1.08, 1.5),
		"SES-KESE": Vector2(1.05, 1.0),
		"SES-FOLEY-SIKKE": Vector2(1.07, 1.2),
		"SES-FOLEY-KAGIT": Vector2(1.06, 1.2),
		"SES-FOLEY-KABZA": Vector2(1.05, 1.0),
		"SES-FOLEY-METAL": Vector2(1.06, 1.2),
		"SES-FOLEY-DERI": Vector2(1.06, 1.0),
	}
	for kod in rastgele_kodlar.keys():
		var akis: AudioStream = _akis_yukle(SES_TABLOSU.get(kod, ""))
		if akis != null:
			var rnd := AudioStreamRandomizer.new()
			rnd.random_pitch = rastgele_kodlar[kod].x
			rnd.random_volume_offset_db = rastgele_kodlar[kod].y
			rnd.add_stream(0, akis)
			_randomizer_onbellek[kod] = rnd


func _akis_yukle(yol: String) -> AudioStream:
	if yol.is_empty():
		return null
	if _akis_onbellek.has(yol):
		return _akis_onbellek[yol]
	if not ResourceLoader.exists(yol):
		ses_hatasi_kaydedildi.emit(yol)
		return null
	var akis := ResourceLoader.load(yol) as AudioStream
	if akis != null:
		_akis_onbellek[yol] = akis
	return akis


## Muhafız konuşurken veya kritik olayda müziği ve dış uğultuyu geçici olarak kısar (Sidechain Ducking)
func ducking_tetikle(tutma_suresi_sn: float = 0.85) -> void:
	if _ducking_tween != null and _ducking_tween.is_valid():
		_ducking_tween.kill()

	_ducking_tween = create_tween()
	_ducking_tween.tween_method(_ducking_orani_uygula, 0.0, 1.0, DUCKING_INIS_SN)
	if tutma_suresi_sn > 0.0:
		_ducking_tween.tween_interval(tutma_suresi_sn)
		_ducking_tween.tween_method(_ducking_orani_uygula, 1.0, 0.0, DUCKING_CIKIS_SN)


func _vokal_bitti_ducking_kaldir() -> void:
	if _ducking_tween != null and _ducking_tween.is_valid():
		_ducking_tween.kill()
	_ducking_tween = create_tween()
	_ducking_tween.tween_method(_ducking_orani_uygula, 1.0, 0.0, DUCKING_CIKIS_SN)


func _ducking_orani_uygula(oran: float) -> void:
	_ducking_ofset_muzik_db = DUCKING_MUZIK_DB * clampf(oran, 0.0, 1.0)
	_ducking_ofset_ortam_db = DUCKING_ORTAM_DB * clampf(oran, 0.0, 1.0)
	_bus_seviyelerini_yenile()


func _bus_seviyelerini_yenile() -> void:
	for bus_adi in _kullanici_bus_db.keys():
		var idx: int = AudioServer.get_bus_index(bus_adi)
		if idx == -1:
			continue
		var hedef_db: float = float(_kullanici_bus_db[bus_adi])
		if bus_adi == BUS_MUZIK:
			hedef_db += _ducking_ofset_muzik_db
		elif bus_adi == BUS_ORTAM_UZAK:
			hedef_db += _ducking_ofset_ortam_db
		AudioServer.set_bus_volume_db(idx, hedef_db)
		AudioServer.set_bus_mute(idx, bool(_bus_sessiz_durumu.get(bus_adi, false)))


## Arayüz seslerini çalar: "secim", "onay", "olay", "gece_bitti"
func arayuz_sesi_cal(tip: String) -> void:
	match tip:
		"secim":
			sfx_kodla_cal("SES-SECIM", BUS_SFX_YAKIN)
		"onay":
			sfx_kodla_cal("SES-ONAY", BUS_SFX_YAKIN)
		"olay":
			ducking_tetikle(0.75)
			sfx_kodla_cal("SES-OLAY", BUS_SFX_YAKIN)
		"gece_bitti":
			ducking_tetikle(2.2)
			sfx_kodla_cal("SES-GECE-BITTI", BUS_MUZIK)


## Kapı açılma ve kapanma mekaniği sesleri
func kapi_sesi_cal(aciliyor_mu: bool) -> void:
	var kod: String = "SES-KAPI-AC" if aciliyor_mu else "SES-KAPI-KAPA"
	sfx_kodla_cal(kod, BUS_SFX_YAKIN)


## Çift kasa (koy_akce ve muhafiz_akce) ve rüşvet işlemleri için kese/sikke sesi
func akce_sesi_cal(kasa_tipi: String = "koy_akce", miktar: int = 1) -> void:
	if kasa_tipi == "muhafiz_akce" or abs(miktar) >= 5:
		sfx_kodla_cal("SES-KESE", BUS_SFX_YAKIN)
	else:
		sfx_kodla_cal("SES-FOLEY-SIKKE", BUS_SFX_YAKIN)


## Kapıdaki karakter ipuçlarına (Clue_*) tıklandığında yakın mikrofon materyal foley'si çalar
func ipucu_foley_cal(materyal: String) -> void:
	var m := materyal.to_lower()
	if "kama" in m or "kabza" in m or "kilic" in m or "bicak" in m:
		sfx_kodla_cal("SES-FOLEY-KABZA", BUS_SFX_YAKIN)
	elif "keski" in m or "demir" in m or "zincir" in m or "nal" in m or "kalkan" in m or "metal" in m:
		sfx_kodla_cal("SES-FOLEY-METAL", BUS_SFX_YAKIN)
	elif "kagit" in m or "ferman" in m or "parsomen" in m or "mektup" in m:
		sfx_kodla_cal("SES-FOLEY-KAGIT", BUS_SFX_YAKIN)
	elif "sikke" in m or "akce" in m or "dirhem" in m or "altin" in m:
		sfx_kodla_cal("SES-FOLEY-SIKKE", BUS_SFX_YAKIN)
	elif "kese" in m or "rusvet" in m:
		sfx_kodla_cal("SES-KESE", BUS_SFX_YAKIN)
	elif "bebek" in m or "cocuk" in m or "kufe" in m:
		sfx_kodla_cal("SES-FOLEY-BEBEK", BUS_SFX_YAKIN)
	elif "oksuruk" in m or "hastalik" in m or "veba" in m or "irin" in m:
		sfx_kodla_cal("SES-OKSURUK", BUS_SFX_YAKIN)
	else:
		sfx_kodla_cal("SES-FOLEY-DERI", BUS_SFX_YAKIN)


## Gece ve kriz olaylarını (kurt_baskini, tekfur_harac, ambar_yangin, kitlik_arbede vb.) çalar
func gece_olayi_sesi_cal(olay_anahtari: String, uzak_ortam_mi: bool = true) -> void:
	var kod: String = OLAY_SES_HARITASI.get(olay_anahtari.to_lower(), "SES-OLAY")
	var hedef_bus: String = BUS_ORTAM_UZAK if uzak_ortam_mi else BUS_SFX_YAKIN
	if kod in ["SES-TEKFUR-BORU", "SES-SALDIRI", "SES-BAR-KIRILDI"]:
		ducking_tetikle(1.8)
	sfx_kodla_cal(kod, hedef_bus)


## Envanter koduyla tekil SFX çalar
func sfx_kodla_cal(envanter_kodu: String, hedef_bus: String = BUS_SFX_YAKIN, ek_db: float = 0.0) -> void:
	var akis: AudioStream = _randomizer_onbellek.get(envanter_kodu, null)
	if akis == null:
		akis = _akis_yukle(SES_TABLOSU.get(envanter_kodu, ""))
	if akis == null:
		return

	var calar: AudioStreamPlayer = _sfx_havuzu[_sfx_havuz_indeksi]
	_sfx_havuz_indeksi = (_sfx_havuz_indeksi + 1) % SFX_HAVUZ_BOYUTU
	calar.stop()
	calar.bus = hedef_bus
	calar.stream = akis
	calar.volume_db = ek_db
	calar.pitch_scale = 1.0
	calar.play()


## Muhafızın sorgu ve karar komut seslendirmelerini çalar ("komut_kimsin", "komut_kabul" vb.)
func komut_sesi_cal(komut_kodu: String) -> void:
	var temiz_kod := komut_kodu.to_lower()
	if not temiz_kod.begins_with("komut_"):
		temiz_kod = "komut_" + temiz_kod
	var yol := "res://assets/ses/vokal/%s.wav" % temiz_kod
	var akis := _akis_yukle(yol)
	if akis != null:
		ducking_tetikle(0.0)
		_vokal_calar.stop()
		_vokal_calar.stream = akis
		_vokal_calar.pitch_scale = randf_range(0.97, 1.03)
		_vokal_calar.play()


## Karakterin (CHR_001..CHR_025) o anki tansiyonuna (0-3 idle, 4-7 stressed, 8-10 panic) uygun Türkçe vokal tepkisini çalar
func karakter_tepki_cal(chr_id: String, tansiyon: int) -> void:
	var durum_eki: String = "idle"
	if tansiyon >= 8:
		durum_eki = "panic"
	elif tansiyon >= 4:
		durum_eki = "stressed"

	var alt_id := chr_id.to_lower()
	var yol := "res://assets/ses/vokal/%s_%s.wav" % [alt_id, durum_eki]
	var akis := _akis_yukle(yol)
	if akis != null:
		ducking_tetikle(0.0)
		_vokal_calar.stop()
		_vokal_calar.stream = akis
		_vokal_calar.pitch_scale = 1.0
		_vokal_calar.play()


## 1. Perde -> 2. Perde (SYS-19, 18 nüfus eşiği) geçişinde ana gece müziğini günceller
func perde_ayarla(yeni_perde: int, hemen_cal: bool = true) -> void:
	aktif_perde = clampi(yeni_perde, 1, 2)
	var hedef_kod: String = "SES-MUZIK-PERDE2" if aktif_perde == 2 else "SES-MUZIK-GECE"
	if hemen_cal:
		muzik_crossfade_gecis(hedef_kod, 2.2)
	perde_muzigi_degisti.emit(aktif_perde, hedef_kod)


## Kapı sorgusunda tansiyon (0-10) değiştikçe arka plan müziğini Sakin -> Gergin -> Panik arasında kesintisiz geçirir
func tansiyon_ayarla(yeni_tansiyon: int) -> void:
	mevcut_tansiyon = clampi(yeni_tansiyon, 0, 10)
	var yeni_faz: String = "sakin"
	var hedef_muzik_kodu: String = "SES-MUZIK-SAKIN"

	if mevcut_tansiyon >= 8:
		yeni_faz = "panik"
		hedef_muzik_kodu = "SES-MUZIK-PANIK"
	elif mevcut_tansiyon >= 4:
		yeni_faz = "gergin"
		hedef_muzik_kodu = "SES-MUZIK-GERGIN"

	if yeni_faz != mevcut_tansiyon_fazi or _aktif_muzik_kodu != hedef_muzik_kodu:
		var eski_faz := mevcut_tansiyon_fazi
		mevcut_tansiyon_fazi = yeni_faz
		muzik_crossfade_gecis(hedef_muzik_kodu, VARSAYILAN_CROSSFADE_SN)
		tansiyon_muzigi_degisti.emit(eski_faz, yeni_faz)


## İki müzik parçası arasında Tween çakışma korumalı yumuşak (crossfade) geçiş yapar
func muzik_crossfade_gecis(envanter_kodu: String, gecis_suresi: float = VARSAYILAN_CROSSFADE_SN) -> void:
	if _aktif_muzik_kodu == envanter_kodu:
		return
	var yeni_akis := _akis_yukle(SES_TABLOSU.get(envanter_kodu, ""))
	if yeni_akis == null:
		return

	if _aktif_muzik_tween != null and _aktif_muzik_tween.is_valid():
		_aktif_muzik_tween.kill()

	_aktif_muzik_kodu = envanter_kodu
	var eski_calar: AudioStreamPlayer = _muzik_calar_a if _aktif_muzik_a_mi else _muzik_calar_b
	var yeni_calar: AudioStreamPlayer = _muzik_calar_b if _aktif_muzik_a_mi else _muzik_calar_a
	_aktif_muzik_a_mi = not _aktif_muzik_a_mi

	yeni_calar.stream = yeni_akis
	yeni_calar.volume_db = -36.0
	yeni_calar.play()

	_aktif_muzik_tween = create_tween().set_parallel(true)
	_aktif_muzik_tween.tween_property(yeni_calar, "volume_db", 0.0, gecis_suresi)
	if eski_calar.playing:
		_aktif_muzik_tween.tween_property(eski_calar, "volume_db", -36.0, gecis_suresi)
		_aktif_muzik_tween.chain().tween_callback(eski_calar.stop)


## Çevresel döngüler arasında Tween çakışma korumalı crossfade geçiş yapar
func ortam_dongusu_gecis(envanter_kodu: String, gecis_suresi: float = 2.0) -> void:
	if _aktif_ortam_kodu == envanter_kodu:
		return
	var yeni_akis := _akis_yukle(SES_TABLOSU.get(envanter_kodu, ""))
	if yeni_akis == null:
		return

	if _aktif_ortam_tween != null and _aktif_ortam_tween.is_valid():
		_aktif_ortam_tween.kill()

	_aktif_ortam_kodu = envanter_kodu
	var eski_calar: AudioStreamPlayer = _ortam_calar_a if _aktif_ortam_a_mi else _ortam_calar_b
	var yeni_calar: AudioStreamPlayer = _ortam_calar_b if _aktif_ortam_a_mi else _ortam_calar_a
	_aktif_ortam_a_mi = not _aktif_ortam_a_mi

	yeni_calar.stream = yeni_akis
	yeni_calar.volume_db = -36.0
	yeni_calar.play()

	_aktif_ortam_tween = create_tween().set_parallel(true)
	_aktif_ortam_tween.tween_property(yeni_calar, "volume_db", 0.0, gecis_suresi)
	if eski_calar.playing:
		_aktif_ortam_tween.tween_property(eski_calar, "volume_db", -36.0, gecis_suresi)
		_aktif_ortam_tween.chain().tween_callback(eski_calar.stop)


## Kapı nöbeti meşale çıtırtısını açar veya kapatır
func mesale_ambiyansi_ayarla(aktif_mi: bool) -> void:
	if aktif_mi:
		if not _mesale_calar.playing:
			var akis := _akis_yukle(SES_TABLOSU["SES-ORTAM-MESALE"])
			if akis != null:
				_mesale_calar.stream = akis
				_mesale_calar.play()
	else:
		_mesale_calar.stop()


## 5 oyun sonundan (1..5: Ertuğrul Obası, Ahi Kasabası, Tekfur Haraççısı, Beyin Uç Köyü, Uç Tutundu) ilgili epilog müziğini çalar
func son_muzigi_cal(son_indeksi: int) -> void:
	var sinirli_indeks: int = clampi(son_indeksi, 1, 5)
	var kod := "SES-MUZIK-SON-%d" % sinirli_indeks
	muzik_crossfade_gecis(kod, 1.8)


## Ayarlar menüsü için 0.0 - 1.0 doğrusal oranı dB değerine çevirerek ilgili kanalı günceller
func kanal_ses_orani_ayarla(bus_adi: String, dogrusal_oran: float, hemen_kaydet: bool = true) -> void:
	if not _kullanici_bus_db.has(bus_adi):
		return
	var sinirli := clampf(dogrusal_oran, 0.0, 1.0)
	if sinirli <= 0.001:
		_bus_sessiz_durumu[bus_adi] = true
		_kullanici_bus_db[bus_adi] = -60.0
	else:
		_bus_sessiz_durumu[bus_adi] = false
		_kullanici_bus_db[bus_adi] = linear_to_db(sinirli)
	_bus_seviyelerini_yenile()
	if hemen_kaydet:
		ayarlari_kaydet()


## Ses ayarlarını user://ses_ayarlari.json içine kaydeder
func ayarlari_kaydet() -> void:
	var veri := {
		"bus_db": _kullanici_bus_db,
		"bus_sessiz": _bus_sessiz_durumu,
	}
	var dosya := FileAccess.open(AYAR_KAYIT_YOLU, FileAccess.WRITE)
	if dosya != null:
		dosya.store_string(JSON.stringify(veri, "\t"))
		dosya.close()
	ses_ayarlari_guncellendi.emit(veri)


## Ses ayarlarını user://ses_ayarlari.json içinden yükler
func ayarlari_yukle() -> void:
	if not FileAccess.file_exists(AYAR_KAYIT_YOLU):
		_bus_seviyelerini_yenile()
		return
	var metin := FileAccess.get_file_as_string(AYAR_KAYIT_YOLU)
	var ayristirilan: Variant = JSON.parse_string(metin)
	if ayristirilan is Dictionary:
		var db_sozluk: Dictionary = ayristirilan.get("bus_db", {})
		var sessiz_sozluk: Dictionary = ayristirilan.get("bus_sessiz", {})
		for k in _kullanici_bus_db.keys():
			if db_sozluk.has(k):
				_kullanici_bus_db[k] = float(db_sozluk[k])
			if sessiz_sozluk.has(k):
				_bus_sessiz_durumu[k] = bool(sessiz_sozluk[k])
	_bus_seviyelerini_yenile()


## Bölüm 0 (ADM-15) Admin HUD için 53 ses kaydının diskteki varlığını denetler ve rapor döndürür
func admin_envanter_dogrula() -> Dictionary:
	var bulunan: int = 0
	var eksikler: Array[String] = []
	for kod in SES_TABLOSU.keys():
		var yol: String = SES_TABLOSU[kod]
		if ResourceLoader.exists(yol):
			bulunan += 1
		else:
			eksikler.append("%s -> %s" % [kod, yol])
	return {
		"toplam": SES_TABLOSU.size(),
		"bulunan": bulunan,
		"eksik_sayisi": eksikler.size(),
		"eksikler": eksikler,
	}
