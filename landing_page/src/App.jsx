import React, { useState, useEffect } from 'react';
import Hero from './components/Hero';
import Features from './components/Features';
import Screenshots from './components/Screenshots';
import AppShowcase from './components/AppShowcase';
import Footer from './components/Footer';
import './App.css';

function App() {
  const [isDark, setIsDark] = useState(() => {
    const saved = localStorage.getItem('theme');
    if (saved) return saved === 'dark';
    return true;
  });

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
    localStorage.setItem('theme', isDark ? 'dark' : 'light');
  }, [isDark]);

  return (
    <div className="app-container">
      <div className="bg-blur-top"></div>
      <div className="bg-blur-bottom"></div>
      <Hero isDark={isDark} onToggleTheme={() => setIsDark(p => !p)} />
      <Features />
      <Screenshots />
      <AppShowcase />
      <Footer />
    </div>
  );
}

export default App;
