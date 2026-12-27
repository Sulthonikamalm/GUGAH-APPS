"""HP 3D: rangka logam, kaca depan belakang, kamera, dan tombol. Satuan 1 = 10 cm.

HP berdiri tegak di bidang XZ dan menghadap ke arah -Y.
"""
import math

import bmesh
import bpy
import bahan as b

LAYAR_L, LAYAR_T = 0.70, 0.70 * 873 / 393
KACA = (LAYAR_L + 0.044, LAYAR_T + 0.044, 0.1)
BADAN = (KACA[0] + 0.018, KACA[1] + 0.018, 0.108)
TEBAL = 0.084
DEPAN = -TEBAL / 2


def titik_layar(x, y):
    """Letak titik di layar aplikasi (393 x 873) terhadap pusat HP."""
    return ((x / 393 - 0.5) * LAYAR_L, DEPAN - 0.004, (0.5 - y / 873) * LAYAR_T)


def _sudut(lebar, tinggi, jari, pangkat=0.86, butir=24):
    """Titik keliling persegi bersudut lembut. Lengkungnya dibuat menerus seperti superelips."""
    for tanda_x, tanda_z, putar in ((1, 1, 0), (-1, 1, 1), (-1, -1, 2), (1, -1, 3)):
        for i in range(butir + 1):
            a = (putar + i / butir) * math.pi / 2
            c, s = abs(math.cos(a)) ** pangkat, abs(math.sin(a)) ** pangkat
            yield (
                tanda_x * (lebar / 2 - jari) + math.copysign(c * jari, tanda_x),
                tanda_z * (tinggi / 2 - jari) + math.copysign(s * jari, tanda_z),
            )


