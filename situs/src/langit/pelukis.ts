import { PECAHAN, TITIK } from './shader'

/** Lebih tajam dari ini tidak lagi terlihat, tetapi tetap membebani HP. */
const RASIO_TERTINGGI = 2
export const rasioLayar = () => Math.min(window.devicePixelRatio || 1, RASIO_TERTINGGI)

type Pasangan = [number, number]
export type Warna = [number, number, number, number]

export interface Lukisan {
  /** Ukuran layar tempat langitnya dihitung. */
  layar: Pasangan
  fajar: number
  siang: number
  /** Letak dan ukuran panel kaca. Tanpa panel, yang dilukis hanya langit. */
  asal?: Pasangan
  panel?: Pasangan
  sudut?: number
  isi?: Warna
}

const TEBAL_TEPI = 16
const NAMA = [
  'uKanvas',
  'uSiang',
  'uLayar',
  'uAsal',
  'uPanel',
  'uSudut',
  'uTebal',
  'uFajar',
  'uRasio',
  'uIsi',
] as const

/** Satu konteks WebGL untuk semua langit dan kaca. Hasilnya disalin ke kanvas tujuan. */
class Pelukis {
  private readonly kanvas = document.createElement('canvas')
  private readonly gl: WebGL2RenderingContext | null
  private letak = {} as Record<(typeof NAMA)[number], WebGLUniformLocation | null>

  constructor() {
    // Tepi kaca sudah dihaluskan oleh shader, jadi penghalus bawaan hanya membuang tenaga.
    this.gl = this.kanvas.getContext('webgl2', { antialias: false, depth: false })
    this.siapkan()
    this.kanvas.addEventListener('webglcontextlost', (kejadian) => kejadian.preventDefault())
    this.kanvas.addEventListener('webglcontextrestored', () => this.siapkan())
  }

  private siapkan() {
    const { gl } = this
    if (!gl) return
    const program = gl.createProgram()
    for (const [jenis, isi] of [
      [gl.VERTEX_SHADER, TITIK],
      [gl.FRAGMENT_SHADER, PECAHAN],
    ] as const) {
      const shader = gl.createShader(jenis)!
      gl.shaderSource(shader, isi)
      gl.compileShader(shader)
      gl.attachShader(program, shader)
    }
    gl.linkProgram(program)
    if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
      console.error('Shader langit gagal disusun', gl.getProgramInfoLog(program))
      return
    }
    gl.useProgram(program)
    for (const nama of NAMA) this.letak[nama] = gl.getUniformLocation(program, nama)
  }

  /** Tanpa WebGL, kanvas dibiarkan kosong dan warna polos dari CSS yang terlihat. */
  lukis(tujuan: HTMLCanvasElement, isi: Lukisan, rasio: number) {
    const { gl, letak } = this
    if (!gl || gl.isContextLost() || !letak.uLayar) return
    const [lebar, tinggi] = (isi.panel ?? isi.layar).map((sisi) =>
      Math.max(1, Math.round(sisi * rasio)),
    ) as Pasangan
    // Dibuat sebesar jendela sejak awal, karena membesarkannya saat digulir terasa tersendat.
    const [luas, jangkung] = [window.innerWidth, window.innerHeight].map((sisi) =>
      Math.ceil(sisi * rasioLayar()),
    ) as Pasangan
    if (this.kanvas.width < Math.max(lebar, luas)) this.kanvas.width = Math.max(lebar, luas)
    if (this.kanvas.height < Math.max(tinggi, jangkung))
      this.kanvas.height = Math.max(tinggi, jangkung)

    gl.viewport(0, 0, lebar, tinggi)
    gl.uniform2f(letak.uKanvas, lebar, tinggi)
    gl.uniform1f(letak.uSiang!, isi.siang)
    gl.uniform2f(letak.uLayar, ...isi.layar)
    gl.uniform2f(letak.uAsal, ...(isi.asal ?? [0, 0]))
    gl.uniform2f(letak.uPanel, ...(isi.panel ?? [0, 0]))
    gl.uniform1f(letak.uSudut, isi.sudut ?? 0)
    gl.uniform1f(letak.uTebal, Math.min(TEBAL_TEPI, Math.min(...(isi.panel ?? [2, 2])) / 2))
    gl.uniform1f(letak.uFajar, isi.fajar)
    gl.uniform1f(letak.uRasio, rasio)
    gl.uniform4f(letak.uIsi, ...(isi.isi ?? [0, 0, 0, 0]))
    gl.drawArrays(gl.TRIANGLES, 0, 3)

    if (tujuan.width !== lebar) tujuan.width = lebar
    if (tujuan.height !== tinggi) tujuan.height = tinggi
    // Bentuknya sudah digambar shader, jadi warna dan sudut cadangan dari CSS dilepas.
    tujuan.dataset.dilukis = ''
    const alas = tujuan.getContext('2d')!
    alas.globalCompositeOperation = 'copy'
    alas.drawImage(this.kanvas, 0, this.kanvas.height - tinggi, lebar, tinggi, 0, 0, lebar, tinggi)
  }
}

export const pelukis = new Pelukis()
