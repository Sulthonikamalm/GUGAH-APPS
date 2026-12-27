#version 460 core
// Langit menjelang fajar dan kaca cair yang membiaskannya. Kaca menghitung ulang langit di titik
// yang sudah dibelokkan, jadi tidak perlu membaca layar dan tetap ringan di HP kelas menengah.
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uLayar;    // Ukuran layar.
uniform vec2 uAsal;     // Letak panel di layar.
uniform vec2 uPanel;    // Ukuran panel. Nol berarti menggambar langit saja.
uniform float uSudut;
uniform float uTebal;   // Lebar tepi kaca yang membiaskan.
uniform float uFajar;   // 0 malam pekat, 1 matahari terbit.
uniform float uRasio;   // Piksel fisik per piksel logis.
uniform vec4 uIsi;      // Warna isi kaca dan kepekatannya.

out vec4 hasil;

const vec3 TINTA = vec3(0.010, 0.022, 0.034);
const vec3 PETROL = vec3(0.016, 0.094, 0.118);
const vec3 LAUT = vec3(0.070, 0.262, 0.272);
const vec3 PUCAT = vec3(0.560, 0.500, 0.372);
const vec3 JINGGA = vec3(0.930, 0.452, 0.212);
const vec3 BARA = vec3(0.250, 0.072, 0.046);
const vec3 FAJAR = vec3(0.980, 0.640, 0.360);

vec3 langit(vec2 titik) {
  vec2 p = titik / uLayar.x;
  float tinggi = uLayar.y / uLayar.x;
  float ufuk = mix(tinggi * 1.04, tinggi * 0.50, uFajar);

  // Lipatan udara: gelombang yang saling membengkokkan, bukan gradien lurus.
  float lipat = sin(p.x * 2.3 + 1.6 * sin(p.y * 1.5 + 0.7)) * 0.5
              + sin(p.y * 2.9 - p.x * 1.7 + 2.1) * 0.5;
  float d = ufuk - p.y + lipat * 0.085 - (p.x - 0.72) * (p.x - 0.72) * 0.34;

  vec3 w = mix(LAUT, PETROL, smoothstep(0.18, 0.72, d));
  w = mix(w, TINTA, smoothstep(0.62, 1.55, d));
  w = mix(PUCAT, w, smoothstep(0.015, 0.30, d));
  w = mix(JINGGA, w, smoothstep(-0.045, 0.135, d));

  // Di bawah ufuk masih gelap saat malam, lalu dipenuhi cahaya saat matahari terbit.
  float terbit = smoothstep(0.38, 1.0, uFajar);
  w = mix(mix(BARA, JINGGA, terbit), w, smoothstep(-0.34, -0.015, d));
  w = mix(mix(TINTA, FAJAR, terbit), w, smoothstep(-0.95, -0.24, d));
  vec2 m = p - vec2(0.70, ufuk + 0.16);
  w += terbit * vec3(0.40, 0.30, 0.17) * exp(-dot(m, m) * 6.0);

  // Sutra cahaya tipis yang memberi kaca sesuatu untuk dibiaskan.
  float sutra = 1.0 - abs(sin(lipat * 2.6 + p.y * 2.4 + p.x * 0.9));
  w += pow(sutra, 7.0) * mix(vec3(0.030, 0.085, 0.088), vec3(0.16, 0.08, 0.04), uFajar)
     * smoothstep(1.9, 0.2, abs(d));
  return w;
}

// Sudut memakai pangkat tiga supaya lengkungnya menyambung halus. Bentuk yang ujungnya bulat penuh
// tetap memakai busur lingkaran, supaya serasi dengan sakelar dan tetesan hari.
float jarakTepi(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  vec2 m = max(q, 0.0);
  float sudut = r > min(b.x, b.y) * 0.98
      ? length(m)
      : pow(m.x * m.x * m.x + m.y * m.y * m.y, 1.0 / 3.0);
  return sudut + min(max(q.x, q.y), 0.0) - r;
}

float derau(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453) - 0.5; }

void main() {
  vec2 f = FlutterFragCoord().xy;
  vec2 g = uAsal + f;
  // Derau setengah tingkat warna menghapus garis-garis pada gradien gelap.
  vec3 halus = vec3(derau(g * uRasio) / 170.0);

  if (uPanel.x <= 0.0) {
    hasil = vec4(langit(g) + halus, 1.0);
    return;
  }

  vec2 b = uPanel * 0.5;
  vec2 c = f - b;
  float d = jarakTepi(c, b, uSudut);
  float tutup = clamp(0.5 - d * uRasio, 0.0, 1.0);
  if (tutup <= 0.0) {
    hasil = vec4(0.0);
    return;
  }

  vec2 e = vec2(0.6, 0.0);
  vec2 n = vec2(jarakTepi(c + e.xy, b, uSudut) - jarakTepi(c - e.xy, b, uSudut),
                jarakTepi(c + e.yx, b, uSudut) - jarakTepi(c - e.yx, b, uSudut));
  n /= max(length(n), 0.0001);

  float tepi = smoothstep(-uTebal, 0.0, d);
  float lensa = tepi * tepi * tepi;
  vec2 bias = -n * lensa * uTebal * 7.0;
  // Merah, hijau, dan biru dibelokkan berbeda, seperti tepi kaca tebal.
  vec3 w = lensa > 0.004
      ? vec3(langit(g + bias).r, langit(g + bias * 1.10).g, langit(g + bias * 1.22).b)
      : langit(g);

  // Makin pekat isinya, makin sedikit biasan yang tembus, jadi tombol utama tetap bersih.
  w = mix(w, uIsi.rgb, uIsi.a * (1.0 - lensa * 0.75 * (1.0 - uIsi.a)));

  vec2 sinar = vec2(-0.42, -0.91);
  float kilap = pow(max(dot(n, sinar), 0.0), 1.6) * 0.62
              + pow(max(dot(n, -sinar), 0.0), 3.0) * 0.30 + 0.07;
  float garis = smoothstep(-1.5, -0.35, d);
  w += garis * kilap * vec3(0.92, 1.0, 0.97);
  w += lensa * kilap * 0.13;

  hasil = vec4(w + halus, 1.0) * tutup;
}
