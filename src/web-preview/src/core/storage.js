// pengganti hive_flutter: localstorage browser.

const read = (key, fallback) => {
  try {
    const raw = localStorage.getItem(key);
    if (raw === null) return fallback;
    return JSON.parse(raw);
  } catch (_) {
    return fallback;
  }
};

const write = (key, value) => {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch (_) {}
};

export const storage = {
  loadQuests: () => read('columbina-quests', []),
  saveQuests: (quests) => write('columbina-quests', quests),
  loadAlarms: () => read('columbina-alarms', []),
  saveAlarms: (alarms) => write('columbina-alarms', alarms),
  loadAgendas: () => read('columbina-agendas', {}),
  saveAgendas: (agendas) => write('columbina-agendas', agendas),
};

export const uid = () =>
  `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`;
