import { useSyncExternalStore } from 'react'
import { PUTARAN_MS, type Hentakan, type IdNada } from '../data/nada'

export type Pemilik = 'getaran' | 'giliran' | 'demo'

interface Putaran {
  pemilik: Pemilik
  id: IdNada
}

const VOLUME_AWAL = 0.3
const LAMA_NAIK_DETIK = 15
const VOLUME_REDAM = 0.5
const GETAR_TERPENDEK_MS = 40

/** Satu suara untuk seluruh halaman, beserta pola getar yang berjalan bersamanya. */
class Pemutar {
  private konteks?: AudioContext
  private sumber?: AudioBufferSourceNode
  private peredam?: GainNode
  private mulaiPada = 0
  private pewaktuGetar = 0
  private pola: Hentakan[] = []
  private teredam = false
  private kini: Putaran | null = null
  private readonly simpanan = new Map<IdNada, Promise<AudioBuffer>>()
  private readonly pendengar = new Set<() => void>()

  langgan = (pendengar: () => void) => {
    this.pendengar.add(pendengar)
    return () => void this.pendengar.delete(pendengar)
  }

  cuplikan = () => this.kini

  /** Harus dipanggil dari ketukan pengunjung, karena peramban melarang bunyi tanpa diminta. */
  async putar(pemilik: Pemilik, id: IdNada, pola: Hentakan[], bertahap = false) {
    this.berhenti()
    const putaran = { pemilik, id }
    this.kini = putaran
    this.pola = pola
    this.kabarkan()
    const konteks = (this.konteks ??= new AudioContext())
    void konteks.resume()
    let isi: AudioBuffer
    try {
      isi = await this.muat(konteks, id)
    } catch (sebab) {
      console.error(`Nada ${id} tidak bisa dimuat`, sebab)
      if (this.kini === putaran) this.berhenti()
      return
    }
    // Pengunjung bisa sudah memilih nada lain selagi yang ini dimuat.
    if (this.kini !== putaran) return
    const [sumber, naik, peredam] = [
      konteks.createBufferSource(),
      konteks.createGain(),
      konteks.createGain(),
    ]
    sumber.buffer = isi
    sumber.loop = true
    sumber.loopEnd = PUTARAN_MS / 1000
    naik.gain.value = bertahap ? VOLUME_AWAL : 1
    naik.gain.linearRampToValueAtTime(1, konteks.currentTime + LAMA_NAIK_DETIK)
    sumber.connect(naik).connect(peredam).connect(konteks.destination)
    sumber.start()
    this.sumber = sumber
    this.peredam = peredam
    this.mulaiPada = konteks.currentTime
    this.getarkan()
  }

  /** Mengganti pola tanpa mengulang suara. */
  gantiPola(pola: Hentakan[]) {
    this.pola = pola
    if (this.sumber) this.getarkan()
  }

  /** Getaran berhenti dan suara mengecil selama pengunjung berjalan. */
  redam(aktif: boolean) {
    if (aktif === this.teredam || !this.peredam || !this.konteks) return
    this.teredam = aktif
    this.peredam.gain.setTargetAtTime(aktif ? VOLUME_REDAM : 1, this.konteks.currentTime, 0.08)
    this.getarkan()
  }

  berhenti() {
    clearTimeout(this.pewaktuGetar)
    if (this.sumber) {
      this.sumber.stop()
      this.sumber = undefined
      navigator.vibrate?.(0)
    }
    this.teredam = false
    if (!this.kini) return
    this.kini = null
    this.kabarkan()
  }

  /** Letak suara di dalam satu putaran, atau kosong saat hening. */
  posisiMs(): number | null {
    if (!this.sumber || !this.konteks) return null
    return ((this.konteks.currentTime - this.mulaiPada) * 1000) % PUTARAN_MS
  }

  /** Kekuatan hentakan yang sedang terasa, 0 sampai 1. */
  hentakanKini(): number {
    const posisi = this.posisiMs()
    if (posisi === null || this.teredam) return 0
    const ini = this.pola.find((satu) => posisi >= satu.mulai && posisi < satu.mulai + satu.durasi)
    return ini ? ini.kekuatan / 255 : 0
  }

  /** HP pengunjung ikut bergetar dengan pola yang sama, bila perambannya mengizinkan. */
  private getarkan() {
    clearTimeout(this.pewaktuGetar)
    const posisi = this.posisiMs()
    if (posisi === null || !navigator.vibrate) return
    navigator.vibrate(this.teredam ? 0 : polaPeramban(this.pola, posisi))
    this.pewaktuGetar = window.setTimeout(() => this.getarkan(), PUTARAN_MS - posisi)
  }

  private muat(konteks: AudioContext, id: IdNada) {
    let janji = this.simpanan.get(id)
    if (!janji) {
      janji = fetch(`nada/${id}.mp3`)
        .then((jawaban) => {
          if (!jawaban.ok) throw new Error(`Status ${jawaban.status}`)
          return jawaban.arrayBuffer()
        })
        .then((isi) => konteks.decodeAudioData(isi))
      janji.catch(() => this.simpanan.delete(id))
      this.simpanan.set(id, janji)
    }
    return janji
  }

  private kabarkan() {
    for (const pendengar of this.pendengar) pendengar()
  }
}

/** Peramban hanya bisa menyala atau mati, jadi kekuatan diganti lama getar seperti di aplikasi. */
function polaPeramban(pola: Hentakan[], dari: number): number[] {
  const hasil: number[] = []
  let letak = dari
  for (const { mulai, durasi, kekuatan } of pola) {
    if (mulai < dari) continue
    const lama = Math.max((durasi * kekuatan) / 255, Math.min(durasi, GETAR_TERPENDEK_MS))
    if (!hasil.length) hasil.push(0)
    hasil.push(Math.round(mulai - letak), Math.round(lama))
    letak = mulai + lama
  }
  return hasil
}

export const pemutar = new Pemutar()

/** Nada yang sedang berbunyi milik [pemilik], atau kosong. */
export function useBerbunyi(pemilik: Pemilik): IdNada | null {
  const kini = useSyncExternalStore(pemutar.langgan, pemutar.cuplikan)
  return kini?.pemilik === pemilik ? kini.id : null
}
