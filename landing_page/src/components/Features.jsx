import React from 'react';

export default function Features() {
  const featuresList = [
    {
      icon: (
        <svg width="24" height="24" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />
        </svg>
      ),
      title: 'Zero Telemetry Privacy',
      desc: 'Completely offline-first. Your files, track details, library logs, and equalizer preferences never leave your device. Absolutely no tracking, advertisements, or cloud APIs.'
    },
    {
      icon: (
        <svg width="24" height="24" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M9 19V6l12-3v13M9 19c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zm12-3c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zM9 10l12-3" />
        </svg>
      ),
      title: 'High-Fidelity Audio Engine',
      desc: 'Powered by a low-latency native player supporting FLAC, WAV, M4A, and MP3. Plays in the background as a foreground service with full lock-screen media center integration.'
    },
    {
      icon: (
        <svg width="24" height="24" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
        </svg>
      ),
      title: 'Video Gesture Controls',
      desc: 'Control playback smoothly: Swipe vertically on the right for volume, and on the left for brightness. Double tap to seek 10s increments, and lock screen layout controls.'
    },
    {
      icon: (
        <svg width="24" height="24" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M12 6V4m0 2a2 2 0 100 4m0-4a2 2 0 110 4m-6 8a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4m6 6v10m6-2a2 2 0 100-4m0 4a2 2 0 110-4m0 4v2m0-6V4" />
        </svg>
      ),
      title: 'Multi-Band Android Equalizer',
      desc: 'A built-in hardware equalizer let you adjust multi-frequency bands, choose standard genre presets, and enhance audio using dedicated bass boost and virtualizer effects.'
    },
    {
      icon: (
        <svg width="24" height="24" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M7 21a4 4 0 01-4-4V5a2 2 0 012-2h4a2 2 0 012 2v12a4 4 0 01-4 4zm0 0h12a2 2 0 002-2v-4a2 2 0 00-2-2h-3" />
        </svg>
      ),
      title: 'Dynamic Theme Generator',
      desc: 'SoftPlayer extracts dominant colors from active media artwork in real-time, automatically adjusting ambient glow and background highlights to seamlessly match the vibes.'
    },
    {
      icon: (
        <svg width="24" height="24" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10" />
        </svg>
      ),
      title: 'Smart Library Scanner',
      desc: 'Scans device storage directories instantly, auto-indexing metadata and folder structures. Features smart favorites toggles, playlist groups, and file deletions.'
    }
  ];

  return (
    <section id="features" className="features-section">
      <div className="section">
        <div className="section-header">
          <span className="section-badge">CORE CAPABILITIES</span>
          <h2 className="section-title">Designed for Audiophiles who Value Privacy</h2>
          <p className="section-desc">
            SoftPlayer removes all clutter, ads, and network dependencies, focusing on delivering a premium local playback experience.
          </p>
        </div>

        <div className="features-grid">
          {featuresList.map((feat, index) => (
            <div key={index} className="feature-card glass-panel">
              <div className="feat-icon-box">{feat.icon}</div>
              <h3 className="feat-title">{feat.title}</h3>
              <p className="feat-desc">{feat.desc}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
