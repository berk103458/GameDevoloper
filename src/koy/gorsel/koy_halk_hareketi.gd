## Köylülerin görsel iş/dinlenme/ev rutini. Kalıcı simülasyonu değiştirmez.
class_name KoyHalkHareketi
extends Node

const HALK_SOLMA_SURESI := 0.35
const SAHNE_AYARI: Dictionary = preload("res://data/ayarlar/sahne.json").data

var sahne: KoyYonetimSahnesi
var modeller: Dictionary = {}
var rotaci := KoyRotasi.new()
var faz_adi: StringName = &"gunduz"
var _ayar: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/koy_hareket.json"))
var _durum: Dictionary = {}
var _bekleyen: Array[int] = []
var _rota_butcesi_us := roundi(float(SAHNE_AYARI.yol_butcesi_ms) * 1000.0)
var rota_butcesi_asimlari := 0


func konusma_bagla(yonetici: KoyDiyalogYoneticisi, id: int) -> void:
	var oturum := yonetici.get_instance_id()
	yonetici.replik_geldi.connect(_is_konusmasi.bind(id, oturum))
	yonetici.diyalog_sonlandi.connect(_is_konusmasini_bitir.bind(id, oturum))


func _is_konusmasi(konusan: String, metin: String, _secenekler: Array, id: int, oturum: int) -> void:
	var kisi := sahne.yonetim.koylu(id)
	var figur: KarakterModel = modeller.get(id)
	if kisi == null or not is_instance_valid(figur):
		return
	var koylu_konusuyor := konusan in ["Köylü", "Villager"] or konusan.nocasecmp_to(kisi.ad) == 0
	if metin.is_empty() or not koylu_konusuyor or konusan in ["Muhafız", "Gatekeeper"]:
		KoyKonusmaKatmani.durdur(figur, oturum)
		return
	if _is_yuruyusu(id):
		KoyKonusmaKatmani.oynat(figur, oturum, clampf(metin.length() / 28.0, 1.5, 5.0), _is_yuruyusu.bind(id))


func _is_konusmasini_bitir(id: int, oturum: int) -> void:
	KoyKonusmaKatmani.durdur(modeller.get(id), oturum)


func _is_yuruyusu(id: int) -> bool:
	var figur: KarakterModel = modeller.get(id)
	var durum: Dictionary = _durum.get(id, {})
	return (is_instance_valid(figur) and durum.get("is", false) and figur.hareket_bandi() == "yuru"
		and figur._yurume != null and figur._yurume.is_running())


## Salt okunur debug gözlemi; rota/animasyon veya kalıcı model ilerletilmez.
func eylem(id: int) -> String:
	if not modeller.has(id): return "Sahne sınırı dışında"
	var d: Dictionary = _durum.get(id, {})
	if d.is_empty(): return "Durum yok"
	if int(d.adim) < d.yol.size():
		return "Yürüyor" if modeller[id].hareket_bandi() != "dur" else "Yol açılınca devam edecek"
	if _bekleyen.has(id): return "Rota bekliyor"
	if d.has("rota_tekrar"): return "Yol kapalı"
	var k := sahne.yonetim.koylu(id)
	if d.get("siginma", false): return "Yağmurdan saçak altında korunuyor"
	if d.get("karantina", false): return "Şifahane karantinasında"
	if d.get("sinsi", false): return "Tenhada bekliyor"
	if d.get("ates_basi", false): return "Ateş başında ısınıyor"
	if d.get("degirmenci", false): return String(d.get("degirmenci_ad", "Öğütme bekliyor"))
	if d.get("coban", false): return String(d.get("coban_ad", "Sürü yolu kapalı"))
	if d.get("oduncu", false): return String(d.get("oduncu_ad", "Tomruk yolu kapalı"))
	if d.get("sulama", false): return String(d.get("sulama_ad", "Sulama bekliyor"))
	if d.get("devriye", false): return String(d.get("devriye_ad", "Nöbette"))
	if faz_adi == &"gece": return "Ev önünde" if k != null and k.ev >= 0 else "Meydanda"
	if faz_adi != &"gunduz": return "Meydanda"
	if d.dinlen: return "Dinleniyor"
	if d.is: return "Çalışıyor"
	return "Nöbette" if k != null and k.is_yeri == KoyYonetimi.MUHAFIZ else "Boşta"

