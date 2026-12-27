"""Pemain pembantu: layar yang berganti, angka dan huruf kaca, jari berupa tetes air, dan percikan."""
import json
import math
import random
import shutil

import bpy

import bahan as b
from gerak import BPS, rekam

URUTAN = b.FOLDER / "rangkai"


def layar_berganti(nama, pilih, rentang):
    """Bahan layar yang gambarnya dipilih oleh pilih(detik) untuk setiap bingkai."""
    folder = URUTAN / nama
    shutil.rmtree(folder, ignore_errors=True)
    folder.mkdir(parents=True)
    awal, akhir = rentang[0] - 1, rentang[1] + 1
    for nomor, bingkai in enumerate(range(awal, akhir + 1), 1):
        (folder / f"{nomor:04d}.jpg").symlink_to(b.FOLDER / "layar" / f"{pilih(bingkai / BPS)}.jpg")
    bahan = b.layar(nama, f"rangkai/{nama}/0001.jpg", akhir - awal + 1)
    pemakai = next(s for s in bahan.node_tree.nodes if s.type == "TEX_IMAGE").image_user
    pemakai.frame_start = awal
    return bahan


def nyala(bahan, fungsi, rentang):
    """Terang layar atau bahan bercahaya, sebagai fungsi dari detik."""
    rekam(b.kuat_nyala(bahan), "default_value", fungsi, rentang)


def _tautkan(benda, induk=None):
    bpy.context.scene.collection.objects.link(benda)
    benda.parent = induk
    return benda


def kosong(nama, letak=(0, 0, 0), induk=None):
    benda = _tautkan(bpy.data.objects.new(nama, None), induk)
    benda.location = letak
    return benda


def tulisan(teks, tinggi, bahan, gaya="tebal", tebal=0.0, tumpul=0.0, letak=(0, 0, 0), induk=None, rata="CENTER", rapat=0.96):
    """Tulisan 3D yang menghadap -Y. [tinggi] adalah ukuran hurufnya."""
    kurva = bpy.data.curves.new(teks, "FONT")
    kurva.body, kurva.size, kurva.align_x, kurva.align_y = teks, tinggi, rata, "CENTER"
    kurva.font = bpy.data.fonts.load(str(b.FOLDER / f"{gaya}.ttf"), check_existing=True)
    kurva.extrude, kurva.bevel_depth, kurva.bevel_resolution = tebal / 2, tumpul, 5
    kurva.resolution_u, kurva.space_character = 24, rapat
    kurva.materials.append(bahan)
    benda = _tautkan(bpy.data.objects.new(teks, kurva), induk)
    benda.location, benda.rotation_euler = letak, (math.pi / 2, 0, 0)
    return benda


def angka(teks, tinggi, tebal, bahan, letak=(0, 0, 0), induk=None):
    """Angka khas Gugah sebagai pipa, berdiri di bidang XZ dan berpusat di [letak]."""
    bentuk = json.loads((b.FOLDER / "angka.json").read_text())
    kurva = bpy.data.curves.new(f"angka {teks}", "CURVE")
    kurva.dimensions, kurva.bevel_depth, kurva.bevel_resolution = "3D", tebal * tinggi / 2, 12
    lebar = sum(_lebar(bentuk, satu) + 21 for satu in teks) - 21
    x, titik_dua = -lebar / 2, []
    for satu in teks:
        if satu != ":":
            _pipa(kurva, bentuk[satu]["jalur"], x, tinggi)
        else:
            titik_dua.append((x + 1) * tinggi / 100)
        x += _lebar(bentuk, satu) + 21
    kurva.materials.append(bahan)
    benda = _tautkan(bpy.data.objects.new(f"angka {teks}", kurva), induk)
    benda.location = letak
    for satu in titik_dua:
        for z in (-0.2, 0.2):
            bola("titik", tebal * tinggi * 0.62, bahan, (satu, 0, z * tinggi), benda)
    return benda


def _lebar(bentuk, satu):
    return 2 if satu == ":" else bentuk[satu]["lebar"]


def _pipa(kurva, jalur, geser, tinggi):
    """Mengubah garis tengah angka menjadi pipa yang belokannya melengkung dan ujungnya membulat."""
    jari = kurva.bevel_depth * 100 / tinggi
    ubah = lambda p: ((p[0] + geser) * tinggi / 100, 0, (50 - p[1]) * tinggi / 100, 1)
    for garis, tutup in _garis(jalur):
        for bagian in [garis] if tutup else _belah(garis):
            titik = _lembutkan(bagian, tutup)
            tebal = [1.0] * len(titik)
            if not tutup:
                titik, tebal = _bulatkan_ujung(titik, jari)
            alur = kurva.splines.new("POLY")
            alur.points.add(len(titik) - 1)
            for satu, p, t in zip(alur.points, titik, tebal):
                satu.co, satu.radius = ubah(p), t
            alur.use_cyclic_u, alur.use_smooth = tutup, True


def _garis(jalur):
    """Jalur huruf sebagai deretan titik berjarak sama."""
    garis = []
    for perintah, titik in jalur:
        if perintah == "moveTo":
            if garis:
                yield _ratakan(garis), False
            garis = [titik[0]]
        elif perintah == "lineTo":
            garis.append(titik[0])
        elif perintah in ("curveTo", "qCurveTo"):
            kendali = [garis[-1], *titik]
            garis += [_bezier(kendali, i / 24) for i in range(1, 25)]
        elif perintah == "closePath":
            yield _ratakan(garis)[:-1], True
            garis = []
    if garis:
        yield _ratakan(garis), False


