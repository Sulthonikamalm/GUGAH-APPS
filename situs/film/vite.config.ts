import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

/** Film dibuka terpisah dari situs, jadi tidak ikut terbit ke Vercel. */
export default defineConfig({
  root: 'film',
  publicDir: '../public',
  plugins: [react()],
  define: { __UNDUHAN__: '{}' },
  server: { port: 5199, strictPort: true, fs: { allow: ['../..'] } },
})