## Mevcut modelleri korur, ayrılan köylüleri siler, değişen atama ve engellere yeni rota kurar.
func yenile() -> void:
	rotaci.kur(TarlaIsNoktalari.gezinme_izgarasi(sahne.yonetim), float(_ayar.zemin_maliyeti))
	KoyZeminNavigasyonu.yenile(self)
	var kalan := {}
	for k in sahne.yonetim.koylular.slice(0, KoyYonetimSahnesi.AZAMI_KOYLU):
		kalan[k.id] = true
		var eski: KarakterModel = modeller.get(k.id)
		var temel_ad := Dunya3B.karakter_adi(k.adli_id, k.portre, k.sinif)
		var ad := KarakterGorunumCesitliligi.koy_modeli(k, temel_ad)
		if eski == null:
			var m := sahne.yonetim.a.meydan
			var tercih := m.position + Vector2i(k.id % m.size.x, (k.id / m.size.x) % m.size.y)
			var h := KoyRotaAraligi.bos_hucre(self, tercih)
			if h.x < 0:
				continue
			var olcek := Vector3.ONE * KarakterGorunumCesitliligi.boy_carpani(k.id)
			var f := _aktor_ekle(k, ad, temel_ad, Transform3D(Basis.from_scale(olcek), _konum(h)))
			_durum[k.id] = {"yol": [], "adim": 0, "bekle": 0.0, "dinlen": false, "is": false, "bak": f.position, "devriye_i": k.id, "devriye": false}
		elif String(eski.get_meta("koy_model_istegi", "")) != ad:
			_aktor_ekle(k, ad, temel_ad, eski.transform)
			_aktoru_ayir(eski)
		var aktor: KarakterModel = modeller[k.id]
		aktor.rota_adimi = KoyRotaAraligi.adim.bind(self, aktor)
		_iste(k.id)
	for id in modeller.keys():
		if not kalan.has(id):
			var silinecek: KarakterModel = modeller[id]
			modeller.erase(id)
			_durum.erase(id)
			_bekleyen.erase(id)
			_aktoru_ayir(silinecek)
	MuhafizDonanimi.yenile(self)
	KonuslanmaDonanimi.yenile(self)
	CobanSurusu.yenile(self)
	KurtSurusu.yenile(self)
	HalkAgaci.bagla(self)
	IhtiyacPlani.bagla(self)


func _aktor_ekle(k: Koylu, ad: String, temel_ad: String, donusum: Transform3D) -> KarakterModel:
	var f := Dunya3B.karakter(ad, temel_ad)
	f.transform = donusum
	f.set_meta("koylu_id", k.id)
	f.set_meta("koy_model_istegi", ad)
	sahne._halk.add_child(f)
	modeller[k.id] = f
	KarakterBeklemeCesitliligi.uygula(f, k.id)
	preload("res://src/koy/gorsel/acilis_hane_gorunumu.gd").kur(f, k)
	preload("res://src/koy/gorsel/koylu_durum_belirteci.gd").guncelle(f, k, faz_adi == &"gece")
	var m := sahne.yonetim.a.meydan
	preload("res://src/koy/gorsel/koy_gunluk_canlilik.gd").uygula(f, k, sahne.yonetim, faz_adi, sahne.alan_merkezi(m.position, m.size))
	f.gorunurluk(0.0)
	f.gorunurluk_gecis(1.0, HALK_SOLMA_SURESI)
	return f


func _aktoru_ayir(f: KarakterModel) -> void:
	f.remove_meta("koylu_id")
	f.yurumeyi_durdur()
	f.rota_adimi = Callable()
	f.solarak_sil(HALK_SOLMA_SURESI)


## Gece eve; akşam meydana; gündüz iş ve kısa dinlenme döngüsüne geçer.
func faz(ad: StringName) -> void:
	faz_adi = ad
	for id in modeller:
		_durum[id].dinlen = false
		_iste(id)
	MuhafizDonanimi.yenile(self)
	KonuslanmaDonanimi.yenile(self)
	CobanSurusu.yenile(self)
	KurtSurusu.yenile(self)
	HalkAgaci.bagla(self)

