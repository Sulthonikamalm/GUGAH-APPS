import './layar-biasa.css'

/** Alarm pada umumnya, sebagai pembanding. Bukan bagian dari Gugah. */
export const LayarBiasa = () => (
  <div className="biasa">
    <p className="biasa__jam">05:00</p>
    <p>Alarm</p>
    <div className="biasa__tombol">
      <span>Tunda</span>
      <span>Matikan</span>
    </div>
  </div>
)

/** Layar kunci beberapa jam setelah alarm tadi dimatikan sambil tidur. */
export const LayarSiang = () => (
  <div className="biasa biasa--siang">
    <p className="biasa__jam">08:52</p>
    <p>3 panggilan tak terjawab</p>
  </div>
)
