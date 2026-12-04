## Tripo animasyonlarının (assets/model/hareket_tripo/<karakter>_<klip>.glb)
## aynı Tripo'da iskelet takılmış çiftçi modeliyle aynı iskelet setinden geldiğini doğrular.
class_name TripoAnimasyonDogrulayici
extends RefCounted

const TRIPO_HAREKET_KOK := "res://assets/model/hareket_tripo/"
const REFERANS_ADAYLARI := [
	"res://assets/model/hareket_tripo/ciftci_iskelet.glb",
	"res://assets/model/hareket_tripo/ciftci_yuru.glb",
	"res://assets/model/hareket_tripo/ciftci_bekle.glb",
	"res://assets/model/karakter/ciftci_yuru.glb",
]
const REST_ACI_ESIGI_DERECE := 15.0
const MIN_IZ_COZULME_ORANI := 0.95


static func referans_ciftci_yolu() -> String:
	for yol in REFERANS_ADAYLARI:
		if ResourceLoader.exists(yol):
			return yol
	return ""


## Verilen animasyon sahnesi (PackedScene veya Node3D), referans çiftçi iskeletiyle uyumlu mu?
static func dogrula_sahne(anim_sahne: Node3D, referans_sahne: Node3D) -> Dictionary:
	var hatalar: Array[String] = []
	if anim_sahne == null or referans_sahne == null:
		return {"uyumlu": false, "hatalar": ["Sahne düğümü boş."]}

	var ref_sk := _ilk_iskelet(referans_sahne)
	var an_sk := _ilk_iskelet(anim_sahne)
	if ref_sk == null:
		return {"uyumlu": false, "hatalar": ["Referans çiftçi modelinde Skeleton3D bulunamadı."]}
	if an_sk == null:
		return {"uyumlu": false, "hatalar": ["Tripo animasyon GLB içinde Skeleton3D bulunamadı."]}

	if ref_sk.get_bone_count() != an_sk.get_bone_count():
		hatalar.append("Kemik sayısı uyuşmuyor: ref=%d, anim=%d" % [ref_sk.get_bone_count(), an_sk.get_bone_count()])
	else:
		for i in ref_sk.get_bone_count():
			var r_ad := ref_sk.get_bone_name(i)
			var a_ad := an_sk.get_bone_name(i)
			if r_ad != a_ad:
				hatalar.append("Kemik adı #%d uyuşmuyor: ref='%s', anim='%s'" % [i, r_ad, a_ad])
				break
			var r_ust := ref_sk.get_bone_parent(i)
			var a_ust := an_sk.get_bone_parent(i)
			if r_ust != a_ust:
				hatalar.append("Kemik hiyerarşisi '%s' uyuşmuyor: ref_parent=%d, anim_parent=%d" % [r_ad, r_ust, a_ust])
				break
			var q_ref := ref_sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion()
			var q_anim := an_sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion()
			var fark := rad_to_deg(q_ref.angle_to(q_anim))
			if fark > REST_ACI_ESIGI_DERECE:
				hatalar.append("Kemik '%s' rest pozu sapması %.1f° (> %.1f°)" % [r_ad, fark, REST_ACI_ESIGI_DERECE])
				break

	var aps := anim_sahne.find_children("*", "AnimationPlayer", true, false)
	if aps.is_empty():
		hatalar.append("Tripo animasyon GLB içinde AnimationPlayer bulunamadı.")
	else:
		var ap := aps[0] as AnimationPlayer
		var liste := ap.get_animation_list()
		if liste.is_empty():
			hatalar.append("AnimationPlayer içinde hiç klip yok.")
		else:
			var anim := ap.get_animation(liste[0])
			if anim.length <= 0.1:
				hatalar.append("Animasyon süresi geçersiz (<= 0.1 sn): %.3f" % anim.length)
			var toplam := 0
			var cozulen := 0
			for ti in anim.get_track_count():
				var sub := String(anim.track_get_path(ti).get_concatenated_subnames())
				if sub.is_empty():
					continue
				toplam += 1
				if ref_sk.find_bone(sub) >= 0:
					cozulen += 1
			var oran := float(cozulen) / float(maxi(1, toplam))
			if toplam == 0 or oran < MIN_IZ_COZULME_ORANI:
				hatalar.append("Animasyon izleri çiftçi iskeletine oturmuyor: %d/%d (%.0f%%)" % [cozulen, toplam, oran * 100.0])

	return {
		"uyumlu": hatalar.is_empty(),
		"hatalar": hatalar,
		"kemik_sayisi": an_sk.get_bone_count(),
	}


static func dogrula_dosya(anim_yol: String, referans_yol: String = "") -> Dictionary:
	var ref_y := referans_yol if not referans_yol.is_empty() else referans_ciftci_yolu()
	if ref_y.is_empty() or not ResourceLoader.exists(ref_y):
		return {"uyumlu": false, "dosya": anim_yol, "hatalar": ["Referans çiftçi modeli bulunamadı."]}
	if not ResourceLoader.exists(anim_yol):
		return {"uyumlu": false, "dosya": anim_yol, "hatalar": ["Animasyon dosyası bulunamadı: " + anim_yol]}
	var ref_ps := load(ref_y) as PackedScene
	var an_ps := load(anim_yol) as PackedScene
	if ref_ps == null or an_ps == null:
		return {"uyumlu": false, "dosya": anim_yol, "hatalar": ["GLB PackedScene olarak yüklenemedi."]}
	var ref_n := ref_ps.instantiate() as Node3D
	var an_n := an_ps.instantiate() as Node3D
	var sonuc := dogrula_sahne(an_n, ref_n)
	sonuc["dosya"] = anim_yol
	sonuc["referans"] = ref_y
	if ref_n != null:
		ref_n.free()
	if an_n != null:
		an_n.free()
	return sonuc


static func tumunu_dogrula(klasor: String = TRIPO_HAREKET_KOK, referans_yol: String = "") -> Dictionary:
	var dosyalar: Array[String] = []
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(klasor)):
		for f in DirAccess.get_files_at(klasor):
			var temiz := f.trim_suffix(".import").trim_suffix(".remap")
			if temiz.ends_with(".glb") and not temiz.ends_with("_iskelet.glb") and not temiz in dosyalar:
				dosyalar.append(temiz)
	dosyalar.sort()
	var sonuclar: Array[Dictionary] = []
	var hatali := 0
	for d in dosyalar:
		var r := dogrula_dosya(klasor.path_join(d), referans_yol)
		if not bool(r.get("uyumlu", false)):
			hatali += 1
		sonuclar.append(r)
	return {
		"toplam": dosyalar.size(),
		"hatali": hatali,
		"sonuclar": sonuclar,
	}


static func _ilk_iskelet(kok: Node) -> Skeleton3D:
	var sks := kok.find_children("*", "Skeleton3D", true, false)
	return sks[0] as Skeleton3D if not sks.is_empty() else null
