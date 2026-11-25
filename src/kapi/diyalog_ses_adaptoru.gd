# res://src/kapi/diyalog_ses_adaptoru.gd
# Kapı Muhafızı (GameDevoloper) — Adım 5 (v3 Kapsamlı Karakter Kişiliği, Ana Karakter ve Eş Sürümü):
# Kapı Sorgusu ve Akşam Muhafız Odası (ODA / OGR-39) İçin Kişilik Bazlı Vokal Prozodi,
# Ana Karakter (10 Kapı/Ev Tavrı), Eş (5 Duygusal Akşam Modu) ve Kurnaz Tüccar / Harami Maske Düşüşü Adaptörü
class_name DiyalogSesAdaptoru
extends Node

## Bu modül 3 ana vokal katmanını yönetir:
## 1. ANA KARAKTER (KAPI MUHAFIZI):
##    - Kapı Usulü (DIY-01): Selam, İkram (su/ekmek), 3 Sorgu Sorusu, Heybeden Soru, Susma Baskısı (iç ses yerine nefes),
##      Beyan Defteri Yüzleşmesi (SOY-10/OGR-14), Yemin Ettirme (DYL-03), 4 Karar Komutu, Kapı Kavgası (CAT-01..04)
##      ve Akşam Odaya Dönüşteki yorgun/içten dertleşme tonu.
## 2. EŞ (MUHAFIZIN EŞİ — OGR-39 & DIY-01 Akşam Yorumu & Bölüm 8 ODA):
##    - Gün sonu köy durumuna, muhafızın yozlaşma/rüşvet sayısına (rusvet_sayisi) ve perdeye göre değişen
##      5 duygusal ses modu: Şefkatli Öğreti (OGR-39), Endişeli Uyarı, Sitemkâr Ahlak, Gururlu Umut, Kuşatma Korkusu.
## 3. KAPIDAKİ YOLCULAR (CHR_001..CHR_025 & GEZGİN TÜCCARLAR):
##    - Her karakterin kişiliğine özel formant/tempo/melodi profili (ör. Çopur Abbas ve Tellal Gaffar için
##      kurnaz/pazarlıkçı dalgalı tüccar tonlaması; İlyas ve Çolak Kerim için tansiyon artınca düşen sahte maske;
##      Dilsiz Seyit için panik anına kadar yalnızca dilsiz homurtusu; Meryem ve Zeynep için titrek vibrato).

signal yolcu_sesi_basladi(chr_id: String, kisilik_profili: String, tansiyon: int)
signal muhafiz_eylem_sesi_calindi(eylem_kodu: String, ton_modu: String)
signal es_aksam_yorumu_basladi(duygu_modu: String, rusvet_uyarisi_mi: bool)
signal maske_dustu_ses_degisti(chr_id: String, eski_profil: String, gercek_profil: String)
signal karar_sesi_tetiklendi(karar_tipi: String)
signal ipucu_sesi_tetiklendi(ipucu_kodu: String, kisilik_profili: String)

@export var ses_yoneticisi_yolu: NodePath = ^"/root/SesYoneticisi"
@export var mirilti_ses_seviyesi_db: float = -7.0
@export var min_hece_araligi_ms: int = 48
@export var otomatik_akis_modu: bool = false  ## ADM-15 hızlı diyalog testinde mırıltıyı susturur

# Temel formant hece dosyaları (tools/comfy_tts_diyalog.py tarafından üretilir)
const HECE_DOSYALARI: Dictionary = {
	"muhafiz": "res://assets/ses/vokal/hece_muhafiz.wav",
	"es_kadin": "res://assets/ses/vokal/hece_es_kadin.wav",
	"tuccar_kurnaz": "res://assets/ses/vokal/hece_tuccar_kurnaz.wav",
	"harami": "res://assets/ses/vokal/hece_harami.wav",
	"asker": "res://assets/ses/vokal/hece_asker.wav",
	"esnaf": "res://assets/ses/vokal/hece_esnaf.wav",
	"ciftci": "res://assets/ses/vokal/hece_ciftci.wav",
	"kadin": "res://assets/ses/vokal/hece_kadin.wav",
	"ihtiyar": "res://assets/ses/vokal/hece_ihtiyar.wav",
}

