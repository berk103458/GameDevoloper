#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import json
import struct
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

import tripo_dogrula  # noqa: E402


def _yaz_sahte_glb(yol: Path, kemikler, ebeveyn_haritasi, anim_hedefler):
    nodes = []
    # 0..len(kemikler)-1 kemik düğümleri
    for i, ad in enumerate(kemikler):
        cocuklar = [c for c, p in ebeveyn_haritasi.items() if p == i]
        nodes.append({"name": ad, "children": cocuklar})
    channels = [{"sampler": 0, "target": {"node": n, "path": "rotation"}} for n in anim_hedefler]
    gltf = {
        "asset": {"version": "2.0"},
        "nodes": nodes,
        "skins": [{"joints": list(range(len(kemikler)))}],
        "animations": [{"name": "klip", "channels": channels, "samplers": [{"input": 0, "output": 0}]}],
    }
    raw = json.dumps(gltf).encode("utf-8")
    while len(raw) % 4 != 0:
        raw += b" "
    toplam = 12 + 8 + len(raw)
    veri = struct.pack("<III", 0x46546C67, 2, toplam) + struct.pack("<I4s", len(raw), b"JSON") + raw
    yol.write_bytes(veri)


class TestTripoDogrula(unittest.TestCase):
    def test_ayni_iskelet_uyumlu(self):
        with tempfile.TemporaryDirectory() as tmp:
            t = Path(tmp)
            ref = t / "ciftci_iskelet.glb"
            anim = t / "ciftci_bekle.glb"
            kemikler = ["Hips", "Spine", "Head"]
            eb = {1: 0, 2: 1}
            _yaz_sahte_glb(ref, kemikler, eb, [0, 1, 2])
            _yaz_sahte_glb(anim, kemikler, eb, [0, 1, 2])
            ok, hatalar = tripo_dogrula.iskelet_uyumlu_mu(anim, ref)
            self.assertTrue(ok, f"Beklenmeyen hata: {hatalar}")

    def test_farkli_iskelet_reddedilir(self):
        with tempfile.TemporaryDirectory() as tmp:
            t = Path(tmp)
            ref = t / "ciftci_iskelet.glb"
            bozuk = t / "yabanci_bekle.glb"
            _yaz_sahte_glb(ref, ["Hips", "Spine", "Head"], {1: 0, 2: 1}, [0, 1, 2])
            _yaz_sahte_glb(bozuk, ["Root", "Spine", "Head"], {1: 0, 2: 1}, [0, 1, 2])
            ok, hatalar = tripo_dogrula.iskelet_uyumlu_mu(bozuk, ref)
            self.assertFalse(ok)
            self.assertTrue(len(hatalar) > 0)

    def test_farkli_hiyerarsi_reddedilir(self):
        with tempfile.TemporaryDirectory() as tmp:
            t = Path(tmp)
            ref = t / "ciftci_iskelet.glb"
            bozuk = t / "karisik_bekle.glb"
            _yaz_sahte_glb(ref, ["Hips", "Spine", "Head"], {1: 0, 2: 1}, [0, 1, 2])
            _yaz_sahte_glb(bozuk, ["Hips", "Spine", "Head"], {1: 0, 2: 0}, [0, 1, 2])
            ok, hatalar = tripo_dogrula.iskelet_uyumlu_mu(bozuk, ref)
            self.assertFalse(ok)
            self.assertTrue(any("hiyerarşi" in h.lower() for h in hatalar))


if __name__ == "__main__":
    unittest.main()
