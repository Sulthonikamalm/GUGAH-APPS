"""Bahan permukaan: logam, kaca, layar, dan cahaya."""
import pathlib

import bpy

FOLDER = pathlib.Path("/content/bahan")

JINGGA = (1.0, 0.32, 0.075)
FAJAR = (1.0, 0.58, 0.26)


def prinsip(nama, **isi):
    """Bahan Principled dengan nilai yang disebut saja, misalnya `Metallic=1`."""
    bahan = bpy.data.materials.new(nama)
    bahan.use_nodes = True
    simpul = bahan.node_tree.nodes["Principled BSDF"]
    for masukan, nilai in isi.items():
        soket = simpul.inputs[masukan.replace("_", " ")]
        soket.default_value = (*nilai, 1) if isinstance(nilai, tuple) and len(nilai) == 3 else nilai
    return bahan


def simpul(bahan, jenis, **isi):
    baru = bahan.node_tree.nodes.new(jenis)
    for nama, nilai in isi.items():
        setattr(baru, nama, nilai)
    return baru


def sambung(bahan, dari, ke):
    bahan.node_tree.links.new(dari, ke)


def logam(warna=(0.09, 0.105, 0.11), kasar=0.24):
    bahan = prinsip("logam", Base_Color=warna, Metallic=1.0, Roughness=kasar, Anisotropic=0.4)
    butir = simpul(bahan, "ShaderNodeTexNoise")
    butir.inputs["Scale"].default_value = 900
    tonjol = simpul(bahan, "ShaderNodeBump")
    tonjol.inputs["Strength"].default_value = 0.025
    sambung(bahan, butir.outputs[0], tonjol.inputs["Height"])
    sambung(bahan, tonjol.outputs[0], bahan.node_tree.nodes["Principled BSDF"].inputs["Normal"])
    return bahan


def kaca(warna=(1, 1, 1), kasar=0.0, ior=1.47):
    return prinsip("kaca", Base_Color=warna, Roughness=kasar, IOR=ior, Transmission_Weight=1.0)


def menyala(nama, warna, kuat):
    """Bahan bercahaya. Kekuatannya bisa digerakkan lewat `kuat_nyala`."""
    return prinsip(nama, Base_Color=(0, 0, 0), Emission_Color=warna, Emission_Strength=kuat, Roughness=0.4)


def kuat_nyala(bahan):
    return bahan.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"]


def gambar(nama):
    return bpy.data.images.load(str(FOLDER / nama), check_existing=True)


def layar(nama, berkas, urutan=0):
    """Layar HP di balik kaca. [urutan] lebih dari nol berarti rangkaian gambar sebanyak itu."""
    bahan = prinsip(nama, Base_Color=(0.002, 0.002, 0.002), Roughness=0.35, Coat_Weight=1.0, Coat_Roughness=0.015)
    inti = bahan.node_tree.nodes["Principled BSDF"]
    isi = simpul(bahan, "ShaderNodeTexImage", image=gambar(berkas), interpolation="Cubic", extension="EXTEND")
    if urutan:
        isi.image.source = "SEQUENCE"
        isi.image_user.frame_duration = urutan
        isi.image_user.use_auto_refresh = True
    sambung(bahan, isi.outputs["Color"], inti.inputs["Emission Color"])
    inti.inputs["Emission Strength"].default_value = 1.0
    return bahan

