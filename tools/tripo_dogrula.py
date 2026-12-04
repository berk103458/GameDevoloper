#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Kapı Muhafızı — Tripo Asset Hattı Doğrulayıcısı ve .import Üreticisi
1. assets/model/hareket_tripo/<karakter>_<klip>.glb dosyalarının referans Tripo çiftçi modeliyle
   aynı iskelet setinden geldiğini (kemik adları, hiyerarşi, animasyon kanalları) doğrular.
2. assets/model/esya/*.glb dosyaları için data/tripo_esya_ayarlari.json tabanlı .import
   ayarlarını (tripo_ice_aktar.gd dahil) kontrol eder / yazar (--import-yaz).
"""
from __future__ import annotations

import argparse
import json
import struct
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parents[1]
ESYA_DIR = ROOT / "assets" / "model" / "esya"
HAREKET_TRIPO_DIR = ROOT / "assets" / "model" / "hareket_tripo"
AYAR_DOSYASI = ROOT / "data" / "tripo_esya_ayarlari.json"


def glb_json_oku(yol: Path) -> Dict[str, Any]:
    with yol.open("rb") as f:
        bas = f.read(12)
        if len(bas) < 12 or bas[:4] != b"glTF":
            raise ValueError(f"Geçersiz GLB başlığı: {yol}")
        surum = struct.unpack("<I", bas[4:8])[0]
        if surum != 2:
            raise ValueError(f"Desteklenmeyen glTF sürümü {surum}: {yol}")
        uzunluk, tur = struct.unpack("<I4s", f.read(8))
        if tur != b"JSON":
            raise ValueError(f"İlk GLB bloğu JSON değil: {yol}")
        return json.loads(f.read(uzunluk).decode("utf-8"))


def iskelet_ozeti_cikar(glb: Dict[str, Any]) -> Dict[str, Any]:
    nodes = glb.get("nodes", [])
    skins = glb.get("skins", [])
    parent_map: Dict[int, int] = {}
    for idx, node in enumerate(nodes):
        for child in node.get("children", []):
            parent_map[int(child)] = idx

    if not skins:
        return {"kemikler": [], "ebeveynler": [], "animasyonlar": len(glb.get("animations", []))}

    joints: List[int] = [int(j) for j in skins[0].get("joints", [])]
    joint_idx_to_order = {j: pos for pos, j in enumerate(joints)}
    kemikler: List[str] = []
    ebeveynler: List[str] = []
    for j in joints:
        ad = str(nodes[j].get("name", f"bone_{j}")) if 0 <= j < len(nodes) else f"bone_{j}"
        kemikler.append(ad)
        p = parent_map.get(j, -1)
        if p in joint_idx_to_order:
            p_ad = str(nodes[p].get("name", f"bone_{p}"))
        else:
            p_ad = "<ROOT>"
        ebeveynler.append(p_ad)

    kanallar: List[str] = []
    for anim in glb.get("animations", []):
        for ch in anim.get("channels", []):
            tgt = ch.get("target", {})
            n_idx = tgt.get("node")
            if n_idx is not None and 0 <= int(n_idx) < len(nodes):
                kanallar.append(str(nodes[int(n_idx)].get("name", "")))

    return {
        "kemikler": kemikler,
        "ebeveynler": ebeveynler,
        "animasyonlar": len(glb.get("animations", [])),
        "kanallar": sorted(set(k for k in kanallar if k)),
    }


def iskelet_uyumlu_mu(anim_glb: Path, ref_glb: Path) -> Tuple[bool, List[str]]:
    hatalar: List[str] = []
    try:
        an = iskelet_ozeti_cikar(glb_json_oku(anim_glb))
        rf = iskelet_ozeti_cikar(glb_json_oku(ref_glb))
    except Exception as exc:
        return False, [f"GLB okuma hatası: {exc}"]

    if not rf["kemikler"]:
        hatalar.append(f"Referans çiftçi modelinde skin/iskelet yok: {ref_glb.name}")
    if not an["kemikler"]:
        hatalar.append(f"Animasyon dosyasında skin/iskelet yok: {anim_glb.name}")
    if hatalar:
        return False, hatalar

    if an["kemikler"] != rf["kemikler"]:
        hatalar.append(
            f"Kemik listesi çiftçi iskeletiyle uyuşmuyor ({len(an['kemikler'])} vs {len(rf['kemikler'])})"
        )
    elif an["ebeveynler"] != rf["ebeveynler"]:
        hatalar.append("Kemik ebeveyn-çocuk hiyerarşisi çiftçi iskeletiyle uyuşmuyor")

    if an["animasyonlar"] == 0:
        hatalar.append("GLB içinde hiç animasyon klibi yok")
    else:
        ref_set = set(rf["kemikler"])
        kanallar = an.get("kanallar", [])
        if kanallar:
            eslesen = sum(1 for k in kanallar if k in ref_set)
            oran = eslesen / len(kanallar)
            if oran < 0.95:
                hatalar.append(
                    f"Animasyon kanallarının yalnızca %{oran * 100:.0f}'i çiftçi iskeletinde mevcut ({eslesen}/{len(kanallar)})"
                )
    return len(hatalar) == 0, hatalar


def referans_ciftci_bul(ozel: Optional[Path] = None) -> Optional[Path]:
    if ozel is not None:
        return ozel if ozel.exists() else None
    for aday in (
        HAREKET_TRIPO_DIR / "ciftci_iskelet.glb",
        HAREKET_TRIPO_DIR / "ciftci_yuru.glb",
        HAREKET_TRIPO_DIR / "ciftci_bekle.glb",
        ROOT / "assets" / "model" / "karakter" / "ciftci_yuru.glb",
    ):
        if aday.exists():
            return aday
    return None


def import_icerigi_olustur(glb_yolu: Path, ayar: Dict[str, Any], esya_mi: bool) -> str:
    rel = "res://" + str(glb_yolu.relative_to(ROOT)).replace("\\", "/")
    ice = ayar.get("ice_aktarim", {})
    post_script = "res://src/dunya/tripo_ice_aktar.gd" if esya_mi else ""
    satirlar = [
        "[remap]",
        "",
        'importer="scene"',
        "importer_version=1",
        'type="PackedScene"',
        "",
        "[deps]",
        "",
        f'source_file="{rel}"',
        "",
        "[params]",
        "",
        f'nodes/apply_root_scale={"true" if ice.get("nodes/apply_root_scale", True) else "false"}',
        f'nodes/root_scale={float(ice.get("nodes/root_scale", 1.0))}',
        f'meshes/ensure_tangents={"true" if ice.get("meshes/ensure_tangents", True) else "false"}',
        f'meshes/generate_lods={"true" if ice.get("meshes/generate_lods", True) else "false"}',
        f'meshes/create_shadow_meshes={"true" if ice.get("meshes/create_shadow_meshes", True) else "false"}',
        f'meshes/light_baking={int(ice.get("meshes/light_baking", 1))}',
        "animation/import=true",
        "animation/fps=30",
        f'import_script/path="{post_script}"',
        f'gltf/embedded_image_handling={int(ice.get("gltf/embedded_image_handling", 1))}',
        f'gltf/texture_map_mode={int(ice.get("gltf/texture_map_mode", 1))}',
        "",
    ]
    return "\n".join(satirlar)


def main() -> int:
    parser = argparse.ArgumentParser(description="Tripo GLB doğrulayıcı ve .import üretici")
    parser.add_argument("--referans", type=Path, default=None, help="Referans Tripo çiftçi GLB yolu")
    parser.add_argument("--import-yaz", action="store_true", help="Eksik/güncel .import dosyalarını yaz")
    args = parser.parse_args()

    ayar = json.loads(AYAR_DOSYASI.read_text(encoding="utf-8")) if AYAR_DOSYASI.exists() else {}
    ref = referans_ciftci_bul(args.referans)
    hareketler = sorted(
        p for p in HAREKET_TRIPO_DIR.glob("*.glb") if not p.name.endswith("_iskelet.glb")
    ) if HAREKET_TRIPO_DIR.exists() else []
    iskeletler = sorted(HAREKET_TRIPO_DIR.glob("*_iskelet.glb")) if HAREKET_TRIPO_DIR.exists() else []
    esyalar = sorted(ESYA_DIR.glob("*.glb")) if ESYA_DIR.exists() else []

    if args.import_yaz:
        for glb in esyalar:
            imp = Path(str(glb) + ".import")
            imp.write_text(import_icerigi_olustur(glb, ayar, True), encoding="utf-8")
        for glb in hareketler + iskeletler:
            imp = Path(str(glb) + ".import")
            imp.write_text(import_icerigi_olustur(glb, ayar, False), encoding="utf-8")

    hatalar: List[str] = []
    for glb in hareketler:
        if ref is None:
            hatalar.append(f"{glb.name}: Referans çiftçi modeli bulunamadı.")
            continue
        ok, nedenler = iskelet_uyumlu_mu(glb, ref)
        if not ok:
            hatalar.append(f"{glb.name}: " + "; ".join(nedenler))

    print(
        f"TRIPO DOĞRULAMA: esya={len(esyalar)} hareket_tripo={len(hareketler)} "
        f"referans={ref.name if ref else 'YOK'} hata={len(hatalar)}"
    )
    for h in hatalar:
        print("  HATA:", h)
    return 1 if hatalar else 0


if __name__ == "__main__":
    raise SystemExit(main())
