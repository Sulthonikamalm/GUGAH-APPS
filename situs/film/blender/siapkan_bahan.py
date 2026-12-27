"""Menyiapkan huruf, bentuk angka, dan logo untuk Blender.

Pakai: python siapkan_bahan.py <folder hasil>
"""
import json
import pathlib
import re
import shutil
import sys

from fontTools.pens.recordingPen import RecordingPen
from fontTools.svgLib.path import parse_path
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

SITUS = pathlib.Path(__file__).parents[2]
GAYA_HURUF = {"tebal": 680, "sedang": 480, "tipis": 300}


def huruf(tujuan):
    for nama, tebal in GAYA_HURUF.items():
        asal = TTFont(SITUS / "src/huruf/roboto-flex.woff2")
        jadi = instancer.instantiateVariableFont(asal, {"wght": tebal, "opsz": 144, "wdth": 100})
        jadi.flavor = None
        jadi.save(tujuan / f"{nama}.ttf")


def angka(tujuan):
    """Garis tengah angka khas Gugah, dibaca langsung dari situsnya supaya selalu sama."""
    sumber = (SITUS / "src/komponen/angka.ts").read_text(encoding="utf-8")
    hasil = {}
    for satu, lebar, jalur in re.findall(r"'(.)': \{\s*lebar: (\d+),\s*jalur:\s*'([^']+)'", sumber):
        pena = RecordingPen()
        parse_path(jalur, pena)
        hasil[satu] = {"lebar": int(lebar), "jalur": pena.value}
    (tujuan / "angka.json").write_text(json.dumps(hasil), encoding="utf-8")
    print(len(hasil), "angka")


tujuan = pathlib.Path(sys.argv[1])
tujuan.mkdir(parents=True, exist_ok=True)
huruf(tujuan)
angka(tujuan)
shutil.copy(SITUS.parent / "assets/logo/logo_gugah.png", tujuan)