def _ratakan(garis, jarak=1.0):
    hasil, sisa = [garis[0]], jarak
    for p, q in zip(garis, garis[1:]):
        panjang = math.dist(p, q)
        letak = sisa
        while letak <= panjang:
            hasil.append(_antara(p, q, letak / panjang))
            letak += jarak
        sisa = letak - panjang
    if math.dist(hasil[-1], garis[-1]) > jarak * 0.3:
        hasil.append(garis[-1])
    return hasil


def _belah(garis, lompat=9):
    """Garis yang berbalik arah, seperti pinggang angka tiga, dijadikan dua pipa yang menyatu."""
    for i in range(2, len(garis) - 2):
        a, b_, c = garis[i - 2], garis[i], garis[i + 2]
        searah = (b_[0] - a[0]) * (c[0] - b_[0]) + (b_[1] - a[1]) * (c[1] - b_[1])
        if searah < -0.5 * math.dist(a, b_) * math.dist(b_, c):
            return [garis[: i + 1], garis[i + lompat :]]
    return [garis]


def _lembutkan(garis, tutup, lebar=5):
    n, hasil = len(garis), []
    for i in range(n):
        tepi = lebar if tutup else min(lebar, i, n - 1 - i)
        dekat = [garis[(i + k) % n] for k in range(-tepi, tepi + 1)]
        hasil.append((sum(p[0] for p in dekat) / len(dekat), sum(p[1] for p in dekat) / len(dekat)))
    return hasil


def _bulatkan_ujung(garis, jari):
    """Menambah setengah bola di kedua ujung dengan menipiskan pipanya."""

    def topi(ujung, sebelum):
        jauh = math.dist(ujung, sebelum)
        arah = ((ujung[0] - sebelum[0]) / jauh, (ujung[1] - sebelum[1]) / jauh)
        sudut = [i / 10 * math.pi / 2 for i in range(1, 11)]
        titik = [(ujung[0] + arah[0] * jari * math.sin(a), ujung[1] + arah[1] * jari * math.sin(a)) for a in sudut]
        return titik, [max(0.001, math.cos(a)) for a in sudut]

    awal, tebal_awal = topi(garis[0], garis[2])
    akhir, tebal_akhir = topi(garis[-1], garis[-3])
    return awal[::-1] + garis + akhir, tebal_awal[::-1] + [1.0] * len(garis) + tebal_akhir


def _antara(p, q, x):
    return (p[0] + (q[0] - p[0]) * x, p[1] + (q[1] - p[1]) * x)


def _bezier(titik, x):
    while len(titik) > 1:
        titik = [_antara(p, q, x) for p, q in zip(titik, titik[1:])]
    return titik[0]


def bola(nama, jari, bahan, letak=(0, 0, 0), induk=None, halus=48):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=halus, ring_count=halus // 2, radius=jari)
    benda = bpy.context.object
    benda.name, benda.location, benda.parent = nama, letak, induk
    benda.data.materials.append(bahan)
    bpy.ops.object.shade_smooth()
    return benda


def tetes(induk, letak, tekan, rentang, jari=0.052):
    """Jari yang mengatur layar: setetes kaca. letak(detik) di permukaan HP, tekan(detik) 0 sampai 1."""
    benda = bola("tetes", jari, b.kaca(ior=1.38), induk=induk, halus=64)
    tinggi = lambda t: 0.012 + 0.20 * (1 - tekan(t)) ** 2
    rekam(benda, "location", lambda t: (letak(t)[0], letak(t)[1] - tinggi(t), letak(t)[2]), rentang)
    rekam(benda, "scale", lambda t: (1 + 0.24 * tekan(t), 0.86 - 0.42 * tekan(t), 1 + 0.24 * tekan(t)), rentang)
    # Jauh dari layar berarti sedang tidak dipakai.
    rekam(benda, "hide_render", lambda t: tekan(t) < -0.75, rentang)
    return benda


def percikan(jumlah, bahan, lempar, rentang, benih=7, ukuran=(0.004, 0.014)):
    """Butir cahaya. lempar(acak) mengembalikan fungsi (detik) -> (letak, besar 0 sampai 1)."""
    acak = random.Random(benih)
    contoh = bola("butir", 1, bahan, halus=12)
    contoh.hide_render = True
    for _ in range(jumlah):
        benda = _tautkan(bpy.data.objects.new("butir", contoh.data))
        lintasan, besar = lempar(acak), acak.uniform(*ukuran)
        rekam(benda, "location", lambda t: lintasan(t)[0], rentang)
        rekam(benda, "scale", lambda t: (max(1e-5, besar * lintasan(t)[1]),) * 3, rentang)


def debu(jumlah, ruang, rentang, benih=3):
    """Debu cahaya yang melayang pelan ke atas di dalam [ruang] ((x0, x1), (y0, y1), (z0, z1))."""
    acak = random.Random(benih)
    contoh = bola("debu", 1, b.menyala("debu", (1.0, 0.62, 0.32), 5), halus=8)
    contoh.hide_render = True
    awal, akhir = rentang[0] / BPS, rentang[1] / BPS
    for _ in range(jumlah):
        x, y, z = (acak.uniform(*batas) for batas in ruang)
        naik, geser, besar = acak.uniform(0.02, 0.16), acak.uniform(-0.12, 0.12), acak.uniform(0.0025, 0.009)
        benda = _tautkan(bpy.data.objects.new("debu", contoh.data))
        benda.scale = (besar,) * 3
        for bingkai, detik in ((rentang[0] - 1, 0.0), (rentang[1] + 1, akhir - awal)):
            benda.location = (x + geser * detik, y, z + naik * detik)
            benda.keyframe_insert("location", frame=bingkai)
