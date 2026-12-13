import React, { useEffect, useRef, useState } from 'react';
import { PixelCard, PixelButton, PixelToggle } from '../../core/widgets.jsx';
import { formatHHmm } from '../../core/timeFormat.js';
import { playClickPanel } from '../../core/audio.js';
import './reminder.css';

const DAY_LETTERS = 'SMTWTFS';
const SNOOZE_MINUTE_OPTIONS = [5, 10, 15, 30];
const SNOOZE_COUNT_OPTIONS = [1, 2, 3];

function SettingsRow({ label, subtitle, value, onChanged, onClick, title }) {
  return (
    <div
      className="settings-row"
      onClick={onClick}
      title={title}
      style={onClick ? { cursor: 'pointer' } : undefined}
    >
      <div className="s-label" style={{ left: 27 }}>{label}</div>
      <div className="s-sub" style={{ left: 27, top: 59 }}>{subtitle}</div>
      <div className="s-toggle" style={{ left: 468 }}>
        <PixelToggle value={value} onChanged={onChanged} />
      </div>
    </div>
  );
}

function SnoozePopup({ initialMinutes, initialCount, onApply, onClose, closing }) {
  const [minutes, setMinutes] = useState(initialMinutes);
  const [count, setCount] = useState(initialCount);

  const optionButton = (selected, label, onPick) => (
    <PixelButton
      label={label}
      variant={selected ? 'control' : 'preset'}
      width={130}
      height={64}
      style={{ fontSize: 20 }}
      onPressed={onPick}
    />
  );

  return (
    <div
      className={`snooze-overlay ${closing ? 'closing' : ''}`}
      style={{
        position: 'absolute',
        left: -604,
        top: -175,
        width: 1920,
        height: 1200,
        background: 'rgba(0,0,0,0.20)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        zIndex: 90,
      }}
      onClick={onClose}
    >
      <div onClick={(e) => e.stopPropagation()}>
        <PixelCard width={680} height={540} className="snooze-card">
          <div
            className="page-title"
            style={{ position: 'absolute', left: 0, right: 0, top: 36, textAlign: 'center' }}
          >
            Snooze
          </div>

          <div style={{ position: 'absolute', left: 60, top: 128, fontSize: 20, color: 'var(--ink85)' }}>
            Duration (minutes)
          </div>
          <div style={{ position: 'absolute', left: 60, top: 168, display: 'flex', gap: 16 }}>
            {SNOOZE_MINUTE_OPTIONS.map((m) =>
              optionButton(m === minutes, `${m}`, () => setMinutes(m)),
            )}
          </div>

          <div style={{ position: 'absolute', left: 60, top: 272, fontSize: 20, color: 'var(--ink85)' }}>
            Repetitions
          </div>
          <div style={{ position: 'absolute', left: 60, top: 312, display: 'flex', gap: 16 }}>
            {SNOOZE_COUNT_OPTIONS.map((c) =>
              optionButton(c === count, `${c}`, () => setCount(c)),
            )}
          </div>

          <div
            style={{
              position: 'absolute',
              right: 40,
              bottom: 36,
              display: 'flex',
              gap: 16,
            }}
          >
            <PixelButton
              label="Close"
              variant="control"
              width={160}
              height={64}
              style={{ fontSize: 20 }}
              onPressed={onClose}
            />
            <PixelButton
              label="Save"
              variant="save"
              width={160}
              height={64}
              style={{ fontSize: 20 }}
              onPressed={() => onApply(minutes, count)}
            />
          </div>
        </PixelCard>
      </div>
    </div>
  );
}

