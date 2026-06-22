import React, { useState, useEffect } from 'react';

export default function Hero({ isDark, onToggleTheme }) {
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    const handler = () => setScrolled(window.scrollY > 20);
    window.addEventListener('scroll', handler);
    return () => window.removeEventListener('scroll', handler);
  }, []);

  return (
    <header className="hero-section">
      {/* Navigation */}
      <nav className={`navbar glass-panel ${scrolled ? 'navbar-scrolled' : ''}`}>
        <div className="nav-container">
          <div className="nav-logo">
            <img src="/app_icon.png" alt="SoftPlayer icon" className="nav-icon" />
            SoftPlayer
          </div>
          <div className="nav-actions">
            <a href="#features" className="nav-link">Features</a>
            <a href="#screenshots" className="nav-link">Screenshots</a>
            <a href="#showcase" className="nav-link">Showcase</a>
            <button
              className="theme-toggle"
              onClick={onToggleTheme}
              aria-label="Toggle theme"
            >
              {isDark ? (
                <svg width="18" height="18" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                  <circle cx="12" cy="12" r="5" /><path strokeLinecap="round" d="M12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42"/>
                </svg>
              ) : (
                <svg width="18" height="18" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M20.354 15.354A9 9 0 018.646 3.646 9.003 9.003 0 0012 21a9.003 9.003 0 008.354-5.646z" />
                </svg>
              )}
            </button>
            <a
              href="https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer"
              target="_blank"
              rel="noopener noreferrer"
              className="btn btn-primary btn-nav"
            >
              Google Play
            </a>
          </div>
        </div>
      </nav>

      {/* Hero Content */}
      <div className="section hero-grid">
        <div className="hero-left">
          <span className="badge">✦ OFFLINE-FIRST · ZERO TELEMETRY</span>
          <h1 className="hero-title">
            <span className="text-gradient">Music &amp; Video</span><br />
            the way it should be.
          </h1>
          <p className="hero-desc">
            SoftPlayer is a premium local media player for Android. Dynamic album-art themes, high-fidelity audio, gesture video controls — with zero ads, zero tracking, zero cloud.
          </p>
          <div className="hero-stats">
            <div className="stat-item">
              <span className="stat-number">0</span>
              <span className="stat-label">Ads</span>
            </div>
            <div className="stat-divider"></div>
            <div className="stat-item">
              <span className="stat-number">0</span>
              <span className="stat-label">Trackers</span>
            </div>
            <div className="stat-divider"></div>
            <div className="stat-item">
              <span className="stat-number">100%</span>
              <span className="stat-label">Offline</span>
            </div>
          </div>
          <div className="hero-ctas">
            <a
              href="https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer"
              target="_blank"
              rel="noopener noreferrer"
              className="btn btn-primary"
            >
              <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
                <path d="M3 5.27v13.46c0 .87.89 1.43 1.66.99l11.78-6.73c.77-.44.77-1.56 0-2l-11.78-6.73C3.89 3.84 3 4.4 3 5.27z"/>
              </svg>
              Google Play
            </a>
          </div>
        </div>

        {/* Hero screenshots cluster */}
        <div className="hero-right">
          <div className="hero-screenshots">
            <div className="screenshot-glow"></div>
            <div className="screenshot-card screenshot-back phone-frame-container">
              <img src="/light.png" alt="SoftPlayer light theme" loading="eager" />
            </div>
            <div className="screenshot-card screenshot-front phone-frame-container">
              <img src="/audioplayer.png" alt="SoftPlayer now playing" loading="eager" />
            </div>
          </div>
        </div>
      </div>
    </header>
  );
}
