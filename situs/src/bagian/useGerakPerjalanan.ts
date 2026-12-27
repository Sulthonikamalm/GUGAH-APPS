import { useGSAP } from '@gsap/react'
import gsap from 'gsap'
import { useState, type RefObject } from 'react'
import { GERAK_BIASA } from '../gerak/gulir'
import { halaman, type Medan } from '../langit/medan'
import { BABAK, FAJAR_AWAL, adeganPada, fajarPada, hitunganPada, type Adegan } from './adegan'

/** Tempat HP di setiap babak. Di layar sempit HP selalu di tengah, di bawah tulisannya. */
const TEMPAT = {
  lebar: {
    pembuka: { x: '23vw', y: '9svh', rotationY: -24, rotationX: 9, rotationZ: 4, scale: 1.08 },
    samping: { x: '21vw', y: '2svh', rotationY: 0, rotationX: 0, rotationZ: 0, scale: 1 },
    tengah: { x: 0, y: '1svh', scale: 1 },
  },
  sempit: {
    pembuka: { x: 0, y: '43svh', rotationY: 0, rotationX: 14, rotationZ: 0, scale: 1.1 },
    samping: { x: 0, y: '18svh', rotationY: 0, rotationX: 0, rotationZ: 0, scale: 0.94 },
    tengah: { x: 0, y: '13svh', scale: 0.86 },
  },
}

const sama = (a: Adegan, b: Adegan) => JSON.stringify(a) === JSON.stringify(b)