export default function AlarmSettingsPage({ draft, isNew, onUpdate, onSave, onDelete, onOpenWheel }) {
  const [snoozePopupOpen, setSnoozePopupOpen] = useState(false);
  const [snoozeClosing, setSnoozeClosing] = useState(false);
  const snoozeTimer = useRef(null);

  useEffect(() => () => clearTimeout(snoozeTimer.current), []);

  const closeSnoozePopup = () => {
    setSnoozeClosing(true);
    snoozeTimer.current = setTimeout(() => {
      setSnoozePopupOpen(false);
      setSnoozeClosing(false);
    }, 190);
  };

  if (!draft) return null;

  const canSave = draft.days && draft.days.length > 0;
  const snoozeMinutes = draft.snoozeMinutes ?? 10;
  const snoozeCount = draft.snoozeCount ?? 2;

  const toggleDay = (day) => {
    const days = [...draft.days];
    const idx = days.indexOf(day);
    if (idx >= 0) days.splice(idx, 1);
    else {
      days.push(day);
      days.sort((a, b) => a - b);
    }
    onUpdate({ ...draft, days });
  };

  return (
    <div style={{ position: 'absolute', left: 604, top: 175 }}>
      <PixelCard width={712} height={850}>
        <div
          style={{
            position: 'absolute',
            right: 32,
            top: 25,
            display: 'flex',
            gap: 16,
          }}
        >
          <PixelButton
            label="SAVE"
            variant="save"
            width={180}
            height={70}
            disabled={!canSave}
            onPressed={onSave}
          />
          <PixelButton
            label="Delete"
            variant="control"
            width={180}
            height={70}
            onPressed={onDelete}
          />
        </div>

        <div
          style={{
            position: 'absolute',
            left: 0,
            right: 0,
            top: 145,
            textAlign: 'center',
          }}
        >
          <span
            className="big-clock"
            onClick={() => {
              playClickPanel();
              onOpenWheel();
            }}
            title="click to open the time picker"
          >
            {formatHHmm(draft.hour, draft.minute)}
          </span>
        </div>

        <div className="settings-panel" style={{ left: 14, width: 684, height: 460 }}>
          <div
            style={{
              position: 'absolute',
              left: 44,
              right: 44,
              top: 50,
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'baseline',
            }}
          >
            {DAY_LETTERS.split('').map((letter, i) => {
              const on = draft.days.includes(i);
              return (
                <span
                  key={`${i}-${on}`}
                  className={`settings-day-letter day-pop ${on ? 'on' : 'off'}`}
                  onClick={() => {
                    playClickPanel();
                    toggleDay(i);
                  }}
                >
                  {letter}
                </span>
              );
            })}
          </div>

          <div
            style={{
              position: 'absolute',
              left: 38,
              right: 38,
              top: 126,
              height: 2,
              background: 'var(--line)',
            }}
          />

          <div style={{ position: 'absolute', left: 44, top: 165 }}>
            <SettingsRow
              label="Alarm Sound"
              subtitle="Default"
              value={draft.soundOn}
              onChanged={(v) => onUpdate({ ...draft, soundOn: v })}
            />
          </div>

          <div style={{ position: 'absolute', left: 44, top: 294 }}>
            <SettingsRow
              label="Snooze"
              subtitle={`${snoozeMinutes} minute | ${snoozeCount} times`}
              value={draft.snoozeOn}
              onChanged={(v) => onUpdate({ ...draft, snoozeOn: v })}
              onClick={() => {
                playClickPanel();
                clearTimeout(snoozeTimer.current);
                setSnoozeClosing(false);
                setSnoozePopupOpen(true);
              }}
              title="click to choose snooze duration and repetitions"
            />
          </div>
        </div>
      </PixelCard>

      {(snoozePopupOpen || snoozeClosing) && (
        <SnoozePopup
          initialMinutes={snoozeMinutes}
          initialCount={snoozeCount}
          closing={snoozeClosing}
          onClose={closeSnoozePopup}
          onApply={(minutes, count) => {
            onUpdate({ ...draft, snoozeMinutes: minutes, snoozeCount: count });
            closeSnoozePopup();
          }}
        />
      )}
    </div>
  );
}
