import React from 'react'
import ReactDOM from 'react-dom/client'
import { BrowserRouter, Routes, Route } from 'react-router-dom'
import App from './App'
import AnimalePage from './AnimalePage'
import AdaposturiPage from './AdaposturiPage'
import AdaugaAnimalPage from './AdaugaAnimalPage'
import Navbar from './Navbar'
import AdoptiiPage from './AdoptiiPage'
import AngajatiPage from './AngajatiPage'
import TransferuriPage from './TransferuriPage'
import RapoartePage from './RapoartePage'


ReactDOM.createRoot(document.getElementById('root') as HTMLElement).render(
  <React.StrictMode>
    <BrowserRouter>
      <Navbar />
      <Routes>
        <Route path="/" element={<App />} />
        <Route path="/animale" element={<AnimalePage />} />
        <Route path="/adaposturi" element={<AdaposturiPage />} />
        <Route path="/adauga-animal" element={<AdaugaAnimalPage />} />
        <Route path="/adoptii" element={<AdoptiiPage />} />
        <Route path="/angajati" element={<AngajatiPage />} />
        <Route path="/transferuri" element={<TransferuriPage />} />
        <Route path="/rapoarte" element={<RapoartePage />} />
      </Routes>
    </BrowserRouter>
  </React.StrictMode>,
)