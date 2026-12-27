"""Musik film, 120 ketukan per menit di D. Setiap pergantian adegan jatuh tepat di ketukan."""
import numpy as np

from naskah import AKHIR, mulai, saat
from sintesis import (LAJU, bantal, dasar, gemakan, jentik, kocok, petik, piano, ruang, saring,
                      tambah, tendang)

KETUK = 0.5
D, BM, G, A = (38, [54, 57, 62, 66]), (35, [54, 59, 62, 66]), (43, [55, 59, 62, 66]), (45, [52, 57, 61, 64])
DM, BES = (38, [53, 57, 62, 65]), (34, [53, 58, 62, 65])
NAMA_LAPIS = ("bantal", "petik", "piano", "dasar", "drum", "atas")


class Papan:
    """Menampung semua lapis bunyi dan mencatat letak setiap tendangan drum."""

    def __init__(self):
        self.n = int((AKHIR + 0.5) * LAJU)
        self.lapis = {nama: np.zeros((self.n, 2)) for nama in NAMA_LAPIS}
        self.tendangan = []

    def taruh(self, lapis, isi, pada, kuat=1.0):
        tambah(self.lapis[lapis], isi, pada, kuat)

    def akor(self, pada, lama, akor, kuat=0.3, terang=1400, naik=0.15, turun=0.5, oktaf=0):
        pokok, isi = akor
        for midi in isi:
            self.taruh("bantal", bantal(midi + oktaf, lama + turun * 0.6, terang, naik, turun), pada, kuat)
        self.taruh("bantal", bantal(pokok, lama + turun * 0.6, 460, naik, turun), pada, kuat * 0.7)

    def pukul(self, pada, kuat=1.0):
        self.taruh("drum", tendang(kuat), pada)
        if kuat > 0.5:
            self.tendangan.append(pada)

    def alur(self, awal, akhir, tendang_di=(0, 1, 2, 3), jentik_di=(1, 3), kocok_per=2, kuat=1.0):
        """Pola drum per birama. Angkanya letak ketukan di dalam birama."""
        for i in range(round((akhir - awal) / KETUK)):
            pada, letak = awal + i * KETUK, i % 4
            for satu in tendang_di:
                if int(satu) == letak:
                    self.pukul(pada + (satu % 1) * KETUK, 0.95 * kuat)
            if letak in jentik_di:
                self.taruh("drum", jentik(0.95 * kuat, 0.1), pada)
                self.taruh("drum", jentik(0.5 * kuat, -0.25), pada + 0.012)
            for k in range(kocok_per):
                self.taruh("drum", kocok((0.75 if k else 0.45) * kuat, 0.35 * (-1) ** k), pada + k * KETUK / kocok_per)

    def denyut_bas(self, awal, akhir, pokok, per=2, kuat=0.7):
        for i in range(round((akhir - awal) / KETUK * per)):
            if per > 1 and i % per == 0:
                continue
            self.taruh("dasar", dasar(pokok, KETUK / per * 0.86, kuat), awal + i * KETUK / per)

    def rantai(self, awal, akhir, akor, per=4, kuat=0.4, oktaf=12, menanjak=0.0):
        """Petikan beruntun yang memutari akor."""
        nada = akor[1]
        jumlah = round((akhir - awal) / KETUK * per)
        for i in range(jumlah):
            midi = nada[(0, 2, 1, 3, 2, 0, 3, 1)[i % 8] % len(nada)] + oktaf + (12 if i % 8 == 6 else 0)
            tenaga = kuat * (1.15 if i % per == 0 else 0.75) * (1 + menanjak * i / max(1, jumlah))
            self.taruh("petik", petik(midi, 1.1, tenaga, 0.55 * (-1) ** i), awal + i * KETUK / per)

    def campur(self):
        aula, kamar = ruang(3.4, 3800), ruang(1.2, 5600, benih=9)
        # Bantalan menunduk sesaat di setiap tendangan, supaya iramanya terasa bernapas.
        t = np.arange(self.n) / LAJU
        tunduk = np.ones(self.n)
        for pada in self.tendangan:
            a = int(pada * LAJU)
            u = t[a : a + int(0.36 * LAJU)] - pada
            tunduk[a : a + len(u)] = np.minimum(tunduk[a : a + len(u)], 0.35 + 0.65 * (u / 0.36) ** 1.2)
        tunduk = tunduk[:, None]
        lapis = self.lapis
        hasil = (
            gemakan(lapis["bantal"], 0.34, aula) * 0.66 * tunduk
            + gemakan(lapis["petik"], 0.26, aula) * 0.72 * (0.5 + 0.5 * tunduk)
            + gemakan(lapis["piano"], 0.45, aula) * 0.66
            + lapis["dasar"] * 0.6 * tunduk
            + gemakan(lapis["drum"], 0.1, kamar) * 0.95
            + gemakan(lapis["atas"], 0.6, aula) * 0.42
        )
        return saring(hasil, 28, "highpass")[: int(AKHIR * LAJU)]


