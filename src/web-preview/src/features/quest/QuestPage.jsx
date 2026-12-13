import React, { useEffect, useRef, useState } from 'react';
import { PixelCard, PixelButton, DashedDivider } from '../../core/widgets.jsx';
import { playClickPanel } from '../../core/audio.js';
import './quest.css';

function SleepingCharacter() {
  return (
    <div className="sleeping-character">
      <img src="/assets/icon/icon-menu-1.png" alt="sleeping columbina character" />
      <span className="z-glyph z1">.</span>
      <span className="z-glyph z2">.</span>
      <span className="z-glyph z3">z</span>
      <span className="z-glyph z4">z</span>
      <span className="z-glyph z5">z</span>
    </div>
  );
}

export default function QuestPage({ quests, onAdd, onToggleDone, onDelete }) {
  const [draft, setDraft] = useState('');
  const [completingIds, setCompletingIds] = useState(new Set());
  const [deletingIds, setDeletingIds] = useState(new Set());
  const timers = useRef([]);

  useEffect(() => () => timers.current.forEach(clearTimeout), []);

  const submit = () => {
    const text = draft.trim();
    if (!text) return;
    playClickPanel();
    onAdd(text);
    setDraft('');
  };

  const completeQuest = (id) => {
    if (completingIds.has(id)) return;
    setCompletingIds((prev) => new Set(prev).add(id));
    timers.current.push(
      setTimeout(() => {
        onToggleDone(id);
        setCompletingIds((prev) => {
          const next = new Set(prev);
          next.delete(id);
          return next;
        });
      }, 300),
    );
  };

  const deleteQuestAnimated = (id) => {
    if (deletingIds.has(id)) return;
    setDeletingIds((prev) => new Set(prev).add(id));
    timers.current.push(
      setTimeout(() => {
        onDelete(id);
        setDeletingIds((prev) => {
          const next = new Set(prev);
          next.delete(id);
          return next;
        });
      }, 280),
    );
  };

  return (
    <div style={{ position: 'absolute', left: 202, top: 117 }}>
      <PixelCard width={1515} height={965}>
        <div className="page-title" style={{ position: 'absolute', left: 487, top: 55 }}>
          Daily Quest
        </div>
        <div style={{ position: 'absolute', left: 162, top: 150 }}>
          <DashedDivider dashCount={24} />
        </div>

        <div className="quest-input-box" style={{ position: 'absolute', left: 557, top: 244 }}>
          <input
            value={draft}
            onChange={(e) => setDraft(e.target.value.slice(0, 22))}
            onKeyDown={(e) => {
              if (e.key === 'Enter') submit();
            }}
            maxLength={22}
            placeholder="Enter New Quest..."
            aria-label="enter new quest"
          />
        </div>

        <div style={{ position: 'absolute', left: 1224, top: 232 }}>
          <PixelButton label="Add" variant="add" width={218} height={120} onPressed={submit} />
        </div>

        <div style={{ position: 'absolute', left: 68, top: 409 }}>
          <SleepingCharacter />
        </div>

        <div
          className="pixel-scroll"
          style={{
            position: 'absolute',
            left: 557,
            top: 420,
            width: 835,
            height: 500,
            display: 'flex',
            flexDirection: 'column',
            gap: 16,
            paddingRight: 4,
          }}
        >
          {quests.map((quest, index) => {
            const completing = completingIds.has(quest.id);
            const deleting = deletingIds.has(quest.id);
            const doneShown = quest.isDone || completing;
            return (
              <div
                className={`quest-row ${deleting ? 'deleting' : ''}`}
                key={quest.id}
                style={{ '--i': Math.min(index, 8) }}
              >
                <div className={`quest-title ${doneShown ? 'done' : ''}`}>
                  • {quest.title}
                  <span className="strike-line" />
                </div>
                {!quest.isDone && (
                  <div className={`ok-pos ${completing ? 'shrinking' : ''}`}>
                    <PixelButton
                      label="OK"
                      variant="ok"
                      width={70}
                      height={60}
                      onPressed={() => completeQuest(quest.id)}
                    />
                  </div>
                )}
                <div className="dell-pos">
                  <PixelButton
                    label="DELL"
                    variant="dell"
                    width={104}
                    height={60}
                    onPressed={() => deleteQuestAnimated(quest.id)}
                  />
                </div>
              </div>
            );
          })}
        </div>
      </PixelCard>
    </div>
  );
}
