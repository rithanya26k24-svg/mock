# SeniorSync Backend

REST API backend for the **SeniorSync** Flutter mobile application, built with Node.js and Express.

## Features
- JWT authentication for **Senior** and **Caregiver** roles (caregivers automatically view and sync their linked senior's data).
- Daily dashboard aggregation (`/api/dashboard`).
- Medications CRUD & daily taken toggle (`/api/medications`).
- Health vitals tracking with automatic status evaluation (`/api/vitals`).
- Doctor appointments & family visits (`/api/appointments`).
- Family / caregiver emergency contacts (`/api/contacts`).
- Daily wellness check-ins (`/api/checkins`) with automatic caregiver alert creation when `need_help` is selected.
- Emergency SOS alerts trigger & resolve (`/api/alerts`).
- Zero-config atomic JSON file persistence with realistic demo seed data.

## Quick Start

```bash
cd backend
npm install
npm start
```

Server listens on `http://0.0.0.0:3000` by default.
- Android Emulator URL: `http://10.0.2.2:3000/api`
- Physical Android device URL: `http://<YOUR_PC_LAN_IP>:3000/api`

## Demo Credentials
- **Senior:** `margaret@seniorsync.app` / `SeniorSync2026!`
- **Caregiver:** `david@seniorsync.app` / `SeniorSync2026!`

## Tests

```bash
npm test
```
