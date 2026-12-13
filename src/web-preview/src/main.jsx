import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App.jsx';
import './core/theme.css';

// Block copying text anywhere in the app: no selection, no copy/cut events.
document.addEventListener('selectstart', (e) => e.preventDefault());
document.addEventListener('copy', (e) => e.preventDefault());
document.addEventListener('cut', (e) => e.preventDefault());

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
