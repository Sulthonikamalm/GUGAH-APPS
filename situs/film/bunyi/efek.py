"""Efek suara film. Setiap fungsi menerima lamanya bila panjangnya ditentukan adegan."""
import numpy as np

from sintesis import LAJU, derau, gemakan, lebar, nada, petik, ruang, saring, selubung, waktu


def _luncur(dari, ke, detik, luruh=9.0):
    t = waktu(detik)
    f = ke + (dari - ke) * np.exp(-t * 16)
    return np.sin(2 * np.pi * np.cumsum(f) / LAJU) * np.exp(-t * luruh)


def _desir(detik, bawah, atas, puncak=0.5):
    """Angin yang melintas: derau yang menyapu dari [bawah] ke [atas] Hz."""
    isi, n = derau(detik), int(detik * LAJU)
    hasil = np.zeros(n)
    potong = 24
    jendela = np.hanning(2 * n // potong + 2)
    for i in range(potong):
        tengah = bawah * (atas / bawah) ** (i / (potong - 1))
        a = i * n // potong - n // potong // 2
        pita = saring(isi, [tengah * 0.7, tengah * 1.45], "bandpass")
        x = np.arange(len(jendela)) + a
        sah = (x >= 0) & (x < n)
        hasil[x[sah]] += pita[x[sah]] * jendela[sah]
    t = np.linspace(0, 1, n)
    bentuk = np.where(t < puncak, (t / puncak) ** 2, ((1 - t) / (1 - puncak)) ** 1.4)
    geser = np.linspace(-0.7, 0.7, n)
    sudut = (geser + 1) * np.pi / 4
    return np.stack([hasil * bentuk * np.cos(sudut), hasil * bentuk * np.sin(sudut)], 1)


def ketuk(_):
    isi = _luncur(1900, 880, 0.16, 38) * 0.5
    isi += saring(derau(0.16), [1800, 7000], "bandpass") * np.exp(-waktu(0.16) * 210) * 0.5
    isi += _luncur(260, 120, 0.16, 32) * 0.55
    return lebar(isi)


def klik(_):
    t = waktu(0.09)
    return lebar(saring(derau(0.09), [900, 4200], "bandpass") * np.exp(-t * 150) * 0.8 + _luncur(620, 300, 0.09, 60) * 0.4)


def gerigi(_):
    t = waktu(0.05)
    return lebar(saring(derau(0.05), [2600, 8000], "bandpass") * np.exp(-t * 260) * 0.6)


def tetes(_):
    t = waktu(0.24)
    f = 480 + 900 * (1 - np.exp(-t * 26))
    return gemakan(lebar(np.sin(2 * np.pi * np.cumsum(f) / LAJU) * np.exp(-t * 22) * 0.6), 0.12)


def muncul(_):
    return lebar(_luncur(300, 760, 0.2, 20) * 0.5)


def sapu(_):
    return _desir(1.0, 260, 3400, 0.42) * 0.85


def ayun(_):
    return _desir(0.24, 500, 1500, 0.5) * 0.9


def naik(_):
    """Tegangan yang menanjak menuju pukulan."""
    detik = 1.9
    t = waktu(detik)
    f = 110 * 2 ** (t / detik * 1.6)
    dengung = saring(2 * ((np.cumsum(f) / LAJU) % 1) - 1, 1400) * (t / detik) ** 2.4 * 0.22
    return _desir(detik, 240, 7600, 0.97) * 1.2 + lebar(dengung)


def dentum(_):
    """Pukulan utama: gelombang rendah, kayu besar, dan gema aula."""
    detik = 3.4
    t = waktu(detik)
    f = 33 + 58 * np.exp(-t * 9)
    rendah = np.tanh(np.sin(2 * np.pi * np.cumsum(f) / LAJU) * 1.9) * np.exp(-t * 1.75)
    badan = saring(derau(detik), 240) * np.exp(-t * 9) * 1.5
    atas = saring(derau(detik), [700, 5200], "bandpass") * np.exp(-t * 26) * 0.35
    return gemakan(lebar(rendah * 0.95 + badan + atas), 0.28, ruang(3.2, 2600, 3)) * 0.8


def pukul(_):
    detik = 1.5
    t = waktu(detik)
    rendah = np.tanh(_luncur(130, 46, detik, 4.2) * 1.7) * 0.9
    tepuk = saring(derau(detik), [500, 3600], "bandpass") * np.exp(-t * 34) * 0.55
    return gemakan(lebar(rendah + tepuk), 0.22) * 0.85


def silau(_):
    """Siang yang datang mendadak: cahaya dingin yang berdenging."""
    detik = 2.0
    t = waktu(detik)
    isi = sum(np.sin(2 * np.pi * f * t + i) for i, f in enumerate((1480, 1976, 2217, 2960, 3322)))
    return gemakan(lebar(isi * np.exp(-t * 1.9) * 0.07), 0.5) + dentum(0)[: int(detik * LAJU)] * 0.35


def padam(_):
    return lebar(_luncur(520, 62, 0.55, 7) * 0.8)


def getar(lama):
    """Motor HP di atas meja kayu."""
    t = waktu(lama)
    motor = np.sign(np.sin(2 * np.pi * 158 * t)) * 0.4 + np.sin(2 * np.pi * 316 * t) * 0.3
    nyala = saring(((t % 1.0) < 0.55).astype(float), 26)
    meja = saring(derau(lama), [240, 1300], "bandpass") * (0.6 + 0.4 * np.sin(2 * np.pi * 79 * t))
    return lebar(saring((motor + meja * 0.35) * nyala, 1500) * selubung(len(t), 0.05, 0.02) * 0.32)


def langkah(_):
    t = waktu(0.26)
    tumit = _luncur(120, 58, 0.26, 24) * 0.95
    sol = saring(derau(0.26), [350, 2100], "bandpass") * (np.exp(-t * 60) * 0.35 + np.exp(-((t - 0.07) ** 2) / 0.0006) * 0.16)
    return lebar(tumit + sol)


def _lonceng(daftar, detik=2.4, jarak=0.09):
    n = int((detik + jarak * len(daftar)) * LAJU)
    hasil = np.zeros((n, 2))
    for i, midi in enumerate(daftar):
        isi = petik(midi, detik, 0.6, 0.5 * (-1) ** i)
        a = int(i * jarak * LAJU)
        hasil[a : a + len(isi)] += isi
    return gemakan(hasil, 0.4)


def sah(_):
    return _lonceng((74, 81)) * 0.8


def tanya(_):
    return _lonceng((78, 73), 2.6, 0.2)


def jawab(_):
    return _lonceng((74, 78, 81, 86), 2.8, 0.06)


def tahan(lama):
    """Dengung yang menanjak selama tombol ditahan."""
    t = waktu(lama)
    f = nada(50) * 2 ** (t / lama)
    isi = np.sin(2 * np.pi * np.cumsum(f) / LAJU) * 0.5 + np.sin(4 * np.pi * np.cumsum(f) / LAJU) * 0.2
    return gemakan(lebar(isi * (t / lama) ** 1.4 * selubung(len(t), 0.05, 0.03) * 0.5), 0.2)


def turun(lama):
    t = waktu(lama)
    f = 520 * 2 ** (-1.6 * t / lama)
    return lebar(np.sin(2 * np.pi * np.cumsum(f) / LAJU) * selubung(len(t), 0.03, 0.05) * 0.26)


def naikcepat(_):
    t = waktu(0.7)
    f = 190 + 620 * (1 - np.exp(-t * 15)) * (1 + 0.12 * np.sin(2 * np.pi * 8.5 * t) * np.exp(-t * 6))
    return gemakan(lebar(np.sin(2 * np.pi * np.cumsum(f) / LAJU) * np.exp(-t * 6) * 0.6), 0.16) + sapu(0)[: len(t)] * 0.5


def malam(lama):
    """Detik jam yang makin cepat lalu melambat sebelum pagi."""
    hasil = np.zeros((int((lama + 0.2) * LAJU), 2))
    u = np.linspace(0, 1, 30)
    for i, letak in enumerate(lama * (u + 0.12 * np.sin(2 * np.pi * u))):
        isi = gerigi(0) * (0.5 if i % 2 else 0.8)
        a = max(0, int(letak * LAJU))
        hasil[a : a + len(isi)] += isi[: len(hasil) - a]
    return hasil


def kilau(_):
    """Serbuk cahaya: nada-nada tinggi yang berjatuhan acak."""
    detik = 2.6
    hasil = np.zeros((int(detik * LAJU), 2))
    acak = np.random.default_rng(12)
    for _ in range(26):
        midi = acak.choice((86, 90, 93, 98, 102, 105))
        t = waktu(0.7)
        isi = np.sin(2 * np.pi * nada(midi) * t) * np.exp(-t * 9) * acak.uniform(0.04, 0.14)
        a = int(acak.beta(1.2, 3) * (detik - 0.8) * LAJU)
        hasil[a : a + len(isi)] += lebar(isi, acak.uniform(-0.9, 0.9))
    return gemakan(hasil, 0.6)


def tunduk(_):
    """Satu baris HP menunduk: kain berat yang jatuh serentak."""
    t = waktu(0.34)
    return lebar(saring(derau(0.34), [90, 900], "bandpass") * np.exp(-((t - 0.05) ** 2) / 0.0016) * 0.8 + _luncur(150, 62, 0.34, 17) * 0.7)


def ubin(_):
    """Ubin yang menyala saat dipijak."""
    return petik(74, 0.8, 0.5) + petik(81, 0.8, 0.3)


def biasa(lama):
    """Alarm pabrik yang datar: dua bip yang itu-itu saja."""
    t = waktu(lama)
    bip = ((t % 0.8) < 0.09) | (((t % 0.8) > 0.16) & ((t % 0.8) < 0.25))
    return lebar(np.sin(2 * np.pi * 1960 * t) * saring(bip.astype(float), 220) * 0.4)


def neon(_):
    """Tabung neon yang menyala: letupan listrik lalu dengung pendek."""
    t = waktu(0.6)
    letup = saring(derau(0.6), [1800, 9000], "bandpass") * np.exp(-t * 95) * 0.7
    dengung = np.sign(np.sin(2 * np.pi * 100 * t)) * np.exp(-t * 7) * 0.16 * (0.6 + 0.4 * np.sin(2 * np.pi * 17 * t))
    return lebar(letup + saring(dengung, 1900))


def gemuruh(lama):
    """Kamera mundur jauh: angin rendah yang membuka ruang."""
    return _desir(lama, 70, 620, 0.62) * 1.3
