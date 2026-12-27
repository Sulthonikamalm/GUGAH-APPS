"""Panggung: perender, kamera, lampu studio, lantai, dan langit."""
import math

import bpy
from mathutils import Vector

import bahan as b


def kosongkan(lebar, sampel):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    adegan = bpy.context.scene
    bpy.context.preferences.edit.keyframe_new_interpolation_type = "LINEAR"
    adegan.render.engine = "CYCLES"
    pilihan = bpy.context.preferences.addons["cycles"].preferences
    pilihan.compute_device_type = "OPTIX"
    pilihan.get_devices()
    for alat in pilihan.devices:
        alat.use = alat.type == "OPTIX"
    c, r = adegan.cycles, adegan.render
    c.device, c.samples, c.use_auto_tile = "GPU", sampel, False
    # Area gelap yang sudah bersih berhenti lebih awal, jadi tenaganya dipakai di bagian yang rumit.
    c.adaptive_threshold, c.adaptive_min_samples = 0.02, 10
    c.use_denoising, c.denoiser, c.denoising_use_gpu = True, "OPENIMAGEDENOISE", True
    c.max_bounces, c.transmission_bounces, c.glossy_bounces, c.diffuse_bounces = 10, 10, 5, 3
    c.sample_clamp_indirect, c.caustics_reflective, c.caustics_refractive = 6, False, True
    r.resolution_x, r.resolution_y, r.resolution_percentage, r.fps = lebar, lebar * 9 // 16, 100, 30
    r.use_persistent_data, r.use_motion_blur, r.motion_blur_shutter = True, True, 0.5
    r.motion_blur_position = "START"
    r.image_settings.file_format, r.image_settings.color_depth = "OPEN_EXR", "16"
    r.image_settings.exr_codec = "DWAA"
    adegan.world = bpy.data.worlds.new("dunia")
    langit((0, 0, 0), 0)
    return adegan


def langit(warna, kuat):
    dunia = bpy.context.scene.world
    dunia.use_nodes = True
    latar = dunia.node_tree.nodes["Background"]
    latar.inputs[0].default_value, latar.inputs[1].default_value = (*warna, 1), kuat
    return latar.inputs[1]


class Kamera:
    """Kamera yang selalu menatap satu titik. Letak, tatapan, dan lensanya fungsi dari detik."""

    def __init__(self, rentang, letak, tatap, lensa=70, bukaan=None, fokus=None, miring=None):
        from gerak import rekam

        data = bpy.data.cameras.new("kamera")
        benda = bpy.data.objects.new("kamera", data)
        bpy.context.scene.collection.objects.link(benda)
        bpy.context.scene.camera = benda
        benda.rotation_mode = "QUATERNION"
        data.sensor_width, data.clip_start = 36, 0.01
        nilai = lambda isi, t: isi(t) if callable(isi) else isi

        def putar(t):
            arah = Vector(nilai(tatap, t)) - Vector(nilai(letak, t))
            hasil = arah.to_track_quat("-Z", "Y")
            if miring:
                from mathutils import Quaternion

                hasil = hasil @ Quaternion((0, 0, 1), nilai(miring, t))
            return hasil

        rekam(benda, "location", lambda t: nilai(letak, t), rentang)
        lalu = [None]

        def searah(t):
            hasil = putar(t)
            if lalu[0] and hasil.dot(lalu[0]) < 0:
                hasil.negate()
            lalu[0] = hasil
            return hasil

        rekam(benda, "rotation_quaternion", searah, rentang)
        rekam(data, "lens", lambda t: nilai(lensa, t), rentang)
        if bukaan:
            data.dof.use_dof = True
            data.dof.aperture_blades, data.dof.aperture_ratio = 0, 1.0
            # Satuan panggung 10 cm, jadi bukaannya disesuaikan supaya kaburnya seperti kamera sungguhan.
            rekam(data.dof, "aperture_fstop", lambda t: nilai(bukaan, t), rentang)
            jauh = fokus or tatap
            rekam(data.dof, "focus_distance", lambda t: (Vector(nilai(jauh, t)) - Vector(nilai(letak, t))).length, rentang)
        self.benda = benda


def lampu(nama, letak, ukuran, kuat, warna=(1, 1, 1), menuju=(0, 0, 0), memantul=True, bentuk="RECTANGLE", hanya=None):
    data = bpy.data.lights.new(nama, "AREA")
    data.shape, data.size, data.size_y = bentuk, *ukuran
    data.energy, data.color, data.spread = kuat, warna, math.pi
    benda = bpy.data.objects.new(nama, data)
    benda.location = letak
    benda.rotation_euler = (Vector(menuju) - Vector(letak)).to_track_quat("-Z", "Y").to_euler()
    benda.visible_camera, benda.visible_glossy = False, memantul
    if hanya:
        benda.light_linking.receiver_collection = hanya
    bpy.context.scene.collection.objects.link(benda)
    return benda


def bidang(nama, ukuran, letak, bahan, putar=(0, 0, 0)):
    bpy.ops.mesh.primitive_plane_add(size=1, location=letak, rotation=putar)
    benda = bpy.context.object
    benda.name, benda.scale = nama, (*ukuran, 1)
    benda.data.materials.append(bahan)
    return benda


def lantai(z, warna=(0.004, 0.005, 0.006), kasar=0.16, ukuran=400, kilap=0.6):
    bahan = b.prinsip("lantai", Base_Color=warna, Roughness=kasar, Specular_IOR_Level=kilap)
    butir = b.simpul(bahan, "ShaderNodeTexNoise")
    butir.inputs["Scale"].default_value, butir.inputs["Detail"].default_value = 60, 6
    atur = b.simpul(bahan, "ShaderNodeMapRange")
    atur.inputs["To Min"].default_value, atur.inputs["To Max"].default_value = kasar * 0.7, kasar * 1.4
    b.sambung(bahan, butir.outputs[0], atur.inputs["Value"])
    b.sambung(bahan, atur.outputs[0], bahan.node_tree.nodes["Principled BSDF"].inputs["Roughness"])
    return bidang("lantai", (ukuran, ukuran), (0, 0, z), bahan)


def studio_putih(z, belakang=6.0):
    """Lantai yang melengkung naik menjadi dinding, tanpa garis sudut."""
    bahan = b.prinsip("siklorama", Base_Color=(0.83, 0.80, 0.76), Roughness=0.55)
    titik = [(-14, 0)] + [
        (belakang + 3 * math.sin(a), 3 - 3 * math.cos(a)) for a in (i / 24 * math.pi / 2 for i in range(25))
    ] + [(belakang + 3, 26)]
    jala = bpy.data.meshes.new("siklorama")
    simpul = [(x, y, z + t) for y, t in titik for x in (-40, 40)]
    jala.from_pydata(simpul, [], [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(len(titik) - 1)])
    jala.materials.append(bahan)
    for satu in jala.polygons:
        satu.use_smooth = True
    benda = bpy.data.objects.new("siklorama", jala)
    bpy.context.scene.collection.objects.link(benda)
    return benda
