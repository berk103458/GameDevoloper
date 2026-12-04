## Bir oyun oturumu: günlük döngü (gündüz kapı → akşam köy → gece hesaplaşma), kuyruk, karar ve kayıt.
## Köyün kendisi `KoyYonetimi`'dir (design/gdd/koy-yonetimi.md); oturum kapı, olaylar ve karakter kadrosunu ona bağlar.
## Eski dört bar kalktı (kullanıcı kararı, 6 Ekim 2026): içerikteki bar etkileri `_bar_uygula` köprüsüyle yeni
## göstergelere çevrilir (Halk → moral, Soylular → adalet, Tüccarlar → akçe, Ordu → asayiş).
class_name Oturum
extends RefCounted

const KAYIT_SURUMU := 3
## Bar köprüsü: eski bir bar puanının yeni göstergedeki karşılığı.
const KOPRU_MORAL := 5
const KOPRU_ADALET := 5
const KOPRU_ASAYIS := 5

var katalog: Katalog
var ayarlar: OyunAyarlari
var koy: KoyNufusu
var kadro: KarakterKadrosu
## Köy yönetimi: ambar, köylüler, yapılar, ekonomi, gece çözümü, sonlar.
var yonetim: KoyYonetimi
var tohum: int = 0
var dedikodu := Dedikodu.new() # KAY-12: mevcut kuyruğun tek oturum nesnesi.
var grup_itibari := GrupItibari.new() # KAY-11: mevcut altı grubun tek oturum nesnesi.
var soz_kaydi := SozKaydi.new() # KAY-07…10: söz alanlarının tek paketi.
var muhafiz_tecrubesi: int = 0
## HAR-02 optional tek gece uyarı defteri; kalan süre gerçek günden türetilir.
var mogol_oncusu: Dictionary = {}
## DNY-01 dünya zaman çizelgesi işaretleri (metin gömülmez).
var dunya_zamani: Dictionary = {}
## HAR-04 optional ferman/seçim makbuzu; tek OlayVerisi akışı.
var sancak_asker_talebi: Dictionary = {}
## HAR-05 optional yol görevi/ek ziyaret makbuzu; nüfus eski kuyruğa bağlıdır.
var goc_yolu_guvenligi: Dictionary = {}
var oba_ittifaki: Dictionary = {}
var haberci_agi: Dictionary = {}
var muhafiz_akce: int = 0
var muhafiz_esyalari: Array[Dictionary] = []
## EKO-14 optional transfer özeti; iki mevcut kasanın bakiyesi ayrı kalır.
var kasa_transferleri: Dictionary = {"son_zimmet": -1, "kurtarma_toplam": 0, "zimmet_toplam": 0}
## ODA-05 optional tek seçim/gece makbuzu; eski kayıtta boş yetenekler.
var muhafiz_yetenekleri: Dictionary = {"alinan": [], "son_harac_gece": -1, "harac_toplam": 0}
## ODA-07 optional tek teftiş sonucu; mevcut kasa/skor kopyalanıp işletilmez.
var sancak_teftisi: Dictionary = {}
## ODA-08 optional kişisel oda geliştirmeleri/yorgunluk; köy statı değildir.
var oda_gelisimi: Dictionary = {}
## ODA-09 optional kişisel vicdan/gece makbuzu; kanıt veya köy statı değildir.
var muhafiz_vicdani: Dictionary = {}
var yeni_binalar: Array[Dictionary] = []
## Olayların bıraktığı işaretler (kararların uzun vadeli izleri).
var bayraklar: Dictionary = {}
var gorulen_olaylar: Dictionary = {}
## Bir sonraki günün gelen sayısına ek (olaylardan).
var sonraki_gelen_ek: int = 0
var _rng: RandomNumberGenerator
var _rng_donus: RandomNumberGenerator
var _rng_ad: RandomNumberGenerator
## Heybe içeriği için ayrı akış (yalan ve eşyalar diğer çekilişleri kaydırmasın).
var _rng_heybe: RandomNumberGenerator
var _gemini: Array = []
var _gemini_sira: int = 0

## Tamamlanan gün sayısı (skor).
var gun: int:
	get:
		return yonetim.gun
	set(v):
		yonetim.gun = v
## 1 = karakol / iskân, 2 = Ağalık (Tekfur diplomasisi).
var perde: int:
	get:
		return 2 if yonetim.agalik else 1
## Kamu bakiyesi EKO-10 kapsamında negatif borç/açık taşıyabilir; kişisel kese ayrıdır.
var koy_akce: int:
	get:
		return yonetim.akce
	set(v):
		yonetim.akce = v
## Eski UI/köy API'si kamu kasasının takma adıdır.
var akce: int:
	get:
		return koy_akce
	set(v):
		koy_akce = v
## Ambardaki gıda (eski "ambar" alanı).
var ambar: int:
	get:
		return yonetim.kaynaklar.miktar("gida")
	set(v):
		yonetim.kaynaklar.stok["gida"] = maxi(0, v)
## Eski yapı seviyeleri (köy sahnesi görünümü için; sur köy yönetiminden).
var yapilar: Dictionary:
	get:
		return {&"pazar": _eski_yapi_seviyesi("pazar"), &"kervansaray": _eski_yapi_seviyesi("kervansaray"),
			&"sur": yonetim.sur_seviye, &"konak": _eski_yapi_seviyesi("konak")}


## Yeni oturum. `tohum` 0 ise rastgele seçilir.
func _init(katalog_: Katalog, tohum_: int = 0) -> void:
	katalog = katalog_
	ayarlar = katalog.ayarlar
	tohum = tohum_ if tohum_ != 0 else int(Time.get_unix_time_from_system()) ^ randi()
	_rng = RandomNumberGenerator.new()
	_rng.seed = tohum
	_rng_donus = RandomNumberGenerator.new()
	_rng_donus.seed = tohum + 1
	_rng_ad = RandomNumberGenerator.new()
	_rng_ad.seed = tohum + 2
	_rng_heybe = RandomNumberGenerator.new()
	_rng_heybe.seed = tohum + 3
	yonetim = KoyYonetimi.new(katalog.koy_ayarlari, katalog.binalar, tohum + 4)
	koy = KoyNufusu.new()
	kadro = KarakterKadrosu.new(katalog, _rng_donus, _rng_ad)
	AksamSohbeti.sifirla()



## Gösterilen gece numarası (1'den).
func gosterilen_gece() -> int:
	return gun + 1



## Bu gecenin varış listesi.
func gece_kuyrugu() -> Array[Gelen]:
	if preload("res://src/sistemler/kapi_acilis_olayi.gd").aile_bekliyor(self):
		set_meta(&"bos_gun", false)
		return preload("res://src/sistemler/kapi_acilis_olayi.gd").kuyruk(self)
	if preload("res://src/sistemler/acilis_senaryosu.gd").kapi_kapali(self):
		set_meta(&"bos_gun", false)
		return []
	if GecisGecesi.gecis_gecesi_mi(yonetim):
		set_meta(&"bos_gun", false)
		return []
	koy.bu_gece_girenler = []
	var sayi := GelenAkisi.gunluk_sayi(self)
	var fark := GocYoluGuvenligi.soylenti_gelen_farki(self)
	if GelenAkisi.serbest_akis_mi(self):
		sayi = 0 if (sayi == 0 and sonraki_gelen_ek <= 0) else clampi(sayi + sonraki_gelen_ek + fark, 0, GelenAkisi.tavan())
	else:
		sayi = maxi(1, sayi + sonraki_gelen_ek + fark)
	sonraki_gelen_ek = 0
	var uygun := GelenAkisi.uygun_adaylar(self, gun)
	var sonuc: Array[Gelen] = []
	for i in sayi:
		var indeks := -1
		if not uygun.is_empty() and _rng.randf() < ayarlar.adli_olasiligi:
			indeks = preload("res://src/sistemler/omurga_suzgeci.gd").adli_indeks(self, uygun)
		if indeks >= 0:
			var id: StringName = uygun.pop_at(indeks)
			kadro.iste(id, gun)
			sonuc.append(_adli_gelen(id))
		else:
			sonuc.append(_figur_gelen())
	GocYoluGuvenligi.ziyaret(self, sonuc)
	for g in sonuc:
		g.heybe = heybe_uret(g.sinif)
		if g.secenekler.has("kabul") and not g.zengin(ayarlar.zengin_esigi) and not g.secenekler.has("harc"):
			g.secenekler.insert(g.secenekler.find("kabul") + 1, "harc")
			g.etkiler[&"harc"] = g.etkiler.get(&"kabul", PackedInt32Array())
	preload("res://src/sistemler/aydogdu_ziyareti.gd").ekle(self, sonuc)
	TuccarKapiGecisi.ekle(self, sonuc)
	DiplomatikHeyet.ekle(self, sonuc)
	preload("res://src/kapi/aile_kafilesi.gd").ekle(self, sonuc)
	YetimBakimi.ekle(self, sonuc)
	preload("res://src/kapi/usta_gelisi.gd").ekle(self, sonuc)
	preload("res://src/sistemler/sancak_ulagi.gd").ekle(self, sonuc)
	KararDonusu.spawn_ekle(self, sonuc)
	sonuc = GelenAkisi.kuyrugu_temizle_ve_sinirla(self, sonuc)
	sonuc = IlkUcGunAkisi.kuyrugu_zenginlestir(self, sonuc)
	sonuc = preload("res://src/sistemler/harita_mekan_derinligi.gd").bekleyen_elcileri_ekle(self, sonuc)
	DunyaZamani.kapi_haberi_ekle(self, sonuc)
	preload("res://src/kapi/kapi_kavgasi_adaptoru.gd").kuyruk_hazirla(self, sonuc)
	set_meta(&"bos_gun", sonuc.is_empty())
	return sonuc



