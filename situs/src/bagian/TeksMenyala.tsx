import { Fragment } from 'react'

/** Kalimat yang kata-katanya dinyalakan satu per satu oleh gulir. */
export const TeksMenyala = ({ className, teks }: { className: string; teks: string }) => (
  <p className={`judul-besar ${className}`}>
    {teks.split(' ').map((kata, urutan) => (
      <Fragment key={urutan}>
        <span className="kata">{kata}</span>{' '}
      </Fragment>
    ))}
  </p>
)