# 12 Özel Vokal Kişilik Profili (Her profilin konuşma hızı, perde dalgalanması, vibratosu ve tınısı farklıdır)
const KISILIK_PROFILLERI: Dictionary = {
	# --- 1. ANA KARAKTER (KAPI MUHAFIZI) ---
	"muhafiz_kapi_otoriter": {
		"hece_anahtari": "muhafiz",
		"temel_perde": 0.94,
		"hece_sikligi": 3,
		"melodi_genligi": 0.03,
		"vibrato_hz": 0.0,
		"vibrato_genligi": 0.0,
		"db_ofset": 1.5,
		"aciklama": "Kapı nöbetinde tok, sert, yorgun ama otoriter sınır muhafızı",
	},
	"muhafiz_kapi_ikram_babacan": {
		"hece_anahtari": "muhafiz",
		"temel_perde": 0.90,
		"hece_sikligi": 3,
		"melodi_genligi": 0.05,
		"vibrato_hz": 0.0,
		"vibrato_genligi": 0.0,
		"db_ofset": -0.5,
		"aciklama": "Yolcuya su/ekmek ikram ederken veya mazlumu teskin ederken yumuşayan babacan ton",
	},
	"muhafiz_kapi_fisilti_rusvet": {
		"hece_anahtari": "muhafiz",
		"temel_perde": 0.88,
		"hece_sikligi": 2,
		"melodi_genligi": 0.04,
		"vibrato_hz": 0.0,
		"vibrato_genligi": 0.0,
		"db_ofset": -4.0,
		"aciklama": "El altından rüşvet veya geçiş bacı (muhafiz_akce) isterken kısık, temkinli fısıltı",
	},
	"muhafiz_oda_yorgun_es": {
		"hece_anahtari": "muhafiz",
		"temel_perde": 0.87,
		"hece_sikligi": 4,
		"melodi_genligi": 0.04,
		"vibrato_hz": 2.5,
		"vibrato_genligi": 0.015,
		"db_ofset": -1.5,
		"aciklama": "Akşam muhafız odasında eşiyle baş başa konuşurken zırhını çıkarmış, içten ve yorgun ton",
	},

	# --- 2. EŞ (MUHAFIZIN EŞİ — 5 DUYGUSAL AKŞAM MODU) ---
	"es_sefkatli_ogreti": {
		"hece_anahtari": "es_kadin",
		"temel_perde": 0.98,
		"hece_sikligi": 3,
		"melodi_genligi": 0.06,
		"vibrato_hz": 3.0,
		"vibrato_genligi": 0.012,
		"db_ofset": 0.0,
		"aciklama": "OGR-39 ilk akşam öğretisi ve ocak başı şefkatli, bilge eş rehberliği",
	},
	"es_endisel_uyari": {
		"hece_anahtari": "es_kadin",
		"temel_perde": 1.03,
		"hece_sikligi": 2,
		"melodi_genligi": 0.05,
		"vibrato_hz": 5.2,
		"vibrato_genligi": 0.025,
		"db_ofset": -1.5,
		"aciklama": "Köyde salgın, kıtlık veya casus şüphesi varken kaygılı, kısık sesli eş uyarısı",
	},
	"es_sitemkar_ahlak": {
		"hece_anahtari": "es_kadin",
		"temel_perde": 0.93,
		"hece_sikligi": 4,
		"melodi_genligi": 0.02,
		"vibrato_hz": 0.0,
		"vibrato_genligi": 0.0,
		"db_ofset": -0.5,
		"aciklama": "Muhafız rüşvet aldığında (rusvet_sayisi > 0) veya adaletsizlik yaptığında kırgın, ağırbaşlı sitem",
	},
	"es_gururlu_umut": {
		"hece_anahtari": "es_kadin",
		"temel_perde": 1.04,
		"hece_sikligi": 3,
		"melodi_genligi": 0.08,
		"vibrato_hz": 3.5,
		"vibrato_genligi": 0.010,
		"db_ofset": 1.0,
		"aciklama": "Köy refahı yüksekken ve 1. Perde -> 2. Perde 'Köy Oturdu' geçişinde umutlu, sıcak ton",
	},
	"es_korku_kusatma": {
		"hece_anahtari": "es_kadin",
		"temel_perde": 1.09,
		"hece_sikligi": 2,
		"melodi_genligi": 0.07,
		"vibrato_hz": 6.5,
		"vibrato_genligi": 0.035,
		"db_ofset": 0.5,
		"aciklama": "2. Perde Tekfur kuşatması veya kapı kavgası gecesinde telaşlı, titrek nefesli ton",
	},

	# --- 3. KAPIDAKİ YOLCU VE TÜCCAR KİŞİLİKLERİ ---
	"tuccar_kurnaz_pazarlikci": {
		"hece_anahtari": "tuccar_kurnaz",
		"temel_perde": 1.07,
		"hece_sikligi": 2,
		"melodi_genligi": 0.11, # Kıvrak, yağcı, inişli-çıkışlı pazarlık melodisi
		"vibrato_hz": 4.2,
		"vibrato_genligi": 0.018,
		"db_ofset": 0.5,
		"aciklama": "Kurnaz, çenebaz, ikna edici, rüşvet ve kelepir mal fısıldayan ticaretçi/çerçi/tellal",
	},
	"tuccar_kibirli_zengin": {
		"hece_anahtari": "asker",
		"temel_perde": 0.92,
		"hece_sikligi": 3,
		"melodi_genligi": 0.05,
		"vibrato_hz": 0.0,
		"vibrato_genligi": 0.0,
		"db_ofset": 1.5,
		"aciklama": "Parasıyla kapı açtırmaya çalışan, tok ve alaycı zengin kervan/kürk tüccarı",
	},
	"harami_hiriltili_tehdit": {
		"hece_anahtari": "asker",
		"temel_perde": 0.85,
		"hece_sikligi": 3,
		"melodi_genligi": 0.02,
		"vibrato_hz": 7.5, # Hırıltılı gırtlak titreşimi
		"vibrato_genligi": 0.028,
		"db_ofset": 2.0,
		"aciklama": "Dişlerinin arasından konuşan, sargısında kama veya katran saklayan acımasız harami",
	},
	"dilsiz_inilti_numarasi": {
		"hece_anahtari": "ciftci",
		"temel_perde": 0.82,
		"hece_sikligi": 5,
		"melodi_genligi": 0.01,
		"vibrato_hz": 4.0,
		"vibrato_genligi": 0.030,
		"db_ofset": -3.5,
		"aciklama": "CHR_006 Dilsiz Seyit: Sıkıştırılana kadar yalnızca boğuk 'Aaa, eee' dilsiz homurtusu çıkarır",
	},
	"kadi_buyurgan_burokrat": {
		"hece_anahtari": "ihtiyar",
		"temel_perde": 0.96,
		"hece_sikligi": 4,
		"melodi_genligi": 0.07,
		"vibrato_hz": 0.0,
		"vibrato_genligi": 0.0,
		"db_ofset": 1.8,
		"aciklama": "CHR_007 Kadı Naibi Şemsettin: Heceleri uzatan, yukarıdan bakan, buyurgan divan memuru",
	},
	"mazlum_titrek_siginmaci": {
		"hece_anahtari": "kadin",
		"temel_perde": 1.05,
		"hece_sikligi": 3,
		"melodi_genligi": 0.06,
		"vibrato_hz": 6.0, # Ağlamaklı, korku dolu ses titremesi
		"vibrato_genligi": 0.032,
		"db_ofset": -1.0,
		"aciklama": "CHR_002 Meryem ve CHR_012 Zeynep: Ürkek, yalvaran, kucağındaki emaneti koruyan titrek ses",
	},
	"bilge_hekim_zanaatkar": {
		"hece_anahtari": "ihtiyar",
		"temel_perde": 0.89,
		"hece_sikligi": 4,
		"melodi_genligi": 0.04,
		"vibrato_hz": 2.8,
		"vibrato_genligi": 0.014,
		"db_ofset": 0.0,
		"aciklama": "CHR_003 Cerrah Haydar, CHR_008 Dudu Hatun, CHR_013 Osman Dayı: Dingin, vakur, bilge üstat",
	},
	"anadolu_emekci_tok": {
		"hece_anahtari": "ciftci",
		"temel_perde": 0.95,
		"hece_sikligi": 3,
		"melodi_genligi": 0.04,
		"vibrato_hz": 0.0,
		"vibrato_genligi": 0.0,
		"db_ofset": 0.5,
		"aciklama": "Harman ırgatı, çoban, bostancı, fırıncı ve nalcı gibi dürüst, tok sesli Anadolu emekçisi",
	},
}

