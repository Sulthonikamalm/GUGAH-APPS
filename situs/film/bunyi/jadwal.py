"""Kapan setiap efek suara berbunyi. Waktunya dibaca dari narator dan angka yang sama dengan gambarnya."""
from naskah import mulai, saat

# Angka-angka ini harus sama dengan yang ada di `blender/adegan`.
GOYANG = (42.5, 46.0)
JALAN = (50.95, 56.5, 1.3)
TAHAN = (62.05, 63.15)


def jadwal():
    """Daftar (nama efek, detik, kuat, lama). Lama nol berarti panjang bawaan efeknya."""
    daftar = []
    bunyi = lambda nama, pada, kuat=1.0, lama=0.0: daftar.append((nama, pada, kuat, lama))
    _gelap(bunyi)
    _judul(bunyi)
    _atur(bunyi)
    _bangun(bunyi)
    _akali(bunyi)
    _penutup(bunyi)
    return daftar


def _gelap(bunyi):
    tekan, padam = saat("matiin", "matiin") + 0.12, saat("lagi", "matiin")
    bunyi("kilau", 0.3, 0.7)
    bunyi("ketuk", mulai("pagi") - 0.05, 0.5)
    bunyi("getar", 4.0, 0.9, tekan - 4.0)
    bunyi("biasa", 4.0, 0.55, tekan - 4.0)
    bunyi("ketuk", tekan)
    bunyi("padam", tekan + 0.12, 0.8)
    for i in range(7):
        bunyi("getar", mulai("lagi") - 0.1 + i * 0.125, 0.5, 0.12)
        bunyi("padam", padam + 0.12 + i * 0.105, 0.35)
        bunyi("ketuk", padam + 0.1 + i * 0.105, 0.6)
    bunyi("naik", 8.15, 0.8)
    bunyi("silau", 10.0)
    bunyi("sapu", 9.95, 1.0)
    # Jam berlari dari lima pagi, lalu berhenti dengan hantaman.
    bunyi("malam", 9.9, 1.2, 1.5)
    bunyi("pukul", 11.45, 1.0)
    nurut = saat("nurut", "nurut")
    bunyi("dentum", 13.0, 0.5)
    bunyi("gemuruh", 13.4, 0.9, 2.9)
    bunyi("dentum", nurut + 0.05, 1.0)
    for i in range(16):
        bunyi("tunduk", nurut + 0.12 + i * 0.075, 1.0 - i * 0.045)
        bunyi("padam", nurut + i * 0.075, 0.3)


def _judul(bunyi):
    bunyi("muncul", mulai("enggak"), 0.8)
    bunyi("dentum", saat("enggak", "enggak") + 0.02, 0.9)
    bunyi("naik", 22.1, 1.0)
    bunyi("pukul", 23.0, 0.7)
    bunyi("pukul", 23.5, 0.7)
    bunyi("sapu", 22.9, 0.7)
    bunyi("dentum", 24.0, 1.2)
    bunyi("kilau", 24.0, 1.0)
    bunyi("sapu", 25.5, 0.9)


def _atur(bunyi):
    bunyi("sapu", 27.85, 0.8)
    for i in range(3):
        bunyi("gerigi", 28.38 + i * 0.09, 1.0)
    for i in range(11):
        bunyi("gerigi", 28.68 + i * 0.066, 0.9)
    bunyi("sapu", 29.6, 0.5)
    for i in range(5):
        bunyi("tetes", 29.9 + i * 0.13, 0.7 + 0.08 * i)
    bunyi("ketuk", 31.2, 0.9)
    bunyi("muncul", 31.25, 0.7)
    bunyi("ketuk", 31.95, 1.0)
    rasa = saat("rasain", "rasain")
    bunyi("genderang", 33.0, 0.8, rasa - 0.15 - 33.0)
    for i in range(8):
        bunyi("getar", 33.0 + i * 0.5, 0.8, 0.22)
    bunyi("naik", rasa - 1.95, 0.9)
    bunyi("dentum", rasa, 1.3)
    bunyi("getar", rasa, 1.0, 1.4)


