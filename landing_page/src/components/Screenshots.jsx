import React, { useState } from 'react';

const shots = [
  { src: '/audioplayer.png', label: 'Now Playing', desc: 'Dynamic beat visualizer + rotating artwork' },
  { src: '/audio.png',       label: 'Audio Library', desc: 'Smart library with folder grouping' },
  { src: '/music.png',       label: 'Music Browser', desc: 'Clean list view with album art' },
  { src: '/dark.png',        label: 'Dark Theme', desc: 'Deep dark OLED-friendly palette' },
  { src: '/light.png',       label: 'Light Theme', desc: 'Warm cream light mode' },
];

export default function Screenshots() {
  const [active, setActive] = useState(0);

  return (
    <section id="screenshots" className="screenshots-section">
      <div className="section">
        <div className="section-header">
          <span className="section-badge">✦ REAL SCREENSHOTS</span>
          <h2 className="section-title">See it in action</h2>
          <p className="section-desc">
            Every screen captured from the actual app — no mockups, no filters.
          </p>
        </div>

        <div className="screenshots-layout">
          {/* Big preview */}
          <div className="screenshot-preview">
            <div className="preview-glow"></div>
            <div className="preview-frame">
              <img
                key={active}
                src={shots[active].src}
                alt={shots[active].label}
                className="preview-img"
              />
            </div>
            <div className="preview-label">
              <h3>{shots[active].label}</h3>
              <p>{shots[active].desc}</p>
            </div>
          </div>

          {/* Thumbnail strip */}
          <div className="screenshot-thumbs">
            {shots.map((s, i) => (
              <button
                key={i}
                className={`thumb-btn ${active === i ? 'active' : ''}`}
                onClick={() => setActive(i)}
              >
                <img src={s.src} alt={s.label} className="thumb-img" />
                <span className="thumb-label">{s.label}</span>
              </button>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
