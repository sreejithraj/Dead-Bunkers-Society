# Dead Bunkers Society

An offline-first Flutter attendance tracker that helps students stay above their target attendance percentage and see how many classes they can safely skip.

## Screenshots

| Splash | Dashboard | Attendance History | Timetable |
| :---: | :---: | :---: | :---: |
| <img src="assets/1783354217442.jpg" alt="Splash screen" width="200" /> | <img src="assets/1783354218442.jpg" alt="Dashboard screen" width="200" /> | <img src="assets/1783354217737.jpg" alt="Attendance history calendar" width="200" /> | <img src="assets/1783354217857.jpg" alt="Weekly timetable screen" width="200" /> |

## Features

- **Attendance Dashboard** — Track present/absent counts per subject with overall percentage, target percentage customization (default 75%), and undo support for the last action.
- **Bunk Calculator** — Automatically calculates how many classes you can skip or need to attend to meet your target.
- **Duty Leave Tracking** — Log duty leaves with optional reasons; duty leaves count toward effective attendance.
- **Attendance Calendar** — View attendance history by day and month.
- **Weekly Timetable** — Manage a Monday–Saturday class schedule.
- **Daily Reminders** — Local Android notification at 8:00 PM (Mon–Sat) to update attendance.
- **Local-Only Storage** — All data stays on-device using `shared_preferences` (no backend, no account required).

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.12.2`)
- **State Management:** `provider`
- **Local Storage:** `shared_preferences`
- **Notifications:** `flutter_local_notifications` & `timezone`
- **Utilities:** `url_launcher`

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (with Dart `^3.12.2`)
- Android Studio / emulator or a physical device

### Run Locally

```bash
git clone https://github.com/sreejithraj/Dead-Bunkers-Society.git
cd dead_bunkers_society
flutter pub get
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

## Project Structure

```text
lib/
├── main.dart               # Entry point & service/provider setup
├── app.dart                # MaterialApp & bottom navigation shell
├── models/                 # Subject, AttendanceRecord, DutyLeaveRecord, Timetable
├── providers/              # AttendanceProvider & TimetableProvider
├── services/               # StorageService & NotificationService
├── theme/                  # Dark theme configuration
└── screens/
    ├── splash/             # Splash screen
    ├── dashboard/          # Main dashboard & subject widgets
    ├── calendar/           # Attendance calendar view
    ├── duty_leave/         # Duty leave log
    └── timetable/          # Weekly schedule manager
```

## License

This is a personal project. Feel free to explore or fork it.