## Bir gelenin heybesi: söylediği akçe, sınıfına göre 1–2 eşya; yalancının astarında akçe ve
## bazen değerli bir eşya (design/gdd/heybe-ve-rusvet.md, F1–F3).
func heybe_uret(sinif: StringName) -> Heybe:
	var h := Heybe.new()
	var a := ayarlar
	var beyan := _rng_heybe.randi_range(a.beyan_akce_min, a.beyan_akce_max)
	h.ekle("akce", "akce", 1, beyan, false)
	var adaylar: Array[int] = []
	var degerliler: Array[int] = []
	for i in a.esya_idleri.size():
		if a.esya_idleri[i] == "akce":
			continue
		if a.esya_gizli[i] == 1:
			degerliler.append(i)
			continue
		var kim := a.esya_siniflari[i]
		if kim == "*" or String(sinif) in kim.split(","):
			adaylar.append(i)
	for n in _rng_heybe.randi_range(1, 2):
		if adaylar.is_empty():
			break
		var i: int = adaylar.pop_at(_rng_heybe.randi_range(0, adaylar.size() - 1))
		h.ekle(a.esya_idleri[i], a.esya_turleri[i], a.esya_degerleri[i], 1, false)
	h.teklif = maxi(1, ceili(beyan * a.teklif_orani))
	if _rng_heybe.randf() < a.yalan_olasiligi:
		h.ekle("akce", "akce", 1, _rng_heybe.randi_range(a.gizli_akce_min, a.gizli_akce_max), true)
		if not degerliler.is_empty() and _rng_heybe.randf() < a.gizli_esya_olasiligi:
			var i: int = degerliler[_rng_heybe.randi_range(0, degerliler.size() - 1)]
			h.ekle(a.esya_idleri[i], a.esya_turleri[i], a.esya_degerleri[i], 1, true)
	return h



## Sohbet açıldı (adlı karakterde ziyaret sayılır).
var kapi_soz_izleri: Array[Dictionary] = []


func ziyaret_basladi(gelen: Gelen) -> void:
	var iz := gelen.kapi_sozu().kapi_izi
	iz["gece"] = gosterilen_gece()
	iz["ziyaret"] = kapi_soz_izleri.size() + 1
	iz["kisi"] = tr_gelen(gelen)
	iz["kaynak"] = "chr" if gelen.chr_sorgusu() != null else "veri"
	kapi_soz_izleri.append(iz)
	preload("res://src/soz/yemin_adaptoru.gd").ziyaret(self, gelen)
	GeceBilancosu.ilk_saat_ziyaret_yaz(self, gelen)
	GeceBilancosu.gelen_yaz(self, gelen)
	if gelen.adli:
		kadro.ziyaret_basladi(gelen.id, gun)


## Karar uygulanır (design/gdd/koy-yonetimi.md, 2–3). Döner: {kaldi, kirilan (-1), rusvet_harcandi (-1),
## alinan, alinan_akce, alinan_ambar, gasp, durust_arandi, harc, koylu_id}.
## Kararlar: `kabul`, `harc` (yoksuldan zorla geçiş akçesi), `rusvet` (teklifini alıp içeri), `kisla` (asker, muhafız),
## `ret`, `elkoy` (astardan çıkanlara el konur, geri çevrilir; yalnız yalan yakalanınca).
func _karar_sonucu(gelen: Gelen, res: Dictionary) -> Dictionary:
	if not bool(res.get("engellendi", false)):
		GelenAkisi.kapi_cikisi_kaydet(self, gelen)
	return res


func karar_ver(gelen: Gelen, karar: StringName, _is_yeri: StringName = &"") -> Dictionary:
	var etki_grubu := "tuccar" if TuccarKapiGecisi.ilgilenir(gelen) else ""
	if etki_grubu.is_empty() and gelen.chr_sorgusu() == null and not DiplomatikHeyet.ilgilenir(gelen):
		etki_grubu = "genel"
	var res := gelen.kapi_sozu().kapi_karar(karar, _kapi_kararini_uygula.bind(gelen, karar, _is_yeri), yonetim, etki_grubu)
	if not bool(res.get("engellendi", false)):
		var kimlik := String(gelen.id) if gelen.adli else gelen.ad_anahtari
		DefterKaydi.ekle(self, kimlik, "Karar: %s" % String(karar))
	return res


