# SeniorSync

A complete, modern, **senior-friendly Flutter mobile application** and **Node.js/Express REST API backend** designed to keep older adults independent and connected with family and caregivers.

## Project Structure

```
SeniorSync/
├── frontend/                  # Flutter (Dart 3.14 / Flutter 3.50 stable) — Android ready
│   ├── android/               # Native Android Gradle project, INTERNET + tel/sms intents
│   ├── lib/
│   │   ├── main.dart          # App entry point & global text scaling
│   │   ├── theme/
│   │   │   └── app_theme.dart # Accessible WCAG AA/AAA palette, large typography, 54–56 dp buttons
│   │   ├── models/
│   │   │   └── models.dart    # UserProfile, MedicationItem, VitalReading, AppointmentItem, CareContact, WellnessCheckin, SafetyAlert
│   │   ├── services/
│   │   │   ├── api_client.dart    # HTTP REST client with timeouts & error handling
│   │   │   └── local_storage.dart # SharedPreferences session, server URL, & accessibility persistence
│   │   ├── providers/
│   │   │   ├── auth_provider.dart     # Auth & offline demo mode state
│   │   │   ├── app_data_provider.dart # Reactive data sync & optimistic updates
│   │   │   └── settings_provider.dart # Larger text, high contrast, server URL
│   │   ├── data/
│   │   │   └── demo_data.dart # Pre-seeded senior care demo dataset
│   │   ├── widgets/
│   │   │   ├── responsive_layout.dart # Android phone / foldable / tablet breakpoints & containers
│   │   │   ├── common_widgets.dart    # SectionHeader, StatusBadge, EmptyStateCard
│   │   │   └── sos_button.dart        # Emergency SOS confirmation dialog & banner button
│   │   └── screens/
│   │       ├── auth_screen.dart         # Sign In / Register / Server URL / Offline Demo Mode
│   │       ├── main_shell.dart          # Adaptive NavigationBar (phones) / NavigationRail (tablets)
│   │       ├── home_screen.dart         # Today dashboard, check-in, SOS, next med, vitals, upcoming visit
│   │       ├── medications_screen.dart  # Daily adherence & grouped schedule CRUD
│   │       ├── vitals_screen.dart       # Interactive fl_chart trend charts & history log
│   │       ├── appointments_screen.dart # Upcoming & completed doctor/family visits
│   │       └── family_screen.dart       # Care circle contacts (Call/SMS), alerts, accessibility & sync
│   └── test/
│       └── widget_test.dart   # Automated tests for 320 dp phone, standard phone, & tablet layouts
└── backend/                   # Node.js + Express REST API with atomic JSON persistence
    ├── src/
    │   ├── server.js          # Express entry point & routes
    │   ├── config.js          # Env configuration
    │   ├── middleware/auth.js # JWT auth & caregiver-to-senior scoping
    │   ├── db/                # Persistent JSON store & demo seed data
    │   └── routes/            # auth, dashboard, medications, vitals, appointments, contacts, checkins, alerts
    └── test/api.test.js       # Automated end-to-end API tests
```

## Key Features
- **Senior-Friendly Accessibility**: Large baseline typography, 54–56 dp readable buttons, high-contrast color palette, toggleable **Larger Text (1.18×)** and **High Contrast Borders** saved locally.
- **Responsive Across Android Devices**: Adapts cleanly from compact 320 dp phones to standard phones and tablets (automatically switches bottom `NavigationBar` to side `NavigationRail` at ≥ 650 dp width).
- **Today Dashboard**: Daily wellness check-in (*Great / Okay / Need Help*), next medication reminder with one-tap Mark as Taken, latest vitals snapshot, upcoming visit preview, and **Emergency SOS**.
- **Medications**: Adherence ring, Morning/Afternoon/Evening/Bedtime schedule, add/toggle/delete medications.
- **Health Vitals**: Heart Rate, Blood Pressure, Blood Sugar, and Weight trend charts (`fl_chart`), status badges, and history log.
- **Schedule / Appointments**: Doctor checkups and family visits with add, complete, and delete actions.
- **Family & Settings**: Care circle with one-tap Call/SMS (`url_launcher`), alert history, editable backend server URL, and offline demo fallback.

## Quick Start

### 1. Start the Backend
```powershell
cd backend
npm install
npm start
```
Runs at `http://0.0.0.0:3000` (health check: `http://localhost:3000/api/health`).
Verify API endpoints: `npm test`.

**Database mode:** If `MONGODB_URI` in `backend/.env` is still the placeholder
(`mongodb+srv://<USERNAME>:<PASSWORD>@<CLUSTER>...`) or MongoDB Atlas is
unreachable, the backend automatically switches to a persistent local database
(`backend/data/seniorsync-local-db.json`). Account creation, login, events,
venues, announcements, attendance and admin APIs all keep working without 503
errors or timeouts. To use MongoDB Atlas, replace `MONGODB_URI` with your real
connection string and restart the backend; `/api/health` then reports
`"storage": "mongodb"`.

### 2. Run the Flutter Frontend on Android
```powershell
cd frontend
C:\src\flutter\bin\flutter.bat pub get
C:\src\flutter\bin\flutter.bat run
```
*(Tip: Add `C:\src\flutter\bin` to your Windows `PATH` to run `flutter` directly.)*

- **Physical Android Device API URL (default):** `http://<YOUR_PC_LAN_IP>:3000/api`
- **Android Emulator API URL:** tap **Server** on Sign In / Create Account and choose **Emulator (10.0.2.2)**
- **Same Laptop API URL:** `http://127.0.0.1:3000/api`

Use the base URL ending in `/api` in the app's **Server** dialog. Do **not**
paste `http://<YOUR_PC_LAN_IP>:3000/api/health` there — that URL is only for
browser verification (`/api/health` returns HTTP 200). The app and backend both
auto-correct an accidentally pasted `/api/health` URL.

If your Wi-Fi LAN IP changes, open **Server** on the Sign In / Create Account
screen and select the new **Phone (LAN IP)** preset or enter your current IP.

### Demo Accounts
- **Senior / User:** `user@seniorsync.app` / `SeniorSync2026!`
- **Legacy Senior:** `margaret@seniorsync.app` / `SeniorSync2026!`
- **Admin:** `admin@seniorsync.app` / `AdminSync2026!`
- Or tap **Demo User / Demo Admin** on the sign-in screen for offline demo mode.
