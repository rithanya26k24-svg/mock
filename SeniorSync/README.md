# SeniorSync

A complete, senior-friendly Flutter mobile application and Node.js/Express REST API backend designed to keep older adults independent and connected with their family and caregivers.

## Project Structure

```
SeniorSync/
├── frontend/   # Flutter (Dart) mobile application (Android ready)
└── backend/    # Node.js + Express REST API with persistent JSON store
```

## Key Features
- **Today Dashboard**: Daily wellness check-in (Great / Okay / Need Help), next medication reminder with one-tap Mark Taken, latest vitals snapshot, upcoming appointment preview, and prominent **Emergency SOS** button.
- **Medications**: Daily adherence progress tracker, schedule grouped by Morning / Afternoon / Evening / Bedtime, add/edit/delete medications, and toggle taken status.
- **Health Vitals**: Track Heart Rate, Blood Pressure, Blood Glucose, and Weight with interactive trend charts (`fl_chart`), automatic normal/attention indicators, and full history log.
- **Schedule / Appointments**: Upcoming doctor visits and family events with add, complete, and delete actions.
- **Family & Settings**: Caregiver/emergency contacts with one-tap Call/SMS (`url_launcher`), alert history, customizable backend server URL (for Android Emulator or LAN device), automatic offline/demo fallback mode, and accessibility toggles (Larger Text & High Contrast).

## Quick Start

### 1. Start the Backend
```powershell
cd backend
npm install
npm start
```
Backend runs at `http://0.0.0.0:3000` (health check: `http://localhost:3000/api/health`).

### 2. Run the Flutter App on Android
```powershell
cd frontend
flutter pub get
flutter run
```
On the **Android Emulator**, the app automatically targets `http://10.0.2.2:3000/api`.
On a **physical Android device**, update the Backend Server URL inside **Family → Server Settings** to `http://<YOUR_PC_LAN_IP>:3000/api`.

### Demo Accounts
- **Senior:** `margaret@seniorsync.app` / `SeniorSync2026!`
- **Caregiver:** `david@seniorsync.app` / `SeniorSync2026!`
- Or tap **Try Offline Demo Mode** on the sign-in screen to explore immediately without running the backend.