func _kapi_kararini_uygula(gelen: Gelen, karar: StringName, _is_yeri: StringName) -> Dictionary:
	if YetimBakimi.ilgilenir(gelen): return _karar_sonucu(gelen, YetimBakimi.karar(self, gelen, karar, _is_yeri))
	if preload("res://src/kapi/usta_gelisi.gd").ilgilenir(gelen): return _karar_sonucu(gelen, preload("res://src/kapi/usta_gelisi.gd").karar(self, gelen, karar, _is_yeri))
	if preload("res://src/kapi/aile_kafilesi.gd").ilgilenir(gelen): return _karar_sonucu(gelen, preload("res://src/kapi/aile_kafilesi.gd").karar(self, gelen, karar, _is_yeri))
	if preload("res://src/sistemler/kapi_acilis_olayi.gd").karar_engelli(self, gelen, karar): return {"engellendi": true, "kaldi": false, "kirilan": -1}
	if not SiraOlayiSonucu.neden(gelen).is_empty(): return {"engellendi": true, "kaldi": false, "kirilan": -1}
	if DiplomatikHeyet.ilgilenir(gelen): return _karar_sonucu(gelen, DiplomatikHeyet.karar(self, gelen, karar))
	if TuccarKapiGecisi.ilgilenir(gelen): return _karar_sonucu(gelen, TuccarKapiGecisi.karar(self, gelen, karar))
	var oba = preload("res://src/sistemler/aydogdu_ziyareti.gd")
	if oba.ilgilenir(gelen): return _karar_sonucu(gelen, oba.karar(self, gelen, karar))
	var ulak = preload("res://src/sistemler/sancak_ulagi.gd")
	if ulak.ilgilenir(gelen): return _karar_sonucu(gelen, ulak.karar(self, gelen, karar))
	var sorgu := gelen.chr_sorgusu()
	if sorgu != null and not sorgu.karar_acik(karar):
		return {"engellendi": true, "kaldi": false, "kirilan": -1}
	if not preload("res://src/kapi/hastalik_teshis_adaptoru.gd").neden(self, gelen, karar).is_empty(): return {"engellendi": true, "kaldi": false, "kirilan": -1}
	if sorgu != null and sorgu.bayraklar["Flag_Sir_Tamamen_Cozuldu"]:
		for bayrak in gelen.gizli_bayraklar:
			if not bayrak in gelen.acik_bayraklar:
				gelen.acik_bayraklar.append(bayrak)
	var h := gelen.heybe
	var dedikodu_once := dedikodu.yazma_sayisi()
	var ek := {"kirilan": -1, "rusvet_harcandi": -1, "alinan": [], "alinan_akce": 0, "alinan_ambar": 0, "gasp": false,
		"durust_arandi": false, "harc": karar == &"harc", "koylu_id": -1}
	if sorgu == null:
		var bar_etkisi: PackedInt32Array = gelen.etkiler.get(&"ret" if karar == &"elkoy" else karar, PackedInt32Array()).duplicate()
		# Eski rüşvet satırındaki Tüccarlar katkısı kamuya para üretemez.
		if karar == &"rusvet" and bar_etkisi.size() > 2:
			bar_etkisi[2] = 0
		_bar_uygula(bar_etkisi)
	var rusvet_akce := 0
	if h != null:
		if karar == &"rusvet" and not h.alinan_var():
			h.teklifi_sec()
		elif karar == &"elkoy":
			h.saklananlari_sec()
		if karar == &"rusvet" or karar == &"elkoy":
			var d := h.alinan_dagilim()
			rusvet_akce = d["akce"]
			if karar == &"elkoy":
				ambar += d["ambar"]
			ek["alinan_akce"] = d["akce"]
			ek["alinan_ambar"] = d["ambar"]
			for e in h.esyalar:
				if int(e["alinan"]) > 0:
					ek["alinan"].append({"id": e["id"], "adet": e["alinan"]})
			if h.gasp() > 0:
				yonetim.adalet = maxi(0, yonetim.adalet - ayarlar.gasp_halk_cezasi * KOPRU_ADALET)
				ek["gasp"] = true
		if h.astar_yoklandi and not h.yalan_var():
			_herkese_moral(-ayarlar.durust_arama_cezasi * KOPRU_MORAL)
			ek["durust_arandi"] = true
	elif karar == &"rusvet":
		rusvet_akce = ayarlar.rusvet_akce
	if karar == &"rusvet":
		bayraklar[&"rusvet_sayisi"] = int(bayraklar.get(&"rusvet_sayisi", 0)) + 1
		var kisisel := preload("res://src/sistemler/cift_kasa_dagitimi.gd").kisisel_rusvet(gelen, ayarlar.rusvet_akce)
		kisisel = MuhafizYetenekleri.rusvet(self, kisisel)
		muhafiz_akce += int(kisisel["akce"])
		muhafiz_esyalari.append_array(kisisel["esyalar"])
		ek["muhafiz_akce"] = kisisel["akce"]
		ek["muhafiz_esyalari"] = kisisel["esyalar"]
		if sorgu != null:
			ek["alinan_akce"] = kisisel["akce"]
			ek["alinan_ambar"] = 0
			ek["alinan"] = []
	var kaldi := karar != &"ret" and karar != &"elkoy"
	if kaldi:
		var sinif: StringName = &"asker" if karar == &"kisla" else gelen.sinif
		var k := yonetim.kabul({"ad": tr_gelen(gelen), "adli_id": gelen.id if gelen.adli else &"", "sinif": sinif,
			"portre": "soldier_01" if karar == &"kisla" and not gelen.adli else gelen.portre, "stat": gelen.stat,
			"bayraklar": gelen.acik_bayraklar + _uzmanlik_bayragi(gelen), "gizli": _gizliler(gelen)},
			karar == &"harc", rusvet_akce if (karar == &"rusvet" and gelen.kusurlu()) else 0,
			gelen.zengin(ayarlar.zengin_esigi), false)
		if karar == &"kisla":
			yonetim.muhafiz_ata(k.id)
		if gelen.adli and not k.bayrak_var("acl01_es"):
			if sorgu != null and bool(sorgu.bayraklar.get(SevilenYuz.KIMLIK_BAYRAGI, false)):
				SevilenYuz.kimlik_ac(k)
			else:
				k.bayrak_ekle(SevilenYuz.MASKE_BAYRAGI)
		ek["koylu_id"] = k.id
		SiraOlayiSonucu.kabul(gelen, k)
		KuyuZehirleme.kabul(yonetim, k, gelen, karar)
		AmbarKundaklamasi.kabul(yonetim, k, gelen, karar)
		DivanKanit.devral(k, gelen)
		preload("res://src/kapi/hastalik_teshis_adaptoru.gd").kabul(self, gelen, k, ek)
	else:
		akce += rusvet_akce
		yonetim.ret(tr_gelen(gelen), not gelen.kusurlu(), _usta_uzmanlik(gelen))
		preload("res://src/kapi/kapi_kavgasi_adaptoru.gd").ret(self, gelen, karar, ek)
	if sorgu != null:
		ek["chr_stat_etkisi"] = preload("res://src/kapi/chr_karar_matrisi.gd").uygula(self, sorgu, karar)
	_koy_esitle()
	if gelen.adli:
		kadro.sonuc(gelen.id, kaldi, &"kabul" if karar == &"harc" else karar, gun)
		if KisiHafizasi.kaydet_olay(kadro, gelen.id, {
			"karar": String(&"kabul" if karar == &"harc" else karar),
			"alinan_akce": int(ek.get("alinan_akce", 0)) + rusvet_akce,
		}, gun):
			ek["hafiza_yazildi"] = true
	preload("res://src/koy/tek_istek.gd").kabul(self, gelen, kaldi)
	preload("res://src/koy/kisisel_iz.gd").karar(self, gelen, karar)
	preload("res://src/soz/yemin_adaptoru.gd").karar(self, gelen, kaldi)
	ek["kaldi"] = kaldi
	muhafiz_tecrubesi += 1
	MuhafizOdaGelisimi.karar(self)
	MuhafizVicdani.karar(self, gelen, karar)
	KararDonusu.kapi_kararini_yaz(self, gelen, karar, ek)
	AksamSohbeti.karardan_ekle(self, gelen, karar, ek)
	SoylentiKoprusu.karar(self, gelen, karar, ek)
	if dedikodu.yazma_sayisi() > dedikodu_once or bool(ek.get("dedikodu_yazildi", false)):
		ek["dedikodu_yazildi"] = true
	preload("res://src/sistemler/kapi_acilis_olayi.gd").karar_sonrasi(self, gelen, ek)
	GelenAkisi.kapi_cikisi_kaydet(self, gelen)
	return ek


## Gece hesaplaşması (Faz 3). Döner: {olaylar: [{anahtar, deger}], kirilan (-1), rusvet_harcandi (-1),
## son: StringName ("" | halk_kirildi | isyan | tekfur | zafer), perde_degisti (Ağalık bu gece), olay, rapor}.
## bilanco: kamu/kişisel açılış-kapanış, gerçek vergi/maaş ve tüm stokların mutabakatı (EKO-15).
func gece_sonu() -> Dictionary:
	if preload("res://src/sistemler/kapi_acilis_olayi.gd").gece_engelli(self): return {"engellendi": true, "neden": "İlk ailenin kararı bekleniyor"}
	var bilanco_once := GeceBilancosu.fotograf(self)
	preload("res://src/koy/cozumleme.gd").gece_baslat(self)
	var cozumleme_mevsimi := MevsimYoneticisi.durum(yonetim)
	var cozumleme_calisma := preload("res://src/koy/cozumleme.gd").gece_fotografi(self)
	var agalik_once := yonetim.agalik
	MuhafizOdaGelisimi.gece(self)
	var harac := MuhafizYetenekleri.harac(self)
	MuhafizAdaletYetenekleri.bagla(self)
	SoylentiKoprusu.bagla(self)
	yonetim.perde2_hedef = ayarlar.perde2_hedef_gece
	var r := yonetim.gece()
	preload("res://src/koy/usta_defterleri.gd").gece(self,r)
	preload("res://src/koy/cozumleme.gd").gece(self,r,cozumleme_mevsimi,cozumleme_calisma)
	dedikodu.gece_ilerlet(gun)
	KararDonusu.ilerlet(self, r)
	SoylentiKoprusu.gece(self, r)
	preload("res://src/sistemler/kayit_gocu_bildirimi.gd").gece(self, r)
	MuhafizYetenekleri.rapora_ekle(r, harac)
	MuhafizVicdani.gece(self, r)
	SancakTeftisi.gece(self, r)
	MogolOncusu.gece(self, r)
	if yonetim.has_meta("tekfur_haraci_karar"):
		var hk := String(yonetim.get_meta("tekfur_haraci_karar", ""))
		yonetim.remove_meta("tekfur_haraci_karar")
		DunyaZamani.karar_kaydet(self, "tekfur_haraci", hk)
	DunyaZamani.gece(self, r)
	SancakAskerTalebi.gece(self, r)
	HaberciAgi.gece(self, r)
	preload("res://src/sistemler/atil_bayraklar.gd").gece(self, r)
	KoyYonetimi.PERDE_GECISI.denetle(yonetim, r, ayarlar.perde2_hedef_gece)
	if r.son == "" and preload("res://src/sistemler/sancak_ulagi.gd").kapida(self):
		r.olaylar = r.olaylar.filter(func(olay: Dictionary) -> bool:
			return not olay.has("sancak_teftisi") and olay.get("anahtar") != SancakAskerTalebi.AYAR.haber)
	_koy_esitle()
	preload("res://src/koy/tek_istek.gd").ilerlet(self)
	kadro.gece_bitti()
	gunun_aksam_kararlari.clear()
	var sonuc := {"olaylar": r["olaylar"], "kirilan": -1, "rusvet_harcandi": -1, "son": StringName(r["son"]),
		"perde_degisti": not agalik_once and yonetim.agalik, "olay": null, "rapor": r}
	if r["son"] == "" and not sonuc["perde_degisti"]:
		sonuc["olay"] = olay_sec()
		if (r["olaylar"] as Array).is_empty():
			GeceBilancosu.sessiz_gece_kontrol(sonuc["olay"], r)
	sonuc["bilanco"] = GeceBilancosu.olustur(self, bilanco_once, r)
	if has_meta(GeceBilancosu.GELEN_META): remove_meta(GeceBilancosu.GELEN_META)
	return sonuc


