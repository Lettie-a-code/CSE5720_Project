import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import Layout from './components/Layout';
import SearchReservations from './pages/SearchReservations';
import CreateReservation from './pages/CreateReservation';
import './index.css';

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <BrowserRouter>
      <Routes>
        <Route element={<Layout />}>
          <Route path="/" element={<SearchReservations />} />
          <Route path="/new" element={<CreateReservation />} />
        </Route>
      </Routes>
    </BrowserRouter>
  </React.StrictMode>
);