# CHR_001..CHR_025 + Gezgin Tüccarlar + Ana Karakter + Eş için Başlangıç (Maske) ve Gerçek (Tansiyon >= 6) Kişilik Eşleşmesi
const KARAKTER_KISILIK_HARITASI: Dictionary = {
	"MUHAFIZ": {
		"maske_profili": "muhafiz_kapi_otoriter",
		"gercek_profil": "muhafiz_kapi_otoriter",
		"perde_ofset": 0.00,
	},
	"ES": {
		"maske_profili": "es_sefkatli_ogreti",
		"gercek_profil": "es_sefkatli_ogreti",
		"perde_ofset": 0.00,
	},
	"CHR_001": { # Hamza: Oduncu maskesi -> Kundakçı harami
		"maske_profili": "anadolu_emekci_tok",
		"gercek_profil": "harami_hiriltili_tehdit",
		"perde_ofset": -0.02,
	},
	"CHR_002": { # Meryem: Kandırılmış safdil köylü kızı
		"maske_profili": "mazlum_titrek_siginmaci",
		"gercek_profil": "mazlum_titrek_siginmaci",
		"perde_ofset": 0.04,
	},
	"CHR_003": { # Haydar Usta: Garip kalaycı -> Vakur ordu cerrahı ve çelik üstadı
		"maske_profili": "bilge_hekim_zanaatkar",
		"gercek_profil": "bilge_hekim_zanaatkar",
		"perde_ofset": -0.02,
	},
	"CHR_004": { # İlyas: Zengin kürk tüccarı maskesi -> Kızıl Karga harami reisi
		"maske_profili": "tuccar_kibirli_zengin",
		"gercek_profil": "harami_hiriltili_tehdit",
		"perde_ofset": -0.05,
	},
	"CHR_005": { # Çolak Kerim: Yaralı mazlum çoban maskesi -> Boğaz biçen harami fedaisi
		"maske_profili": "anadolu_emekci_tok",
		"gercek_profil": "harami_hiriltili_tehdit",
		"perde_ofset": -0.04,
	},
	"CHR_006": { # Dilsiz Seyit: Dilsiz iniltisi -> Panikte dili çözülen kundakçı çırak
		"maske_profili": "dilsiz_inilti_numarasi",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": 0.06,
	},
	"CHR_007": { # Kadı Naibi Şemsettin: Buyurgan ve rüşvetçi divan memuru
		"maske_profili": "kadi_buyurgan_burokrat",
		"gercek_profil": "kadi_buyurgan_burokrat",
		"perde_ofset": -0.02,
	},
	"CHR_008": { # Otacı Dudu Hatun: Şefkatli ve bilge dağ hekimi kadın
		"maske_profili": "bilge_hekim_zanaatkar",
		"gercek_profil": "mazlum_titrek_siginmaci",
		"perde_ofset": 0.14,
	},
	"CHR_009": { # Çopur Abbas: Yılışık, kurnaz, çenebaz gezgin çerçi / zehir kuryesi
		"maske_profili": "tuccar_kurnaz_pazarlikci",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": 0.03,
	},
	"CHR_010": { # Tellal Gaffar: Göz kırpan, fısıldayan, kurnaz pazar tellalı ve madrabaz
		"maske_profili": "tuccar_kurnaz_pazarlikci",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": 0.01,
	},
	"CHR_011": { # İdris: Tefeciden kaçan yorgun harman ırgatı
		"maske_profili": "anadolu_emekci_tok",
		"gercek_profil": "anadolu_emekci_tok",
		"perde_ofset": -0.02,
	},
	"CHR_012": { # Zeynep: Küfesinde yetim oğlunu saklayan korumacı bağcı anne
		"maske_profili": "mazlum_titrek_siginmaci",
		"gercek_profil": "mazlum_titrek_siginmaci",
		"perde_ofset": 0.01,
	},
	"CHR_013": { # Koca Osman Dayı: Yedi kuşaklık bilge ihtiyar tohumcu
		"maske_profili": "bilge_hekim_zanaatkar",
		"gercek_profil": "bilge_hekim_zanaatkar",
		"perde_ofset": -0.05,
	},
	"CHR_014": { # Çoban Bekir: Genç, diri yayla çobanı
		"maske_profili": "anadolu_emekci_tok",
		"gercek_profil": "anadolu_emekci_tok",
		"perde_ofset": 0.03,
	},
	"CHR_015": { # Emine Hatun: Ağanın su bendini yıkan vakur, gür sesli bostancı kadın
		"maske_profili": "es_gururlu_umut",
		"gercek_profil": "es_gururlu_umut",
		"perde_ofset": -0.04,
	},
	"CHR_016": { # Sahne 11: Kalkanlı yaralı nefer
		"maske_profili": "muhafiz_kapi_otoriter",
		"gercek_profil": "muhafiz_kapi_otoriter",
		"perde_ofset": -0.02,
	},
	"CHR_017": { # Sahne 12: Bakır taslı ve kepçeli rüşvet teklif eden kalaycı esnaf
		"maske_profili": "tuccar_kurnaz_pazarlikci",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": -0.01,
	},
	"CHR_018": { # Sahne 13: Topal oğlaklı mazlum çoban
		"maske_profili": "anadolu_emekci_tok",
		"gercek_profil": "anadolu_emekci_tok",
		"perde_ofset": -0.01,
	},
	"CHR_019": { # Sahne 14: Tuz kesesinden rüşvet teklif eden kurnaz tuz tüccarı
		"maske_profili": "tuccar_kurnaz_pazarlikci",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": 0.02,
	},
	"CHR_020": { # Sahne 15: Gözetleme kulesi borazancısı
		"maske_profili": "muhafiz_kapi_otoriter",
		"gercek_profil": "muhafiz_kapi_otoriter",
		"perde_ofset": 0.02,
	},
	"CHR_021": { # Sahne 16: İncir çeliği rüşveti veren bağ bekçisi
		"maske_profili": "anadolu_emekci_tok",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": -0.01,
	},
	"CHR_022": { # Sahne 17: Pirinç dirhem ve el terazili kurnaz yün çerçisi
		"maske_profili": "tuccar_kurnaz_pazarlikci",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": 0.04,
	},
	"CHR_023": { # Sahne 18: Kale hendeğinde harç karan ağır ırgat
		"maske_profili": "anadolu_emekci_tok",
		"gercek_profil": "anadolu_emekci_tok",
		"perde_ofset": -0.05,
	},
	"CHR_024": { # Sahne 19: Çörekotu rüşveti teklif eden menzil fırıncısı
		"maske_profili": "tuccar_kurnaz_pazarlikci",
		"gercek_profil": "anadolu_emekci_tok",
		"perde_ofset": 0.00,
	},
	"CHR_025": { # Sahne 20: Seyyar at nallayıcısı usta
		"maske_profili": "bilge_hekim_zanaatkar",
		"gercek_profil": "bilge_hekim_zanaatkar",
		"perde_ofset": -0.01,
	},
	"TUC_GEZGIN": { # Bölüm 6 (TUC-11..15): Karaborsacı ve Gezgin Kervan Tüccarı
		"maske_profili": "tuccar_kurnaz_pazarlikci",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": 0.02,
	},
	"TUC_CELEP": { # Bölüm 6 (TUC-14): Canlı hayvan tüccarı Celep Hamdullah
		"maske_profili": "tuccar_kibirli_zengin",
		"gercek_profil": "tuccar_kurnaz_pazarlikci",
		"perde_ofset": -0.03,
	},
}

