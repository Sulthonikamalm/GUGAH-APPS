const JARI = [46, 30] as const
const LAJU = [130, 330] as const
const UMUR = [4, 2.6] as const
/** Setelah bola ini tingkat kesulitannya tidak naik lagi. */
const BOLA_TERSULIT = 10
/** Ujung jari menutupi bolanya, jadi meleset sedikit masih dihitung kena. */
const KELONGGARAN = 8
const BELOKAN = 2.4
const PERCOBAAN = 12

const antara = ([awal, akhir]: readonly [number, number], bagian: number) =>
  awal + (akhir - awal) * bagian
const jepit = (nilai: number, bawah: number, atas: number) =>
  Math.min(Math.max(nilai, bawah), Math.max(bawah, atas))

export interface Titik {
  x: number
  y: number
}

/** Satu bola yang terus berpindah, aturannya sama dengan `permainan_bola.dart` di aplikasi. */
export class PermainanBola {
  letak: Titik = { x: 0, y: 0 }
  private lebar = 0
  private tinggi = 0
  private arah = 0
  private usia = 0
  private kesulitan = 0

  get jari() {
    return antara(JARI, this.kesulitan)
  }

  /** Sisa waktu bola ini, dari 1 sampai 0. */
  get sisa() {
    return Math.max(0, 1 - this.usia / antara(UMUR, this.kesulitan))
  }

  /** Memunculkan bola baru, jauh dari letak bola sebelumnya. */
  lempar(lebar: number, tinggi: number, sudahKena: number) {
    const lama = this.letak
    Object.assign(this, { lebar, tinggi, usia: 0, arah: Math.random() * 2 * Math.PI })
    this.kesulitan = Math.min(1, sudahKena / BOLA_TERSULIT)
    for (let i = 0; i < PERCOBAAN; i++) {
      this.letak = this.diArena({ x: Math.random() * lebar, y: Math.random() * tinggi })
      const jauh = Math.hypot(this.letak.x - lama.x, this.letak.y - lama.y)
      if (jauh > Math.min(lebar, tinggi) / 3) return
    }
  }

  /** Memajukan bola. Hasil benar berarti waktunya habis sebelum kena. */
  maju(detik: number) {
    this.usia += detik
    this.arah += Math.sin(this.usia * 3) * BELOKAN * detik
    const jarak = antara(LAJU, this.kesulitan) * detik
    const baru = {
      x: this.letak.x + Math.cos(this.arah) * jarak,
      y: this.letak.y + Math.sin(this.arah) * jarak,
    }
    this.letak = this.diArena(baru)
    if (this.letak.x !== baru.x) this.arah = Math.PI - this.arah
    if (this.letak.y !== baru.y) this.arah = -this.arah
    return this.sisa === 0
  }

  /** Ketukan maupun tebasan dari [dari] ke [ke] yang melewati bola. */
  kena(dari: Titik, ke: Titik) {
    const garis = { x: ke.x - dari.x, y: ke.y - dari.y }
    const panjang = garis.x ** 2 + garis.y ** 2
    const { x, y } = this.letak
    const bagian = panjang ? ((x - dari.x) * garis.x + (y - dari.y) * garis.y) / panjang : 0
    const t = jepit(bagian, 0, 1)
    const jauh = Math.hypot(dari.x + garis.x * t - x, dari.y + garis.y * t - y)
    return jauh <= this.jari + KELONGGARAN
  }

  private diArena({ x, y }: Titik): Titik {
    const { jari } = this
    return { x: jepit(x, jari, this.lebar - jari), y: jepit(y, jari, this.tinggi - jari) }
  }
}
