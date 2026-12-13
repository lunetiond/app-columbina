import React, { useCallback, useEffect, useLayoutEffect, useRef, useState } from 'react';
import { HamburgerButton, BackButton, HamburgerLines, PixelButton } from './core/widgets.jsx';
import { playClickIcon, playAlarm, stopAlarm } from './core/audio.js';
import { storage, uid } from './core/storage.js';
import { keyForDate, dayIndex } from './core/timeFormat.js';
import QuestPage from './features/quest/QuestPage.jsx';
import ReminderPage from './features/reminder/ReminderPage.jsx';
import AlarmSettingsPage from './features/reminder/AlarmSettingsPage.jsx';
import TimeWheelPage from './features/reminder/TimeWheelPage.jsx';
import CalendarPage from './features/calendar/CalendarPage.jsx';
import SchedulePage from './features/calendar/SchedulePage.jsx';
import './core/sidebar.css';

const CANVAS_W = 1920;
const CANVAS_H = 1200;

function useCanvasScale() {
  const [scale, setScale] = useState(1);
  useLayoutEffect(() => {
    const update = () => {
      const s = Math.min(window.innerWidth / CANVAS_W, window.innerHeight / CANVAS_H);
      setScale(s);
    };
    update();
    window.addEventListener('resize', update);
    return () => window.removeEventListener('resize', update);
  }, []);
  return scale;
}

const SIDEBAR_ITEMS = [
  { label: 'Quest', icon: '/assets/icon/icon-dailyquest.png', route: 'quest' },
  { label: 'Reminder', icon: '/assets/icon/icon-reminder.png', route: 'reminder' },
  { label: 'Calendar', icon: '/assets/icon/icon-calendar.png', route: 'calendar' },
];

// legacy alarms persisted without any day can never ring; they are kept in the
// list (visible to the user) but normalized to inactive on load.
function normalizeAlarms(list) {
  if (!Array.isArray(list)) return [];
  return list.map((a) => {
    const withSnooze = {
      snoozeMinutes: a?.snoozeMinutes ?? 10,
      snoozeCount: a?.snoozeCount ?? 2,
      ...(a ?? {}),
    };
    return Array.isArray(a?.days) && a.days.length > 0
      ? withSnooze
      : { ...withSnooze, enabled: false };
  });
}

function createDraft(now = new Date()) {
  return {
    id: uid(),
    hour: now.getHours(),
    minute: now.getMinutes(),
    days: [],
    enabled: true,
    soundOn: true,
    snoozeOn: false,
    snoozeMinutes: 10,
    snoozeCount: 2,
  };
}

