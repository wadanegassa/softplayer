import React, { useState } from 'react';

const mockSongs = [
  { title: 'Synthesized Ambient', artist: 'Lofi Horizon', color: 'rgba(255, 59, 48, 0.4)' },
  { title: 'Acoustic Breeze', artist: 'Bensound Folk', color: 'rgba(255, 159, 10, 0.4)' },
  { title: 'Deep Space Chill', artist: 'Galaxy Nebula', color: 'rgba(156, 39, 176, 0.4)' },
];

export default function AppShowcase() {
  const [activeTab, setActiveTab] = useState('audio'); // 'audio' | 'video' | 'eq'
  const [selectedSongIndex, setSelectedSongIndex] = useState(0);
  const [isPlaying, setIsPlaying] = useState(true);
  const [eqSliders, setEqSliders] = useState({
    '60Hz': 60,
    '230Hz': 45,
    '910Hz': 70,
    '4kHz': 35,
    '14kHz': 50,
  });

  const handleSongChange = (index) => {
    setSelectedSongIndex(index);
    setIsPlaying(true);
  };

  const handleEqChange = (band, val) => {
    setEqSliders({
      ...eqSliders,
      [band]: parseInt(val),
    });
  };

  const currentSong = mockSongs[selectedSongIndex];

  return (
    <section id="showcase" className="showcase-section">
      <div className="section">
        <div className="section-header">
          <span className="section-badge">INTERACTIVE PREVIEW</span>
          <h2 className="section-title">Experience the Interface</h2>
          <p className="section-desc">
            Interact with the demo controls below to see how SoftPlayer adapts its theme, equalizer, and player layouts in real-time.
          </p>
        </div>

        <div className="showcase-container">
          {/* Controls Panel */}
          <div className="showcase-panel glass-panel">
            <div className="showcase-tabs">
              <button 
                id="showcase-tab-audio"
                className={`tab-btn ${activeTab === 'audio' ? 'active' : ''}`}
                onClick={() => setActiveTab('audio')}
              >
                Music Player
              </button>
              <button 
                id="showcase-tab-video"
                className={`tab-btn ${activeTab === 'video' ? 'active' : ''}`}
                onClick={() => setActiveTab('video')}
              >
                Video Player
              </button>
              <button 
                id="showcase-tab-eq"
                className={`tab-btn ${activeTab === 'eq' ? 'active' : ''}`}
                onClick={() => setActiveTab('eq')}
              >
                Equalizer (EQ)
              </button>
            </div>

            <div className="tab-content">
              {activeTab === 'audio' && (
                <div className="tab-pane">
                  <h3>Adaptive Theme System</h3>
                  <p>
                    SoftPlayer reads the active track's metadata and extracts colors to form a soft, flowing ambient gradient. Click on the songs below to see the UI adapt:
                  </p>
                  <div className="song-selector">
                    {mockSongs.map((song, i) => (
                      <button 
                        key={i} 
                        id={`showcase-song-select-${i}`}
                        className={`song-select-btn ${selectedSongIndex === i ? 'selected' : ''}`}
                        onClick={() => handleSongChange(i)}
                      >
                        <div className="song-select-info">
                          <span className="song-select-title">{song.title}</span>
                          <span className="song-select-artist">{song.artist}</span>
                        </div>
                        <span className="color-dot" style={{ backgroundColor: song.color }}></span>
                      </button>
                    ))}
                  </div>
                </div>
              )}

              {activeTab === 'video' && (
                <div className="tab-pane">
                  <h3>Seamless Gestures & PiP</h3>
                  <p>
                    Enjoy full-screen immersion without interrupting buttons. The video player relies on natural touch gestures:
                  </p>
                  <ul className="showcase-list">
                    <li>
                      <strong>Left Side Vertical Drag:</strong> Instantly adjust the screen brightness.
                    </li>
                    <li>
                      <strong>Right Side Vertical Drag:</strong> Instantly adjust the media volume.
                    </li>
                    <li>
                      <strong>Double Tap:</strong> Quick skip forward or rewind by 10s increments.
                    </li>
                    <li>
                      <strong>Mini-Player mode:</strong> Dock the active player in a Picture-in-Picture window and continue browsing.
                    </li>
                  </ul>
                </div>
              )}

              {activeTab === 'eq' && (
                <div className="tab-pane">
                  <h3>Multi-Frequency Equalizer</h3>
                  <p>
                    Adjust frequency sliders to fine-tune your sound. Drag these sliders to see how they modify the app values:
                  </p>
                  <div className="eq-sliders-container">
                    {Object.entries(eqSliders).map(([band, val]) => (
                      <div key={band} className="eq-slider-col">
                        <span className="eq-val">{val}%</span>
                        <div className="vertical-slider-wrapper">
                          <input 
                            id={`showcase-eq-slider-${band.replace('Hz', '').replace('kHz', 'k')}`}
                            type="range" 
                            min="0" 
                            max="100" 
                            value={val} 
                            orient="vertical"
                            className="vertical-slider"
                            onChange={(e) => handleEqChange(band, e.target.value)}
                          />
                        </div>
                        <span className="eq-band">{band}</span>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </div>
          </div>

          {/* Interactive Mockup Display */}
          <div className="showcase-display">
            <div className="phone-wrapper">
              <div 
                className="phone-glow" 
                style={{ 
                  backgroundColor: activeTab === 'audio' ? currentSong.color : 'rgba(255, 59, 48, 0.25)' 
                }}
              ></div>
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

                  <div className="phone-content">
                    {activeTab === 'audio' && (
                      <div className="showcase-audio-view">
                        <div className="mock-app-bar">
                          <svg width="20" height="20" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M4 6h16M4 12h16M4 18h16" /></svg>
                          <span>SoftPlayer</span>
                          <svg width="20" height="20" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" /></svg>
                        </div>

                        <div className="mock-artwork-container">
                          <div className={`mock-artwork ${isPlaying ? 'rotating' : ''}`} style={{ borderColor: currentSong.color }}>
                            <div className="artwork-inner" style={{ background: `linear-gradient(135deg, ${currentSong.color} 0%, #15151A 100%)` }}>
                              <div className="vinyl-center"></div>
                            </div>
                          </div>
                        </div>

                        <div className="mock-track-info">
                          <h3>{currentSong.title}</h3>
                          <p>{currentSong.artist}</p>
                        </div>

                        <div className="mock-progress-bar">
                          <div className="track-slider">
                            <div className="slider-fill" style={{ width: '40%', backgroundColor: currentSong.color }}></div>
                            <div className="slider-thumb" style={{ left: '40%', backgroundColor: currentSong.color }}></div>
                          </div>
                          <div className="track-time">
                            <span>1:36</span>
                            <span>4:00</span>
                          </div>
                        </div>

                        <div className="mock-controls">
                          <button id="showcase-mock-btn-repeat" className="control-btn mini"><svg width="18" height="18" fill="currentColor" viewBox="0 0 24 24"><path d="M19 12a7 7 0 11-14 0 7 7 0 0114 0zM12 2a10 10 0 100 20 10 10 0 000-20z"/></svg></button>
                          <button id="showcase-mock-btn-prev" className="control-btn"><svg width="24" height="24" fill="currentColor" viewBox="0 0 24 24"><path d="M6 18V6h2v12H6zm9-12L9 12l6 6V6z"/></svg></button>
                          <button id="showcase-mock-btn-play-pause" className="control-btn play-pause" onClick={() => setIsPlaying(!isPlaying)} style={{ backgroundColor: currentSong.color }}>
                            {isPlaying ? (
                              <svg width="28" height="28" fill="currentColor" viewBox="0 0 24 24"><path d="M6 19h4V5H6v14zm8-14v14h4V5h-4z"/></svg>
                            ) : (
                              <svg width="28" height="28" fill="currentColor" viewBox="0 0 24 24"><path d="M8 5v14l11-7z"/></svg>
                            )}
                          </button>
                          <button id="showcase-mock-btn-next" className="control-btn"><svg width="24" height="24" fill="currentColor" viewBox="0 0 24 24"><path d="M19 12l-6-6v12l6-6zM5 6h2v12H5V6z"/></svg></button>
                          <button id="showcase-mock-btn-shuffle" className="control-btn mini"><svg width="18" height="18" fill="currentColor" viewBox="0 0 24 24"><path d="M10.59 9.17L5.41 4 4 5.41l5.17 5.17 1.42-1.41zM14.5 4l2.04 2.04L4 18.59 5.41 20 17.96 7.46 20 9.5V4h-5.5zm.33 9.41l-1.41 1.41 3.13 3.13L14.5 20H20v-5.5l-2.04 2.04-3.13-3.13z"/></svg></button>
                        </div>
                      </div>
                    )}

                    {activeTab === 'video' && (
                      <div className="showcase-video-view">
                        <div className="mock-video-container">
                          <div className="video-player-scrim"></div>
                          <span className="gesture-indicator-left">🔆 70%</span>
                          <span className="gesture-indicator-right">🔊 50%</span>
                          <div className="mock-video-play-btn">
                            <svg width="32" height="32" fill="currentColor" viewBox="0 0 24 24"><path d="M8 5v14l11-7z"/></svg>
                          </div>
                          <div className="video-progress">
                            <div className="video-slider">
                              <div className="video-slider-fill"></div>
                            </div>
                            <div className="video-controls-row">
                              <svg width="16" height="16" fill="currentColor" viewBox="0 0 24 24"><path d="M8 5v14l11-7z"/></svg>
                              <span>01:15 / 03:40</span>
                              <svg width="16" height="16" fill="currentColor" viewBox="0 0 24 24"><path d="M7 14H5v5h5v-2H7v-3zm-2-4h2V7h3V5H5v5zm12 7h-3v2h5v-5h-2v3zM14 5v2h3v3h2V5h-5z"/></svg>
                            </div>
                          </div>
                        </div>
                        <div className="mock-video-info">
                          <h4>Big Buck Bunny</h4>
                          <p>Blender Foundation • 4.5 MB</p>
                        </div>
                      </div>
                    )}

                    {activeTab === 'eq' && (
                      <div className="showcase-eq-view">
                        <div className="mock-app-bar">
                          <svg width="20" height="20" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M15 19l-7-7 7-7" /></svg>
                          <span>Equalizer Settings</span>
                          <div style={{ width: 20 }}></div>
                        </div>

                        <div className="mock-preset-chips">
                          <span className="preset-chip active">Normal</span>
                          <span className="preset-chip">Rock</span>
                          <span className="preset-chip">Jazz</span>
                          <span className="preset-chip">Pop</span>
                        </div>

                        <div className="mock-eq-display">
                          {Object.entries(eqSliders).map(([band, val]) => (
                            <div key={band} className="mock-eq-bar-col">
                              <div className="mock-eq-bar-track">
                                <div 
                                  className="mock-eq-bar-fill" 
                                  style={{ height: `${val}%` }}
                                ></div>
                              </div>
                              <span className="mock-eq-band-label">{band.replace('Hz', '').replace('kHz', 'k')}</span>
                            </div>
                          ))}
                        </div>

                        <div className="mock-effects">
                          <div className="mock-effect-row">
                            <span>Bass Boost</span>
                            <div className="mock-switch active"></div>
                          </div>
                          <div className="mock-effect-row">
                            <span>3D Virtualizer</span>
                            <div className="mock-switch"></div>
                          </div>
                        </div>
                      </div>
                    )}
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