## Eski bar etkisini yeni göstergelere çevirir: [Halk, Soylular, Tüccarlar, Ordu] → moral, adalet, akçe, asayiş.
func _bar_uygula(etki: PackedInt32Array) -> void:
	if etki.size() > 0 and etki[0] != 0:
		_herkese_moral(etki[0] * KOPRU_MORAL)
	if etki.size() > 1 and etki[1] != 0:
		yonetim.adalet = clampi(yonetim.adalet + etki[1] * KOPRU_ADALET, 0, 100)
	if etki.size() > 2 and etki[2] != 0:
		akce += etki[2]
	if etki.size() > 3 and etki[3] != 0:
		yonetim.asayis_riski = clampi(yonetim.asayis_riski - etki[3] * KOPRU_ASAYIS, 0, 100)


## Eski bar koşulları için 0–10 gösterge: 0 huzur, 1 adalet, 2 akçe, 3 güvenlik (100 − asayiş riski).
func gosterge(i: int) -> int:
	match i:
		0:
			return yonetim.huzur() / 10
		1:
			return yonetim.adalet / 10
		2:
			return clampi(akce / 5, 0, 10)
		3:
			return KervanKorumasi.guvenlik(yonetim) / 10
	return 0


func _herkese_moral(m: int) -> void:
	for k in yonetim.koylular:
		k.moral = clampi(k.moral + m, 0, 100)


## Köy nüfusu (sınıf sayıları ve adlılar) köy yönetiminden yeniden kurulur.
func _koy_esitle() -> void:
	DunyaEtkisi.esitle(self)
	for s in koy.sayilar:
		koy.sayilar[s] = 0
	koy.adlilar.clear()
	for k in yonetim.koylular:
		koy.sayilar[k.sinif] = int(koy.sayilar.get(k.sinif, 0)) + 1
		if k.adli_id != &"":
			koy.adlilar.append(k.adli_id)
	koy.degisti.emit()


func _sinif_cikar(sinif: StringName) -> void:
	for i in range(yonetim.koylular.size() - 1, -1, -1):
		if yonetim.koylular[i].sinif == sinif:
			yonetim.koylular.remove_at(i)
			return


func _yapi_sayisi(tur: String) -> int:
	var n := 0
	for b in yonetim.binalar:
		if b.tur == tur and b.hazir():
			n += 1
	return n


## Olay koşullarındaki eski yapılar: pazar ≈ atölye, kervansaray ≈ ambar, konak ≈ Ağalık.
func _eski_yapi_seviyesi(ad: String) -> int:
	match ad:
		"pazar":
			return mini(_yapi_sayisi("atolye"), 3)
		"kervansaray":
			return mini(_yapi_sayisi("ambar"), 3)
		"konak":
			return 1 if yonetim.agalik else 0
		"sur":
			return yonetim.sur_seviye
	return 0


## Usta gelenin uzmanlık bayrağı (kapıda görülen el, alet: stat 7 ve üstü). Karakter sayfası ustalığı gizli
## bayrak olarak veriyorsa sınıftan türetilmez: o ustalık ancak sorguda açılırsa köyde işe yarar.
func _uzmanlik_bayragi(g: Gelen) -> PackedStringArray:
	for b in g.gizli_bayraklar + g.acik_bayraklar:
		if b.begins_with("usta_"):
			return PackedStringArray()
	var u := _usta_uzmanlik(g)
	return PackedStringArray(["usta_" + u]) if u != "" else PackedStringArray()


func _usta_uzmanlik(g: Gelen) -> String:
	if g.stat < 7:
		return ""
	# UZM-01 gerçek zanaatı olan CHR, eski üçlü sınıftan usta sayılmaz (otacı Dudu "usta_demirci" olmaz).
	var kimlik := String(g.id).to_lower()
	if ZanaatTuru.CHR.has(kimlik):
		return {ZanaatTuru.Tur.CERRAH: "cerrah", ZanaatTuru.Tur.OTACI: "cerrah", ZanaatTuru.Tur.DEMIRCI: "demirci", ZanaatTuru.Tur.CIFTCI: "ciftci", ZanaatTuru.Tur.COBAN: "coban"}.get(ZanaatTuru.CHR[kimlik], "")
	return {&"ciftci": "ciftci", &"esnaf": "demirci", &"asker": "avci"}.get(g.sinif, "")


## Kapıda açılmayan gizli gerçekler köye taşınır.
func _gizliler(g: Gelen) -> PackedStringArray:
	var s := PackedStringArray()
	for b in g.gizli_bayraklar:
		if not b in g.acik_bayraklar:
			s.append(b)
	return s


## Gelenin köydeki adı (çeviri anahtarı çevrilmiş).
func tr_gelen(g: Gelen) -> String:
	return TranslationServer.translate(g.ad_anahtari)


func tr_ad(sinif: StringName) -> String:
	return TranslationServer.translate("arayuz.sinif." + String(sinif))


# ─── Olaylar ─────────────────────────────────────────────────────────────


## Bu gece sonu için uygun bir olay (ağırlıklı rastgele) ya da null.
func olay_sec() -> OlayVerisi:
	var taskin := IlkbaharTaskini.olay(self)
	if taskin != null: return taskin
	var tutanak := CasusDevriyesi.olay(self)
	if tutanak != null: return tutanak
	var pusula := FisiltiGazetesi.olay(self)
	if pusula != null: return pusula
	if not preload("res://src/sistemler/sancak_ulagi.gd").kapida(self):
		var ferman := SancakAskerTalebi.olay(self)
		if ferman != null: return ferman
	var soy_kapanis := SoylentiKapanisi.olay(self) # SOY-SON-01: olgunlaşan kritik söylenti hesaplaşması.
	if soy_kapanis != null: return soy_kapanis
	var haber := HaberciAgi.olay(self)
	if haber != null: return haber
	var bekleyen := preload("res://src/sistemler/ozel_olay.gd").bekleyen(self, katalog)
	if bekleyen != null:
		return bekleyen
	if _rng.randf() >= ayarlar.olay_olasiligi:
		return null
	var adaylar: Array[OlayVerisi] = []
	var toplam_agirlik := 0.0
	for o in katalog.olaylar():
		if not preload("res://src/sistemler/olay_on_kosulu.gd").havuzda(self, o.id): continue
		if not preload("res://src/sistemler/ozel_olay.gd").aday(self, o): continue
		if SoylentiKapanisi.tanimli(o): continue
		if o.tek_sefer and gorulen_olaylar.has(o.id):
			continue
		if not _kosul_tutar(o.kosullar):
			continue
		adaylar.append(o)
		toplam_agirlik += o.agirlik
	if adaylar.is_empty():
		return null
	var r := _rng.randf() * toplam_agirlik
	for o in adaylar:
		r -= o.agirlik
		if r <= 0.0:
			gorulen_olaylar[o.id] = true
			return preload("res://src/sistemler/ozel_olay.gd").sonuc(self, o)
	gorulen_olaylar[adaylar[-1].id] = true
	return preload("res://src/sistemler/ozel_olay.gd").sonuc(self, adaylar[-1])