const SESSIZ_KARAKTERLER: String = " \t\n.,!?;:\"'()-[]{}…"
const TURKCE_KALIN_UNLULER: String = "aıouAIOUâûÂÛ"
const TURKCE_INCE_UNLULER: String = "eiöüEİÖÜîÎ"

var _hece_calar: AudioStreamPlayer
var _hece_onbellek: Dictionary = {}
var _harf_sayaci: int = 0
var _son_hece_zamani_ms: int = 0

var _aktif_konusmaci_id: String = "CHR_001"
var _aktif_kisilik_kodu: String = "anadolu_emekci_tok"
var _aktif_karakter_perde_ofseti: float = 0.0
var _aktif_tansiyon: int = 2
var _maske_dustu_mu: bool = false

var _aktif_satir_metni: String = ""
var _aktif_satir_soru_mu: bool = false
var _aktif_satir_unlem_mi: bool = false
var _aktif_satir_tereddut_mu: bool = false
var _aktif_satir_fisilti_mi: bool = false


func _ready() -> void:
	_hece_calar = AudioStreamPlayer.new()
	_hece_calar.bus = SesYoneticisi.BUS_VOKAL
	_hece_calar.volume_db = mirilti_ses_seviyesi_db
	add_child(_hece_calar)

	for anahtar in HECE_DOSYALARI.keys():
		var yol: String = HECE_DOSYALARI[anahtar]
		if ResourceLoader.exists(yol):
			_hece_onbellek[anahtar] = ResourceLoader.load(yol) as AudioStream


func _exit_tree() -> void:
	if is_instance_valid(_hece_calar):
		_hece_calar.stop()
		_hece_calar.stream = null
	_hece_onbellek.clear()


func _ses_yoneticisi_al() -> SesYoneticisi:
	if has_node(ses_yoneticisi_yolu):
		return get_node(ses_yoneticisi_yolu) as SesYoneticisi
	if get_tree() != null and get_tree().root != null and get_tree().root.has_node("SesYoneticisi"):
		return get_tree().root.get_node("SesYoneticisi") as SesYoneticisi
	return null


# ==============================================================================
# 1. ANA KARAKTER (KAPI MUHAFIZI) KAPSAMLI SES VE TAVIR SİSTEMİ
# ==============================================================================

## Muhafızın kapıdaki veya akşam odasındaki konuşma balonunu başlatır ve tavrına göre ses tonunu ayarlar
## tavir_kodu: "otoriter", "ikram_babacan", "fisilti_rusvet", "oda_yorgun_es"
func muhafiz_konusmasi_baslat(tavir_kodu: String = "otoriter") -> void:
	_aktif_konusmaci_id = "MUHAFIZ"
	_aktif_karakter_perde_ofseti = 0.0
	_harf_sayaci = 0

	match tavir_kodu:
		"ikram_babacan", "selam":
			_aktif_kisilik_kodu = "muhafiz_kapi_ikram_babacan"
		"fisilti_rusvet", "rusvet":
			_aktif_kisilik_kodu = "muhafiz_kapi_fisilti_rusvet"
		"oda_yorgun_es", "ev":
			_aktif_kisilik_kodu = "muhafiz_oda_yorgun_es"
		_:
			_aktif_kisilik_kodu = "muhafiz_kapi_otoriter"


