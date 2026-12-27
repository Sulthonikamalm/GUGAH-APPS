"""Langit fajar: matahari besar di ufuk dengan sebaran warna yang sama seperti di aplikasi."""
import bpy

import bahan as b
import pemain
from gerak import rekam

# Dari ufuk ke atas: bara, jingga, laut, petrol, lalu tinta.
WARNA = (
    (0.0, (2.2, 0.85, 0.22)), (0.05, (1.7, 0.44, 0.075)), (0.12, (0.6, 0.13, 0.05)),
    (0.2, (0.05, 0.075, 0.085)), (0.36, (0.006, 0.04, 0.05)), (1.0, (0.001, 0.005, 0.008)),
)


def langit_fajar(tinggi, rentang, jarak=60, besar=10, kuat=lambda t: 1.0, matahari=lambda t: 1.0, samping=lambda t: 0.0, lebar=0.36):
    """[tinggi] adalah letak matahari terhadap ufuk, [kuat] terang langit, [matahari] terang cakramnya,
    [samping] geserannya ke kanan, dan [lebar] rapatnya cahaya ke samping."""
    dunia = bpy.context.scene.world
    pohon = dunia.node_tree
    latar = pohon.nodes["Background"]
    baru = lambda jenis: pohon.nodes.new(jenis)
    arah, pisah = baru("ShaderNodeTexCoord"), baru("ShaderNodeSeparateXYZ")
    pohon.links.new(arah.outputs["Generated"], pisah.inputs[0])
    # Jarak sudut ke titik terbit, dibuat pipih supaya cahayanya melebar di ufuk.
    gabung = baru("ShaderNodeCombineXYZ")
    for sumbu, skala, pusat in (("X", lebar, samping), ("Z", 1.0, lambda t: tinggi(t) - 0.02)):
        geser, kali = baru("ShaderNodeMath"), baru("ShaderNodeMath")
        geser.operation, kali.operation = "SUBTRACT", "MULTIPLY"
        rekam(geser.inputs[1], "default_value", pusat, rentang)
        kali.inputs[1].default_value = skala
        pohon.links.new(pisah.outputs[sumbu], geser.inputs[0])
        pohon.links.new(geser.outputs[0], kali.inputs[0])
        pohon.links.new(kali.outputs[0], gabung.inputs[sumbu])
    depan = baru("ShaderNodeMapRange")
    depan.inputs["From Min"].default_value, depan.inputs["From Max"].default_value = 0.9, -0.2
    pohon.links.new(pisah.outputs["Y"], depan.inputs["Value"])
    pohon.links.new(depan.outputs[0], gabung.inputs["Y"])
    panjang = baru("ShaderNodeVectorMath")
    panjang.operation = "LENGTH"
    pohon.links.new(gabung.outputs[0], panjang.inputs[0])
    jalur = baru("ShaderNodeValToRGB")
    jalur.color_ramp.interpolation = "B_SPLINE"
    while len(jalur.color_ramp.elements) < len(WARNA):
        jalur.color_ramp.elements.new(0.5)
    for titik, (letak, warna) in zip(jalur.color_ramp.elements, WARNA):
        titik.position, titik.color = letak, (*warna, 1)
    pohon.links.new(panjang.outputs["Value"], jalur.inputs[0])
    pohon.links.new(jalur.outputs[0], latar.inputs[0])
    rekam(latar.inputs[1], "default_value", kuat, rentang)
    cakram = b.menyala("matahari", (1.0, 0.56, 0.24), 1)
    pemain.nyala(cakram, lambda t: 6.5 * matahari(t), rentang)
    bulat = pemain.bola("matahari", besar / 2, cakram, halus=96)
    rekam(bulat, "location", lambda t: (samping(t) * jarak, jarak, tinggi(t) * jarak), rentang)
