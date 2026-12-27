import { Kaca } from '../../langit/Kaca'

interface Props {
  catatan: string
  saatBerubah: (catatan: string) => void
}

/** Pesan yang ditulis di sini ikut muncul di demo di bawahnya. */
export const UbinCatatan = ({ catatan, saatBerubah }: Props) => (
  <Kaca isi="tahan" className="ubin ubin--catatan muncul">
    <div className="ubin__kata">
      <h3 className="judul-sedang">Pesan dari Anda semalam.</h3>
      <p className="redup">Tulis di sini, lalu temukan lagi saat alarm demo berbunyi.</p>
    </div>
    <Kaca className="catatan">
      <textarea
        aria-label="Pesan untuk diri Anda"
        value={catatan}
        maxLength={120}
        rows={3}
        onChange={(kejadian) => saatBerubah(kejadian.target.value)}
      />
    </Kaca>
  </Kaca>
)