def _bangun(bunyi):
    pagi = mulai("pagi2")
    bunyi("muncul", pagi, 0.7)
    bunyi("dering", 40.5, 0.5, 5.4)
    bunyi("getar", 40.5, 0.6, 1.9)
    awal, henti = GOYANG
    bunyi("neon", awal - 0.04, 0.9)
    for i in range(20):
        bunyi("ayun", awal + (i + 0.35) * (henti - awal) / 20, 0.75 if i % 2 else 1.0)
        bunyi("klik", awal + (i + 1) * (henti - awal) / 20, 0.5)
    bunyi("pukul", henti, 0.8)
    bunyi("sah", henti + 0.02, 0.8)
    bunyi("muncul", mulai("belum"), 0.8)
    bunyi("muncul", saat("belum", "belum"), 0.7)
    bunyi("neon", saat("belum", "belum"), 1.0)
    bunyi("neon", saat("belum", "belum") + 0.14, 0.7)
    turun = mulai("kasur") + 0.72
    bunyi("sapu", turun - 0.15, 0.6)
    bunyi("langkah", turun + 0.42, 1.5)
    mula, sampai, pangkat = JALAN
    for i in range(1, 31):
        pada = mula + (sampai - mula) * (i / 30) ** (1 / pangkat)
        bunyi("langkah", pada, 0.7 + 0.3 * (i % 2))
        bunyi("ubin", pada, 0.4 + 0.6 * i / 30, 0.0)
    bunyi("naik", 53.1, 0.8)
    bunyi("dentum", 55.0, 1.0)
    bunyi("kilau", 55.0, 1.0)
    bunyi("malam", 57.9, 0.9, 1.4)
    bunyi("sapu", saat("balik", "balik") - 0.25, 0.8)
    bunyi("tanya", mulai("masih") - 0.05, 0.7)


def _akali(bunyi):
    awal, lepas = TAHAN
    bunyi("ketuk", awal)
    bunyi("tahan", awal, 0.8, lepas - awal)
    for i in range(20):
        bunyi("gerigi", awal + (lepas - awal - 0.05) * i / 20, 0.4 + 0.03 * i)
    bunyi("jawab", lepas, 0.8)
    for i in range(5):
        bunyi("klik", 63.75 + i * 0.2)
    naik = saat("volume", "naik")
    bunyi("turun", 63.75, 0.6, 0.95)
    bunyi("naikcepat", naik - 0.02, 1.0)
    bunyi("dering", naik, 0.55, saat("mati", "dimatiin") + 0.1 - naik)
    tekan, ledak = saat("mati", "dimatiin") + 0.05, saat("mati", "lanjut")
    bunyi("klik", tekan)
    bunyi("padam", tekan + 0.06, 1.3)
    bunyi("kilau", saat("mati", "nyala"), 0.35)
    bunyi("dentum", ledak, 1.3)
    bunyi("sapu", ledak - 0.4, 0.9)
    bunyi("dering", ledak, 0.5, 70 - ledak)
    bunyi("getar", ledak, 0.7, 70 - ledak)


def _penutup(bunyi):
    for pada in (70.0, 71.0):
        bunyi("sapu", pada - 0.36, 0.7)
        bunyi("pukul", pada, 0.8)
    bunyi("dentum", 72.0, 1.2)
    bunyi("kilau", 72.0, 1.0)
    bunyi("naik", 72.1, 0.5)
    bunyi("sapu", 73.4, 0.6)
    bunyi("kilau", 74.0, 0.8)
    geser = mulai("bangun") - 0.15
    bunyi("sapu", geser - 0.1, 0.5)
    for i, tunda in enumerate((0.45, 0.95, 1.9)):
        bunyi("muncul", geser + tunda, 0.45 + 0.1 * i)
