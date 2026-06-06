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
              href="https://github.com/wadanegassa/softplayer/releases"
              target="_blank"
              rel="noopener noreferrer"
              className="btn btn-primary btn-nav"
            >
              Download APK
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
              href="https://github.com/wadanegassa/softplayer/releases/download/v1.0.1/app-release.aab"
              className="btn btn-primary"
            >
              <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 16l-5-5 1.41-1.41L11 13.17V4h2v9.17l2.59-2.58L17 11l-5 5zm-7 2h14v2H5v-2z"/>
              </svg>
              Get App Bundle
            </a>
            <a
              href="https://github.com/wadanegassa/softplayer"
              target="_blank"
              rel="noopener noreferrer"
              className="btn btn-secondary"
            >
              <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor">
                <path fillRule="evenodd" clipRule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 4.42 2.865 8.166 6.839 9.489.5.092.682-.217.682-.482 0-.237-.008-.866-.013-1.7-2.782.603-3.369-1.34-3.369-1.34-.454-1.156-1.11-1.464-1.11-1.464-.908-.62.069-.608.069-.608 1.003.07 1.531 1.03 1.531 1.03.892 1.529 2.341 1.087 2.91.831.092-.646.35-1.086.636-1.336-2.22-.253-4.555-1.11-4.555-4.943 0-1.091.39-1.984 1.029-2.683-.103-.253-.446-1.27.098-2.647 0 0 .84-.269 2.75 1.025A9.564 9.564 0 0112 6.844c.85.004 1.705.115 2.504.337 1.909-1.294 2.747-1.025 2.747-1.025.546 1.377.203 2.394.1 2.647.64.699 1.028 1.592 1.028 2.683 0 3.842-2.339 4.687-4.566 4.935.359.309.678.919.678 1.852 0 1.336-.012 2.415-.012 2.743 0 .267.18.579.688.481C19.137 20.162 22 16.418 22 12c0-5.523-4.477-10-10-10z" />
              </svg>
              View Source
            </a>
          </div>
        </div>

        {/* Hero screenshots cluster */}
        <div className="hero-right">
          <div className="hero-screenshots">
            <div className="screenshot-glow"></div>
            <div className="screenshot-card screenshot-back">
              <img src="/light.png" alt="SoftPlayer light theme" loading="eager" />
            </div>
            <div className="screenshot-card screenshot-front">
              <img src="/audioplayer.png" alt="SoftPlayer now playing" loading="eager" />
            </div>
          </div>
        </div>
      </div>
    </header>
  );
}
