import { Fragment } from 'react'

/** Gradasi untuk halaman dan untuk layar HP yang selalu malam. Cukup dipasang sekali. */
export const Corak = () => (
  <svg width="0" height="0" style={{ position: 'absolute' }} aria-hidden>
    {['halaman', 'malam'].map((nama) => (
      <Fragment key={nama}>
        <linearGradient
          id={`angka-${nama}`}
          className={nama}
          gradientUnits="userSpaceOnUse"
          x2="0"
          y1="-5"
          y2="105"
        >
          <stop offset="0" stopColor="var(--angka-atas)" />
          <stop offset="1" stopColor="var(--angka-bawah)" />
        </linearGradient>
        <linearGradient id={`cairan-${nama}`} className={nama} x2="0" y2="1">
          <stop offset="0" stopColor="var(--cairan-atas)" />
          <stop offset="1" stopColor="var(--cairan-bawah)" />
        </linearGradient>
      </Fragment>
    ))}
  </svg>
)
