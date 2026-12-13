import React from 'react';
import { playClickPanel, playClickIcon } from './audio.js';

export function PixelButton({
  label,
  onPressed,
  width = 180,
  height = 70,
  variant = 'control',
  onClick,
  style,
  children,
  disabled = false,
  className = '',
}) {
  const handle = (e) => {
    if (disabled) return;
    playClickPanel();
    if (onPressed) onPressed(e);
    if (onClick) onClick(e);
  };
  return (
    <button
      type="button"
      className={`pixel-button ${variant} ${disabled ? 'disabled' : ''} ${!disabled && variant === 'save' ? 'save-ready' : ''} ${className}`}
      style={{ width, height, ...style }}
      onClick={handle}
      disabled={disabled}
      aria-disabled={disabled}
    >
      {children ?? label}
    </button>
  );
}

export function PixelCard({ width, height, children, style, className = '' }) {
  return (
    <div className={`pixel-card ${className}`} style={{ width, height, ...style }}>
      {children}
    </div>
  );
}

export function DashedDivider({ dashCount = 12 }) {
  return <div className="dashed-divider">{'-'.repeat(dashCount)}</div>;
}

export function PixelToggle({ value, onChanged }) {
  return (
    <div
      className={`pixel-toggle ${value ? 'on' : 'off'}`}
      role="switch"
      aria-checked={value}
      onClick={(e) => {
        e.stopPropagation();
        playClickPanel();
        onChanged(!value);
      }}
    >
      <div className="knob" />
    </div>
  );
}

export function HamburgerLines({ size = 80 }) {
  const scale = size / 80;
  return (
    <div className="hamburger-lines" style={{ transform: `scale(${scale})` }}>
      <span />
      <span />
      <span />
    </div>
  );
}

export function HamburgerButton({ onTap }) {
  return (
    <button
      type="button"
      className="nav-button"
      aria-label="open sidebar"
      onClick={() => {
        playClickIcon();
        onTap();
      }}
    >
      <HamburgerLines size={80} />
    </button>
  );
}

export function BackButton({ onTap }) {
  return (
    <button
      type="button"
      className="nav-button"
      aria-label="back"
      onClick={() => {
        playClickIcon();
        onTap();
      }}
    >
      <svg className="back-arrow" viewBox="0 0 80 80" aria-hidden="true">
        <path
          d="M59 59 Q64 24 29 32"
          fill="none"
          stroke="#382830"
          strokeWidth="8"
          strokeLinecap="round"
        />
        <path d="M13 34 L35 19 L35 46 Z" fill="#382830" />
      </svg>
    </button>
  );
}