def gubah():
    papan = Papan()
    for bagian in (_gelap, _barisan, _judul, _atur, _ketukan, _goyang, _jalan, _cek, _mati, _janji, _penutup):
        bagian(papan)
    return papan.campur()


def _gelap(p):
    padam = saat("matiin", "matiin") + 0.2
    for midi, kuat in ((26, 0.3), (38, 0.22), (45, 0.12), (51, 0.05)):
        p.taruh("bantal", bantal(midi, padam + 0.3, 520, 2.0, 0.12), 0.1, kuat)
    for i in range(7):
        p.taruh("piano", piano(62 if i % 2 else 57, 3.0, 0.16, 0.3 * (-1) ** i), 0.5 + i)
    p.taruh("piano", piano(65, 4.5, 0.4, 0.1), 1.6)
    p.taruh("piano", piano(64, 4.5, 0.36, -0.1), 3.6)
    # Setiap alarm baru menambah satu nada, sampai semuanya padam.
    p.taruh("bantal", bantal(38, 2.7, 700, 0.1, 0.1), 7.0, 0.32)
    for i, midi in enumerate((62, 64, 65, 67, 69, 70, 72)):
        p.taruh("petik", petik(midi, 1.2, 0.5, -0.6 + i * 0.2), 7.1 + i * 0.125)
        p.taruh("dasar", dasar(26, 0.1, 0.5), 7.1 + i * 0.125)
    # Siang: piano telanjang yang sumbang.
    for i, midi in enumerate((50, 57, 61, 62, 68)):
        p.taruh("piano", piano(midi, 4, 0.42, -0.4 + 0.2 * i), 10.0 + i * 0.012)
    p.taruh("piano", piano(61, 3, 0.3, 0.2), 11.5)


def _barisan(p):
    nurut, terang, enggak = saat("nurut", "nurut"), mulai("enggak"), saat("enggak", "enggak")
    for pada, akor, terang_nada in ((13.0, DM, 620), (15.0, BES, 760), (17.0, (43, [55, 58, 62, 67]), 1000)):
        p.akor(pada, min(2.0, nurut - 0.12 - pada), akor, 0.32, terang_nada, 0.5, 0.25)
    for i in range(11):
        p.pukul(13.0 + i * KETUK, 0.42 + 0.03 * i)
        p.taruh("drum", kocok(0.3 + 0.03 * i, 0.4 * (-1) ** i), 13.25 + i * KETUK)
    p.taruh("bantal", bantal(26, terang - nurut + 0.3, 380, 0.4, 0.3), nurut + 0.1, 0.34)
    p.akor(terang, 23 - terang, (38, [50, 57, 62, 66, 69]), 0.3, 900, 1.1, 0.3)
    for i, midi in enumerate((62, 66, 69, 74)):
        p.taruh("piano", piano(midi, 4, 0.5, -0.3 + 0.2 * i), enggak + i * 0.03)


