import { useState } from 'react'
import { Routes, Route } from 'react-router-dom'
import './App.scss'
import Home from './pages/Home'

function App() {

  return (
    <>
      <div className="container">
        <Routes>
          <Route path="/" element={<Home />} />
          {/* <Route path="/map" element={<Map />} />
        <Route path="/" element={<Order />} />
        <Route path="/" element={<FoodDetail />} />
        <Route path="/" element={<Talk />} />
        <Route path="/" element={<Info />} /> */}
      </Routes>
      </div>
    </>
  )
}

export default App
