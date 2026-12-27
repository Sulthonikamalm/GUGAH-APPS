import { statSync } from 'node:fs'
import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

const VERSI = '0.1.0'
const apk = `unduh/gugah-${VERSI}.apk`

export default defineConfig({
  // Alamat relatif, jadi hasilnya bisa ditaruh di folder mana pun.
  base: './',
  plugins: [react()],
  // Ukuran dibaca dari berkasnya, supaya tulisan di tombol unduh selalu benar.
  define: {
    __UNDUHAN__: JSON.stringify({
      versi: VERSI,
      berkas: apk,
      bita: statSync(`public/${apk}`).size,
    }),
  },
  // Shader dan logo dipakai langsung dari folder aplikasi.
  server: { fs: { allow: ['..'] } },
})