func _iste(id: int, dolu_adimdan: bool = false) -> void:
	if not _bekleyen.has(id):
		_bekleyen.append(id)
	_durum[id].erase("rota_tekrar")
	var f: KarakterModel = modeller[id]
	if f._yurume == null or not f._yurume.is_running():
		# Tween bitmiş ya da hiç yok: duruşa düşürme, yeni rota aynı klibi sürdürsün.
		f.yurume_tweenini_kes()
		_durum[id].yol = []
		_durum[id].adim = 0
	_durum[id].sinsi_kacis = false
	_durum[id].dolu_adimdan = dolu_adimdan
	if not dolu_adimdan:
		_durum[id].sikisma = 0.0
		_durum[id].ilerleme_konumu = f.position
	_durum[id].bekle = 0.0

func _process(delta: float) -> void:
	var rota_baslangici := Time.get_ticks_usec()
	for i in mini(int(_ayar.kare_basina_rota), _bekleyen.size()):
		if i > 0 and Time.get_ticks_usec() - rota_baslangici >= _rota_butcesi_us:
			rota_butcesi_asimlari += 1
			break
		var id: int = _bekleyen.pop_front()
		if modeller.has(id):
			_planla(id)
	for id in modeller:
		var d: Dictionary = _durum[id]
		if _bekleyen.has(id) and int(d.adim) >= d.yol.size():
			continue
		if d.has("rota_tekrar"):
			d.rota_tekrar -= delta
			if d.rota_tekrar <= 0.0:
				_iste(id)
			continue
		var f: KarakterModel = modeller[id]
		if SinsiGeceRutini.guncelle(self, id, delta): continue
		if d.adim < d.yol.size():
			var hedef: Vector3 = d.yol[d.adim]
			var ara_durak: bool = int(d.adim) + 1 < d.yol.size()
			var varis_mesafesi := float(_ayar.ara_varis_mesafesi if ara_durak else _ayar.varis_mesafesi)
			var fark := f.position - hedef
			var vardi := Vector2(fark.x, fark.z).length_squared() <= varis_mesafesi * varis_mesafesi
			if vardi or KoyRotaAraligi.duz_nokta_gecildi(self, f.position, d.yol, d.adim, varis_mesafesi):
				d.adim += 1
				if d.adim < d.yol.size():
					_adim(id)
				else:
					f.yurumeyi_durdur(d.is and d.get("zanaat", false))
					OduncuRutini.varis(f, d.get("oduncu", false) and int(d.get("oduncu_i", 0)) == 0)
					SulamaRutini.varis(f, d.get("sulama", false) and int(d.get("sulama_i", 0)) == 1)
					f.bak(d.bak)
					var hareket := &""
					if d.get("ates_basi", false):
						hareket = &"isin"
					elif d.get("devriye", false):
						hareket = &"nobet"
					elif d.is:
						hareket = StringName(d.get("zanaat_hareket", "calis"))
					f.calis(hareket)
					d.bekle = 0.0
			elif _sikisti(f, d, delta):
				f.yurumeyi_durdur()
				_iste(id, true)
			elif f._yurume == null or not f._yurume.is_running():
				_adim(id)
		elif d.get("oduncu", false):
			d.bekle += delta
			if d.bekle >= float(OduncuRutini.AYAR.sureler[d.oduncu_i]):
				d.oduncu_i = (int(d.oduncu_i) + 1) % 3
				_iste(id)
		elif d.get("sulama", false):
			d.bekle += delta
			if d.bekle >= float(SulamaRutini.AYAR.sureler[d.sulama_i]):
				d.sulama_i = (int(d.sulama_i) + 1) % 3
				_iste(id)
		elif d.get("devriye", false):
			if d.get("kapi_nobeti", false) and KapiNobeti.yuva(sahne.yonetim) == id:
				continue
			d.bekle += delta
			if d.bekle >= float(MuhafizDevriyesi.AYAR.durak_suresi):
				d.devriye_i += 1
				_iste(id)
		elif d.get("degirmenci", false):
			d.bekle += delta
			if d.bekle >= float(DegirmenHareketi.AYAR.sureler[d.degirmenci_i]):
				d.degirmenci_i = (int(d.degirmenci_i) + 1) % 3
				_iste(id)
		elif d.get("coban", false):
			continue
		elif faz_adi == &"gunduz":
			d.bekle += delta
			var sure := float(_ayar.dinlenme_suresi if d.dinlen else _ayar.calisma_suresi)
			if d.bekle >= sure:
				d.dinlen = not d.dinlen
				_iste(id)

