import React, { useEffect, useRef, useState } from 'react';
import { PixelCard } from '../../core/widgets.jsx';
import './reminder.css';

const ITEM_HEIGHT = 91;
const LOOPS = 40;
const PAD = 305; // top/bottom spacer so the centered item sits in the middle

// One independently scrollable wheel column (hours or minutes). Scrolling
// only changes this column's value; the centered entry is displayed largest
// through transform scale + opacity, and tapping an entry scrolls it center.
function WheelColumn({ count, initialValue, format, onChanged }) {
  const ref = useRef(null);
  const totalVirtual = count * LOOPS;
  const initialIndex = useRef(Math.floor(LOOPS / 2) * count + initialValue);
  const lastReported = useRef(initialValue);
  const [centerIndex, setCenterIndex] = useState(initialIndex.current);

  const scrollTopFor = (el, virtualIndex) =>
    PAD + virtualIndex * ITEM_HEIGHT + ITEM_HEIGHT / 2 - el.clientHeight / 2;

  useEffect(() => {
    const el = ref.current;
    if (el) el.scrollTop = scrollTopFor(el, initialIndex.current);
    // only once, when the wheel page opens
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const handleScroll = () => {
    const el = ref.current;
    if (!el) return;
    const idx = Math.round(
      (el.scrollTop + el.clientHeight / 2 - ITEM_HEIGHT / 2 - PAD) / ITEM_HEIGHT,
    );
    if (idx !== centerIndex) setCenterIndex(idx);
    const value = ((idx % count) + count) % count;
    if (value !== lastReported.current) {
      lastReported.current = value;
      onChanged(value);
    }
  };

  const jumpTo = (virtualIndex) => {
    const el = ref.current;
    if (!el) return;
    el.scrollTo({ top: scrollTopFor(el, virtualIndex), behavior: 'smooth' });
  };

  const WINDOW = 10;
  const items = [];
  for (let i = centerIndex - WINDOW; i <= centerIndex + WINDOW; i++) {
    if (i < 0 || i >= totalVirtual) continue;
    const dist = Math.abs(i - centerIndex);
    const isSelected = dist === 0;
    const scale = isSelected ? 1.65 : Math.max(0.72, 1.12 - dist * 0.09);
    const opacity = isSelected ? 1 : Math.max(0.3, 1 - dist * 0.13);
    const value = ((i % count) + count) % count;
    items.push(
      <div
        key={i}
        className={`wheel-item ${isSelected ? 'selected' : ''}`}
        style={{
          top: PAD + i * ITEM_HEIGHT,
          transform: `scale(${scale})`,
          opacity,
        }}
        onClick={() => jumpTo(i)}
      >
        {format(value)}
      </div>,
    );
  }

  return (
    <div
      className="combined-wheel"
      ref={ref}
      onScroll={handleScroll}
      style={{ height: 700, width: 240 }}
    >
      <div style={{ position: 'relative', height: totalVirtual * ITEM_HEIGHT + PAD * 2 }}>
        {items}
      </div>
    </div>
  );
}

const pad2 = (n) => String(n).padStart(2, '0');

export default function TimeWheelPage({ draft, onUpdate }) {
  if (!draft) return null;

  return (
    <div style={{ position: 'absolute', left: 604, top: 175 }}>
      <PixelCard width={712} height={850}>
        <div style={{ position: 'absolute', left: 106, top: 75 }}>
          <WheelColumn
            count={24}
            initialValue={draft.hour}
            format={pad2}
            onChanged={(hour) => onUpdate({ ...draft, hour })}
          />
        </div>
        <div style={{ position: 'absolute', left: 366, top: 75 }}>
          <WheelColumn
            count={60}
            initialValue={draft.minute}
            format={pad2}
            onChanged={(minute) => onUpdate({ ...draft, minute })}
          />
        </div>
      </PixelCard>
    </div>
  );
}
