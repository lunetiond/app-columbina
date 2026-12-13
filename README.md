# app-columbina

a personal retro pixel productivity desktop application built with a pastel pink aesthetic and chibi columbina illustrations. it helps manage daily tasks, countdown timers, alarms, and monthly agendas locally on your computer without external cloud dependencies.

---

## purpose

- organize daily tasks in a focused, retro-styled checklist without automatic daily resets
- manage work or study sessions with quick countdown presets and manual timer inputs
- schedule recurring weekly alarms that run reliably in the background via the system tray
- track monthly schedules and daily notes in an interactive calendar

---

## features

- collapsible sidebar navigation to switch between quest, reminder, and calendar views
- daily quest tracker with a 22-character task limit, strikethrough completion, and manual deletion
- countdown reminder with `25 min`, `15 min`, and `5 min` quick presets alongside custom manual input up to 1440 minutes
- recurring alarm manager with a real-time clock display, weekday toggles (`s m t w t f s`), and customizable snooze intervals
- monthly calendar view with custom month-year picker and color-coded indicators for today and scheduled dates
- interactive daily schedule list with inline note editing up to 40 characters per date
- persistent local storage keeping all quests, alarms, and calendar agendas saved across sessions
- system tray integration allowing the application to stay active in the background when the main window is closed

---

## platform availability

the application is currently built for desktop environments, with mobile support actively in progress.

- windows and macos: native desktop support is available, with a pre-built standalone `.exe` installer (v1.5) currently provided exclusively for windows
- macos packaging: a dedicated `.dmg` installer is not yet available and must be built from source
- android compatibility: mobile support is currently under development and not included in this release

---

## tech stack

flutter and dart for the native desktop application, paired with modern web technologies (`node.js`, vite, react) for the local web preview environment.

---

## installation

- windows installer: download the version 1.5 `.exe` installer from the releases section and run it to install the application per user without requiring administrator privileges (windows smartscreen may show a warning since the binary is unsigned)
- local web preview: navigate to the web preview directory (`src/web-preview`), install dependencies using `npm install`, and run `npm run dev` via `node.js` to test the interface locally in your browser

---

## data and background behavior

all tasks, alarm schedules, and calendar entries are stored locally on your machine.

- closing the main window minimizes the application to the desktop system tray so scheduled alarms and timers continue running
- uninstalling the application via windows settings removes the program files and shortcuts while preserving your local user data directory