"""Mencampur narator, musik, efek, dan nada asli aplikasi menjadi satu jalur suara film.

Pakai: python campur.py <rekaman narator.mp3> <hasil.wav>
"""
import pathlib
import sys

import librosa
import numpy as np
import soundfile as sf
from scipy.ndimage import maximum_filter1d, uniform_filter1d

SINI = pathlib.Path(__file__).parent
sys.path.insert(0, str(SINI.parent))

import efek
from jadwal import jadwal
from musik import gubah
from naskah import AKHIR, potongan
from sintesis import LAJU, gemakan, lebar, ruang, saring, selubung, tambah

NADA = SINI.parents[2] / "android/app/src/main/assets/nada"
KERAS_AKHIR_DB = -18.5
PUNCAK = 0.84
KERAS = {
    "dentum": 0.42, "pukul": 0.38, "silau": 0.42, "naik": 0.32, "langkah": 0.22, "ayun": 0.3, "getar": 0.3, "gerigi": 0.24,
    "sapu": 0.32, "malam": 0.4, "tahan": 0.28, "tunduk": 0.5, "ubin": 0.16, "kilau": 0.5, "biasa": 0.22, "dering": 0.62, "genderang": 0.85,
}


def muat(berkas):
    isi, _ = librosa.load(berkas, sr=LAJU, mono=True)
    return isi


def rms(isi, batas=0.02):
    keras = np.abs(isi) > batas * np.abs(isi).max()
    return np.sqrt((isi[keras] ** 2).mean())


def narator(berkas, n):
    """Suara dekat dan hangat. Bisikannya tetap lirih, tetapi setiap kata masih jelas."""
    asli = saring(muat(berkas), 70, "highpass")
    asli += saring(asli, [140, 300], "bandpass") * 0.2 + saring(asli, [2800, 6000], "bandpass") * 0.16
    asli *= 0.13 / rms(asli)
    kuat = np.sqrt(uniform_filter1d(asli ** 2, int(0.05 * LAJU)) + 1e-9)
    asli *= np.clip((0.12 / np.maximum(kuat, 0.02)) ** 0.42, 0.6, 1.9)
    jalur = np.zeros((n, 2))
    for dari, sampai, pada in potongan():
        isi = asli[int(dari * LAJU) : int(sampai * LAJU)]
        tambah(jalur, lebar(isi * selubung(len(isi), 0.012, 0.04)) * 1.42, pada)
    return gemakan(jalur, 0.03, ruang(0.8, 5200, 11))


def nada_aplikasi(nama, lama, meredam):
    satu = muat(NADA / f"{nama}.ogg")
    isi = np.tile(satu, int(np.ceil(lama * LAJU / len(satu))))[: int(lama * LAJU)]
    # Kerasnya naik bertahap, sama seperti alarm aslinya.
    if meredam:
        isi = isi * np.minimum(1, 0.45 + 0.55 * np.arange(len(isi)) / (3 * LAJU))
    return gemakan(lebar(isi / rms(isi) * 0.1 * selubung(len(isi), 0.01, 0.12)), 0.08)


def batasi(isi):
    """Menahan puncak tanpa mengubah warna suaranya, dengan melihat sedikit ke depan."""
    puncak = maximum_filter1d(np.abs(isi).max(1), int(0.012 * LAJU))
    turun = np.minimum(1, PUNCAK / np.maximum(puncak, 1e-6))
    turun = -maximum_filter1d(-turun, int(0.02 * LAJU))
    return isi * uniform_filter1d(turun, int(0.01 * LAJU))[:, None]


def utama(rekaman, hasil):
    n = int(AKHIR * LAJU)
    suara = narator(rekaman, n)
    musik = gubah()[:n]
    musik *= 0.13 / np.sqrt((musik ** 2).mean())
    bunyi = np.zeros((n, 2))
    for nama, pada, kuat, lama in jadwal():
        if nama in ("dering", "genderang"):
            isi = nada_aplikasi("gugah" if nama == "dering" else nama, lama, nama == "dering")
        else:
            isi = getattr(efek, nama)(lama)
        tambah(bunyi, isi, pada, kuat * KERAS.get(nama, 0.34))

    # Musik dan efek mundur saat narator bicara, lalu kembali mengisi ruang di sela kalimat.
    bicara = maximum_filter1d(np.abs(suara).max(1), int(0.22 * LAJU))
    bicara = uniform_filter1d(np.clip(bicara / 0.09, 0, 1), int(0.16 * LAJU))[:, None]
    campuran = suara * 1.12 + musik * (1 - 0.62 * bicara) + bunyi * (1 - 0.55 * bicara)
    campuran = saring(campuran, 26, "highpass")
    campuran *= 10 ** (KERAS_AKHIR_DB / 20) / np.sqrt((campuran ** 2).mean())
    campuran = batasi(campuran) * selubung(n, 0.05, 1.4)[:, None]
    sf.write(hasil, campuran, LAJU, subtype="PCM_24")
    print("panjang %.2f detik, puncak %.2f" % (n / LAJU, np.abs(campuran).max()))


utama(*sys.argv[1:])