## DIY-01 Kapı Usulü, DYL-03 Yemin, SOY-10 Beyan Defteri Yüzleşmesi ve CAT-01 Kapı Kavgası için Muhafız Eylemleri
## eylem_tipi: "selam", "ikram_su", "ikram_ekmek", "susma_baskisi", "heybe_sorgu",
##             "defter_yuzlesme", "yemin_ettir", "kapi_kavgasi", "aksam_eve_giris"
func muhafiz_ozel_eylem_cal(eylem_tipi: String) -> void:
	var sy := _ses_yoneticisi_al()
	if sy == null:
		return

	var e := eylem_tipi.to_lower()
	match e:
		"selam":
			muhafiz_konusmasi_baslat("ikram_babacan")
			if not otomatik_akis_modu:
				sy.komut_sesi_cal("komut_selam")
			sy.ipucu_foley_cal("deri")
		"ikram_su", "ikram_ekmek", "ikram":
			# DIY-01: İkram tansiyonu düşürür, muhafız babacan tona geçer
			muhafiz_konusmasi_baslat("ikram_babacan")
			if not otomatik_akis_modu:
				sy.komut_sesi_cal("komut_ikram")
			sy.ipucu_foley_cal("kumas")
		"susma_baskisi", "susmak":
			# DIY-01: "Susmak cevaptır; iç ses yok" — derin nefes ve deri zırh gıcırtısı ile sessiz baskı
			sy.ducking_tetikle(1.4)
			sy.ipucu_foley_cal("deri")
			if not otomatik_akis_modu:
				sy.komut_sesi_cal("komut_susma_nefes")
		"heybe_sorgu":
			# DIY-01: "Soru heybeden sürüklenir"
			muhafiz_konusmasi_baslat("otoriter")
			sy.ipucu_foley_cal("deri")
			if not otomatik_akis_modu:
				sy.komut_sesi_cal("komut_heybe_ac")
		"defter_yuzlesme", "celiski":
			# SOY-10 / OGR-14: Beyan defteri açılır ve çelişki yüzüne vurulur
			muhafiz_konusmasi_baslat("otoriter")
			sy.ipucu_foley_cal("kagit")
			sy.arayuz_sesi_cal("olay")
			if not otomatik_akis_modu:
				sy.komut_sesi_cal("komut_yuzlesme")
		"yemin_ettir", "yemin":
			# DYL-03: Yemin ettirme törensel ağırlığı
			muhafiz_konusmasi_baslat("otoriter")
			sy.ducking_tetikle(1.6)
			sy.arayuz_sesi_cal("onay")
			if not otomatik_akis_modu:
				sy.komut_sesi_cal("komut_yemin")
		"kapi_kavgasi", "siddet":
			# CAT-01 / CAT-02 / CAT-04: Kapıda kavga ve sırayı korkutan sert müdahale
			muhafiz_konusmasi_baslat("otoriter")
			sy.ipucu_foley_cal("kabza")
			sy.gece_olayi_sesi_cal("kitlik_arbede", false)
			if not otomatik_akis_modu:
				sy.komut_sesi_cal("komut_kavga_mudahale")
		"aksam_eve_giris":
			# Muhafız nöbet sonunda kılıcını ve zırhını çıkarıp odasına (ODA) girer
			muhafiz_konusmasi_baslat("oda_yorgun_es")
			sy.ipucu_foley_cal("deri")
			sy.mesale_ambiyansi_ayarla(true)

	muhafiz_eylem_sesi_calindi.emit(eylem_tipi, _aktif_kisilik_kodu)


# ==============================================================================
# 2. EŞ (MUHAFIZIN EŞİ — OGR-39, DIY-01 AKŞAM YORUMU, BÖLÜM 8 ODA) SES SİSTEMİ
# ==============================================================================

## Akşam muhafız odasında (ODA) eşin o günkü kararlar, köy durumu ve rüşvet sayısına göre
## ses kimliğini ve duygusal konuşma tonunu otomatik belirler.
func es_aksam_sohbeti_baslat(
	ilk_aksam_ogretisi_mi: bool = false,
	gunluk_rusvet_sayisi: int = 0,
	koy_saglik_veya_erzak_kritik_mi: bool = false,
	kusatma_veya_kavga_var_mi: bool = false
) -> String:
	_aktif_konusmaci_id = "ES"
	_aktif_karakter_perde_ofseti = 0.0
	_harf_sayaci = 0

	var secilen_duygu_modu: String = "es_sefkatli_ogreti"
	var vokal_dosya_eki: String = "ogreti"

	if kusatma_veya_kavga_var_mi:
		secilen_duygu_modu = "es_korku_kusatma"
		vokal_dosya_eki = "kusatma"
	elif gunluk_rusvet_sayisi > 0:
		# Muhafız rüşvet aldıysa eş sitemkâr ve kırgın bir vicdan tonuyla konuşur
		secilen_duygu_modu = "es_sitemkar_ahlak"
		vokal_dosya_eki = "sitem"
	elif koy_saglik_veya_erzak_kritik_mi:
		secilen_duygu_modu = "es_endisel_uyari"
		vokal_dosya_eki = "endise"
	elif ilk_aksam_ogretisi_mi:
		# OGR-39: Eş ilk akşam sohbetinde kapı usulünü şefkatle öğretir
		secilen_duygu_modu = "es_sefkatli_ogreti"
		vokal_dosya_eki = "ogreti"
	else:
		secilen_duygu_modu = "es_gururlu_umut"
		vokal_dosya_eki = "umut"

	_aktif_kisilik_kodu = secilen_duygu_modu

	var sy := _ses_yoneticisi_al()
	if sy != null:
		# Ocak başı sıcaklığı için meşale/ocak çıtırtısını aç ve dış müziği yumuşakça eğ
		sy.mesale_ambiyansi_ayarla(true)
		sy.ducking_tetikle(1.5)
		if not otomatik_akis_modu:
			sy.komut_sesi_cal("komut_es_" + vokal_dosya_eki)

	es_aksam_yorumu_basladi.emit(secilen_duygu_modu, gunluk_rusvet_sayisi > 0)
	return secilen_duygu_modu


