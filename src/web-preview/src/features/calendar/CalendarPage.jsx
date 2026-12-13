import React, { useEffect, useRef, useState } from 'react';
import { PixelCard, PixelButton, DashedDivider } from '../../core/widgets.jsx';
import { monthName, monthShortName, keyForDate } from '../../core/timeFormat.js';
import { playClickPanel } from '../../core/audio.js';
import './calendar.css';

const MONTH_GRID_WIDTH = 1300;
const MONTH_GRID_HEIGHT = 574;
const CIRCLE_SIZE = 115;

function daysInMonth(year, month0) {
  return new Date(year, month0 + 1, 0).getDate();
}

function offsetFor(year, month0) {
  return new Date(year, month0, 1).getDay();
}

function rowCountFor(year, month0) {
  return Math.ceil((offsetFor(year, month0) + daysInMonth(year, month0)) / 7);
}

function MonthGrid({ year, month0, agendas, onTapDate }) {
  const today = new Date();
  const offset = offsetFor(year, month0);
  const days = daysInMonth(year, month0);
  const pitchX = MONTH_GRID_WIDTH / 7;
  const pitchY = MONTH_GRID_HEIGHT / rowCountFor(year, month0);

  const cells = [];
  for (let day = 1; day <= days; day++) {
    const index = offset + day - 1;
    const date = new Date(year, month0, day);
    const key = keyForDate(date);
    const hasAgenda = Object.prototype.hasOwnProperty.call(agendas, key) && agendas[key].trim() !== '';
    const isToday =
      date.getFullYear() === today.getFullYear() &&
      date.getMonth() === today.getMonth() &&
      date.getDate() === today.getDate();
    cells.push(
      <div
        key={day}
        className="month-cell"
        style={{
          left: (index % 7) * pitchX,
          top: Math.floor(index / 7) * pitchY,
          width: pitchX,
          height: pitchY,
        }}
        onClick={() => {
          playClickPanel();
          onTapDate(date);
        }}
      >
        <div className={`date-circle ${hasAgenda ? 'has-agenda' : isToday ? 'today' : ''}`}>
          {day}
        </div>
      </div>,
    );
  }
  return <div className="month-grid">{cells}</div>;
}

function MonthYearPicker({ year, month0, onSelectMonth, onShiftYear, onClose, closing }) {
  return (
    <div
      className={`picker-overlay ${closing ? 'closing' : ''}`}
      style={{
        position: 'absolute',
        left: -235,
        top: -75,
        width: 1920,
        height: 1200,
        background: 'rgba(0,0,0,0.20)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        zIndex: 80,
      }}
      onClick={onClose}
    >
      <div onClick={(e) => e.stopPropagation()}>
        <PixelCard width={700} height={520} className="month-picker-card">
          <div style={{ position: 'absolute', left: 40, top: 40 }}>
            <PixelButton label="<" variant="preset" width={60} height={60} onPressed={() => onShiftYear(-1)} />
          </div>
          <div style={{ position: 'absolute', right: 40, top: 40 }}>
            <PixelButton label=">" variant="preset" width={60} height={60} onPressed={() => onShiftYear(1)} />
          </div>
          <div
            style={{
              position: 'absolute',
              left: 110,
              top: 48,
              width: 480,
              textAlign: 'center',
              fontSize: 43,
              color: 'var(--ink95)',
            }}
          >
            {year}
          </div>
          <div
            style={{
              position: 'absolute',
              left: 40,
              top: 140,
              width: 620,
              height: 340,
              display: 'grid',
              gridTemplateColumns: 'repeat(4, 1fr)',
              gridTemplateRows: 'repeat(3, 1fr)',
            }}
          >
            {Array.from({ length: 12 }, (_, i) => i + 1).map((m) => (
              <div
                key={m}
                className={`picker-month-cell ${month0 === m - 1 ? 'selected' : ''}`}
                onClick={() => {
                  playClickPanel();
                  onSelectMonth(year, m - 1);
                }}
              >
                {monthShortName(m)}
              </div>
            ))}
          </div>
        </PixelCard>
      </div>
    </div>
  );
}

export default function CalendarPage({ agendas, initialYear, initialMonth0, onOpenSchedule }) {
  const today = new Date();
  const [year, setYear] = useState(initialYear ?? today.getFullYear());
  const [month0, setMonth0] = useState(initialMonth0 ?? today.getMonth());
  const [pickerOpen, setPickerOpen] = useState(false);
  const [pickerClosing, setPickerClosing] = useState(false);
  const pickerTimer = useRef(null);

  useEffect(() => () => clearTimeout(pickerTimer.current), []);

  const openPicker = () => {
    playClickPanel();
    clearTimeout(pickerTimer.current);
    setPickerClosing(false);
    setPickerOpen(true);
  };

  const closePicker = () => {
    setPickerClosing(true);
    pickerTimer.current = setTimeout(() => {
      setPickerOpen(false);
      setPickerClosing(false);
    }, 190);
  };

  return (
    <div style={{ position: 'absolute', left: 235, top: 75 }}>
      <PixelCard width={1450} height={1050}>
        <img
          src="/assets/icon/icon-menu-3.png"
          alt="sitting columbina character"
          style={{ position: 'absolute', left: 85, top: 46, width: 380, height: 382 }}
        />
        <div className="page-title" style={{ position: 'absolute', left: 703, top: 59 }}>
          Calender
        </div>
        <div style={{ position: 'absolute', left: 539, top: 153 }}>
          <DashedDivider dashCount={17} />
        </div>

        <div
          style={{
            position: 'absolute',
            left: 1002,
            top: 260,
            fontSize: 43,
            color: 'var(--ink95)',
            cursor: 'pointer',
          }}
          onClick={openPicker}
          title="click to choose month and year"
        >
          {year}
        </div>
        <div
          style={{
            position: 'absolute',
            left: 577,
            top: 303,
            fontSize: 85,
            color: 'var(--ink95)',
            textShadow: '5px 8px 5px var(--text-shadow-pink)',
            cursor: 'pointer',
            lineHeight: 1.1,
          }}
          onClick={openPicker}
          title="click to choose month and year"
        >
          {monthName(month0 + 1)}
        </div>

        <div
          style={{
            position: 'absolute',
            left: 85,
            top: 424,
            width: 1300,
            display: 'flex',
          }}
        >
          {'SMTWTFS'.split('').map((letter, i) => (
            <div
              key={i}
              style={{
                flex: 1,
                textAlign: 'center',
                fontSize: 20,
                color: 'var(--ink55)',
              }}
            >
              {letter}
            </div>
          ))}
        </div>

        <div
          key={`${year}-${month0}`}
          className="month-fade"
          style={{ position: 'absolute', left: 85, top: 471 }}
        >
          <MonthGrid
            year={year}
            month0={month0}
            agendas={agendas}
            onTapDate={(date) => onOpenSchedule(date)}
          />
        </div>
      </PixelCard>

      {(pickerOpen || pickerClosing) && (
        <MonthYearPicker
          year={year}
          month0={month0}
          closing={pickerClosing}
          onShiftYear={(delta) => setYear((y) => y + delta)}
          onSelectMonth={(y, m0) => {
            setYear(y);
            setMonth0(m0);
            closePicker();
          }}
          onClose={closePicker}
        />
      )}
    </div>
  );
}
