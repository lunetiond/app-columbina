const DAY_NAMES = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

export const MONTH_NAMES = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

export const MONTH_SHORT_NAMES = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const pad = (n) => String(n).padStart(2, '0');

export function formatTimer(totalSeconds) {
  const h = Math.floor(totalSeconds / 3600);
  const m = Math.floor((totalSeconds % 3600) / 60);
  const s = totalSeconds % 60;
  if (totalSeconds >= 3600) {
    return `${pad(h)}:${pad(m)}:${pad(s)}`;
  }
  return `${pad(m)}:${pad(s)}`;
}

export function formatHHmm(hour, minute) {
  return `${pad(hour)}:${pad(minute)}`;
}

export function dayName(date) {
  return DAY_NAMES[date.getDay() === 0 ? 6 : date.getDay() - 1];
}

// indeks hari ala flutter: 0 = minggu ... 6 = sabtu (sesuai SMTWTFS)
export function dayIndex(date) {
  return date.getDay();
}

export function formatDayTime(date) {
  return `${dayName(date)} | ${pad(date.getHours())}:${pad(date.getMinutes())}`;
}

export function monthName(month1to12) {
  return MONTH_NAMES[month1to12 - 1];
}

export function monthShortName(month1to12) {
  return MONTH_SHORT_NAMES[month1to12 - 1];
}

export function keyForDate(date) {
  const y = String(date.getFullYear()).padStart(4, '0');
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}
