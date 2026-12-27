/**
 * Jam buatan. Waktu hanya bergerak saat `majukan` dipanggil, sehingga setiap bingkai film bisa
 * direkam tanpa ada gerakan yang terlewat, selambat apa pun komputernya.
 */
;(() => {
  const TanggalAsli = Date
  const AWAL = new TanggalAsli(2026, 11, 27, 21, 48).getTime()
  const pewaktu = new Map()
  let bingkai = new Map()
  let kini = 0
  let nomor = 0

  performance.now = () => kini
  // Kaca dilukis setajam potretnya, karena kamera sering mendekat.
  Object.defineProperty(window, 'devicePixelRatio', { get: () => 4 })
  window.Date = class extends TanggalAsli {
    constructor(...isi) {
      if (isi.length) super(...isi)
      else super(AWAL + kini)
    }
    static now() {
      return AWAL + kini
    }
  }
  window.requestAnimationFrame = (tugas) => {
    bingkai.set(++nomor, tugas)
    return nomor
  }
  window.cancelAnimationFrame = (id) => bingkai.delete(id)
  const pasang = (ulang) => (tugas, lama = 0, ...isi) => {
    pewaktu.set(++nomor, { tugas: () => tugas(...isi), pada: kini + lama, ulang: ulang && Math.max(1, lama) })
    return nomor
  }
  window.setTimeout = pasang(false)
  window.setInterval = pasang(true)
  window.clearTimeout = window.clearInterval = (id) => pewaktu.delete(id)

  // Semua kanvas dianggap terlihat, karena film tidak pernah digulir.
  window.IntersectionObserver = class {
    constructor(kabarkan) {
      this.kabarkan = kabarkan
    }
    observe() {
      this.kabarkan([{ isIntersecting: true }])
    }
    disconnect() {}
  }

  const mulaiGerak = new WeakMap()
  function samakanGerakCss() {
    for (const gerak of document.getAnimations()) {
      if (!mulaiGerak.has(gerak)) {
        mulaiGerak.set(gerak, kini)
        gerak.pause()
      }
      const lewat = kini - mulaiGerak.get(gerak)
      if (lewat >= gerak.effect.getComputedTiming().endTime) gerak.finish()
      else gerak.currentTime = lewat
    }
  }

  /** Memajukan waktu, lalu menunggu React selesai menggambar. */
  window.majukan = async (ms) => {
    kini += ms
    for (const [id, satu] of [...pewaktu]) {
      if (satu.pada > kini) continue
      if (satu.ulang) satu.pada += satu.ulang
      else pewaktu.delete(id)
      satu.tugas()
    }
    const antrean = bingkai
    bingkai = new Map()
    for (const tugas of antrean.values()) tugas(kini)
    await new Promise((lanjut) => {
      const saluran = new MessageChannel()
      saluran.port1.onmessage = lanjut
      saluran.port2.postMessage(0)
    })
    samakanGerakCss()
  }
})()
