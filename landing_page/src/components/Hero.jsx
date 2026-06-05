import React from 'react';

export default function Hero({ isDark, onToggleTheme }) {
  return (
    <header className="hero-section">
      {/* Navigation */}
      <nav className="navbar glass-panel">
        <div className="nav-container">
          <div className="nav-logo">
            <span className="logo-dot"></span>
            SoftPlayer
          </div>
          <div className="nav-actions">
            <a href="#features" id="nav-link-features" className="nav-link">Features</a>
            <a href="#showcase" id="nav-link-showcase" className="nav-link">Showcase</a>
            <button 
              id="theme-toggle-btn"
              className="theme-toggle" 
              onClick={onToggleTheme} 
              aria-label="Toggle theme mode"
              title="Toggle theme mode"
            >
              {isDark ? (
                <svg width="20" height="20" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M12 3v1m0 16v1m9-9h-1M4 12H3m15.364-6.364l-.707.707M6.343 17.657l-.707.707m12.728 0l-.707-.707M6.343 6.343l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.072.072a5 5 0 01-7 0z" />
                </svg>
              ) : (
                <svg width="20" height="20" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" d="M20.354 15.354A9 9 0 018.646 3.646 9.003 9.003 0 0012 21a9.003 9.003 0 008.354-5.646z" />
                </svg>
              )}
            </button>
            <a 
              href="https://github.com/wadanegassa/softplayer/releases" 
              id="nav-btn-download-apk"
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
          <span className="badge">OFFLINE-FIRST MEDIA PLAYER</span>
          <h1 className="hero-title text-gradient">
            Aesthetics First.<br />
            Zero Telemetry.
          </h1>
          <p className="hero-desc">
            SoftPlayer is a premium local music and video player designed for clean UX, dynamic album-art themes, and complete privacy. No tracking. No ads. Just high-fidelity audio, customizable equalizer, and gesture video controls.
          </p>
          <div className="hero-ctas">
            <a 
              href="https://github.com/wadanegassa/softplayer/releases/download/v1.0.1/app-release.aab"
              id="hero-download-aab-btn"
              className="btn btn-primary"
            >
              <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
                <path d="M17.523 15.3l-2.03-3.52 2.03-3.52h-2.12l-2.03 3.52-2.03-3.52H9.223l2.03 3.52-2.03 3.52h2.12l2.03-3.52 2.03 3.52h2.12zm-3.02-8.3h-5v1.25h5V7zm0 8.75h-5V17h5v-1.25zM12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8z"/>
              </svg>
              Get App Bundle (AAB)
            </a>
            <a 
              href="https://github.com/wadanegassa/softplayer" 
              id="hero-source-code-btn"
              target="_blank" 
              rel="noopener noreferrer" 
              className="btn btn-secondary"
            >
              <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
                <path fillRule="evenodd" clipRule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 4.42 2.865 8.166 6.839 9.489.5.092.682-.217.682-.482 0-.237-.008-.866-.013-1.7-2.782.603-3.369-1.34-3.369-1.34-.454-1.156-1.11-1.464-1.11-1.464-.908-.62.069-.608.069-.608 1.003.07 1.531 1.03 1.531 1.03.892 1.529 2.341 1.087 2.91.831.092-.646.35-1.086.636-1.336-2.22-.253-4.555-1.11-4.555-4.943 0-1.091.39-1.984 1.029-2.683-.103-.253-.446-1.27.098-2.647 0 0 .84-.269 2.75 1.025A9.564 9.564 0 0112 6.844c.85.004 1.705.115 2.504.337 1.909-1.294 2.747-1.025 2.747-1.025.546 1.377.203 2.394.1 2.647.64.699 1.028 1.592 1.028 2.683 0 3.842-2.339 4.687-4.566 4.935.359.309.678.919.678 1.852 0 1.336-.012 2.415-.012 2.743 0 .267.18.579.688.481C19.137 20.162 22 16.418 22 12c0-5.523-4.477-10-10-10z" />
              </svg>
              Source Code
            </a>
          </div>
        </div>

        <div className="hero-right">
          <div className="phone-wrapper">
            {/* Ambient Background Glow matching the art */}
            <div className="phone-glow"></div>
            
            {/* Hardware Frame */}
            <div className="phone-frame">
              <div className="phone-screen">
                <div className="phone-island"></div>
                <div className="phone-header">
                  <span className="phone-time">9:41</span>
                  <div className="phone-icons">
                    <svg width="14" height="10" viewBox="0 0 24 24" fill="currentColor"><path d="M12 21l-12-18h24z"/></svg>
                    <svg width="14" height="10" viewBox="0 0 24 24" fill="currentColor"><path d="M20 10V4H4v6H2v8h20v-8h-2zm-2 6H6v-4h12v4z"/></svg>
                  </div>
                </div>

                {/* Mock Mobile Screen Content: Now Playing */}
                <div className="phone-content">
                  <div className="mock-app-bar">
                    <svg width="20" height="20" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M15 19l-7-7 7-7" /></svg>
                    <span>Now Playing</span>
                    <svg width="20" height="20" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z" /></svg>
                  </div>

                  {/* Artwork */}
                  <div className="mock-artwork-container">
                    <div className="mock-artwork">
                      <div className="artwork-inner">
                        <div className="vinyl-center"></div>
                      </div>
                    </div>
                  </div>

                  {/* Info */}
                  <div className="mock-track-info">
                    <h3>Synthesized Ambient</h3>
                    <p>Lofi Horizon</p>
                  </div>

                  {/* Progress Slider */}
                  <div className="mock-progress-bar">
                    <div className="track-slider">
                      <div className="slider-fill"></div>
                      <div className="slider-thumb"></div>
                    </div>
                    <div className="track-time">
                      <span>2:45</span>
                      <span>6:12</span>
                    </div>
                  </div>

                  {/* Controls */}
                  <div className="mock-controls">
                    <button id="hero-mock-btn-repeat" className="control-btn mini"><svg width="18" height="18" fill="currentColor" viewBox="0 0 24 24"><path d="M19 12a7 7 0 11-14 0 7 7 0 0114 0zM12 2a10 10 0 100 20 10 10 0 000-20z"/></svg></button>
                    <button id="hero-mock-btn-prev" className="control-btn"><svg width="24" height="24" fill="currentColor" viewBox="0 0 24 24"><path d="M6 18V6h2v12H6zm9-12L9 12l6 6V6z"/></svg></button>
                    <button id="hero-mock-btn-play-pause" className="control-btn play-pause"><svg width="28" height="28" fill="currentColor" viewBox="0 0 24 24"><path d="M8 5v14l11-7z"/></svg></button>
                    <button id="hero-mock-btn-next" className="control-btn"><svg width="24" height="24" fill="currentColor" viewBox="0 0 24 24"><path d="M19 12l-6-6v12l6-6zM5 6h2v12H5V6z"/></svg></button>
                    <button id="hero-mock-btn-shuffle" className="control-btn mini"><svg width="18" height="18" fill="currentColor" viewBox="0 0 24 24"><path d="M10.59 9.17L5.41 4 4 5.41l5.17 5.17 1.42-1.41zM14.5 4l2.04 2.04L4 18.59 5.41 20 17.96 7.46 20 9.5V4h-5.5zm.33 9.41l-1.41 1.41 3.13 3.13L14.5 20H20v-5.5l-2.04 2.04-3.13-3.13z"/></svg></button>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </header>
  );
}
