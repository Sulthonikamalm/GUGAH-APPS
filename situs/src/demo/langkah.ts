const SELANG_TERCEPAT_MS = 280
const SELANG_TERLAMA_MS = 1_500
const BATAS_TIMPANG = 0.6
const BERUNTUN_MINIMAL = 4

/** Hanya langkah yang berirama yang dihitung, aturan yang sama dengan `PenghitungLangkah`. */
export class PenghitungLangkah {
  private terakhir = -Infinity
  private selangLalu = Infinity
  private beruntun = 0

  /** Jumlah langkah yang baru dinyatakan sah, bisa nol atau beberapa sekaligus. */
  langkah(waktuMs: number): number {
    const selang = waktuMs - this.terakhir
    this.terakhir = waktuMs
    if (selang < SELANG_TERCEPAT_MS) {
      this.beruntun = 0
      return 0
    }
    const sebelumnya = this.selangLalu
    this.selangLalu = selang
    const timpang =
      sebelumnya <= SELANG_TERLAMA_MS && Math.abs(selang - sebelumnya) > sebelumnya * BATAS_TIMPANG
    this.beruntun = selang > SELANG_TERLAMA_MS || timpang ? 1 : this.beruntun + 1
    if (this.beruntun < BERUNTUN_MINIMAL) return 0
    return this.beruntun === BERUNTUN_MINIMAL ? BERUNTUN_MINIMAL : 1
  }
}
