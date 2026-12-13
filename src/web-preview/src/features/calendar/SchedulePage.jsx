import React, { useEffect, useRef, useState } from 'react';
import { PixelCard, DashedDivider } from '../../core/widgets.jsx';
import { keyForDate } from '../../core/timeFormat.js';
import { playClickPanel } from '../../core/audio.js';
import './calendar.css';

const ROW_HEIGHT = 134;
const MAX_LENGTH = 40;

function ScheduleRow({ date, isToday, agendaText, editing, onTap, onSubmit }) {
  const [value, setValue] = useState(agendaText ?? '');
  const inputRef = useRef(null);

  useEffect(() => {
    if (editing) {
      setValue(agendaText ?? '');
      const t = setTimeout(() => {
        if (inputRef.current) inputRef.current.focus();
      }, 30);
      return () => clearTimeout(t);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [editing]);

  const hasAgenda = (agendaText ?? '').trim() !== '';
  const triColor = isToday ? 'var(--tri-today)' : hasAgenda ? 'var(--tri-agenda)' : 'var(--ink85)';

  return (
    <div
      className={`schedule-row ${editing ? 'editing' : ''}`}
      onClick={(e) => {
        e.stopPropagation();
        if (!editing) playClickPanel();
        onTap();
      }}
    >
      {hasAgenda && <div className="s-circle" />}
      <div className="s-date">{date.getDate()}</div>
      <div
        className="s-triangle"
        style={{ borderLeft: `40px solid ${triColor}` }}
      />
      <div className="s-line" />
      {editing ? (
        <div className="s-editor" onClick={(e) => e.stopPropagation()}>
          <input
            ref={inputRef}
            value={value}
            maxLength={MAX_LENGTH}
            onChange={(e) => setValue(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'Enter') onSubmit(value);
            }}
            onBlur={() => {
              // klik keluar membatalkan edit tanpa menyimpan (penyimpanan hanya lewat enter)
            }}
            aria-label={`agenda for day ${date.getDate()}`}
          />
        </div>
      ) : hasAgenda ? (
        <div className="s-text">{agendaText}</div>
      ) : (
        <div className="s-dash">-</div>
      )}
    </div>
  );
}

export default function SchedulePage({ focusDate, agendas, onSaveAgenda }) {
  const today = new Date();
  const base = focusDate ?? today;
  const year = base.getFullYear();
  const month0 = base.getMonth();
  const days = new Date(year, month0 + 1, 0).getDate();
  const [editingKey, setEditingKey] = useState(null);
  const scrollRef = useRef(null);

  useEffect(() => {
    const el = scrollRef.current;
    if (el && focusDate) {
      const target = (focusDate.getDate() - 1) * ROW_HEIGHT;
      const max = Math.max(0, days * ROW_HEIGHT - el.clientHeight);
      el.scrollTop = Math.min(target, max);
    }
    // hanya saat halaman rincian dibuka
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const submit = (date, text) => {
    onSaveAgenda(date, text);
    setEditingKey(null);
  };

  return (
    <div style={{ position: 'absolute', left: 235, top: 75 }}>
      <PixelCard width={1450} height={1050}>
        <div className="page-title" style={{ position: 'absolute', left: 317, top: 59 }}>
          Calender Schedule
        </div>
        <div style={{ position: 'absolute', left: 173, top: 153 }}>
          <DashedDivider dashCount={23} />
        </div>

        <div
          ref={scrollRef}
          className="pixel-scroll"
          style={{
            position: 'absolute',
            left: 65,
            top: 305,
            width: 1345,
            height: 725,
          }}
          onClick={() => setEditingKey(null)}
        >
          {Array.from({ length: days }, (_, i) => i + 1).map((day) => {
            const date = new Date(year, month0, day);
            const key = keyForDate(date);
            const isToday =
              date.getFullYear() === today.getFullYear() &&
              date.getMonth() === today.getMonth() &&
              date.getDate() === today.getDate();
            return (
              <ScheduleRow
                key={key}
                date={date}
                isToday={isToday}
                agendaText={agendas[key]}
                editing={editingKey === key}
                onTap={() => setEditingKey(key)}
                onSubmit={(text) => submit(date, text)}
              />
            );
          })}
        </div>
      </PixelCard>
    </div>
  );
}