# ==============================================================================
# 3. KAPIDAKİ YOLCULAR VE KİŞİLİK BAZLI PROZODİ (TÜCCAR, HARAMİ, KADIN, İHTİYAR)
# ==============================================================================

## Kapıya yeni bir yolcu (CHR_001..CHR_025 veya TUC_GEZGIN / TUC_CELEP) geldiğinde çağrılır
func yeni_yolcu_baslat(
	chr_id: String,
	sinif_etiketi: String = "",
	baslangic_tansiyonu: int = 2,
	hastalik_suphesi_var_mi: bool = false,
	ziyaret_sayisi: int = 1
) -> void:
	_aktif_konusmaci_id = chr_id.to_upper()
	_aktif_tansiyon = clampi(baslangic_tansiyonu, 0, 10)
	_maske_dustu_mu = _aktif_tansiyon >= 6
	_aktif_kisilik_kodu = _kisilik_profili_coz(_aktif_konusmaci_id, sinif_etiketi, _aktif_tansiyon)
	_aktif_karakter_perde_ofseti = _karakter_perde_ofseti_al(_aktif_konusmaci_id)
	_harf_sayaci = 0

	var sy := _ses_yoneticisi_al()
	if sy != null:
		sy.mesale_ambiyansi_ayarla(true)
		sy.sfx_kodla_cal("SES-ADIM")
		sy.tansiyon_ayarla(_aktif_tansiyon)

		# Kurnaz tüccar / çerçi / tellal kapıya geldiğinde kuşağındaki akçe/çıngırak şıngırtısıyla gelir
		if _aktif_kisilik_kodu in ["tuccar_kurnaz_pazarlikci", "tuccar_kibirli_zengin"]:
			sy.akce_sesi_cal("koy_akce", 2)

		if not otomatik_akis_modu:
			sy.karakter_tepki_cal(_aktif_konusmaci_id, _aktif_tansiyon)
		if hastalik_suphesi_var_mi:
			hastalik_belirtisi_tetikle("oksuruk")
		if ziyaret_sayisi >= 2:
			sy.ipucu_foley_cal("kagit")

	yolcu_sesi_basladi.emit(_aktif_konusmaci_id, _aktif_kisilik_kodu, _aktif_tansiyon)


func _kisilik_profili_coz(chr_id: String, ham_sinif: String, tansiyon: int) -> String:
	if KARAKTER_KISILIK_HARITASI.has(chr_id):
		var kayit: Dictionary = KARAKTER_KISILIK_HARITASI[chr_id]
		# Tansiyon 6 ve üzerine çıktığında sahte maske düşer (ör. İlyas kürk tüccarından harami reisine,
		# Çolak Kerim mazlum çobandan hırıltılı katil sesine, Dilsiz Seyit iniltiden konuşmaya geçer)
		if tansiyon >= 6:
			return String(kayit["gercek_profil"])
		return String(kayit["maske_profili"])

	var s := ham_sinif.to_lower()
	if "tuccar" in s or "cerci" in s or "tellal" in s or "madrabaz" in s or "karaborsa" in s:
		return "tuccar_kurnaz_pazarlikci"
	if "harami" in s or "haydut" in s or "sabotaj" in s:
		return "harami_hiriltili_tehdit"
	if "kadi" in s or "memur" in s or "katip" in s or "tekfur" in s:
		return "kadi_buyurgan_burokrat"
	if "hekim" in s or "cerrah" in s or "otaci" in s or "ihtiyar" in s or "dayi" in s:
		return "bilge_hekim_zanaatkar"
	if "kadin" in s or "hatun" in s or "kiz" in s:
		return "mazlum_titrek_siginmaci"
	if "asker" in s or "nefer" in s or "muhafiz" in s:
		return "muhafiz_kapi_otoriter"
	return "anadolu_emekci_tok"


func _karakter_perde_ofseti_al(chr_id: String) -> float:
	if KARAKTER_KISILIK_HARITASI.has(chr_id):
		return float(KARAKTER_KISILIK_HARITASI[chr_id]["perde_ofset"])
	return 0.0


## Yeni bir diyalog satırı daktilo ile yazılmaya başlamadan hemen önce çağrılır
## Not: Satırın başında "(Fısıldar)" veya rüşvet iması varsa otomatik fısıltı moduna geçer.
func metin_satiri_hazirla(tam_metin: String, konusmaci_id: String = "") -> void:
	if not konusmaci_id.is_empty():
		var ust := konusmaci_id.to_upper()
		if ust == "MUHAFIZ":
			muhafiz_konusmasi_baslat("otoriter")
		elif ust == "ES":
			if not _aktif_kisilik_kodu.begins_with("es_"):
				_aktif_kisilik_kodu = "es_sefkatli_ogreti"
			_aktif_konusmaci_id = "ES"
		elif ust != _aktif_konusmaci_id:
			_aktif_konusmaci_id = ust
			_aktif_kisilik_kodu = _kisilik_profili_coz(ust, "", _aktif_tansiyon)
			_aktif_karakter_perde_ofseti = _karakter_perde_ofseti_al(ust)

	_aktif_satir_metni = tam_metin.strip_edges()
	_harf_sayaci = 0
	_aktif_satir_soru_mu = _aktif_satir_metni.ends_with("?")
	_aktif_satir_unlem_mi = _aktif_satir_metni.ends_with("!")
	_aktif_satir_tereddut_mu = "..." in _aktif_satir_metni or "…" in _aktif_satir_metni

	var kucuk := _aktif_satir_metni.to_lower()
	_aktif_satir_fisilti_mi = (
		"fısılda" in kucuk
		or "fisilda" in kucuk
		or "aramızda" in kucuk
		or "aramizda" in kucuk
		or "torbana" in kucuk
		or "kemerine iliştir" in kucuk
	)


