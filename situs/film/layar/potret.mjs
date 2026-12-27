/**
 * Memotret layar aplikasi untuk dipasang di HP 3D.
 * Pakai: jalankan `npx vite --config film/vite.config.ts`, lalu `node film/layar/potret.mjs <folder hasil>`
 */
import { mkdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { bukaLayar } from './peramban.mjs'

const [folder] = process.argv.slice(2)
const LEBAR = 393
const TINGGI = 873
const KETAJAMAN = 5
const SELANG = 1000 / 30
/** Cukup lama supaya setiap gerakan masuk di aplikasi sudah selesai. */
const TENANG = 60

mkdirSync(folder, { recursive: true })
const layar = await bukaLayar({ rasio: KETAJAMAN, porta: 9460, lebar: LEBAR, tinggi: TINGGI })
const simpan = async (nama) => writeFileSync(join(folder, `${nama}.jpg`), await layar.potret(94))
async function tampil(nama, tampilan) {
  await layar.jalankan(`window.layar.tampil(${JSON.stringify(tampilan)})`)
  await layar.maju(SELANG, TENANG)
  await simpan(nama)
}
const dering = (tahap, hitungan, target, sisaDetik, jam, tombol) => ({
  layar: 'dering', jam, tombol, keadaan: { tahap, hitungan, target, sisaDetik },
})
const DARURAT = 'Darurat: tahan 60 detik'

for (const jam of ['05:00', '05:10', '05:20', '05:30', '05:40', '05:50', '06:00'])
  await tampil(`biasa_${jam.replace(':', '')}`, { layar: 'biasa', jam })
await tampil('biasa_tekan', { layar: 'biasa', jam: '05:00', ditekan: true })
await tampil('siang', { layar: 'siang' })
await tampil('alarm', { layar: 'alarm' })
for (let i = 0; i <= 20; i++) await tampil(`goyang_${i}`, dering('goyang', i, 20, 0, '05.00', DARURAT))
for (let i = 0; i <= 30; i++) await tampil(`langkah_${i}`, dering('langkah', i, 30, 0, '05.01', DARURAT))
await tampil('jeda', dering('jeda', 0, 0, 299, '05.02'))
for (const sisa of [60, 59, 58, 57]) {
  await tampil(`cek_${sisa}`, dering('cek', 0, 0, sisa, '05.07', 'Tahan 3 detik, saya bangun'))
  await tampil(`tahan_${sisa}`, dering('cek', 0, 0, sisa, '05.07', 'Jangan dilepas'))
}

await tampil('ubah_awal', { layar: 'ubah' })
await layar.jalankan('void window.layar.ubah({ jam: 0.3, hari: 1.9, nada: 3.2 })')
for (let i = 0; i < 165; i++) {
  await simpan(`ubah_${String(i).padStart(3, '0')}`)
  await layar.maju(SELANG)
}
layar.tutup()