## İki gelen arasında kuyrukta bir olay (ağırlıklı rastgele) ya da null. `kuyruk`: sırada bekleyen sayısı.
func sira_olayi_sec(kuyruk: int) -> OlayVerisi:
	if preload("res://src/sistemler/ozel_olay.gd").sira_kapali(self):
		preload("res://src/sistemler/ozel_olay.gd").bos_gun_yaz(self)
		return null
	var erken_sira := IlkUcGunAkisi.garantili_sira_olayi(self, kuyruk)
	if erken_sira != null:
		return erken_sira
	if kuyruk <= 0 or _rng.randf() >= ayarlar.sira_olay_olasiligi:
		return null
	var adaylar: Array[OlayVerisi] = []
	var toplam := 0.0
	for o in katalog.sira_olaylari():
		if kuyruk < int(o.kosullar.get("kuyruk_min", 1)):
			continue
		adaylar.append(o)
		toplam += o.agirlik
	if adaylar.is_empty():
		return null
	var r := _rng.randf() * toplam
	for o in adaylar:
		r -= o.agirlik
		if r <= 0.0:
			return o
	return adaylar[-1]



## Bir seçeneğin gereklilikleri karşılanıyor mu.
func secenek_olur(olay: OlayVerisi, i: int) -> bool:
	if HaberciAgi.tanimli(olay): return HaberciAgi.uygun(self, olay, i)
	if SancakAskerTalebi.tanimli(olay): return SancakAskerTalebi.uygun(self, olay, i)
	if IlkbaharTaskini.tanimli(olay): return IlkbaharTaskini.uygun(self, olay, i)
	if CasusDevriyesi.tanimli(olay): return CasusDevriyesi.uygun(self, olay, i)
	if FisiltiGazetesi.tanimli(olay): return FisiltiGazetesi.uygun(self, olay, i)
	var e: Dictionary = olay.secenek_etkileri[i]
	var g: Dictionary = e.get("gerekli", {})
	if akce < int(g.get("akce", 0)) or ambar < int(g.get("ambar", 0)):
		return false
	for id in g.get("koyde", []):
		if kadro.durumlar.get(StringName(id), {}).get("durum") != &"koyde":
			return false
	var gs: Dictionary = g.get("sinif", {})
	for s in gs:
		if koy.sayi(StringName(s)) < int(gs[s]):
			return false
	return true



## Seçeneği uygular. Döner: {kirilan, rusvet_harcandi, sonuc_anahtari}.
## `puan`: seçenek bir mini oyun açtıysa (`oyun`) alınan puan; ödül `oyun_odul` × puan, puan ≥ `oyun_esik`
## ise `oyun_basari` etkisi de uygulanır (design/gdd/koy-mini-oyunlari.md). −1 = oyun oynanmadı.
func olay_uygula(olay: OlayVerisi, i: int, puan: int = -1) -> Dictionary:
	if HaberciAgi.tanimli(olay): return HaberciAgi.uygula(self, olay, i)
	if SancakAskerTalebi.tanimli(olay): return SancakAskerTalebi.uygula(self, olay, i)
	if IlkbaharTaskini.tanimli(olay): return IlkbaharTaskini.uygula(self, olay, i)
	if CasusDevriyesi.tanimli(olay): return CasusDevriyesi.uygula(self, olay, i)
	if FisiltiGazetesi.tanimli(olay): return FisiltiGazetesi.uygula(self, olay, i)
	SoylentiKapanisi.uygula(self, olay, i) # SOY-SON-01: başlatıcı söylenti açar, kapanış hükme bağlar.
	DefterKaydi.olaydan(self, olay)
	var e: Dictionary = olay.secenek_etkileri[i]
	if puan >= 0 and e.has("oyun"):
		var odul: Dictionary = e.get("oyun_odul", {})
		akce += int(odul.get("akce", 0)) * puan
		ambar += int(odul.get("ambar", 0)) * puan
		if puan >= int(e.get("oyun_esik", 9999)):
			var b: Dictionary = e.get("oyun_basari", {})
			if b.has("bar"):
				_bar_uygula(PackedInt32Array(b["bar"]))
	var g: Dictionary = e.get("gerekli", {})
	akce -= int(g.get("akce", 0))
	ambar -= int(g.get("ambar", 0))
	if e.has("bar"):
		_bar_uygula(PackedInt32Array(e["bar"]))
	akce += int(e.get("akce", 0))
	ambar = maxi(0, ambar + int(e.get("ambar", 0)))
	sonraki_gelen_ek += int(e.get("sonraki_gelen", 0))
	var nufus: Dictionary = e.get("nufus", {})
	for sinif in nufus:
		var n := int(nufus[sinif])
		for k in absi(n):
			if n > 0:
				yonetim.kabul({"ad": tr_ad(StringName(sinif)), "sinif": sinif, "stat": _rng.randi_range(3, 7)})
			else:
				_sinif_cikar(StringName(sinif))
	if e.has("bayrak"):
		bayraklar[StringName(e["bayrak"])] = true
	if e.has("ayril"):
		var id := StringName(e["ayril"])
		if kadro.durumlar.has(id) and kadro.durumlar[id]["durum"] == &"koyde":
			kadro.durumlar[id]["durum"] = &"kalici_ayrildi"
			for k in yonetim.koylular:
				if k.adli_id == id:
					yonetim.koylular.erase(k)
					break
	_koy_esitle()
	preload("res://src/sistemler/ozel_olay.gd").secildi(self, olay, i)
	var sonuc := {"kirilan": -1, "rusvet_harcandi": -1}
	sonuc["sonuc_anahtari"] = "%s.sonuc%d" % [olay.metin_anahtari.trim_suffix(".metin"), i + 1]
	sonuc["oyun_puan"] = puan
	if puan >= 0 and e.has("oyun") and puan < int(e.get("oyun_esik", 0)):
		sonuc["sonuc_anahtari"] += "_az"
	return sonuc



func _kosul_tutar(k: Dictionary) -> bool:
	if not preload("res://src/sistemler/olay_on_kosulu.gd").uygun(self, k): return false
	if gun < int(k.get("gece_min", 0)) or gun > int(k.get("gece_max", 9999)):
		return false
	if k.has("perde") and perde != int(k["perde"]):
		return false
	for id in k.get("koyde", []):
		if kadro.durumlar.get(StringName(id), {}).get("durum") != &"koyde":
			return false
	for id in k.get("ayrildi", []):
		if not kadro.durumlar.get(StringName(id), {}).get("durum") in [&"kalici_ayrildi", &"donebilir"]:
			return false
	for b in k.get("bayrak", []):
		if not bayraklar.has(StringName(b)):
			return false
	for b in k.get("bayrak_yok", []):
		if bayraklar.has(StringName(b)):
			return false
	if koy.toplam() < int(k.get("nufus_min", 0)):
		return false
	if _yapi_sayisi("tarla") < int(k.get("tarla_ekili_min", 0)):
		return false
	var sm: Dictionary = k.get("sinif_min", {})
	for s in sm:
		if koy.sayi(StringName(s)) < int(sm[s]):
			return false
	if ambar > int(k.get("ambar_max", 9999)) or akce < int(k.get("akce_min", 0)):
		return false
	var ym: Dictionary = k.get("yapi_min", {})
	for y in ym:
		if _eski_yapi_seviyesi(String(y)) < int(ym[y]):
			return false
	var bm: Dictionary = k.get("bar_max", {})
	for i in bm:
		if gosterge(int(i)) > int(bm[i]):
			return false
	var bmin: Dictionary = k.get("bar_min", {})
	for i in bmin:
		if gosterge(int(i)) < int(bmin[i]):
			return false
	if k.has("sans") and _rng.randf() >= float(k["sans"]):
		return false
	return true



