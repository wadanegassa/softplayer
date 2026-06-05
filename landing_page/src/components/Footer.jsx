import React from 'react';

export default function Footer() {
  return (
    <footer className="footer-section glass-panel">
      <div className="section footer-grid">
        <div className="footer-left">
          <div className="footer-logo">
            <span className="logo-dot"></span>
            SoftPlayer
          </div>
          <p className="footer-tagline">
            An aesthetics-first, offline-first local media player for modern mobile operating systems.
          </p>
        </div>
        <div className="footer-right">
          <div className="footer-links-col">
            <h4>Application</h4>
            <a href="https://github.com/wadanegassa/softplayer/releases" id="footer-link-downloads" target="_blank" rel="noopener noreferrer">Downloads</a>
            <a href="https://github.com/wadanegassa/softplayer" id="footer-link-github" target="_blank" rel="noopener noreferrer">GitHub Repository</a>
          </div>
          <div className="footer-links-col">
            <h4>Legal</h4>
            <a href="https://wadanegassa.github.io/softplayer/web/privacy.html" id="footer-link-privacy" target="_blank" rel="noopener noreferrer">Privacy Policy</a>
            <a href="#features" id="footer-link-terms">Terms of Service</a>
          </div>
          <div className="footer-links-col">
            <h4>Contact</h4>
            <a href="mailto:wada.negassa@gmail.com" id="footer-link-email">Developer Support</a>
          </div>
        </div>
      </div>
      <div className="footer-bottom">
        <p>&copy; {new Date().getFullYear()} SoftPlayer. All rights reserved. Built with passion for clean design.</p>
      </div>
    </footer>
  );
}
