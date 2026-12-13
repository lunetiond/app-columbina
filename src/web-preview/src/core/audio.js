// pengganti audioplayers flutter: elemen audio browser.
// pemutaran hanya dilakukan setelah ada interaksi pengguna (kebijakan autoplay browser).

const cache = {};

function getAudio(src) {
  if (!cache[src]) {
    const audio = new Audio(src);
    cache[src] = audio;
  }
  return cache[src];
}

export function playClickPanel() {
  try {
    const audio = getAudio('/assets/audio/audio-click-panel.mp3');
    audio.currentTime = 0;
    audio.play().catch(() => {});
  } catch (_) {}
}

export function playClickIcon() {
  try {
    const audio = getAudio('/assets/audio/audio-click-icon.mp3');
    audio.currentTime = 0;
    audio.play().catch(() => {});
  } catch (_) {}
}

let alarmAudio = null;

export function playAlarm() {
  try {
    if (!alarmAudio) {
      alarmAudio = new Audio('/assets/audio/audio-alarm.mp3');
      alarmAudio.loop = true;
    }
    alarmAudio.currentTime = 0;
    alarmAudio.play().catch(() => {});
  } catch (_) {}
}

export function stopAlarm() {
  try {
    if (alarmAudio) {
      alarmAudio.pause();
      alarmAudio.currentTime = 0;
    }
  } catch (_) {}
}
