import gsap from 'gsap'

const JARAK_ANGKA = 92

const klik = (pemilih: string, urutan = 0) =>
  document.querySelectorAll<HTMLElement>(pemilih)[urutan]!.click()

/** Memutar roda jam dengan menyeretnya, persis seperti jari. */
function putarRoda(garis: gsap.core.Timeline, urutan: number, langkah: number, pada: number, lama: number) {
  const seret = { y: 0 }
  const kirim = (jenis: string) =>
    document.querySelectorAll<HTMLElement>('.roda')[urutan]!.dispatchEvent(
      new PointerEvent(jenis, { bubbles: true, pointerId: 1, clientY: 436 - seret.y * langkah * JARAK_ANGKA }),
    )
  garis
    .call(() => kirim('pointerdown'), undefined, pada)
    .to(seret, { y: 1, duration: lama, ease: 'power2.inOut', onUpdate: () => kirim('pointermove') }, pada + 0.01)
    .call(() => kirim('pointermove'), undefined, pada + lama + 0.02)
    .call(() => kirim('pointerup'), undefined, pada + lama + 0.05)
}

interface Saat {
  jam: number
  hari: number
  nada: number
}

/** Mengatur alarm di aplikasi yang sesungguhnya: 06.10 menjadi 05.00, Senin sampai Jumat, Genderang. */
export function susunUbah({ jam, hari, nada }: Saat) {
  const garis = gsap.timeline()
  putarRoda(garis, 0, -1, jam, 0.4)
  putarRoda(garis, 1, -10, jam + 0.3, 0.8)
  for (let i = 0; i < 5; i++) garis.call(() => klik('.hari button', i), undefined, hari + i * 0.13)
  garis.call(() => klik('.ubah__baris button'), undefined, nada)
  garis.call(() => klik('.pilihan button', 3), undefined, nada + 0.75)
}
