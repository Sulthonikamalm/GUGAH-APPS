import sumber from '../../../shaders/kaca.frag?raw'

/** Pasangan siang untuk setiap warna langit di shader aplikasi, yang hanya mengenal malam. */
const SIANG: Record<string, string> = {
  TINTA: 'vec3(0.640, 0.785, 0.800)',
  PETROL: 'vec3(0.745, 0.860, 0.860)',
  LAUT: 'vec3(0.880, 0.930, 0.905)',
  PUCAT: 'vec3(0.985, 0.930, 0.830)',
  JINGGA: 'vec3(0.985, 0.710, 0.520)',
  BARA: 'vec3(0.940, 0.790, 0.690)',
  FAJAR: 'vec3(0.990, 0.850, 0.700)',
}

const KEPALA = `#version 300 es
precision highp float;
uniform vec2 uKanvas;
uniform float uSiang;
#define FlutterFragCoord() (vec2(gl_FragCoord.x, uKanvas.y - gl_FragCoord.y) / uRasio)
`

/**
 * Shader langit dan kaca milik aplikasi, dibaca langsung dari `shaders/kaca.frag`.
 * Yang disesuaikan hanya bagian khusus Flutter dan warna siangnya.
 */
export const PECAHAN =
  KEPALA +
  sumber
    .replace(/#version.*|#include.*/g, '')
    .replace(
      /const vec3 (\w+) = (vec3\([^)]*\));/g,
      (_, nama: string, malam: string) =>
        `#define ${nama} mix(${malam}, ${SIANG[nama] ?? malam}, uSiang)`,
    )
    // Di langit siang yang sudah terang, cahaya matahari sebesar malam hari membuatnya kekuningan.
    .replace('w += terbit *', 'w += terbit * (1.0 - 0.75 * uSiang) *')

export const TITIK = `#version 300 es
void main() {
  vec2 p = vec2(gl_VertexID & 1, gl_VertexID >> 1);
  gl_Position = vec4(p * 4.0 - 1.0, 0.0, 1.0);
}`
