import React, { useEffect, useRef, useState } from 'react';
import { PixelCard, PixelButton, DashedDivider, PixelToggle } from '../../core/widgets.jsx';
import { formatTimer, formatDayTime, formatHHmm, dayIndex } from '../../core/timeFormat.js';
import { playAlarm, stopAlarm } from '../../core/audio.js';
import './reminder.css';

const DAY_LETTERS = 'SMTWTFS';

function ReminderCard({ notify }) {
  const [durationSec, setDurationSec] = useState(0);
  const [remainingSec, setRemainingSec] = useState(0);
  const [status, setStatus] = useState('idle'); // idle | running | paused
  const [manual, setManual] = useState('');
  const [alarmRinging, setAlarmRinging] = useState(false);
  const [activePreset, setActivePreset] = useState(null);
  const endAtRef = useRef(null);

  useEffect(() => {
    if (status !== 'running') return undefined;
    endAtRef.current = Date.now() + remainingSec * 1000;
    const id = setInterval(() => {
      const left = Math.max(0, Math.round((endAtRef.current - Date.now()) / 1000));
      setRemainingSec(left);
      if (left <= 0) {
        clearInterval(id);
        setStatus('idle');
        setAlarmRinging(true);
        playAlarm();
        if (notify) notify('Reminder finished, countdown complete');
      }
    }, 250);
    return () => clearInterval(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]);

  const setDuration = (seconds, presetMinutes = null) => {
    stopAlarm();
    setAlarmRinging(false);
    setActivePreset(presetMinutes);
    setDurationSec(seconds);
    setRemainingSec(seconds);
    setStatus('idle');
  };

  const start = () => {
    stopAlarm();
    setAlarmRinging(false);
    if (remainingSec <= 0 || status === 'running') return;
    setStatus('running');
  };

  const pause = () => {
    if (status !== 'running') return;
    setStatus('paused');
  };

  const reset = () => {
    stopAlarm();
    setAlarmRinging(false);
    setRemainingSec(durationSec);
    setStatus('idle');
  };

  const stopTimer = () => {
    stopAlarm();
    setAlarmRinging(false);
    setRemainingSec(durationSec);
    setStatus('idle');
  };

  const applyManual = () => {
    const minutes = parseInt(manual.trim(), 10);
    if (Number.isNaN(minutes) || minutes < 1 || minutes > 1440) {
      if (notify) notify('Manual input must be between 1 and 1440 minutes');
      return;
    }
    setDuration(minutes * 60, null);
  };

  const presetClass = (minutes) =>
    activePreset === minutes && status === 'idle' ? 'active-preset' : '';

  return (
    <div style={{ position: 'relative', width: '100%', height: '100%' }}>
      <div className="page-title" style={{ position: 'absolute', left: 164, top: 52 }}>
        Reminder
      </div>
      <div style={{ position: 'absolute', left: 68, top: 133 }}>
        <DashedDivider dashCount={12} />
      </div>
      <div
        className="timer-display"
        style={{ position: 'absolute', left: 116, top: 214, width: 580, overflow: 'hidden' }}
      >
        {formatTimer(remainingSec)}
      </div>

      <div style={{ position: 'absolute', left: 41, top: 425 }}>
        <PixelButton label="25 Min" variant="preset" width={180} height={70} className={presetClass(25)} onPressed={() => setDuration(25 * 60, 25)} />
      </div>
      <div style={{ position: 'absolute', left: 266, top: 425 }}>
        <PixelButton label="15 Min" variant="preset" width={180} height={70} className={presetClass(15)} onPressed={() => setDuration(15 * 60, 15)} />
      </div>
      <div style={{ position: 'absolute', left: 491, top: 425 }}>
        <PixelButton label="5 Min" variant="preset" width={180} height={70} className={presetClass(5)} onPressed={() => setDuration(5 * 60, 5)} />
      </div>

      <div style={{ position: 'absolute', left: 41, top: 545 }}>
        <PixelButton label="Start" variant="control" width={180} height={70} onPressed={start} />
      </div>
      <div style={{ position: 'absolute', left: 266, top: 545 }}>
        <PixelButton label="Pause" variant="control" width={180} height={70} onPressed={pause} />
      </div>
      <div style={{ position: 'absolute', left: 491, top: 545 }}>
        <PixelButton label="Reset" variant="control" width={180} height={70} onPressed={reset} />
      </div>

      <div className="reminder-input-box" style={{ position: 'absolute', left: 176, top: 689 }}>
        <input
          value={manual}
          inputMode="numeric"
          onChange={(e) => setManual(e.target.value.replace(/[^0-9]/g, '').slice(0, 4))}
          onKeyDown={(e) => {
            if (e.key === 'Enter') applyManual();
          }}
          placeholder=""
          aria-label="manual time input (minutes)"
        />
      </div>
      <div style={{ position: 'absolute', left: 407, top: 689 }}>
        <PixelButton label="Set" variant="preset" width={125} height={70} onPressed={applyManual} />
      </div>

      {(status !== 'idle' || alarmRinging) && (
        <div style={{ position: 'absolute', left: 552, top: 689 }}>
          <PixelButton
            label="Stop"
            variant={alarmRinging ? 'control' : 'preset'}
            width={125}
            height={70}
            className={alarmRinging ? 'stop-btn-active' : 'stop-btn-muted'}
            onPressed={stopTimer}
          />
        </div>
      )}
    </div>
  );
}

function AlarmCard({ alarms, onCreate, onOpenSettings, onToggle }) {
  const [now, setNow] = useState(() => new Date());

  useEffect(() => {
    const id = setInterval(() => setNow(new Date()), 1000);
    return () => clearInterval(id);
  }, []);

  return (
    <div style={{ position: 'relative', width: '100%', height: '100%' }}>
      <div className="page-title" style={{ position: 'absolute', left: 236, top: 52 }}>
        Alarm
      </div>
      <div style={{ position: 'absolute', left: 68, top: 133 }}>
        <DashedDivider dashCount={12} />
      </div>

      <div
        style={{
          position: 'absolute',
          left: 58,
          top: 214,
          display: 'flex',
          alignItems: 'baseline',
          gap: 18,
        }}
      >
        <span className="today-title">Today</span>
        <span className="today-title">&gt;_&lt;</span>
      </div>
      <div className="day-time" style={{ position: 'absolute', left: 58, top: 322 }}>
        {formatDayTime(now)}
      </div>

      <button
        type="button"
        className="plus-button"
        style={{ position: 'absolute', right: 58, top: 338 }}
        aria-label="add alarm"
        onClick={onCreate}
      >
        +
      </button>

      <div
        className="pixel-scroll"
        style={{
          position: 'absolute',
          left: 58,
          top: 420,
          width: 596,
          height: 410,
          display: 'flex',
          flexDirection: 'column',
          gap: 26,
        }}
      >
        {alarms.map((alarm, index) => (
          <div
            className="alarm-row"
            key={alarm.id}
            style={{ '--i': index }}
            onClick={() => onOpenSettings(alarm.id)}
            title="click to open alarm settings"
          >
            <div className="day-letters">
              {DAY_LETTERS.split('').map((letter, i) => (
                <span key={i} className={alarm.days.includes(i) ? 'on' : 'off'}>
                  {letter}
                </span>
              ))}
            </div>
            <div className={`alarm-time ${alarm.enabled ? '' : 'off'}`}>
              {formatHHmm(alarm.hour, alarm.minute)}
            </div>
            <div className="toggle-pos">
              <PixelToggle value={alarm.enabled} onChanged={() => onToggle(alarm.id)} />
            </div>
          </div>
        ))}
        {alarms.length === 0 && (
          <div style={{ fontSize: 20, color: 'var(--ink55)', paddingTop: 20, lineHeight: 1.6 }}>
            No alarms yet — press + to add
          </div>
        )}
      </div>
    </div>
  );
}

export default function ReminderPage({ alarms, onCreate, onOpenSettings, onToggle, notify }) {
  return (
    <>
      <div style={{ position: 'absolute', left: 204, top: 175 }}>
        <PixelCard width={712} height={850}>
          <ReminderCard notify={notify} />
        </PixelCard>
      </div>
      <div style={{ position: 'absolute', left: 1004, top: 175 }}>
        <PixelCard width={712} height={850}>
          <AlarmCard
            alarms={alarms}
            onCreate={onCreate}
            onOpenSettings={onOpenSettings}
            onToggle={onToggle}
          />
        </PixelCard>
      </div>
    </>
  );
}

export { dayIndex };