export default function App() {
  const scale = useCanvasScale();
  const [route, setRoute] = useState('quest');
  const [subPage, setSubPage] = useState(null); // alarmSettings | timeWheel | schedule
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [scheduleFocus, setScheduleFocus] = useState(null);
  const [toast, setToast] = useState('');
  const toastTimer = useRef(null);

  // quests, alarms and agendas live in localstorage (standing in for hive_flutter)
  const [quests, setQuests] = useState(() => storage.loadQuests());
  const [alarms, setAlarms] = useState(() => normalizeAlarms(storage.loadAlarms()));
  const [agendas, setAgendas] = useState(() => storage.loadAgendas());

  useEffect(() => storage.saveQuests(quests), [quests]);
  useEffect(() => storage.saveAlarms(alarms), [alarms]);
  useEffect(() => storage.saveAgendas(agendas), [agendas]);

  const notify = useCallback((message) => {
    setToast(message);
    if (toastTimer.current) clearTimeout(toastTimer.current);
    toastTimer.current = setTimeout(() => setToast(''), 4500);
  }, []);

  // ---- quest ----
  const addQuest = (title) => {
    const quest = { id: uid(), title, isDone: false, createdAt: Date.now() };
    setQuests((prev) => [quest, ...prev]);
  };
  const toggleQuestDone = (id) =>
    setQuests((prev) => prev.map((q) => (q.id === id ? { ...q, isDone: true } : q)));
  const deleteQuest = (id) => setQuests((prev) => prev.filter((q) => q.id !== id));

  // ---- alarm draft ----
  // Drafts are never part of the saved alarms list and never reach localstorage,
  // so the scheduler cannot see (or ring) them before SAVE. Back discards the draft.
  const [draftState, setDraftState] = useState(null); // { data, isNew }

  const draft = draftState?.data ?? null;
  const draftIsNew = draftState?.isNew ?? true;

  const startNewDraft = () => {
    setDraftState({ data: createDraft(), isNew: true });
    setSubPage('alarmSettings');
  };
  const startEditDraft = (id) => {
    const alarm = alarms.find((a) => a.id === id);
    if (!alarm) return;
    setDraftState({ data: { ...alarm, days: [...alarm.days] }, isNew: false });
    setSubPage('alarmSettings');
  };
  const updateDraft = (updated) => {
    setDraftState((prev) => (prev ? { ...prev, data: updated } : prev));
  };
  const discardDraft = () => {
    setDraftState(null);
    setSubPage(null);
  };
  const saveDraft = () => {
    if (!draft || !draft.days || draft.days.length === 0) return;
    if (draftIsNew) {
      const saved = { ...draft, enabled: true };
      setAlarms((prev) => [...prev, saved]);
    } else {
      setAlarms((prev) =>
        prev.map((a) => (a.id === draft.id ? { ...draft, enabled: a.enabled } : a)),
      );
    }
    setDraftState(null);
    setSubPage(null);
    notify('Alarm saved');
  };
  const deleteDraft = () => {
    if (!draft) return;
    if (!draftIsNew) {
      setAlarms((prev) => prev.filter((a) => a.id !== draft.id));
      setDraftState(null);
      setSubPage(null);
      notify('Alarm deleted');
    } else {
      discardDraft();
    }
  };
  const toggleAlarm = (id) =>
    setAlarms((prev) => prev.map((a) => (a.id === id ? { ...a, enabled: !a.enabled } : a)));

  // Alarm scheduling (preview version): an alarm only rings while this browser
  // tab stays open, and only when today is one of its selected days. Ringing
  // shows an in-app notification with Snooze and Close actions; Close also
  // stops the sound and cancels any pending snoozes for that alarm.
  const [ringing, setRinging] = useState(null); // { alarmId, label, snoozeUsed, snoozeMax, snoozeMinutes }
  const [ringingClosing, setRingingClosing] = useState(false);
  const ringingTimer = useRef(null);
  const lastFiredRef = useRef('');
  const snoozesRef = useRef([]); // { alarmId, at (timestamp ms), count, total, minutes }
  const snoozeUsedRef = useRef({});

  const scheduleAutoSnoozes = (alarm, nowMs) => {
    snoozesRef.current = snoozesRef.current.filter((s) => s.alarmId !== alarm.id);
    const minutes = alarm.snoozeMinutes ?? 10;
    const total = alarm.snoozeCount ?? 2;
    for (let i = 1; i <= total; i++) {
      snoozesRef.current.push({
        alarmId: alarm.id,
        at: nowMs + minutes * i * 60 * 1000,
        count: i,
        total,
        minutes,
      });
    }
  };

  useEffect(() => () => clearTimeout(ringingTimer.current), []);

  const beginRingingClose = () => {
    setRingingClosing(true);
    ringingTimer.current = setTimeout(() => {
      setRinging(null);
      setRingingClosing(false);
    }, 190);
  };

  const fireAlarm = (alarm, now, isRefire, refireCount = 0) => {
    clearTimeout(ringingTimer.current);
    setRingingClosing(false);
    if (alarm.soundOn) playAlarm();
    if (!isRefire) {
      snoozeUsedRef.current[alarm.id] = 0;
      if (alarm.snoozeOn) scheduleAutoSnoozes(alarm, now.getTime());
    } else {
      snoozeUsedRef.current[alarm.id] = refireCount;
    }
    setRinging({
      alarmId: alarm.id,
      label: `${String(alarm.hour).padStart(2, '0')}:${String(alarm.minute).padStart(2, '0')}`,
      snoozeUsed: snoozeUsedRef.current[alarm.id] ?? 0,
      snoozeMax: alarm.snoozeCount ?? 2,
      snoozeMinutes: alarm.snoozeMinutes ?? 10,
    });
  };

  const handleRingingSnooze = () => {
    if (!ringing || ringingClosing) return;
    const alarm = alarms.find((a) => a.id === ringing.alarmId);
    stopAlarm();
    beginRingingClose();
    if (!alarm) return;
    const used = snoozeUsedRef.current[alarm.id] ?? 0;
    const max = alarm.snoozeCount ?? 2;
    if (used >= max) {
      notify('Snooze limit reached');
      return;
    }
    const minutes = alarm.snoozeMinutes ?? 10;
    snoozesRef.current = snoozesRef.current.filter((s) => s.alarmId !== alarm.id);
    snoozeUsedRef.current[alarm.id] = used + 1;
    snoozesRef.current.push({
      alarmId: alarm.id,
      at: Date.now() + minutes * 60 * 1000,
      count: used + 1,
      total: max,
      minutes,
    });
    notify(`Snoozed for ${minutes} minutes`);
  };

  const handleRingingClose = () => {
    if (!ringing || ringingClosing) return;
    stopAlarm();
    snoozesRef.current = snoozesRef.current.filter((s) => s.alarmId !== ringing.alarmId);
    delete snoozeUsedRef.current[ringing.alarmId];
    beginRingingClose();
  };

  useEffect(() => {
    const id = setInterval(() => {
      const now = new Date();
      const todayIdx = dayIndex(now);

      const dueSnoozes = snoozesRef.current.filter((s) => s.at <= now.getTime());
      if (dueSnoozes.length > 0) {
        snoozesRef.current = snoozesRef.current.filter((s) => s.at > now.getTime());
        dueSnoozes.forEach((s) => {
          const alarm = alarms.find((a) => a.id === s.alarmId);
          if (alarm && alarm.enabled) fireAlarm(alarm, now, true, s.count);
        });
      }

      alarms.forEach((alarm) => {
        if (!alarm.enabled) return;
        if (!alarm.days || !alarm.days.includes(todayIdx)) return;
        if (alarm.hour !== now.getHours() || alarm.minute !== now.getMinutes()) return;
        const fireKey = `${alarm.id}-${keyForDate(now)}-${alarm.hour}:${alarm.minute}`;
        if (lastFiredRef.current === fireKey) return;
        lastFiredRef.current = fireKey;
        fireAlarm(alarm, now, false);
      });
    }, 1000);
    return () => clearInterval(id);
  }, [alarms]);

  // ---- agenda ----
  const saveAgenda = (date, text) => {
    const key = keyForDate(date);
    const normalized = text.trim().slice(0, 40);
    setAgendas((prev) => {
      const next = { ...prev };
      if (normalized) next[key] = normalized;
      else delete next[key];
      return next;
    });
  };

  const goTo = (r) => {
    setRoute(r);
    setSubPage(null);
    setDraftState(null);
  };

  const popSubPage = () => {
    if (subPage === 'timeWheel') {
      setSubPage('alarmSettings');
    } else if (subPage === 'alarmSettings') {
      discardDraft();
    } else {
      setSubPage(null);
    }
  };

  const isSubPage = subPage !== null;

  let page = null;
  if (subPage === 'alarmSettings') {
    page = (
      <AlarmSettingsPage
        draft={draft}
        isNew={draftIsNew}
        onUpdate={updateDraft}
        onSave={saveDraft}
        onDelete={deleteDraft}
        onOpenWheel={() => setSubPage('timeWheel')}
      />
    );
  } else if (subPage === 'timeWheel') {
    page = <TimeWheelPage draft={draft} onUpdate={updateDraft} />;
  } else if (subPage === 'schedule') {
    page = (
      <SchedulePage focusDate={scheduleFocus} agendas={agendas} onSaveAgenda={saveAgenda} />
    );
  } else if (route === 'quest') {
    page = (
      <QuestPage
        quests={quests}
        onAdd={addQuest}
        onToggleDone={toggleQuestDone}
        onDelete={deleteQuest}
      />
    );
  } else if (route === 'reminder') {
    page = (
      <ReminderPage
        alarms={alarms}
        onCreate={startNewDraft}
        onOpenSettings={startEditDraft}
        onToggle={toggleAlarm}
        notify={notify}
      />
    );
  } else {
    page = (
      <CalendarPage
        agendas={agendas}
        onOpenSchedule={(date) => {
          setScheduleFocus(date);
          setSubPage('schedule');
        }}
      />
    );
  }

  const pageKey = subPage ?? route;

  return (
    <div className="canvas-outer">
      <div
        className="canvas-scaler"
        style={{ transform: `translate(-50%, -50%) scale(${scale})` }}
      >
        <div className="canvas-inner">
          <div key={pageKey} className="page-transition" style={{ position: 'absolute', inset: 0 }}>
            {page}
          </div>

          <div style={{ position: 'absolute', left: 52, top: 39, zIndex: 60 }}>
            <HamburgerButton onTap={() => setSidebarOpen(true)} />
          </div>

          {isSubPage && (
            <div style={{ position: 'absolute', left: 52, top: 174, zIndex: 60 }}>
              <BackButton onTap={popSubPage} />
            </div>
          )}

          {/* sidebar */}
          <div
            className={`sidebar-overlay ${sidebarOpen ? 'open' : ''}`}
            onClick={() => setSidebarOpen(false)}
          />
          <div className={`sidebar-panel ${sidebarOpen ? 'open' : ''}`}>
            <button
              type="button"
              aria-label="close sidebar"
              onClick={() => {
                playClickIcon();
                setSidebarOpen(false);
              }}
              style={{
                position: 'absolute',
                left: 85,
                top: 80,
                background: 'transparent',
                border: 'none',
                padding: 0,
                width: 80,
                height: 80,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <HamburgerLines size={80} />
            </button>

            {SIDEBAR_ITEMS.map((item, i) => (
              <div
                key={item.route}
                className="sidebar-item"
                style={{ top: 180 + i * 115, '--i': i }}
                onClick={() => {
                  playClickIcon();
                  goTo(item.route);
                  setSidebarOpen(false);
                }}
              >
                <div className="sidebar-icon-box">
                  <img src={item.icon} alt={item.label} />
                </div>
                <div className="sidebar-label">{item.label}</div>
              </div>
            ))}
          </div>

          {/* in-page notification standing in for local_notifier */}
          <div
            className={`toast ${toast ? 'show' : ''}`}
            onClick={() => {
              stopAlarm();
              setToast('');
            }}
          >
            {toast}
          </div>

          {/* ringing alarm notification with snooze / close actions */}
          {ringing && (
            <div className={`alarm-notification ${ringingClosing ? 'closing' : ''}`}>
              <div className="an-title">Alarm {ringing.label} is ringing</div>
              <div className="an-sub">
                Snooze {ringing.snoozeMinutes} min
                {ringing.snoozeUsed > 0
                  ? ` — ${ringing.snoozeUsed} of ${ringing.snoozeMax} used`
                  : ` — up to ${ringing.snoozeMax} times`}
              </div>
              <div className="an-actions">
                <PixelButton
                  label="Snooze"
                  variant="preset"
                  width={170}
                  height={64}
                  style={{ fontSize: 20 }}
                  disabled={ringing.snoozeUsed >= ringing.snoozeMax}
                  onPressed={handleRingingSnooze}
                />
                <PixelButton
                  label="Close"
                  variant="control"
                  width={170}
                  height={64}
                  style={{ fontSize: 20 }}
                  onPressed={handleRingingClose}
                />
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
