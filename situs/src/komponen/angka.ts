/** Garis tengah setiap angka pada kisi setinggi 100, sama dengan `angka_cair.dart`. */
export const BENTUK: Record<string, { lebar: number; jalur: string }> = {
  '0': { lebar: 56, jalur: 'M28 0A28 28 0 0 1 56 28V72A28 28 0 0 1 0 72V28A28 28 0 0 1 28 0Z' },
  '1': { lebar: 24, jalur: 'M0 17Q15 12 24 0V100' },
  '2': { lebar: 54, jalur: 'M1 27C1 11 12 0 27 0C42 0 53 11 53 26C53 50 24 66 0 100H54' },
  '3': {
    lebar: 55,
    jalur:
      'M3 20C7 7 16 0 28 0C43 0 52 10 52 23C52 37 42 46 26 46C44 46 55 57 55 73C55 89 43 100 27 100C13 100 3 92 0 78',
  },
  '4': { lebar: 58, jalur: 'M36 0L1 66Q-1 71 5 71H58M43 45V100' },
  '5': {
    lebar: 55,
    jalur:
      'M49 0H13Q8 0 7.5 5L4 47C11 40 19 37 28 37C44 37 55 50 55 68C55 87 43 100 27 100C14 100 4 93 0 81',
  },
  '6': {
    lebar: 56,
    jalur:
      'M41 0C19 22 0 46 0 72C0 88 12 100 28 100C44 100 56 88 56 72C56 56 44 44 28 44C14 44 4 53 1 65',
  },
  '7': { lebar: 52, jalur: 'M0 0H47Q53 0 51 5L16 100' },
  '8': {
    lebar: 56,
    jalur: 'M28 0A24 23 0 0 1 28 46A24 23 0 0 1 28 0ZM28 46A28 27 0 0 1 28 100A28 27 0 0 1 28 46Z',
  },
  // Sembilan adalah enam yang diputar setengah lingkaran.
  '9': {
    lebar: 56,
    jalur:
      'M15 100C37 78 56 54 56 28C56 12 44 0 28 0C12 0 0 12 0 28C0 44 12 56 28 56C42 56 52 47 55 35',
  },
  '.': { lebar: 1, jalur: 'M0 99.5L0.5 100' },
}

export const JARAK_ANTAR = 21