func _adli_gelen(id: StringName) -> Gelen:
	var k := katalog.karakter(id)
	var s := katalog.sohbet(k.sohbet_id)
	var g := Gelen.new()
	g.adli = true
	g.id = id
	g.ad_anahtari = k.ad_anahtari
	g.sinif = k.sinif
	g.portre = k.portre
	var ziyaret := int(kadro.durumlar[id]["ziyaret"]) + 1
	g.giris_anahtari = s.giris(ziyaret)
	g.acilis = s.acilis(ziyaret)
	var yerel := {}
	for i in s.sorular(ziyaret):
		yerel[i] = g.sorular.size()
		g.sorular.append(PackedStringArray([s.soru_anahtarlari[i], s.cevap_anahtarlari[i]]))
	for i in s.sorular(ziyaret):
		g.soru_ust.append(int(yerel.get(s.ust(i), -1)))
	g.secenekler = preload("res://src/kapi/chr_karar_matrisi.gd").gorunen_secenekler(g.chr_sorgusu(), _perde_secenekleri(k.karar_secenekleri))
	if g.chr_sorgusu() == null:
		for karar in g.secenekler:
			g.etkiler[StringName(karar)] = k.etki(karar)
	g.azami_soru = k.azami_soru
	g.tehlikeli = k.tehlikeli
	g.stat = k.zanaat if k.zanaat > 0 else 4 + int(String(id).hash() % 4)
	g.gizli_bayraklar = k.gizli_bayraklar.duplicate()
	if g.tehlikeli and g.gizli_bayraklar.is_empty():
		g.gizli_bayraklar.append("casus_suphesi")
	g.soru_bayraklari = s.soru_bayraklari_ziyaret(ziyaret)
	preload("res://src/soz/yemin_adaptoru.gd").veri_isle(g)
	return g



## Sıradaki hazır diyalog (data/diyalog). Her biri oyun başına bir kez gelir; bitince boş döner
## ve adsız gelenler sınıf şablonlarına düşer (aynı kişi ikinci kez kapıya gelmez).
func _gemini_al() -> Dictionary:
	if _gemini.is_empty():
		var _yol := "res://data/diyalog/en/diyalog_01_20.json" if (TranslationServer.get_locale() == "en" and FileAccess.file_exists("res://data/diyalog/en/diyalog_01_20.json")) else "res://data/diyalog/diyalog_01_20.json"
		var metin := FileAccess.get_file_as_string(_yol)
		var ayris = JSON.parse_string(metin)
		if ayris is Array:
			_gemini = ayris
	if _gemini_sira >= _gemini.size():
		return {}
	var d: Dictionary = _gemini[_gemini_sira]
	_gemini_sira += 1
	return d



func _figur_gelen() -> Gelen:
	var d := _gemini_al()
	if d.is_empty():
		return _figur_sablon()
	var sablon := katalog.sinif(StringName(String(d["sinif"])))
	var ornek := kadro.figur_ornegi(sablon)
	var g := Gelen.new()
	g.ad_anahtari = ornek["ad_anahtari"]
	g.sinif = sablon.sinif
	g.portre = String(d.get("portre", sablon.portreler[0]))
	var kok := "diyalog.kapi." + String(d["id"])
	g.giris_anahtari = kok + ".sahne"
	g.acilis = kok + ".acilis" if not String(d.get("acilis", "")).is_empty() else ""
	_json_sorular(g, d["sorular"], -1, kok)
	var tum: Array = []
	for i in d["secenekler"].size():
		tum.append({"k": String(d["secenekler"][i]), "e": int(d["esik"][i])})
	if perde != 1:
		var sade: Array = []
		for o in tum:
			if o["k"] == "kabul" or o["k"] == "ret":
				sade.append(o)
		tum = sade
	g.secenekler = PackedStringArray()
	g.esikler = PackedInt32Array()
	for o in tum:
		g.secenekler.append(o["k"])
		g.esikler.append(int(o["e"]))
	for karar in d["yanitlar"]:
		g.yanitlar[karar] = kok + ".karar." + String(karar)
	g.stat = _rng.randi_range(3, 7)
	for karar in g.secenekler:
		var etki := sablon.etki(karar).duplicate()
		if karar == "kabul":
			etki[_rng.randi_range(0, etki.size() - 1)] += 1 if _rng.randf() < 0.5 else -1
		g.etkiler[StringName(karar)] = etki
	preload("res://src/soz/yemin_adaptoru.gd").veri_isle(g)
	return g



## JSON diyalogdaki soru ağacını düzler: [soru, cevap, [takipler]].
func _json_sorular(g: Gelen, liste: Array, ust: int, kok: String) -> void:
	for cift in liste:
		var i := g.sorular.size()
		var soru := "%s.soru.%d" % [kok, i]
		g.sorular.append(PackedStringArray([soru, soru + ".cevap"]))
		g.soru_ust.append(ust)
		var b: String = String(cift[3]) if cift.size() > 3 and cift[3] is String else ""
		g.soru_bayraklari.append(b)
		if cift.size() > 2 and cift[2] is Array:
			_json_sorular(g, cift[2], i, kok)



func _figur_sablon() -> Gelen:
	var sablon := katalog.sinif(GuvenlikKafileDengesi.sinif_sec(self))
	var ornek := kadro.figur_ornegi(sablon)
	var cesit: int = ornek["cesit"]
	var g := Gelen.new()
	g.ad_anahtari = ornek["ad_anahtari"]
	g.sinif = sablon.sinif
	g.portre = sablon.portreler[cesit]
	g.giris_anahtari = sablon.giris_anahtarlari[cesit]
	if cesit < sablon.acilis_anahtarlari.size():
		g.acilis = sablon.acilis_anahtarlari[cesit]
	var yerel := {}
	for i in sablon.soru_anahtarlari.size():
		if sablon.soru_cesidi[i] == cesit:
			yerel[i] = g.sorular.size()
			g.sorular.append(PackedStringArray([sablon.soru_anahtarlari[i], sablon.cevap_anahtarlari[i]]))
			var u: int = sablon.soru_ust[i] if i < sablon.soru_ust.size() else -1
			g.soru_ust.append(int(yerel.get(u, -1)))
	g.stat = _rng.randi_range(3, 7)
	g.secenekler = _perde_secenekleri(sablon.karar_secenekleri)
	for karar in g.secenekler:
		var etki := sablon.etki(karar).duplicate()
		# Figürlerde gizli küçük fark: kabulün bir bara ek etkisi.
		if karar == "kabul":
			etki[_rng.randi_range(0, etki.size() - 1)] += 1 if _rng.randf() < 0.5 else -1
		g.etkiler[StringName(karar)] = etki
	preload("res://src/soz/yemin_adaptoru.gd").veri_isle(g)
	return g



## İkinci perdede kapı sade bir süzgeçtir: yalnız kabul ve ret.
func _perde_secenekleri(secenekler: PackedStringArray) -> PackedStringArray:
	if perde == 1:
		return secenekler
	return PackedStringArray(["kabul", "ret"])


## Gün sonu kaydı için sözlük (oturum + köy yönetimi).
var ipucu_kaydi := IpucuKaydi.new()
var son_kaydi := SonKaydi.new()
var gecikmeli_kuyruk: Array[Dictionary] = []
var gunun_aksam_kararlari: Array[Dictionary] = []
var aksam_sohbeti_gece: int = -1
var ilk_saat_gelen: int = 0


func _es_bilgisi() -> Dictionary:
	var es_id := int(preload("res://src/sistemler/acilis_senaryosu.gd").durum(self).get("es_id", -1))
	if es_id <= 0:
		return {"es_id": -1, "es": null, "es_hayatta": false, "es_meslegi": "dokumaci"}
	var es := yonetim.koylu(es_id)
	var hayatta := es != null and es.saglik > 0
	var meslek := String(HaneEsi.durum(yonetim, self).meslek)
	if es != null and not HaneEsi.meslek_gecerli_mi(meslek, self, es):
		var s := String(es.sinif).to_lower()
		if s in ["dokumaci", "firinci", "ebe"]:
			meslek = s
		elif es.zanaat_turu == ZanaatTuru.Tur.BEZCI:
			meslek = "dokumaci"
		elif es.zanaat_turu == ZanaatTuru.Tur.DEGIRMENCI:
			meslek = "firinci"
		elif es.zanaat_turu == ZanaatTuru.Tur.OTACI or es.zanaat_turu == ZanaatTuru.Tur.CERRAH:
			meslek = "ebe"
	return {"es_id": es_id, "es": es, "es_hayatta": hayatta, "es_meslegi": meslek}


func aksam_sohbeti_ekle(konu_id: String, ziyaret_sirasi: int = -1) -> void:
	if konu_id.strip_edges().is_empty():
		return
	var sira := ziyaret_sirasi if ziyaret_sirasi >= 0 else gunun_aksam_kararlari.size()
	gunun_aksam_kararlari.append({"konu_id": konu_id, "ziyaret_sirasi": sira})


