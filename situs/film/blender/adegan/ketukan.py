"""Kota batang getar. Gelombangnya memancar dari HP di setiap ketukan."""
import math

import bpy

import bahan as b
import panggung as p
import pemain
import ponsel
from gerak import goyah, keluar, lewat, rekam
from naskah import saat

RENTANG = (990, 1169)
SISI = 33
SELA = 0.42
KETUK = 0.5


def _gelombang(jarak, t, rasa):
    """Tinggi batang: setiap ketukan musik melempar cincin yang melebar dari tengah."""
    tinggi = 0.0
    for k in range(-3, 13):
        lahir = 33.0 + k * KETUK
        umur = t - lahir
        if 0 <= umur < 2.6:
            jauh = umur * 4.6
            besar = 0.55 if k % 2 else 0.95
            tinggi += besar * math.exp(-(((jarak - jauh) / 0.55) ** 2)) * math.exp(-umur * 0.75)
    ledak = t - rasa
    if ledak > 0:
        tinggi += 2.6 * math.exp(-(((jarak - ledak * 6.5) / 0.9) ** 2)) * math.exp(-ledak * 0.7)
    return tinggi


def susun():
    rasa = saat("rasain", "rasain")
    logam = b.logam((0.03, 0.045, 0.05), 0.3)
    contoh = ponsel.lempeng("batang", (0.27, 0.27, 0.05), 1.0, 0, logam, 0.018)
    ujung = ponsel.lempeng("ujung", (0.262, 0.262, 0.048), 0.02, 0, _bara(), 0.006)
    jala = [ponsel.padatkan(satu) for satu in (contoh, ujung)]
    for satu in (contoh, ujung):
        bpy.data.objects.remove(satu)
    for i in range(SISI):
        for j in range(SISI):
            x, y = (i - SISI // 2) * SELA, (j - SISI // 2) * SELA
            jarak = math.hypot(x, y)
            if jarak < 0.8:
                continue
            _batang(*jala, x, y, jarak, rasa)
    _hp(rasa)
    p.lantai(-1.0, (0, 0, 0), 0.5, kilap=0.05)
    p.lampu("tepi", (0, 11, 5), (16, 0.6), 1300, (0.6, 0.85, 1), (0, 0, 0))
    p.lampu("kiri", (-10, -1, 4.5), (0.5, 12), 620, (0.7, 0.9, 1), (0, 0, 0))
    p.lampu("kanan", (10, 1, 3.5), (0.5, 12), 520, b.FAJAR, (0, 0, 0))
    getar = lambda t: 0.05 * math.exp(-max(0, t - rasa) * 3.2) * (t > rasa)
    putar = lambda t: lewat(t, (33, -1.05), (rasa, -0.2), (39, 0.28))
    jauh = lambda t: lewat(t, (33, 4.6), (35, 5.6), (rasa - 0.1, 4.0), (rasa + 0.5, 6.3, keluar), (39, 6.7))
    p.Kamera(
        RENTANG,
        lambda t: (jauh(t) * math.sin(putar(t)) + getar(t) * math.sin(t * 97), -jauh(t) * math.cos(putar(t)), lewat(t, (33, 0.5), (rasa - 0.1, 1.5), (rasa + 0.5, 2.5, keluar), (39, 2.9)) + getar(t) * math.sin(t * 83) + goyah(t, 3, 0.02)),
        lambda t: (0, 0, lewat(t, (33, 0.1), (rasa, 0.45), (39, 0.3)) + getar(t) * math.sin(t * 71)),
        lambda t: lewat(t, (33, 30), (rasa, 40), (39, 36)), 0.9, (0, -0.2, 0.4),
    )


def _bara():
    """Ujung batang menyala sesuai tingginya, dibaca dari warna objek."""
    bahan = b.menyala("bara", b.JINGGA, 1)
    objek = b.simpul(bahan, "ShaderNodeObjectInfo")
    b.sambung(bahan, objek.outputs["Alpha"], bahan.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"])
    return bahan


def _batang(contoh, ujung, x, y, jarak, rasa):
    tinggi = lambda t: 0.10 + _gelombang(jarak, t, rasa)
    for asal in (contoh, ujung):
        benda = bpy.data.objects.new("batang", asal)
        bpy.context.scene.collection.objects.link(benda)
        benda.rotation_euler = (math.pi / 2, 0, 0)
        if asal is contoh:
            benda.location = (x, y, -1.0)
            rekam(benda, "scale", lambda t: (1, tinggi(t), 1), RENTANG)
        else:
            rekam(benda, "location", lambda t: (x, y, -1.0 + tinggi(t)), RENTANG)
            rekam(benda, "color", lambda t: (1, 1, 1, 0.03 + 6.0 * min(1.4, tinggi(t) - 0.10) ** 1.3), RENTANG)


def _hp(rasa):
    layar = b.layar("layar", "layar/goyang_0.jpg")
    hp = ponsel.buat(layar)
    ketuk = lambda t: math.exp(-((t - 33.0) % KETUK) * 9)
    pemain.nyala(layar, lambda t: 1.4 + 0.5 * ketuk(t), RENTANG)
    kuat = lambda t: 0.007 * ketuk(t) + 0.03 * math.exp(-max(0, t - rasa) * 1.6) * (t > rasa)
    rekam(hp, "location", lambda t: (kuat(t) * math.sin(t * 181), 0, 0.42 + 0.05 * ketuk(t) + lewat(t, (rasa - 0.08, 0.0), (rasa + 0.22, 1.15, keluar), (rasa + 1.5, 0.3))), RENTANG)
    rekam(hp, "rotation_euler", lambda t: (0.04, kuat(t) * 2 * math.sin(t * 167), lewat(t, (33, -0.75), (39, 0.22))), RENTANG)
