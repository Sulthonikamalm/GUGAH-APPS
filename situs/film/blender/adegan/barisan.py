"""Ratusan alarm berdiri patuh, lalu menunduk serentak saat disuruh diam. Hanya satu yang tetap tegak."""

import bpy
from mathutils import Matrix

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import halus, keluar, lewat, maju, pantul, rekam
from naskah import mulai, saat

RENTANG = (390, 689)
KOLOM, BARIS = 25, 17
SELA = (1.32, 1.75)
BINTANG = (12, 5)
LANTAI = -ponsel.BADAN[1] / 2


def susun():
    tunduk, terang = saat("nurut", "nurut") - 0.06, mulai("enggak")
    contoh = _contoh()
    # Lampu tepi hanya mengenai HP, supaya lantainya tetap hitam pekat.
    pasukan = bpy.data.collections.new("pasukan")
    bpy.context.scene.collection.children.link(pasukan)
    for k in range(KOLOM):
        for r in range(BARIS):
            if (k, r) != BINTANG:
                _prajurit(contoh, k, r, tunduk, pasukan)
    _gugah(terang)
    p.lantai(LANTAI, kasar=0.1)
    x0, y0 = _letak(*BINTANG)
    p.lampu("tepi", (x0, y0 + 16, 6.5), (26, 0.5), 3600, (0.62, 0.84, 1), (x0, y0, 0), hanya=pasukan)
    p.lampu("tepi kiri", (x0 - 17, y0 + 4, 5), (0.5, 22), 2200, (0.7, 0.88, 1), (x0, y0, 0), hanya=pasukan)
    jalan = [
        (13.0, (0.12, -1.75, 0.16)),
        (13.5, (0.05, -1.95, 0.18)),
        (16.0, (-2.6, -6.6, 2.5)),
        (18.3, (-1.4, -4.4, 3.3), lambda n: n),
        (20.4, (x0 - 0.5, y0 - 6.6, 1.5), halus),
        (23.0, (x0 + 0.12, y0 - 2.75, 0.02), halus),
    ]
    p.Kamera(
        RENTANG,
        lambda t: lewat(t, *jalan),
        lambda t: lewat(t, (13.0, (0, 0, 0.16)), (13.5, (0, 0, 0.14)), (16.0, (0.3, 7.0, -0.4)), (18.3, (x0, y0 + 1.5, -0.3)), (20.4, (x0, y0, -0.05)), (23.0, (x0, y0, 0.0))),
        lambda t: lewat(t, (13, 44), (13.5, 44), (16, 30), (20.4, 40), (23, 52)),
        lambda t: lewat(t, (13, 0.9), (20.4, 0.6), (23, 0.5)),
        lambda t: lewat(t, (13.5, (0, 0, 0)), (16.0, (x0, y0, 0))),
    )


def _letak(k, r):
    return ((k - (KOLOM - 1) / 2) * SELA[0] + (r % 2) * SELA[0] / 2, r * SELA[1])


def _contoh():
    """Satu HP ringan yang dipakai bersama. Porosnya di kaki, supaya bisa menunduk."""
    layar = b.layar("layar barisan", "layar/biasa_0500.jpg")
    inti = layar.node_tree.nodes["Principled BSDF"]
    # Terang layar setiap HP dibaca dari warna objeknya.
    objek = b.simpul(layar, "ShaderNodeObjectInfo")
    b.sambung(layar, objek.outputs["Color"], inti.inputs["Emission Strength"])
    pusat = ponsel.buat(layar, rinci=False)
    bagian = []
    for benda in list(pusat.children):
        jala = ponsel.padatkan(benda)
        jala.transform(Matrix.Translation((0, 0, -LANTAI)) @ benda.matrix_basis)
        bagian.append((jala, benda.name.startswith("layar")))
        bpy.data.objects.remove(benda)
    bpy.data.objects.remove(pusat)
    return bagian


def _prajurit(contoh, k, r, tunduk, pasukan):
    x, y = _letak(k, r)
    x0, y0 = _letak(*BINTANG)
    kaki = pemain.kosong("kaki", (x, y, LANTAI))
    # Perintahnya merambat dari depan ke belakang seperti gelombang.
    mulai_tunduk = tunduk + 0.075 * r + 0.02 * abs(k - BINTANG[0])
    sudut = lambda t: 0.62 * pantul(maju(t, mulai_tunduk, mulai_tunduk + 1.1), 1.3, 5)
    rekam(kaki, "rotation_euler", sudut, RENTANG, 0)
    for jala, berlayar in contoh:
        benda = bpy.data.objects.new("prajurit", jala)
        pasukan.objects.link(benda)
        benda.parent = kaki
        if berlayar:
            padam = lambda t: 1.6 * (1 - maju(t, mulai_tunduk + 0.05, mulai_tunduk + 0.12))
            rekam(benda, "color", lambda t: (padam(t),) * 3 + (1,), RENTANG)


def _gugah(terang):
    x0, y0 = _letak(*BINTANG)
    tunduk = saat("nurut", "nurut") + 0.35
    layar = pemain.layar_berganti("gugah", lambda t: "goyang_0" if t > terang - 0.4 else "biasa_0500", RENTANG)
    kuat = lambda t: 1.6 * (1 - maju(t, tunduk, tunduk + 0.06)) if t < terang - 0.4 else lewat(t, (terang, 0), (terang + 0.2, 1.9, keluar), (terang + 1.2, 1.5))
    pemain.nyala(layar, kuat, RENTANG)
    hp = ponsel.buat(layar)
    hp.location = (x0, y0, 0)
    ledak = saat("enggak", "enggak")
    fajar = p.lampu("fajar", (x0, y0 + 0.9, 0.2), (1.6, 2.2), 0, b.JINGGA, (x0, y0 + 9, -0.6), bentuk="ELLIPSE")
    rekam(fajar.data, "energy", lambda t: lewat(t, (terang, 0), (terang + 0.3, 60, keluar), (ledak, 60), (ledak + 0.35, 900, keluar), (23, 700)), RENTANG)
    depan = p.lampu("pantul", (x0, y0 - 1.6, 1.4), (1.2, 0.3), 0, b.FAJAR, (x0, y0 - 5, LANTAI))
    rekam(depan.data, "energy", lambda t: lewat(t, (ledak, 0), (ledak + 0.35, 240, keluar), (23, 180)), RENTANG)
