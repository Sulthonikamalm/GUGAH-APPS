"""Waktu setiap kalimat dan kata narator di dalam film, dalam detik."""
import json
import pathlib

_ISI = json.loads((pathlib.Path(__file__).parent / "naskah.json").read_text(encoding="utf-8"))
_BARIS = {baris["id"]: baris for baris in _ISI["baris"]}
AKHIR = _ISI["akhir"]


def mulai(baris):
    return _BARIS[baris]["pada"]


def saat(baris, kata):
    return mulai(baris) + _BARIS[baris]["kata"][kata] - _BARIS[baris]["dari"]


def potongan():
    """Potongan rekaman narator: (dari, sampai, pada detik film)."""
    return [(baris["dari"], baris["sampai"], baris["pada"]) for baris in _ISI["baris"]]
