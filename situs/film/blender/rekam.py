"""Merender satu adegan.

Pakai: blender -b -P rekam.py -- <adegan> <awal> <akhir> <langkah> <lebar> <sampel> <folder hasil>
Awal dan akhir dalam nomor bingkai film (30 per detik). Bingkai yang sudah ada dilewati.
"""
import importlib
import pathlib
import sys
import time

SINI = pathlib.Path(__file__).parent
sys.path[:0] = [str(SINI), str(SINI.parent)]

import bpy

import panggung


def utama(nama, awal, akhir, langkah, lebar, sampel, folder):
    berkas = importlib.import_module(f"adegan.{nama}")
    folder = pathlib.Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    awal, akhir = max(int(awal), berkas.RENTANG[0]), min(int(akhir), berkas.RENTANG[1])
    adegan = panggung.kosongkan(int(lebar), int(sampel))
    mulai = time.time()
    berkas.susun()
    potongan = {round(detik * adegan.render.fps) for detik in getattr(berkas, "POTONGAN", ())}
    print("susun %.1f detik" % (time.time() - mulai), flush=True)
    for bingkai in range(awal, akhir + 1, int(langkah)):
        tujuan = folder / f"b_{bingkai:05d}.exr"
        if tujuan.exists():
            continue
        mulai = time.time()
        adegan.frame_set(bingkai)
        # Bingkai terakhir sebelum potongan tidak boleh kabur menuju gambar sesudahnya.
        adegan.render.use_motion_blur = bingkai + 1 not in potongan
        adegan.render.filepath = str(tujuan)
        bpy.ops.render.render(write_still=True)
        print(f"bingkai {bingkai} {time.time() - mulai:.1f} detik", flush=True)


utama(*sys.argv[sys.argv.index("--") + 1 :])