func _sikisti(figur: KarakterModel, durum: Dictionary, delta: float) -> bool:
	var onceki: Vector3 = durum.get("ilerleme_konumu", figur.position)
	if figur.position.distance_squared_to(onceki) >= 0.0001:
		durum.ilerleme_konumu = figur.position
		durum.sikisma = 0.0
		return false
	durum.sikisma = float(durum.get("sikisma", 0.0)) + delta
	return KalabalikYol.sikisma_durumu(durum.sikisma) == "bekle"


func _planla(id: int) -> void:
	var f: KarakterModel = modeller[id]
	var d: Dictionary = _durum[id]
	var k: Koylu
	for aday in sahne.yonetim.koylular:
		if aday.id == id:
			k = aday
			break
	if k == null:
		return
	f.yurume_tweenini_kes()
	d.yol = []
	d.adim = 0
	var ham := KoyRotaAraligi.hucre(self, f.position)
	var bas := ham
	if not rotaci.gecilir(ham):
		bas = KoyRotaAraligi.bos_hucre(self, ham, f)
		if bas.x < 0:
			d.rota_tekrar = float(_ayar.rota_tekrar_suresi)
			return
		if f.position.distance_to(_konum(bas)) > 5.0 or d.get("dolu_adimdan", false):
			f.position = _konum(bas)
	var m := sahne.yonetim.a.meydan
	var bekleme := rotaci.yakin(m.position + Vector2i(id % m.size.x, (id / m.size.x) % m.size.y))
	var son := bekleme
	var b := sahne.yonetim.bina(k.ev if faz_adi == &"gece" else k.is_yeri)
	d.is = false
	d.bak = sahne.alan_merkezi(m.position, m.size)
	if b != null and b.hazir() and (faz_adi == &"gece" or (faz_adi == &"gunduz" and not d.dinlen)):
		son = rotaci.bina_duragi(bas, Rect2i(b.hucre, b.boyut(sahne.yonetim.katalog)), id)
		d.bak = sahne.alan_merkezi(b.hucre, b.boyut(sahne.yonetim.katalog))
		d.is = faz_adi == &"gunduz"
	elif k.is_yeri == KoyYonetimi.MUHAFIZ and faz_adi == &"gunduz" and not d.dinlen:
		son = rotaci.yakin(KapiNobeti.esik_hucresi(sahne.yonetim))
		d.bak = _konum(son) + Vector3.FORWARD * -sahne.HUCRE
	son = TasYatagiGorseli.planla(self, k, bas, son, d)
	d.kapi_nobeti = faz_adi in [&"aksam", &"gece"] and KapiNobeti.yuva(sahne.yonetim) == id
	d.devriye = d.kapi_nobeti or MuhafizMaasi.aday(k, sahne.yonetim)
	if d.devriye:
		var nobet := MuhafizDevriyesi.hedef(sahne.yonetim, rotaci, bas, int(d.devriye_i), id)
		d.is = false
		d.dinlen = false
		son = bas if nobet.is_empty() else nobet.son
		d.bak = _konum(son) + Vector3.FORWARD * -sahne.HUCRE
		d.devriye_ad = "Nöbette" if nobet.is_empty() else nobet.ad
		if not nobet.is_empty(): d.devriye_i = nobet.sira
	d.sulama = SulamaRutini.aday(sahne.yonetim, k, faz_adi)
	if d.sulama:
		d.sulama_i = int(d.get("sulama_i", 0))
		var su := SulamaRutini.hedef(self, k, bas, d.sulama_i)
		d.is = not su.is_empty() and d.sulama_i == 1
		d.dinlen = d.sulama_i == 2
		son = bas if su.is_empty() else su.son
		d.bak = f.position if su.is_empty() else su.bak
		d.sulama_ad = "Sulama yolu kapalı" if su.is_empty() else su.ad
	else:
		d.sulama_i = 0
	SulamaRutini.esya(f, d.sulama, int(d.sulama_i))
	d.oduncu = OduncuRutini.aday(sahne.yonetim, k, faz_adi)
	if d.oduncu:
		d.oduncu_i = int(d.get("oduncu_i", 0))
		var odun := OduncuRutini.hedef(self, k, bas, d.oduncu_i)
		d.is = not odun.is_empty() and d.oduncu_i == 0
		d.dinlen = d.oduncu_i == 2
		son = bas if odun.is_empty() else odun.son
		d.bak = f.position if odun.is_empty() else odun.bak
		d.oduncu_ad = "Tomruk yolu kapalı" if odun.is_empty() else odun.ad
	else:
		d.oduncu_i = 0
	OduncuRutini.esya(f, sahne.yonetim, id, d.oduncu, int(d.oduncu_i))
	d.coban = CobanSurusu.hazir(sahne.yonetim.bina(k.is_yeri))
	if d.coban:
		var suru := CobanSurusu.hedef(self, k, bas)
		son = bas if suru.is_empty() else suru.son
		d.is = false
		d.dinlen = true
		d.bak = _konum(son)
		d.coban_ad = "Sürü yolu kapalı" if suru.is_empty() else suru.ad
	d.degirmenci = DegirmenHareketi.aday(sahne.yonetim, k, faz_adi)
	var tasiyor := false
	if d.degirmenci:
		d.degirmenci_i = int(d.get("degirmenci_i", 0))
		var un := DegirmenHareketi.hedef(self, k, bas, d.degirmenci_i)
		son = bas if un.is_empty() else un.son
		d.degirmenci_ad = "Öğütme yolu kapalı" if un.is_empty() else un.ad
		d.is = not un.is_empty() and un.calisiyor and d.degirmenci_i == 0
		d.dinlen = not d.is
		tasiyor = not un.is_empty() and un.calisiyor and d.degirmenci_i == 1
		d.bak = sahne.alan_merkezi(b.hucre, b.boyut(sahne.yonetim.katalog))
	else:
		d.degirmenci_i = 0
	DegirmenHareketi.esya(f, d.degirmenci, tasiyor)
	d.zanaat = ZanaatTezgahi.aday(sahne.yonetim, k, faz_adi)
	d.zanaat_hareket = "calis"
	var alet_turu := ""
	if d.zanaat:
		var z := sahne.yonetim.bina(k.is_yeri)
		var tezgah := ZanaatTezgahi.hedef(self, k, bas)
		d.is = not d.dinlen and not tezgah.is_empty() and ZanaatTezgahi.aktif(sahne.yonetim, k)
		if d.is:
			son = tezgah.son
			d.bak = tezgah.bak
			d.zanaat_hareket = ZanaatTezgahi.AYAR.turler[z.tur]
			alet_turu = z.tur
	if faz_adi == &"gunduz" and b != null and ZanaatTezgahi.AYAR.turler.has(b.tur) and not d.zanaat: d.is = false
	ZanaatTezgahi.esya(f, alet_turu)
	d.ates_basi = false
	if AtesBasiRutini.aday(sahne.yonetim, k, faz_adi):
		var ates := AtesBasiRutini.hedef(self, k, bas)
		if not ates.is_empty():
			son = ates.son
			d.bak = ates.bak
			d.ates_basi = true
			d.is = false
	d.siginma = false
	var hava := KarakterHavaTepkisi.hedef(self, k, bas)
	if not hava.is_empty():
		son = hava.son
		d.bak = hava.bak
		d.siginma = true
		d.is = false
		d.ates_basi = false
		d.oduncu = false
		d.sulama = false
		d.degirmenci = false
		d.coban = false
		d.zanaat = false
		OduncuRutini.esya(f, sahne.yonetim, id, false, 0)
		SulamaRutini.esya(f, false, 0)
		DegirmenHareketi.esya(f, false, false)
		ZanaatTezgahi.esya(f, "")
	son = SinsiGeceRutini.planla(self, k, bas, son)
	KoyHavaKatmani.uygula(f, KarakterHavaTepkisi.egim(sahne.yonetim))
	son = CatiKarRutini.hedef(self, k, d, bas, son)
	son = KervanKorumaGorseli.hedef(self, k, d, bas, son)
	son = KarantinaRutini.hedef(self, k, d, bas, son)
	son = TarlaIsNoktalari.planla(self, k, d, bas, son)
	if preload("res://src/koy/aclik_kademesi.gd").uretim(k) <= 0.0:
		var ev := sahne.yonetim.bina(k.ev)
		if ev != null and ev.hazir():
			son = rotaci.bina_duragi(bas, Rect2i(ev.hucre, ev.boyut(sahne.yonetim.katalog)), id)
		d.is = false
		d.dinlen = true
	if d.kapi_nobeti:
		son = rotaci.yakin(KapiNobeti.esik_hucresi(sahne.yonetim))
		d.devriye_ad = "Kapıda nöbet"
		d.bak = _konum(son) - Vector3.FORWARD * sahne.HUCRE
	var ortak_durak: bool = d.devriye or (not d.is and son == bekleme)
	var dolu_adimdan: bool = d.get("dolu_adimdan", false)
	var hucreler := KoyRotaAraligi.varis_yolu(self, f, bas, son) if ortak_durak else rotaci.yol(bas, son)
	if dolu_adimdan and not ortak_durak:
		var duranlar := {}
		for diger_id in modeller:
			if diger_id != id and modeller[diger_id].hareket_bandi() == "dur":
				duranlar[KoyRotaAraligi.hucre(self, modeller[diger_id].position)] = true
		hucreler = rotaci.kalabalik_yolu(bas, [son], duranlar, {})
	d.yol = KoyZeminNavigasyonu.yol(self, hucreler)
	d.sikisma = 0.0
	d.ilerleme_konumu = f.position
	if d.yol.is_empty():
		d.is = false
		d.rota_tekrar = float(_ayar.rota_tekrar_suresi)
		f.dur()
		return
	if not d.yol.is_empty() and not d.ates_basi:
		# Küçük, hücre içinde kalan durak farkı: aynı durakta üst üste binmeyi azaltır.
		d.yol[-1] += Vector3((id % 3 - 1) * float(_ayar.durak_araligi), 0, ((id / 3) % 3 - 1) * float(_ayar.durak_araligi))
	TarlaIsNoktalari.bitir(d)
	d.adim = 1 if dolu_adimdan and bas == ham and d.yol.size() > 1 else 0
	d.dolu_adimdan = false
	if d.coban: CobanSurusu.plan(self, k, d.yol)
	if not d.yol.is_empty():
		_adim(id)

