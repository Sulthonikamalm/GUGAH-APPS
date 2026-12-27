import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './gaya/token.css'
import './gaya/dasar.css'
import { Situs } from './Situs'

createRoot(document.getElementById('akar')!).render(
  <StrictMode>
    <Situs />
  </StrictMode>,
)