func _meclis_gecesi_mi() -> bool:
	var md := CinarAltiMeclisi.durum(yonetim)
	if CinarAltiMeclisi.haftalik_bekliyor(yonetim) or MeclisSesi.haftalik_mi(yonetim):
		return true
	if int(md.get("son_gun", -1)) == yonetim.gun or int(md.get("haftalik_gun", -1)) == yonetim.gun:
		return true
	var oylama: Variant = md.get("oylama", {})
	return oylama is Dictionary and not (oylama as Dictionary).is_empty() and String((oylama as Dictionary).get("karar", "")) == ""


## ACL-03 / HAN-13 / HAN-34: Gece raporundan önce en çok 1 akşam sohbeti konusu seçer; meclis/ölü eş/tekrarda boş döner.
func aksam_sohbeti_hazirla(ek_baglam: Dictionary = {}) -> Dictionary:
	if aksam_sohbeti_gece == gun:
		return {}
	if preload("res://src/sistemler/kapi_acilis_olayi.gd").gece_engelli(self):
		return {}
	if _meclis_gecesi_mi() or bool(ek_baglam.get("meclis_gecesi", false)) or bool(ek_baglam.get("es_meclis_sozu", false)) or int(get_meta(&"es_meclis_sozu_gecesi", -1)) == gun:
		return {}
	var misafir_veri: Dictionary = {}
	if ek_baglam.get("misafir") is Dictionary and not (ek_baglam["misafir"] as Dictionary).is_empty():
		misafir_veri = (ek_baglam["misafir"] as Dictionary).duplicate(true)
	elif yonetim != null and yonetim.hane != null and not yonetim.hane.misafirler.is_empty():
		misafir_veri = (yonetim.hane.misafirler.back() as Dictionary).duplicate(true)
	if not misafir_veri.is_empty():
		var m_id := StringName(misafir_veri.get("chr_id", ""))
		if m_id != &"":
			var m_hafiza := KisiHafizasi.oku(kadro, m_id, gun + 1)
			if not misafir_veri.has("ziyaret"):
				misafir_veri["ziyaret"] = int(m_hafiza.get("ziyaret", 0))
			if not misafir_veri.has("son_karar"):
				misafir_veri["son_karar"] = String(m_hafiza.get("son_karar", ""))
	var etkin_kararlar: Array = gunun_aksam_kararlari
	if etkin_kararlar.is_empty() and misafir_veri.is_empty():
		if not bool(ek_baglam.get("otomatik_hikaye", false)):
			return {}
		etkin_kararlar = preload("res://src/koy/ilk_gunler_hikayesi.gd").otomatik_kararlar(self)
		if etkin_kararlar.is_empty():
			return {}
	var es_bilgi := _es_bilgisi()
	if bool(ek_baglam.get("es_oldu", false)) or not bool(es_bilgi["es_hayatta"]):
		return {}
	var baglam := {
		"es_hayatta": true,
		"es_oldu": false,
		"es_meslegi": String(ek_baglam.get("es_meslegi", es_bilgi["es_meslegi"])),
		"es_gecmis": KisiHafizasi.es_hafizasi_oku(kadro, &"es"),
		"meclis_gecesi": false,
		"es_meclis_sozu": false,
		"misafir": misafir_veri,
	}
	var secim := AksamSohbeti.konu_sec(etkin_kararlar, gun + 1, baglam)
	if not secim.is_empty():
		aksam_sohbeti_gece = gun
		preload("res://src/koy/ilk_gunler_istek_zinciri.gd").aksam_yankisi_ekle(self, secim)
		preload("res://src/koy/es_aksam_ogretisi.gd").ekle(self, secim)
	return secim


func aksam_sohbeti_uygula(konu_id: String, cevap_tipi: String) -> Dictionary:
	aksam_sohbeti_gece = gun
	var sonuc := AksamSohbeti.cevap_ver(konu_id, cevap_tipi, {"gun": gun + 1})
	if sonuc.is_empty():
		return {}
	var es := _es_bilgisi().get("es") as Koylu
	var delta := int(sonuc.get("moral_etkisi", 0))
	if es != null and es.saglik > 0 and delta != 0:
		es.moral = clampi(es.moral + delta, 0, 100)
	var terazi := String(sonuc.get("terazi", ""))
	if not terazi.is_empty():
		set_meta(&"aksam_son_terazi", terazi)
		if terazi == "kabul_etti":
			yonetim.adalet = clampi(yonetim.adalet + 1, 0, 100)
	var ipucu := String(sonuc.get("ipucu", ""))
	if not ipucu.is_empty():
		set_meta(&"es_aksam_ipucu", ipucu)
	if not kadro.durumlar.has(&"es"):
		kadro.durumlar[&"es"] = {}
	KisiHafizasi.es_hafizasi_yaz(kadro, &"es", {
		"son_konu": konu_id,
		"son_cevap": cevap_tipi,
		"son_terazi": terazi,
		"gun": gun + 1,
		"ipucu": ipucu,
	})
	return sonuc


func aksam_sohbeti_atla() -> Dictionary:
	aksam_sohbeti_gece = gun
	return AksamSohbeti.atla()


## OMR-17: Seçilen son ve epilog verisini oturumun son kaydına işler.
func son_verisi_isle(son_verisi: Dictionary) -> void:
	son_kaydi.son_isle(son_verisi)


func kaydet() -> Dictionary:
	var veri := {"surum": KAYIT_SURUMU, "tohum": str(tohum), "sonraki_gelen_ek": sonraki_gelen_ek,
		"zorluk": yonetim.get_meta(&"zorluk", "olagan"),
		"ogretici": ipucu_kaydi.sozluge(),
		"dedikodu": dedikodu.kaydet(),
		"soylenti_agi": SoylentiKoprusu.kaydet(self),
		"grup_itibari": grup_itibari.kaydet(),
		"kayit_gocu_bildirimi": preload("res://src/sistemler/kayit_gocu_bildirimi.gd").durum(self),
		"aile_kararlari": preload("res://src/kapi/aile_kafilesi.gd").durum(self),
		"yetim_bakimi": YetimBakimi.durum(self),
		"muhafiz_gecmisi": preload("res://src/sistemler/muhafiz_gecmisi.gd").kimlik(self),
		"acilis_hanesi": preload("res://src/sistemler/acilis_senaryosu.gd").durum(self),
		"faz": preload("res://src/sistemler/oturum_fazi.gd").durum(self),
		"bayraklar": bayraklar.keys().map(func(x): return String(x)),
		"rusvet_sayisi": int(bayraklar.get(&"rusvet_sayisi", 0)),
		"gorulen_olaylar": gorulen_olaylar.keys().map(func(x): return String(x)),
		"kadro": kadro.kaydet(),
		"diyalog_sira": _gemini_sira,
		"muhafiz_tecrubesi": muhafiz_tecrubesi,
		"muhafiz_akce": muhafiz_akce, "muhafiz_esyalari": muhafiz_esyalari.duplicate(true),
		"kasa_transferleri": kasa_transferleri.duplicate(true),
		"muhafiz_vicdani": MuhafizVicdani.oku(muhafiz_vicdani),
		"oda_gelisimi": MuhafizOdaGelisimi.oku(oda_gelisimi),
		"sancak_teftisi": SancakTeftisi.oku(sancak_teftisi),
		"mogol_oncusu": MogolOncusu.oku(mogol_oncusu),
		"dunya_zamani": DunyaZamani.oku(dunya_zamani),
		"sancak_asker_talebi": SancakAskerTalebi.oku(sancak_asker_talebi),
		"goc_yolu_guvenligi": GocYoluGuvenligi.oku(goc_yolu_guvenligi),
		"pusu_ticaret_akisi": preload("res://src/koy/ticaret/pusu_ticaret_akisi.gd").durum(self),
		"oba_ittifaki": ObaIttifaki.oku(oba_ittifaki),
		"haberci_agi": HaberciAgi.oku(haberci_agi), "diplomatik_heyet": DiplomatikHeyet.durum(self),
		"muhafiz_yetenekleri": MuhafizYetenekleri.oku(muhafiz_yetenekleri),
		"mevsim": yonetim.mevsim(), "yeni_binalar": yeni_binalar.duplicate(true),
		"baglar": KoyluBagi.oku(yonetim.baglar),
		"koy_yonetimi": yonetim.kaydet(),
		"rng": [str(_rng.state), str(_rng_donus.state), str(_rng_ad.state), str(_rng_heybe.state)]}
	# 64 bit sayılar JSON'da float'a döner; metin olarak saklanır.
	if SozKaydi.acik(ayarlar):
		veri["soz"] = soz_kaydi.paket(kadro)
	if GeceBilancosu.kisa_mi(self) and has_meta(GeceBilancosu.GELEN_META):
		veri["ilk_gece_gelenleri"] = GeceBilancosu.gelenleri_oku(get_meta(GeceBilancosu.GELEN_META))
	if gun <= GeceBilancosu.ILK_SAAT_SON_GECE and ilk_saat_gelen >= 0:
		veri["ilk_saat_gelen"] = ilk_saat_gelen
	if has_meta(preload("res://src/kapi/usta_gelisi.gd").META):
		veri["yap03_ustalar"] = preload("res://src/kapi/usta_gelisi.gd").durum(self)
	if not gecikmeli_kuyruk.is_empty():
		veri["gecikmeli_kuyruk"] = gecikmeli_kuyruk.duplicate(true)
	if aksam_sohbeti_gece >= 0 or not gunun_aksam_kararlari.is_empty():
		veri["aksam_sohbeti"] = {
			"gece": aksam_sohbeti_gece,
			"kararlar": gunun_aksam_kararlari.duplicate(true),
			"durum": AksamSohbeti.durum_al(),
		}
	preload("res://src/debug/ilk_saat_kancasi.gd").kayda_yaz(self, veri)
	son_kaydi.kayda_yaz(veri)
	return veri