func _adim(id: int) -> void:
	var fark := sin(float(id) * 2.4) * float(_ayar.hiz_farki)
	var d: Dictionary = _durum[id]
	var kisi := sahne.yonetim.koylu(id)
	var durum := SinsiGeceRutini.hareket_baglami(self, id)
	var hiz := float(_ayar.yurume_hizi) * (1.0 + fark) * SinsiGeceRutini.hiz(d)
	var kosu := HareketGecisi.kosu_izni(durum)
	if kosu:
		hiz = maxf(hiz, HareketGecisi.kosu_taban_hizi())
	elif kisi != null and NobetYorgunlugu.aktif(kisi, sahne.yonetim):
		hiz = HareketGecisi.yorgun_yuruyus_hizi(hiz)
	if kisi != null and not kosu:
		var yas_carpanlari: Dictionary = SAHNE_AYARI.yas_yuruyus_carpanlari
		hiz *= float(yas_carpanlari.get(String(kisi.yas_grubu), 1.0))
	hiz *= KarakterHavaTepkisi.hiz(sahne.yonetim) * preload("res://src/koy/aclik_kademesi.gd").yurume(kisi)
	modeller[id].rota_parcasina_yuru(d.yol[d.adim], hiz, durum)
	# SAH-19: kaçış başlayınca yakındaki nöbetçi aynı anda kovalamaya (koşuya) geçer.
	if durum == &"kacis":
		for gid in SinsiGeceRutini.kovalayanlar(self, id):
			var gd: Dictionary = _durum.get(gid, {})
			if not gd.is_empty() and int(gd.adim) < gd.yol.size():
				_adim(gid)

func _konum(h: Vector2i) -> Vector3:
	return sahne.alan_merkezi(h, Vector2i.ONE)