def _judul(p):
    for i, pada in enumerate((23.0, 23.5)):
        p.pukul(pada, 1.0)
        p.akor(pada, 0.34, (D, A)[i], 0.42, 2400, 0.01, 0.1)
    for pada, akor in ((24.0, D), (26.0, BM)):
        p.akor(pada, 2.0, akor, 0.46, 2700, 0.02, 0.5)
        p.akor(pada, 2.0, akor, 0.16, 3600, 0.02, 0.5, oktaf=12)
        p.denyut_bas(pada, pada + 2, akor[0], 2, 0.85)
        p.rantai(pada, pada + 2, akor, 4, 0.42)
    p.alur(24.0, 28.0)


def _atur(p):
    for pada, akor in ((28.0, G), (30.0, A), (32.0, A)):
        lama = min(2.0, 33.0 - pada)
        p.akor(pada, lama, akor, 0.17, 1100, 0.05, 0.4)
        p.denyut_bas(pada, pada + lama, akor[0], 2, 0.6)
        p.rantai(pada, pada + lama, akor, 2, 0.5, 12)
    p.alur(28.0, 32.5, (0, 2.5), (1, 3), 4, 0.62)


def _ketukan(p):
    rasa = saat("rasain", "rasain")
    for pada, akor in ((33.0, BM), (35.0, G)):
        lama = min(2.0, rasa - 0.12 - pada)
        p.akor(pada, lama, akor, 0.24, 1300, 0.02, 0.2)
        p.denyut_bas(pada, pada + lama, akor[0], 2, 0.9)
    p.alur(33.0, 36.5, (0, 1, 2, 3), (), 4, 0.9)
    p.akor(37.0, 2.2, D, 0.5, 2900, 0.02, 0.8)
    p.akor(37.0, 2.2, D, 0.18, 3800, 0.02, 0.8, oktaf=12)
    p.denyut_bas(37.0, 39.0, 38, 2, 1.0)
    p.rantai(37.0, 39.0, D, 4, 0.5)
    p.alur(37.0, 39.0, (0, 1, 2, 3, 3.5), (1, 3), 4, 1.0)


def _goyang(p):
    p.taruh("bantal", bantal(26, 3.2, 420, 0.4, 0.2), 39.0, 0.34)
    p.akor(39.5, 2.8, (38, [57, 62, 66]), 0.16, 700, 1.2, 0.3)
    # Goyangan: iramanya dua kali lebih rapat dan terus menanjak.
    for pada, akor in ((42.5, BM), (44.5, A)):
        lama = min(2.0, 46.0 - pada)
        p.akor(pada, lama, akor, 0.32 + 0.04 * (pada > 43), 1900 + 900 * (pada > 43), 0.02, 0.1)
        p.denyut_bas(pada, pada + lama, akor[0], 4, 0.8)
        p.rantai(pada, pada + lama, akor, 4, 0.5, 12 if pada < 43 else 24, 0.5)
    p.alur(42.5, 45.5, (0, 1, 2, 3), (1, 3), 4, 1.0)
    for i in range(8):
        p.taruh("drum", jentik(0.35 + 0.09 * i, 0.2 * (-1) ** i), 45.5 + i * KETUK / 8)
    eits, geleng = mulai("belum"), saat("belum", "belum")
    for pada, midi in ((eits, 66), (eits + 0.1, 73), (geleng, 64), (geleng + 0.1, 71)):
        p.taruh("petik", petik(midi + 12, 1.2, 0.75, 0.3), pada)


def _jalan(p):
    p.akor(49.0, 2.0, G, 0.22, 900, 0.5, 0.5)
    for pada, akor, kuat in ((51.0, BM, 0.26), (53.0, G, 0.36)):
        p.akor(pada, 2.0, akor, kuat, 1100 + 3500 * (kuat - 0.26), 0.05, 0.5)
        p.denyut_bas(pada, pada + 2, akor[0], 2, 0.8)
        p.rantai(pada, pada + 2, akor, 4, 0.32 + kuat * 0.4, 12, 0.3)
    p.alur(51.0, 53.0, (0, 2), (), 2, 0.7)
    p.alur(53.0, 55.0, (0, 1, 2, 3), (1, 3), 4, 0.9)
    for oktaf, kuat in ((0, 0.5), (12, 0.24)):
        p.akor(55.0, 2.6, (38, [57, 62, 66, 69]), kuat, 3200, 0.02, 1.2, oktaf)
    p.denyut_bas(55.0, 57.0, 38, 2, 0.95)
    p.rantai(55.0, 57.0, D, 4, 0.55, 24)
    p.alur(55.0, 57.0, (0, 1, 2, 3), (1, 3), 4, 1.0)