## Kayıttan oturum kurar; geçersizse null.
static func kayittan(katalog_: Katalog, veri: Dictionary) -> Oturum:
	veri = preload("res://src/sistemler/kayit_gocu.gd").uygula(veri, katalog_.koy_ayarlari.mevsim_gun)
	if veri.is_empty():
		push_warning("Kayıt göçü veya doğrulaması başarısız; kayıt dosyaları korundu")
		return null
	var o := Oturum.new(katalog_, String(veri["tohum"]).to_int())
	preload("res://src/sistemler/oturum_fazi.gd").ayarla(o, preload("res://src/sistemler/oturum_fazi.gd").oku(veri.get("faz")))
	o.yonetim = KoyYonetimi.kayittan(katalog_.koy_ayarlari, katalog_.binalar, veri["koy_yonetimi"])
	if o.yonetim != null and o.yonetim.baglar.is_empty() and veri.get("baglar") is Array:
		o.yonetim.baglar = KoyluBagi.oku(veri.get("baglar", []))
	o.yonetim.set_meta(&"zorluk", preload("res://src/sistemler/zorluk_secimi.gd").oku(veri.get("zorluk")))
	o.sonraki_gelen_ek = int(veri.get("sonraki_gelen_ek", 0))
	for b in veri.get("bayraklar", []):
		o.bayraklar[StringName(b)] = true
	if int(veri.get("rusvet_sayisi", 0)) > 0:
		o.bayraklar[&"rusvet_sayisi"] = int(veri["rusvet_sayisi"])
	for g in veri.get("gorulen_olaylar", []):
		o.gorulen_olaylar[StringName(g)] = true
	if not o.kadro.yukle(veri.get("kadro", {})):
		return null
	if SozKaydi.acik(o.ayarlar):
		o.soz_kaydi.uygula(o.kadro, veri.get("soz", {}))
	var r: Array = veri.get("rng", [])
	if r.size() >= 4:
		o._rng.state = String(r[0]).to_int()
		o._rng_donus.state = String(r[1]).to_int()
		o._rng_ad.state = String(r[2]).to_int()
		o._rng_heybe.state = String(r[3]).to_int()
	o._gemini_sira = preload("res://src/sistemler/diyalog_sirasi.gd").oku(veri.get("diyalog_sira"))
	o.muhafiz_tecrubesi = maxi(0, int(veri.get("muhafiz_tecrubesi", 0)))
	o.muhafiz_akce = maxi(0, int(veri.get("muhafiz_akce", 0)))
	o.kasa_transferleri = KasaTransferi.oku(veri.get("kasa_transferleri"))
	o.muhafiz_vicdani = MuhafizVicdani.oku(veri.get("muhafiz_vicdani"))
	o.oda_gelisimi = MuhafizOdaGelisimi.oku(veri.get("oda_gelisimi"))
	o.sancak_teftisi = SancakTeftisi.oku(veri.get("sancak_teftisi"))
	o.mogol_oncusu = MogolOncusu.oku(veri.get("mogol_oncusu"))
	DunyaZamani.kayittan_oku(o, veri)
	o.sancak_asker_talebi = SancakAskerTalebi.oku(veri.get("sancak_asker_talebi"))
	o.goc_yolu_guvenligi = GocYoluGuvenligi.oku(veri.get("goc_yolu_guvenligi"))
	o.set_meta(&"har14_ticaret_akisi", preload("res://src/koy/ticaret/pusu_ticaret_akisi.gd").oku(veri.get("pusu_ticaret_akisi")))
	o.oba_ittifaki = ObaIttifaki.oku(veri.get("oba_ittifaki"))
	o.haberci_agi = HaberciAgi.oku(veri.get("haberci_agi"))
	o.set_meta(DiplomatikHeyet.META, DiplomatikHeyet.oku(veri.get("diplomatik_heyet")))
	o.muhafiz_yetenekleri = MuhafizYetenekleri.oku(veri.get("muhafiz_yetenekleri"))
	MuhafizAdaletYetenekleri.bagla(o)
	o.muhafiz_esyalari = preload("res://src/sistemler/cift_kasa_dagitimi.gd").esyalari_yukle(veri.get("muhafiz_esyalari", []))
	o.yeni_binalar.assign(veri.get("yeni_binalar", []))
	preload("res://src/sistemler/acilis_senaryosu.gd").yukle(o, veri.get("acilis_hanesi"))
	preload("res://src/sistemler/muhafiz_gecmisi.gd").yukle(o, veri.get("muhafiz_gecmisi"))
	preload("res://src/kapi/aile_kafilesi.gd").yukle(o, veri.get("aile_kararlari"))
	YetimBakimi.yukle(o, veri.get("yetim_bakimi"))
	if veri.has("yap03_ustalar"):
		preload("res://src/kapi/usta_gelisi.gd").yukle(o, veri.get("yap03_ustalar"))
	preload("res://src/sistemler/kayit_gocu_bildirimi.gd").yukle(o, veri.get("kayit_gocu_bildirimi"))
	var grup_verisi: Variant = veri.get("grup_itibari", {})
	if not grup_verisi is Dictionary or not o.grup_itibari.yukle(grup_verisi): return null
	var dedikodu_verisi: Variant = veri.get("dedikodu", {})
	if not dedikodu_verisi is Dictionary or not o.dedikodu.yukle(dedikodu_verisi): return null
	SoylentiKoprusu.yukle(o, veri.get("soylenti_agi"))
	o._koy_esitle()
	o.ipucu_kaydi.kayittan_oku(veri)
	o.son_kaydi.kayittan_oku(veri)
	o.gecikmeli_kuyruk = KararDonusu.oku(veri.get("gecikmeli_kuyruk", []))
	var ak_v: Variant = veri.get("aksam_sohbeti", {})
	if ak_v is Dictionary:
		var ak_d: Dictionary = ak_v
		o.aksam_sohbeti_gece = int(ak_d.get("gece", -1))
		for k_item in ak_d.get("kararlar", []):
			if k_item is Dictionary:
				o.gunun_aksam_kararlari.append((k_item as Dictionary).duplicate(true))
		AksamSohbeti.durum_yukle(ak_d.get("durum", {}))
	if veri.has("ilk_saat_iz"):
		preload("res://src/debug/ilk_saat_kancasi.gd").kayittan_oku(o, veri.get("ilk_saat_iz"))
	o.ilk_saat_gelen = GeceBilancosu.ilk_saat_gelen_oku(veri.get("ilk_saat_gelen"))
	if GeceBilancosu.kisa_mi(o) and veri.has("ilk_gece_gelenleri"):
		o.set_meta(GeceBilancosu.GELEN_META, GeceBilancosu.gelenleri_oku(veri["ilk_gece_gelenleri"]))
	return o
