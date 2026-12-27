"""Alat musik dan ruang gema buatan sendiri, jadi tidak ada rekaman berhak cipta di film ini."""
import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

LAJU = 48_000
_acak = np.random.default_rng(20)


def waktu(detik):
    return np.arange(int(detik * LAJU)) / LAJU


def nada(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def saring(isi, batas, jenis="lowpass", tingkat=2):
    batas = np.clip(np.atleast_1d(batas), 20, LAJU * 0.45)
    sos = butter(tingkat, batas if len(batas) > 1 else batas[0], jenis, fs=LAJU, output="sos")
    return sosfilt(sos, isi, axis=0)


def derau(detik):
    return _acak.standard_normal(int(detik * LAJU))


def selubung(n, naik, turun):
    """Naik lalu turun halus, dalam detik."""
    e = np.ones(n)
    a, b = min(n, int(naik * LAJU)), min(n, int(turun * LAJU))
    if a:
        e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    if b:
        e[-b:] *= np.cos(np.linspace(0, np.pi / 2, b)) ** 2
    return e


def lebar(mono, geser=0.0):
    """Menempatkan suara mono di antara telinga kiri (-1) dan kanan (1)."""
    sudut = (geser + 1) * np.pi / 4
    return np.stack([mono * np.cos(sudut), mono * np.sin(sudut)], 1)


def bantal(midi, detik, terang=1400, naik=0.9, turun=1.4):
    """Bunyi hangat dari banyak gelombang yang sedikit sumbang, untuk akor panjang."""
    t = waktu(detik)
    hasil = np.zeros((len(t), 2))
    for i, sumbang in enumerate(np.linspace(-9, 9, 7)):
        f = nada(midi) * 2 ** (sumbang / 1200)
        fase = _acak.uniform(0, 1)
        goyang = 0.0009 * np.sin(2 * np.pi * (0.13 + 0.05 * i) * t + i)
        putaran = f * t * (1 + goyang) + fase
        hasil += lebar(2 * (putaran % 1) - 1, (i - 3) / 3.4)
    dasar = np.sin(2 * np.pi * nada(midi) * t)[:, None]
    hasil = saring(hasil, terang, tingkat=2) * 0.16 + dasar * 0.22
    return hasil * selubung(len(t), naik, turun)[:, None]


def petik(midi, detik=1.6, kuat=1.0, geser=0.0):
    """Petikan kayu bernada bulat, seperti marimba dan kalimba."""
    t = waktu(detik)
    f = nada(midi)
    badan = np.sin(2 * np.pi * f * t) * np.exp(-t * 3.6)
    atas = np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 15) * 0.3
    kilau = np.sin(2 * np.pi * f * 9.2 * t) * np.exp(-t * 42) * 0.11
    palu = saring(derau(detik), [900, 5200], "bandpass") * np.exp(-t * 170) * 0.22
    return lebar((badan + atas + kilau + palu) * kuat, geser)


def piano(midi, detik=4.0, kuat=1.0, geser=0.0):
    """Piano lembut berlapis kain: harmonik yang sedikit meregang dan meluruh sendiri-sendiri."""
    t = waktu(detik)
    f = nada(midi)
    hasil = np.zeros((len(t), 2))
    for n in range(1, 11):
        fn = f * n * np.sqrt(1 + 0.00042 * n * n)
        if fn > 9000:
            break
        tenaga = np.exp(-0.52 * (n - 1)) * (0.6 + 0.4 * kuat ** 0.5)
        luruh = np.exp(-t * (0.72 + 0.34 * n)) * 0.75 + np.exp(-t * (2.6 + n)) * 0.25
        for sisi, sumbang in ((-0.45, 0.9996), (0.45, 1.0004)):
            hasil += lebar(np.sin(2 * np.pi * fn * sumbang * t + n) * luruh * tenaga * 0.3, geser + sisi * 0.5)
    palu = saring(derau(detik), [180, 1500], "bandpass") * np.exp(-t * 85) * 0.1
    return (hasil + lebar(palu, geser)) * selubung(len(t), 0.003, 0.25)[:, None] * kuat


def dasar(midi, detik, kuat=1.0):
    """Bas dalam yang terasa di dada."""
    t = waktu(detik)
    f = nada(midi)
    gerigi = saring(2 * ((f * t) % 1) - 1, 260) * 0.35
    isi = np.sin(2 * np.pi * f * t) * 0.8 + gerigi + np.sin(4 * np.pi * f * t) * 0.12
    return lebar(np.tanh(isi * 1.3) * selubung(len(t), 0.012, min(0.12, detik / 3)) * kuat)


def tendang(kuat=1.0):
    t = waktu(0.42)
    f = 44 + 96 * np.exp(-t * 34)
    badan = np.sin(2 * np.pi * np.cumsum(f) / LAJU) * np.exp(-t * 8.5)
    klik = saring(derau(0.42), [1200, 6000], "bandpass") * np.exp(-t * 260) * 0.2
    return lebar(np.tanh((badan + klik) * 1.6) * kuat * 0.8)


def jentik(kuat=1.0, geser=0.0):
    """Jentikan jari berlapis derau halus."""
    t = waktu(0.3)
    isi = saring(derau(0.3), [1500, 7800], "bandpass")
    bentuk = sum(np.where(t > d, np.exp(-(t - d) * 85), 0) for d in (0, 0.011, 0.023))
    return lebar(isi * bentuk * kuat * 0.42, geser)


def kocok(kuat=1.0, geser=0.0):
    t = waktu(0.12)
    return lebar(saring(derau(0.12), 7000, "highpass") * np.exp(-((t - 0.022) ** 2) / 0.00028) * kuat * 0.2, geser)


def ruang(detik=2.8, redam=4200, benih=5):
    """Gema aula: derau yang meluruh, makin lama makin gelap."""
    acak = np.random.default_rng(benih)
    n = int(detik * LAJU)
    t = np.arange(n) / LAJU
    isi = acak.standard_normal((n, 2)) * np.exp(-t * 6.4 / detik)[:, None]
    gelap = saring(isi, redam)
    campur = np.exp(-t * 2.4)[:, None]
    isi = isi * campur * 0.4 + gelap * (1 - campur * 0.4)
    isi = np.concatenate([np.zeros((int(0.024 * LAJU), 2)), saring(isi, 160, "highpass")])
    return isi / np.sqrt((isi ** 2).sum(0).mean())


def gemakan(isi, basah, balasan=None):
    balasan = ruang() if balasan is None else balasan
    ekor = np.stack([fftconvolve(isi[:, k], balasan[:, k])[: len(isi)] for k in (0, 1)], 1)
    return isi + ekor * basah


def tambah(jalur, isi, pada, kuat=1.0):
    """Menaruh [isi] ke [jalur] pada detik tertentu. Yang melewati ujungnya dipotong."""
    a = int(pada * LAJU)
    if a < 0:
        isi, a = isi[-a:], 0
    b = min(len(jalur), a + len(isi))
    if b > a:
        jalur[a:b] += isi[: b - a] * kuat