def _cek(p):
    p.akor(57.8, 1.7, A, 0.2, 1500, 0.1, 0.4)
    p.rantai(58.0, 59.5, A, 4, 0.36, 24, 0.4)
    p.taruh("bantal", bantal(43, 3.0, 520, 0.6, 0.6), 60.7, 0.2)
    for pada, midi in ((60.7, 78), (61.5, 73), (62.1, 74), (62.6, 76), (63.1, 81)):
        p.taruh("piano", piano(midi, 3.5, 0.42, 0.2), pada)
    # Volume surut bersama musiknya, lalu melonjak.
    naik = saat("volume", "naik")
    for i, midi in enumerate((69, 66, 62, 57, 54)):
        p.taruh("petik", petik(midi, 0.9, 0.6 - 0.08 * i, 0.3), 63.75 + i * 0.2)
    p.akor(naik, 66 - naik, D, 0.42, 2800, 0.02, 0.2)
    p.pukul(naik, 1.0)
    p.alur(65.0, 66.0, (0, 1), (1,), 4, 0.9)


def _mati(p):
    tekan, hidup, ledak = saat("mati", "dimatiin"), saat("mati", "nyala"), saat("mati", "lanjut")
    p.akor(66.0, tekan - 66.0, BM, 0.24, 1100, 0.02, 0.04)
    p.denyut_bas(66.0, tekan, 35, 2, 0.7)
    for pada in (hidup - 0.62, hidup - 0.44, hidup + 0.18, hidup + 0.36):
        p.pukul(pada, 0.4)
    p.akor(ledak, 70 - ledak, G, 0.5, 2900, 0.01, 0.3)
    p.akor(ledak, 70 - ledak, G, 0.18, 3800, 0.01, 0.3, oktaf=12)
    p.alur(69.0, 70.0, (0, 1), (1,), 4, 1.0)
    p.denyut_bas(69.0, 70.0, 43, 2, 0.9)


def _janji(p):
    for pada, akor, oktaf in ((70.0, BM, 0), (71.0, G, 0), (72.0, D, 12)):
        lama = 1.5 if akor is D else 1.0
        p.akor(pada, lama - 0.15, akor, 0.48, 3000, 0.01, 0.2)
        p.akor(pada, lama - 0.15, akor, 0.2, 3800, 0.01, 0.2, oktaf=12)
        p.denyut_bas(pada, pada + lama, akor[0], 4, 0.8)
        p.rantai(pada, pada + lama, akor, 4, 0.45, 12 + oktaf)
        p.alur(pada, pada + lama, (0, 1), (1,), 4, 1.0)


def _penutup(p):
    for pada, lama, akor in ((74.0, 2.0, (38, [50, 57, 62, 66, 69])), (76.0, 2.0, (43, [55, 59, 62, 66, 71])), (78.0, 4.0, (38, [50, 57, 62, 66, 69, 76]))):
        ujung = pada == 78.0
        p.akor(pada, lama, akor, 0.34, 2400, 0.08, 2.6 if ujung else 0.6)
        p.taruh("dasar", dasar(akor[0] - 12 * ujung, min(lama, 3.2), 0.75), pada)
        p.pukul(pada, 0.9)
        for i, midi in enumerate(akor[1]):
            p.taruh("piano", piano(midi + 12 * (i > 3), 5.0, 0.55, -0.4 + i * 0.16), pada + i * 0.03)
    for i in range(18):
        midi = [74, 78, 81, 86, 85, 81, 78, 76][i % 8] + (12 if i % 5 == 3 else 0)
        p.taruh("atas", petik(midi, 2, 0.36 * (1 - i / 24), 0.7 * (-1) ** i), 74.0 + i * KETUK / 2)
