"""Kamar gelap film: pijar, warna, butiran, dan lensa. Semuanya dihitung di GPU.

Pakai: python olah.py lembar <folder exr> <hasil.jpg> [kolom] [lebar]
       python olah.py film <folder exr> <hasil.mp4>   (dibesarkan ke 4K sebelum diberi butiran film)
"""
import os
import pathlib
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

os.environ["OPENCV_IO_ENABLE_OPENEXR"] = "1"
import cv2
import numpy as np
import torch
import torch.nn.functional as F

ALAT = "cuda" if torch.cuda.is_available() else "cpu"
UKURAN_FILM = (2160, 3840)


def baca(berkas):
    gambar = cv2.imread(str(berkas), cv2.IMREAD_UNCHANGED)[:, :, 2::-1]
    return torch.from_numpy(np.ascontiguousarray(gambar)).float()


def kabur(x, jari):
    n = int(jari * 3) | 1
    inti = torch.exp(-0.5 * ((torch.arange(n, device=x.device) - n // 2) / jari) ** 2)
    inti = (inti / inti.sum()).expand(3, 1, n)
    x = F.conv2d(F.pad(x, (n // 2, n // 2, 0, 0), "replicate"), inti[:, :, None, :], groups=3)
    return F.conv2d(F.pad(x, (0, 0, n // 2, n // 2), "replicate"), inti[:, :, :, None], groups=3)


def pijar(x):
    """Cahaya terang merembes di lensa: bertingkat dari dekat sampai jauh, plus rona hangat film."""
    terang = x * torch.clamp((x.amax(1, keepdim=True) - 0.75) / 0.75, 0, 1)
    terang = torch.clamp(terang, max=14)
    jumlah = torch.zeros_like(x)
    kecil = terang
    for bobot in (0.05, 0.05, 0.045, 0.04, 0.035, 0.03):
        kecil = F.avg_pool2d(kecil, 2)
        jumlah += bobot * F.interpolate(kabur(kecil, 2.4), x.shape[2:], mode="bilinear", align_corners=False)
    rona = torch.tensor([1.12, 0.97, 0.86], device=x.device).view(1, 3, 1, 1)
    return x + jumlah * rona


def lengkung(x):
    """Lengkung film: gelapnya pekat, terangnya melandai tanpa memutih mendadak."""
    a, b, c, d, e = 2.51, 0.03, 2.43, 0.59, 0.14
    kurva = lambda n: torch.clamp(n * (a * n + b) / (n * (c * n + d) + e), 0, 1)
    x = x * 0.68
    terang = (x * torch.tensor([0.2126, 0.7152, 0.0722], device=x.device).view(1, 3, 1, 1)).sum(1, keepdim=True)
    sewarna = x * (kurva(terang) / torch.clamp(terang, min=1e-5))
    return torch.clamp(0.72 * kurva(x) + 0.28 * torch.clamp(sewarna, 0, 1), 0, 1)


class Lensa:
    """Menyiapkan bidang yang sama untuk semua bingkai seukuran."""

    def __init__(self, tinggi, lebar):
        y, x = torch.meshgrid(torch.linspace(-1, 1, tinggi, device=ALAT), torch.linspace(-1, 1, lebar, device=ALAT), indexing="ij")
        self.kisi = torch.stack((x, y), -1)[None]
        jarak = (x * 0.92) ** 2 + (y * 0.72) ** 2
        self.redup = 1 - 0.24 * torch.clamp(jarak, 0, 1.6) ** 1.4
        self.jarak = jarak[None, ..., None]
        self.skala = tinggi / 2160

    def __call__(self, x, benih):
        x = x.to(ALAT, non_blocking=True).permute(2, 0, 1)[None]
        x = torch.nan_to_num(x, 0, 0, 0).clamp(min=0)
        if x.shape[2:] != self.jarak.shape[1:3]:
            x = F.interpolate(x, self.jarak.shape[1:3], mode="bicubic", align_corners=False).clamp(min=0)
        geser = 0.0007 * self.jarak
        merah = F.grid_sample(x[:, :1], self.kisi * (1 - geser), mode="bicubic", padding_mode="border", align_corners=True)
        biru = F.grid_sample(x[:, 2:], self.kisi * (1 + geser), mode="bicubic", padding_mode="border", align_corners=True)
        x = pijar(torch.cat((merah, x[:, 1:2], biru), 1).clamp(min=0)) * self.redup
        x = lengkung(x)
        x = torch.where(x <= 0.0031308, x * 12.92, 1.055 * x.clamp(min=1e-6) ** (1 / 2.4) - 0.055)
        torch.manual_seed(benih)
        butir = torch.randn(1, 1, *x.shape[2:], device=ALAT)
        if self.skala > 0.6:
            butir = F.avg_pool2d(butir, 3, 1, 1) * 2.2
        terang = x.mean(1, keepdim=True)
        x = x + butir * (0.0045 + 0.011 * terang * (1 - terang) * 2)
        return (x.clamp(0, 1) * 255 + 0.5).byte()[0].permute(1, 2, 0).cpu().numpy()


def lembar(folder, hasil, kolom="4", lebar="960"):
    kolom, lebar = int(kolom), int(lebar)
    isi, lensa = [], None
    for berkas in sorted(pathlib.Path(folder).glob("*.exr")):
        gambar = baca(berkas)
        lensa = lensa or Lensa(*gambar.shape[:2])
        jadi = lensa(gambar, 1)
        jadi = cv2.resize(jadi, (lebar, lebar * jadi.shape[0] // jadi.shape[1]), interpolation=cv2.INTER_AREA)
        cv2.putText(jadi, berkas.stem[2:], (12, 28), 0, 0.7, (255, 255, 255), 1, cv2.LINE_AA)
        isi.append(jadi)
    while len(isi) % kolom:
        isi.append(np.zeros_like(isi[0]))
    baris = [np.hstack(isi[i : i + kolom]) for i in range(0, len(isi), kolom)]
    cv2.imwrite(hasil, np.vstack(baris)[:, :, ::-1], [cv2.IMWRITE_JPEG_QUALITY, 88])


def film(folder, hasil):
    berkas = sorted(pathlib.Path(folder).glob("*.exr"))
    nomor = [int(satu.stem[2:]) for satu in berkas]
    hilang = set(range(nomor[0], nomor[-1] + 1)) - set(nomor)
    if hilang:
        sys.exit(f"{len(hilang)} bingkai belum ada, misalnya {sorted(hilang)[:5]}")
    tinggi, lebar = UKURAN_FILM
    lensa = Lensa(tinggi, lebar)
    perintah = (
        f"ffmpeg -y -loglevel error -f rawvideo -pix_fmt rgb24 -s {lebar}x{tinggi} -r 30 -i - -c:v h264_nvenc "
        "-preset p7 -tune hq -rc vbr -cq 19 -b:v 0 -maxrate 70M -bufsize 140M -bf 3 -profile:v high -vf scale=out_color_matrix=bt709:out_range=tv,format=yuv420p "
        f"-colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv {hasil}"
    )
    with subprocess.Popen(perintah.split(), stdin=subprocess.PIPE) as penyandi, ThreadPoolExecutor(3) as pembaca:
        for awal in range(0, len(berkas), 12):
            for geser, gambar in enumerate(pembaca.map(baca, berkas[awal : awal + 12])):
                penyandi.stdin.write(lensa(gambar, nomor[awal + geser]).tobytes())
    print(len(berkas), "bingkai", f"{lebar}x{tinggi}")


{"lembar": lembar, "film": film}[sys.argv[1]](*sys.argv[2:])
