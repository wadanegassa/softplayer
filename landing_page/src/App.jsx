import React, { useState, useEffect } from 'react';
import Hero from './components/Hero';
import Features from './components/Features';
import AppShowcase from './components/AppShowcase';
import Footer from './components/Footer';
import './App.css';

function App() {
  // Sync with local storage or system preference, default to dark
  const [isDark, setIsDark] = useState(() => {
    const saved = localStorage.getItem('theme');
    if (saved) return saved === 'dark';
    return true; // Default to dark mode matching the app default
  });

  useEffect(() => {
    const theme = isDark ? 'dark' : 'light';
    document.documentElement.setAttribute('data-theme', theme);
    localStorage.setItem('theme', theme);
  }, [isDark]);

  const toggleTheme = () => {
    setIsDark(prev => !prev);
  };

  return (
    <div className="app-container">
      {/* Background Decorative Glow (Top Right) */}
      <div className="bg-blur-glow"></div>
      
      <Hero isDark={isDark} onToggleTheme={toggleTheme} />
      <Features />
      <AppShowcase />
      <Footer />
    </div>
  );
}

export default App;
