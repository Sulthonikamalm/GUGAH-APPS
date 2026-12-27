"""Alat gerak: kurva percepatan dan perekaman gerak ke setiap bingkai."""
import math

from bpy_extras.anim_utils import action_get_channelbag_for_slot

BPS = 30


def jepit(x, bawah=0.0, atas=1.0):
    return max(bawah, min(atas, x))


def maju(t, awal, akhir):
    """Kemajuan 0 sampai 1 dari detik [awal] ke [akhir]."""
    return jepit((t - awal) / (akhir - awal))


def halus(x):
    return x * x * x * (x * (x * 6 - 15) + 10)


def keluar(x, pangkat=4):
    """Cepat di awal, lalu mendarat pelan."""
    return 1 - (1 - x) ** pangkat


def masuk(x, pangkat=3):
    return x**pangkat


def pantul(x, ayun=1.9, redam=5.5):
    """Melewati sasaran sedikit, lalu tenang, seperti benda sungguhan."""
    return 1 - math.exp(-redam * x) * math.cos(ayun * math.pi * x) if x < 1 else 1.0


def antara(a, b, x):
    if isinstance(a, (int, float)):
        return a + (b - a) * x
    return tuple(p + (q - p) * x for p, q in zip(a, b))


def lewat(t, *titik):
    """Nilai di antara titik-titik (detik, nilai[, kurva]). Kurvanya berlaku menuju titik itu."""
    if t <= titik[0][0]:
        return titik[0][1]
    for (t0, n0, *_), (t1, n1, *kurva) in zip(titik, titik[1:]):
        if t <= t1:
            return antara(n0, n1, (kurva[0] if kurva else halus)(maju(t, t0, t1)))
    return titik[-1][1]


def goyah(t, benih=0.0, kuat=1.0):
    """Gelombang lambat yang tidak berulang, supaya kamera terasa dipegang manusia."""
    return kuat * (math.sin(t * 0.9 + benih * 7.1) * 0.6 + math.sin(t * 2.1 + benih * 3.3) * 0.28)


def rekam(benda, sifat, fungsi, rentang, indeks=None):
    """Menulis nilai fungsi(detik) ke setiap bingkai, termasuk satu di luar kedua ujungnya."""
    bingkai = range(rentang[0] - 1, rentang[1] + 2)
    nilai = [fungsi(satu / BPS) for satu in bingkai]
    banyak = indeks is None and hasattr(nilai[0], "__len__")
    if indeks is None:
        setattr(benda, sifat, nilai[0])
        benda.keyframe_insert(sifat, frame=bingkai[0])
    else:
        getattr(benda, sifat)[indeks] = nilai[0]
        benda.keyframe_insert(sifat, index=indeks, frame=bingkai[0])
    pemilik = benda.id_data
    jalur = benda.path_from_id(sifat) if benda != pemilik else sifat
    gerakan = pemilik.animation_data
    kurva = action_get_channelbag_for_slot(gerakan.action, gerakan.action_slot).fcurves
    for urutan in range(len(nilai[0])) if banyak else [indeks or 0]:
        satu = kurva.find(jalur, index=urutan)
        satu.keyframe_points.add(len(nilai) - 1)
        isi = [x for f, n in zip(bingkai, nilai) for x in (f, n[urutan] if banyak else n)]
        satu.keyframe_points.foreach_set("co", isi)
        satu.keyframe_points.foreach_set("interpolation", [1] * len(nilai))
        satu.update()