## Diyalog kutusunda daktilo (typewriter) efekti her yeni harf açtığında çağrılır.
## Her karakterin kişilik profiline (kurnaz tüccar melodisi, mazlum vibratosu, harami hırıltısı,
## kadı uzatması, eşin şefkati ve muhafızın tokluğu) göre gerçek zamanlı prozodi üretir.
func metin_harf_ilerledi(harf: String, harf_indeksi: int = -1, toplam_uzunluk: int = -1) -> void:
	if otomatik_akis_modu or harf.is_empty() or harf in SESSIZ_KARAKTERLER:
		return

	var simdi_ms: int = Time.get_ticks_msec()
	if (simdi_ms - _son_hece_zamani_ms) < min_hece_araligi_ms:
		return

	var profil: Dictionary = KISILIK_PROFILLERI.get(
		_aktif_kisilik_kodu,
		KISILIK_PROFILLERI["anadolu_emekci_tok"]
	)
	var hece_sikligi: int = int(profil.get("hece_sikligi", 3))

	_harf_sayaci += 1
	if (_harf_sayaci % maxi(1, hece_sikligi)) != 0:
		return

	var hece_anahtari: String = String(profil.get("hece_anahtari", "ciftci"))
	var akis: AudioStream = _hece_onbellek.get(hece_anahtari, null)
	if akis == null:
		return

	_son_hece_zamani_ms = simdi_ms

	# 1. Kişilik profilinin temel perdesi ve ses yüksekliği
	var temel_perde: float = float(profil.get("temel_perde", 1.0)) + _aktif_karakter_perde_ofseti
	var melodi_genligi: float = float(profil.get("melodi_genligi", 0.04))
	var vibrato_hz: float = float(profil.get("vibrato_hz", 0.0))
	var vibrato_genligi: float = float(profil.get("vibrato_genligi", 0.0))
	var ses_db_ofseti: float = float(profil.get("db_ofset", 0.0))

	# 2. Kurnaz tüccar dalgalanması (sinüzoidal ikna/pazarlık melodisi) ve vibrato (titrek/hırıltılı ses)
	var melodi_ofseti: float = melodi_genligi * sin(float(_harf_sayaci) * 0.85)
	var vibrato_ofseti: float = 0.0
	if vibrato_hz > 0.0:
		vibrato_ofseti = vibrato_genligi * sin(( float(simdi_ms) / 1000.0 ) * TAU * vibrato_hz)

	# 3. Tansiyon etkisi (Muhafız ve Eş hariç kapıdaki yolcular tansiyonla gerilir)
	var tansiyon_perde_ofseti: float = 0.0
	if not _aktif_konusmaci_id in ["MUHAFIZ", "ES"]:
		tansiyon_perde_ofseti = (_aktif_tansiyon - 2) * 0.016
		# Kurnaz tüccar Stressed (4-7) durumunda sesini alçaltıp sinsi rüşvet fısıltısına geçer
		if _aktif_kisilik_kodu == "tuccar_kurnaz_pazarlikci" and _aktif_tansiyon >= 4 and _aktif_tansiyon <= 7:
			ses_db_ofseti -= 3.5
			temel_perde -= 0.04

	if _aktif_satir_fisilti_mi:
		ses_db_ofseti -= 3.5
		temel_perde -= 0.03

	# 4. Türkçe kalın/ince ünlü formant farkı (Dilsiz Seyit maske modundayken ünlü farkı yapmaz, sadece boğuk inler)
	var unlu_ofseti: float = 0.0
	if _aktif_kisilik_kodu == "dilsiz_inilti_numarasi":
		unlu_ofseti = -0.05
	elif harf in TURKCE_INCE_UNLULER:
		unlu_ofseti = 0.035
	elif harf in TURKCE_KALIN_UNLULER:
		unlu_ofseti = -0.030
	else:
		ses_db_ofseti -= 2.2

	# 5. Cümle sonu noktalama prozodisi (?, !, ...)
	var prozodi_ofseti: float = 0.0
	if toplam_uzunluk > 4 and harf_indeksi >= 0:
		var ilerleme: float = float(harf_indeksi) / float(toplam_uzunluk)
		if _aktif_satir_soru_mu and ilerleme > 0.78:
			prozodi_ofseti = 0.085 * ((ilerleme - 0.78) / 0.22)
		elif _aktif_satir_unlem_mi:
			prozodi_ofseti = 0.045
			ses_db_ofseti += 1.5
		elif _aktif_satir_tereddut_mu and ilerleme > 0.70:
			prozodi_ofseti = -0.055

	var rastgele_sapma: float = randf_range(-0.035, 0.035)
	var son_perde: float = clampf(
		temel_perde + melodi_ofseti + vibrato_ofseti + tansiyon_perde_ofseti + unlu_ofseti + prozodi_ofseti + rastgele_sapma,
		0.70,
		1.45
	)

	_hece_calar.volume_db = mirilti_ses_seviyesi_db + ses_db_ofseti
	_hece_calar.stream = akis
	_hece_calar.pitch_scale = son_perde
	_hece_calar.play()