def lempeng(nama, ukuran, tebal, letak_y, bahan, tumpul=0.0, induk=None):
    """Lempeng bersudut lembut dengan tepi tumpul, tebalnya sepanjang sumbu Y."""
    jala = bpy.data.meshes.new(nama)
    bm = bmesh.new()
    muka = bm.faces.new([bm.verts.new((x, 0, z)) for x, z in _sudut(*ukuran)])
    if tebal:
        hasil = bmesh.ops.extrude_face_region(bm, geom=[muka])
        bmesh.ops.translate(bm, vec=(0, tebal, 0), verts=[v for v in hasil["geom"] if isinstance(v, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if not tebal and muka.normal.y > 0:
        muka.normal_flip()
    uv = bm.loops.layers.uv.new()
    for satu in bm.faces:
        for simpul in satu.loops:
            x, _, z = simpul.vert.co
            simpul[uv].uv = (x / ukuran[0] + 0.5, z / ukuran[1] + 0.5)
        satu.smooth = True
    bm.to_mesh(jala)
    bm.free()
    benda = bpy.data.objects.new(nama, jala)
    benda.location.y = letak_y
    jala.materials.append(bahan)
    if tumpul:
        ubah = benda.modifiers.new("tumpul", "BEVEL")
        ubah.width, ubah.segments, ubah.limit_method, ubah.angle_limit = tumpul, 6, "ANGLE", 0.9
        halus = benda.modifiers.new("halus", "WEIGHTED_NORMAL")
        halus.keep_sharp = False
    bpy.context.scene.collection.objects.link(benda)
    benda.parent = induk
    return benda


def tabung(nama, jari, tebal, letak, bahan, induk, tumpul=0.004):
    return _geser(lempeng(nama, (jari * 2, jari * 2, jari * 0.999, 1), tebal, 0, bahan, tumpul, induk), letak)


def _geser(benda, letak):
    benda.location = letak
    return benda


def _kamera(induk, rangka, kaca_gelap):
    pulau = lempeng("pulau", (0.25, 0.44, 0.105), 0.022, TEBAL / 2, kaca_gelap, 0.008, induk)
    pulau.location.x, pulau.location.z = -0.205, 0.55
    lensa = b.prinsip(
        "lensa", Base_Color=(0.004, 0.004, 0.008), Roughness=0.05, Coat_Weight=1.0, Coat_Roughness=0.0,
        Thin_Film_Thickness=380.0, Thin_Film_IOR=1.7,
    )
    for z in (0.645, 0.455):
        tabung("cincin", 0.082, 0.02, (-0.205, TEBAL / 2 + 0.018, z), rangka, induk)
        tabung("lensa", 0.069, 0.004, (-0.205, TEBAL / 2 + 0.0365, z), b.prinsip("gelap", Base_Color=(0, 0, 0), Roughness=0.2), induk)
        bola = bpy.data.objects.new("bola lensa", _setengah_bola(0.05, lensa))
        bola.location, bola.parent = (-0.205, TEBAL / 2 + 0.034, z), induk
        bpy.context.scene.collection.objects.link(bola)
    kilat = b.menyala("kilat", (1, 0.93, 0.82), 0.02)
    tabung("kilat", 0.022, 0.004, (-0.035, TEBAL / 2, 0.64), kilat, induk, 0.001)


def _setengah_bola(jari, bahan):
    jala = bpy.data.meshes.new("bola")
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=48, v_segments=24, radius=jari)
    bmesh.ops.scale(bm, vec=(1, 0.28, 1), verts=bm.verts)
    for satu in bm.faces:
        satu.smooth = True
    bm.to_mesh(jala)
    bm.free()
    jala.materials.append(bahan)
    return jala


def _logo(induk):
    bahan = b.prinsip("logo", Metallic=0.9, Roughness=0.22, Coat_Weight=1.0)
    inti = bahan.node_tree.nodes["Principled BSDF"]
    isi = b.simpul(bahan, "ShaderNodeTexImage", image=b.gambar("logo_gugah.png"), interpolation="Cubic")
    terang = b.simpul(bahan, "ShaderNodeMapRange")
    terang.inputs["From Min"].default_value, terang.inputs["From Max"].default_value = 0.02, 0.06
    abu = b.simpul(bahan, "ShaderNodeRGBToBW")
    b.sambung(bahan, isi.outputs["Color"], inti.inputs["Base Color"])
    b.sambung(bahan, isi.outputs["Color"], abu.inputs[0])
    b.sambung(bahan, abu.outputs[0], terang.inputs["Value"])
    b.sambung(bahan, terang.outputs[0], inti.inputs["Alpha"])
    stiker = lempeng("logo", (0.42, 0.42, 0.01), 0, TEBAL / 2 + 0.0034, bahan, induk=induk)
    stiker.location.z = -0.06
    stiker.rotation_euler.z = math.pi


def buat(bahan_layar, rinci=True, warna=(0.075, 0.095, 0.1)):
    """Mengembalikan pusat HP. Tombolnya bisa dicari sebagai anak bernama `volume` dan `daya`."""
    pusat = bpy.data.objects.new("ponsel", None)
    bpy.context.scene.collection.objects.link(pusat)
    rangka = b.logam(warna)
    hitam = b.prinsip("kaca depan", Base_Color=(0.002, 0.002, 0.003), Roughness=0.4, Coat_Weight=1.0, Coat_Roughness=0.015)
    belakang = b.prinsip("kaca belakang", Base_Color=(0.018, 0.07, 0.078), Roughness=0.32, Metallic=0.35, Coat_Weight=0.6, Coat_Roughness=0.18)
    lempeng("rangka", BADAN, TEBAL, DEPAN, rangka, 0.02, pusat)
    lempeng("kaca depan", KACA, 0.012, DEPAN - 0.0025, hitam, 0.0035, pusat)
    lempeng("layar", (LAYAR_L, LAYAR_T, 0.078), 0, DEPAN - 0.0031, bahan_layar, induk=pusat)
    lempeng("kaca belakang", KACA, 0.012, TEBAL / 2 - 0.0095, belakang, 0.0035, pusat)
    if not rinci:
        return pusat
    tabung("lubang", 0.0165, 0.001, (0, DEPAN - 0.0042, LAYAR_T / 2 - 0.045), hitam, pusat, 0)
    for nama, z, panjang in (("volume", 0.42, 0.24), ("daya", 0.16, 0.13)):
        tombol = lempeng(nama, (0.032, panjang, 0.0155), 0.014, 0, rangka, 0.004, pusat)
        tombol.rotation_euler.z = math.pi / 2
        tombol.location = (BADAN[0] / 2 + 0.009, 0, z)
    garis = b.prinsip("garis antena", Base_Color=(0.03, 0.04, 0.042), Roughness=0.5)
    for x, z in ((1, 0.66), (1, -0.66), (-1, 0.66), (-1, -0.66)):
        pita = lempeng("antena", (0.0035, 0.009, 0.0008), 0, 0, garis, induk=pusat)
        pita.scale = (1, 1, 1)
        pita.location = (x * (BADAN[0] / 2 + 0.0003), 0, z)
        pita.rotation_euler = (0, 0, x * math.pi / 2)
        pita.scale.x = 14
    _kamera(pusat, rangka, belakang)
    _logo(pusat)
    return pusat


def anak(pusat, nama):
    return next(satu for satu in pusat.children if satu.name.split(".")[0] == nama)


def padatkan(benda):
    """Jala jadi dari [benda] lengkap dengan tepi tumpulnya, supaya bisa dipakai bersama oleh banyak benda."""
    hasil = benda.evaluated_get(bpy.context.evaluated_depsgraph_get())
    return bpy.data.meshes.new_from_object(hasil)
