# res://src/kapi/mesale_fiziksel_inceleme.gd
# Kapı Muhafızı — 3B Ziyaretçi Üzerinde Meşale ile Fiziksel Muayene & Kanıt Tespiti
class_name MesaleFizikselInceleme
extends RefCounted

const BOLGELER := ["bas_yuz", "omuz_sargi", "kusak_el", "cizme_etek"]


static func ziyaretci_izleri(o: Oturum, g: Gelen) -> Dictionary:
	var izler := {
		"bas_yuz": "Bakışları yorgun ama yüzünde açık bir yara veya humma lekesi seçilmiyor.",
		"omuz_sargi": "Aba ve omuz dikişleri sıradan yol tozuyla kaplı.",
		"kusak_el": "Kuşağı ve elleri olağan yolcu eşyası taşıyor.",
		"cizme_etek": "Çizmeleri düz kervan yolu tozuyla örtülü.",
		"bulgular": {}
	}
	if g == null:
		return izler

	var yalan_var := g.heybe != null and g.heybe.yalan_var()
	var eskal_uyum := SancakEskalPanosu.eskal_uyuyor_mu(o, g)
	var cid := String(g.id).to_upper()

	if cid == "CHR_005" or (g.tehlikeli and g.sinif == &"asker"):
		izler["omuz_sargi"] = "[BULGU] Sargı bezinin altında sert, uzun bir kama kabzası şişkinliği var!"
		izler["bulgular"]["omuz_sargi"] = "sargi_alti_kama"
	elif cid == "CHR_006" or cid == "CHR_001":
		izler["kusak_el"] = "[BULGU] Parmak uçları ve kol yeni taze katran ve is lekesi tutmuş!"
		izler["bulgular"]["kusak_el"] = "katran_isi"
	elif cid == "CHR_009" or (g.sinif == &"esnaf" and yalan_var):
		izler["kusak_el"] = "[BULGU] Elinde taze balmumu ve sahte sancak mührü izi parlıyor!"
		izler["bulgular"]["kusak_el"] = "sahte_muhur_izi"
	elif yalan_var or eskal_uyum:
		izler["cizme_etek"] = "[BULGU] Çizme ökçesinde taze kızıl Karaboran dağ çamuru sıvanmış!"
		izler["bulgular"]["cizme_etek"] = "camurlu_cizme"
	if g.stat <= 3 and g.sinif == &"ciftci":
		izler["bas_yuz"] = "[BULGU] Alnında soğuk humma teri ve boynunda soluk isilik halkaları görünüyor."
		izler["bulgular"]["bas_yuz"] = "humma_belirtisi"
	return izler


static func bolge_sec(o: Oturum, g: Gelen, bolge: String) -> Dictionary:
	if bolge not in BOLGELER:
		return {"bulundu": false, "metin": "", "kanit_kodu": ""}
	var izler := ziyaretci_izleri(o, g)
	var bulgular: Dictionary = izler.get("bulgular", {})
	var kodu := String(bulgular.get(bolge, ""))
	var metin := String(izler.get(bolge, ""))
	if g != null and not kodu.is_empty():
		var kayit: Dictionary = g.get_meta(&"mesale_kanitlari", {}) if g.has_meta(&"mesale_kanitlari") else {}
		kayit[bolge] = kodu
		g.set_meta(&"mesale_kanitlari", kayit)
		g.set_meta(&"fiziksel_kanit_bulundu", true)
	return {"bulundu": not kodu.is_empty(), "metin": metin, "kanit_kodu": kodu}