## Sorgu seçenekleri ("Kimsin", "Nesin", "Kendini tanıt") veya diyalog dalları seçildiğinde çağrılır
func sorgu_butonu_tiklandi(buton_metni: String, yeni_tansiyon: int = -1) -> void:
	var sy := _ses_yoneticisi_al()
	if sy == null:
		return

	sy.arayuz_sesi_cal("secim")
	var m := buton_metni.to_lower()
	if not otomatik_akis_modu:
		if m.begins_with("kimsin"):
			sy.komut_sesi_cal("komut_kimsin")
		elif m.begins_with("nesin"):
			sy.komut_sesi_cal("komut_nesin")
		elif "kendini" in m and ("tanıt" in m or "tanit" in m):
			sy.komut_sesi_cal("komut_kendini_tanit")
		elif "ikram" in m or "su ver" in m or "çorba" in m:
			muhafiz_ozel_eylem_cal("ikram")
		elif "sus" in m or "sessiz kal" in m:
			muhafiz_ozel_eylem_cal("susma_baskisi")
		elif "yemin" in m:
			muhafiz_ozel_eylem_cal("yemin_ettir")
		elif "defter" in m or "çelişki" in m or "yalan" in m:
			muhafiz_ozel_eylem_cal("defter_yuzlesme")

	if yeni_tansiyon >= 0 and yeni_tansiyon != _aktif_tansiyon:
		var onceki := _aktif_tansiyon
		_aktif_tansiyon = clampi(yeni_tansiyon, 0, 10)
		sy.tansiyon_ayarla(_aktif_tansiyon)

		# Tansiyon 6'ya ulaştığında sahte maskeli karakterlerin (İlyas, Çolak Kerim, Dilsiz Seyit) gerçek sesi açığa çıkar
		var yeni_profil := _kisilik_profili_coz(_aktif_konusmaci_id, "", _aktif_tansiyon)
		if yeni_profil != _aktif_kisilik_kodu:
			var eski_profil := _aktif_kisilik_kodu
			_aktif_kisilik_kodu = yeni_profil
			_maske_dustu_mu = true
			maske_dustu_ses_degisti.emit(_aktif_konusmaci_id, eski_profil, yeni_profil)

		if not otomatik_akis_modu and ((onceki < 4 and _aktif_tansiyon >= 4) or (onceki < 8 and _aktif_tansiyon >= 8)):
			sy.karakter_tepki_cal(_aktif_konusmaci_id, _aktif_tansiyon)


## Nihai kapı karar düğmeleri ("Kabul", "Ret", "Rüşvet", "Kışla") tıklandığında çağrılır
func karar_butonu_tiklandi(karar_tipi: String) -> void:
	var sy := _ses_yoneticisi_al()
	if sy == null:
		return

	sy.arayuz_sesi_cal("onay")
	var k := karar_tipi.to_lower()
	if "kabul" in k:
		muhafiz_konusmasi_baslat("otoriter")
		if not otomatik_akis_modu:
			sy.komut_sesi_cal("komut_kabul")
		sy.kapi_sesi_cal(true)
	elif "ret" in k:
		muhafiz_konusmasi_baslat("otoriter")
		if not otomatik_akis_modu:
			sy.komut_sesi_cal("komut_ret")
		sy.kapi_sesi_cal(false)
	elif "rüşvet" in k or "rusvet" in k:
		muhafiz_konusmasi_baslat("fisilti_rusvet")
		if not otomatik_akis_modu:
			sy.komut_sesi_cal("komut_rusvet")
		sy.akce_sesi_cal("muhafiz_akce", 10)
	elif "kışla" in k or "kisla" in k:
		muhafiz_konusmasi_baslat("otoriter")
		if not otomatik_akis_modu:
			sy.komut_sesi_cal("komut_kisla")
		sy.ipucu_foley_cal("metal")

	karar_sesi_tetiklendi.emit(karar_tipi)


## Yolcunun heybesine, sargısına veya görsel ipucuna (ör. Clue_CHR005_SargiliKama) tıklandığında çağrılır
func ipucu_tiklandi(ipucu_kodu: String) -> void:
	var sy := _ses_yoneticisi_al()
	if sy == null:
		return
	sy.ipucu_foley_cal(ipucu_kodu)
	ipucu_sesi_tetiklendi.emit(ipucu_kodu, _aktif_kisilik_kodu)


## KRI-11: Kapıda bulaşıcı hastalık (kanlı öksürük, irin, ateş) tespit edildiğinde veya şifahane karantinasında çağrılır
func hastalik_belirtisi_tetikle(belirti_tipi: String = "oksuruk") -> void:
	var sy := _ses_yoneticisi_al()
	if sy == null:
		return
	if "oksuruk" in belirti_tipi.to_lower() or "veba" in belirti_tipi.to_lower():
		sy.sfx_kodla_cal("SES-OKSURUK", SesYoneticisi.BUS_SFX_YAKIN)
	else:
		sy.ipucu_foley_cal("bebek")


## TUC-11 / TUC-12: Gezgin tüccardan kapıda geçiş bacı veya karaborsa eşya alındığında çağrılır
func tuccar_islem_sesi_cal(karaborsa_mi: bool = false, akce_miktari: int = 5) -> void:
	var sy := _ses_yoneticisi_al()
	if sy == null:
		return
	_aktif_kisilik_kodu = "tuccar_kurnaz_pazarlikci"
	var kasa: String = "muhafiz_akce" if karaborsa_mi else "koy_akce"
	sy.akce_sesi_cal(kasa, akce_miktari)
	if karaborsa_mi:
		sy.ipucu_foley_cal("deri")


## Kapı arayüzündeki sorgu ve karar Button düğümlerini tek çağrıyla otomatik olarak ses sistemine bağlar
func butonlari_otomatik_bagla(kok_dugum: Node) -> int:
	if kok_dugum == null:
		return 0
	var baglanan: int = 0
	for cocuk in kok_dugum.find_children("*", "Button", true, false):
		var btn := cocuk as Button
		if btn == null:
			continue
		var etiket := btn.text.strip_edges().to_lower()
		if etiket in ["kabul", "ret", "rüşvet", "rusvet", "kışla", "kisla"]:
			var cb := karar_butonu_tiklandi.bind(btn.text)
			if not btn.pressed.is_connected(cb):
				btn.pressed.connect(cb)
				baglanan += 1
		elif (
			etiket.begins_with("kimsin")
			or etiket.begins_with("nesin")
			or "kendini" in etiket
			or "ikram" in etiket
			or "yemin" in etiket
			or "defter" in etiket
		):
			var cb_sorgu := sorgu_butonu_tiklandi.bind(btn.text, -1)
			if not btn.pressed.is_connected(cb_sorgu):
				btn.pressed.connect(cb_sorgu)
				baglanan += 1
	return baglanan