/** Seluruh perjalanan digerakkan oleh satu garis waktu yang diikat ke gulir. */
export function useGerakPerjalanan(akar: RefObject<HTMLElement | null>, medan: Medan) {
  const [adegan, setAdegan] = useState(() => adeganPada(0))

  useGSAP(
    () => {
      const terapkan = (t: number) => {
        const baru = adeganPada(t)
        setAdegan((lama) => (sama(lama, baru) ? lama : baru))
        halaman.fajar = fajarPada(t)
        medan.fajar = baru.layar === 'alarm' ? 0.24 : Math.max(0.28, halaman.fajar)
      }

      gsap
        .matchMedia(akar)
        .add(
          { lebar: '(min-width: 861px)', biasa: GERAK_BIASA, semua: 'all' },
          ({ conditions }) => {
            const { lebar, biasa } = conditions as { lebar: boolean; biasa: boolean }
            const tempat = lebar ? TEMPAT.lebar : TEMPAT.sempit
            const garis = gsap.timeline({
              defaults: { ease: 'none' },
              scrollTrigger: {
                trigger: akar.current,
                start: 'top top',
                end: 'bottom bottom',
                scrub: biasa ? 0.5 : true,
              },
            })
            const ayun = gsap.quickSetter('.panggung__ayun', 'css') as (
              nilai: gsap.TweenVars,
            ) => void
            garis.eventCallback('onUpdate', () => {
              const t = garis.time()
              terapkan(t)
              if (!biasa) return
              // Satu ayunan penuh setiap hitungan, jadi HP berhenti tepat di tengah.
              const lengkung = Math.sin(hitunganPada(t) * Math.PI)
              if (t < BABAK.langkah) ayun({ rotation: lengkung * 11, x: lengkung * 34, y: 0 })
              else ayun({ rotation: lengkung * 2.5, x: lengkung * 6, y: -Math.abs(lengkung) * 16 })
            })

            const muncul = (kelas: string, dari: number, sampai: number) => {
              garis
                .fromTo(
                  kelas,
                  { autoAlpha: 0, y: 40 },
                  { autoAlpha: 1, y: 0, duration: 0.25 },
                  dari,
                )
                .to(kelas, { autoAlpha: 0, y: -40, duration: 0.22 }, sampai - 0.22)
            }
            const nyalakan = (kelas: string, dari: number, lama: number) =>
              garis.fromTo(
                `${kelas} .kata`,
                { opacity: 0.14 },
                { opacity: 1, duration: 0.12, stagger: { amount: lama } },
                dari,
              )

            garis
              .set({}, {}, BABAK.akhir)
              .fromTo('.panggung__hp', tempat.pembuka, { ...tempat.samping, duration: 0.95 }, 0.05)
              .to('.pembuka', { autoAlpha: 0, y: '-14svh', duration: 0.5 }, 0.15)
            muncul('.masalah--1', BABAK.biasa - 0.1, BABAK.tekan)
            nyalakan('.masalah--1', BABAK.biasa + 0.1, 0.55)
            muncul('.masalah--2', BABAK.tekan, BABAK.gugah)
            nyalakan('.masalah--2', BABAK.tekan + 0.2, 0.5)
            muncul('.masalah--3', BABAK.gugah, BABAK.tengah + 0.15)
            nyalakan('.masalah--3', BABAK.gugah + 0.15, 0.4)

            garis
              .fromTo(
                '.telunjuk',
                { autoAlpha: 0, x: 60, y: 90 },
                { autoAlpha: 1, x: 0, y: 0, duration: 0.35 },
                BABAK.tekan + 0.1,
              )
              .to('.telunjuk', { scale: 0.72, duration: 0.08 }, BABAK.tekan + 0.46)
              .to('.telunjuk', { autoAlpha: 0, scale: 1, duration: 0.05 }, BABAK.tekan + 0.56)
              .to(
                '.panggung__hp',
                { ...tempat.tengah, duration: 0.6, ease: 'power2.inOut' },
                BABAK.tengah,
              )
              .fromTo(
                '.apit--kiri',
                { autoAlpha: 0, x: '18vw' },
                { autoAlpha: 1, x: 0, duration: 0.4 },
                BABAK.tengah + 0.3,
              )
              .fromTo(
                '.apit--kanan',
                { autoAlpha: 0, x: '-18vw' },
                { autoAlpha: 1, x: 0, duration: 0.4 },
                BABAK.tengah + 0.3,
              )
            muncul('.tahap--goyang', BABAK.goyang - 0.15, BABAK.langkah)
            muncul('.tahap--langkah', BABAK.langkah, BABAK.jeda)
            muncul('.jejak', BABAK.langkah, BABAK.jeda + 0.1)
            muncul('.tahap--jeda', BABAK.jeda, BABAK.cek)
            muncul('.tahap--cek', BABAK.cek, BABAK.usai)
            garis
              // Tombol jawab keluar dari layar HP supaya jelas apa yang harus ditahan.
              .fromTo(
                '.jawab',
                { autoAlpha: 0, scale: 0.6, y: 0 },
                { autoAlpha: 1, scale: 1, y: '-3svh', duration: 0.35, ease: 'back.out(1.6)' },
                BABAK.cek + 0.15,
              )
              .to('.jawab', { scale: 1.06, duration: 0.1 }, BABAK.cek + 0.55)
              .fromTo('.jawab__isi', { scaleX: 0 }, { scaleX: 1, duration: 0.7 }, BABAK.cek + 0.55)
              .to('.jawab', { autoAlpha: 0, scale: 0.9, duration: 0.15 }, BABAK.usai - 0.2)
              .to('.apit', { autoAlpha: 0, duration: 0.25 }, BABAK.usai)
              .to('.panggung__hp', { y: '-24svh', autoAlpha: 0, duration: 0.55 }, BABAK.usai + 0.1)
            terapkan(garis.time())
          },
        )

      gsap.matchMedia(akar).add(GERAK_BIASA, () => {
        if (window.scrollY > 10) return
        const masuk = gsap.timeline({ paused: true })
        // Lebar setiap huruf dikunci, supaya huruf yang menebal tidak menggeser tetangganya.
        void document.fonts.ready.then(() => {
          gsap.set('.pembuka__huruf', { fontWeight: 300 })
          gsap.set('.pembuka__huruf', { width: (_, huruf: HTMLElement) => huruf.offsetWidth })
          masuk.play()
        })
        masuk
          .fromTo(
            halaman,
            { fajar: 0 },
            { fajar: FAJAR_AWAL, duration: 2.4, ease: 'power2.out' },
            0,
          )
          .fromTo(
            '.pembuka__huruf',
            { yPercent: 46, autoAlpha: 0 },
            { yPercent: 0, autoAlpha: 1, duration: 0.5, stagger: 0.13 },
            0.35,
          )
          .fromTo(
            '.pembuka__huruf',
            { fontWeight: 900 },
            {
              fontWeight: 300,
              duration: 1.1,
              stagger: 0.13,
              ease: 'elastic.out(1, 0.45)',
              clearProps: 'width',
            },
            0.4,
          )
          .fromTo(
            '.panggung__masuk',
            { y: '70vh', rotation: 7 },
            { y: 0, rotation: 0, duration: 1.5, ease: 'expo.out' },
            0.6,
          )
          .fromTo(
            '.ponsel',
            { x: 0 },
            { x: 7, duration: 0.05, repeat: 9, yoyo: true, ease: 'none', immediateRender: false },
            2.0,
          )
          .fromTo(
            '.pembuka__susul',
            { y: 28, autoAlpha: 0 },
            { y: 0, autoAlpha: 1, stagger: 0.12 },
            1.05,
          )
      })
    },
    { scope: akar },
  )

  return adegan
}
