import { spawn } from 'node:child_process'
import { existsSync, mkdtempSync, readdirSync } from 'node:fs'
import { homedir, tmpdir } from 'node:os'
import { join } from 'node:path'

const tidur = (ms) => new Promise((lanjut) => setTimeout(lanjut, ms))

/** Chrome khusus perekaman milik Playwright. Pasang dengan `npx playwright install chromium`. */
function cariPeramban() {
  const gudang = [join(process.env.LOCALAPPDATA ?? '', 'ms-playwright'), join(homedir(), '.cache/ms-playwright')]
  const isi = [
    'chrome-headless-shell-win64/chrome-headless-shell.exe',
    'chrome-headless-shell-linux64/chrome-headless-shell',
  ]
  for (const tempat of gudang.filter(existsSync))
    for (const versi of readdirSync(tempat).filter((nama) => nama.startsWith('chromium_headless_shell')).reverse())
      for (const satu of isi) if (existsSync(join(tempat, versi, satu))) return join(tempat, versi, satu)
  throw new Error('Chrome perekam belum ada. Jalankan: npx playwright install chromium')
}

/**
 * Membuka halaman layar di peramban tanpa jendela, lalu mengembalikan alat untuk memutar dan memotretnya.
 * Peramban hanya menggambar saat diperintah, jadi tidak ada bingkai yang terlewat atau ganda.
 */
export async function bukaLayar({ rasio, porta, lebar, tinggi }) {
  const proses = spawn(
    cariPeramban(),
    [
      `--remote-debugging-port=${porta}`, `--user-data-dir=${mkdtempSync(join(tmpdir(), 'film-gugah-'))}`,
      `--force-device-scale-factor=${rasio}`, '--enable-begin-frame-control',
      '--run-all-compositor-stages-before-draw', '--disable-new-content-rendering-timeout',
      '--hide-scrollbars', '--force-color-profile=srgb', '--ignore-gpu-blocklist', '--enable-gpu',
      ...(process.platform === 'win32' ? ['--use-angle=d3d11'] : []), 'about:blank',
    ],
    { stdio: 'ignore' },
  )
  let versi
  for (let i = 0; i < 80 && !versi; i++) {
    await tidur(150)
    versi = await fetch(`http://127.0.0.1:${porta}/json/version`).then((j) => j.json()).catch(() => null)
  }
  const saluran = new WebSocket(versi.webSocketDebuggerUrl)
  await new Promise((lanjut) => (saluran.onopen = lanjut))
  const tunggu = new Map()
  let nomor = 0
  let sessionId
  saluran.onmessage = ({ data }) => {
    const pesan = JSON.parse(data)
    if (pesan.method === 'Runtime.exceptionThrown')
      console.error('GALAT', pesan.params.exceptionDetails.exception?.description?.slice(0, 400))
    tunggu.get(pesan.id)?.(pesan)
    tunggu.delete(pesan.id)
  }
  const kirim = (method, params = {}) =>
    new Promise((lanjut) => {
      tunggu.set(++nomor, lanjut)
      saluran.send(JSON.stringify({ id: nomor, method, params, sessionId }))
    })
  const jalankan = async (expression) => {
    const { result } = await kirim('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true })
    if (result.exceptionDetails) throw new Error(result.exceptionDetails.exception?.description)
    return result.result.value
  }
  let detak = 1000
  const gambar = async (screenshot) => {
    const { result } = await kirim('HeadlessExperimental.beginFrame', {
      frameTimeTicks: (detak += 16), interval: 16, ...(screenshot && { screenshot }),
    })
    return result?.screenshotData
  }

  const { result } = await kirim('Target.createTarget', {
    url: 'about:blank', width: lebar, height: tinggi, enableBeginFrameControl: true,
  })
  sessionId = (await kirim('Target.attachToTarget', { targetId: result.targetId, flatten: true })).result.sessionId
  await kirim('Page.enable')
  await kirim('Runtime.enable')
  void kirim('Page.navigate', { url: 'http://localhost:5199/' })
  for (let i = 0; i < 200; i++) {
    await tidur(100)
    await gambar()
    if (await jalankan('!!window.layar && document.fonts.status === "loaded"')) break
  }

  return {
    jalankan,
    maju: (ms, kali = 1) => jalankan(`(async()=>{for(let i=0;i<${kali};i++)await majukan(${ms})})()`),
    potret: async (quality = 93) => {
      const isi = await gambar({ format: 'jpeg', quality, optimizeForSpeed: true })
      if (!isi) throw new Error('Bingkai kosong')
      return Buffer.from(isi, 'base64')
    },
    tutup: () => {
      saluran.close()
      proses.kill()
    },
  }
}
