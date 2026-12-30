# SeniorSync Backend

REST API backend for the **SeniorSync** Flutter mobile application, built with **Node.js**, **Express**, **MongoDB (Mongoose)**, **bcryptjs**, and **JWT**.

## Authentication & Security
- **MongoDB User Model** (`src/models/User.js`): Stores users with unique lowercase email indexing, Mongoose schema validation, `timestamps`, and `passwordHash` hidden by default (`select: false` + `toJSON` transform).
- **Secure Password Hashing**: Uses `bcryptjs` with configurable cost factor (`BCRYPT_ROUNDS`, default `12`). Plaintext passwords are never stored or returned.
- **JWT Sessions**: `POST /api/auth/register` and `POST /api/auth/login` return signed JWT tokens (`JWT_SECRET`, `JWT_EXPIRES_IN`). Protected routes validate `Authorization: Bearer <token>` and fetch the active account from MongoDB.

## Endpoints
| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `GET` | `/api/health` | Public | Server & MongoDB connection health |
| `POST` | `/api/auth/register` | Public | Register with `name`, `email`, `password` (min 8 chars) |
| `POST` | `/api/auth/login` | Public | Sign in with `email` and `password` |
| `GET` | `/api/auth/me` | JWT | Fetch authenticated user profile |
| `POST` | `/api/auth/logout` | JWT | Confirm client logout |
| `GET` | `/api/dashboard` | JWT | Daily summary snapshot |
| `*` | `/api/medications` | JWT | Medication schedule CRUD & toggle |
| `*` | `/api/vitals` | JWT | Health vital readings |
| `*` | `/api/appointments` | JWT | Doctor & family appointments |
| `*` | `/api/contacts` | JWT | Family/caregiver emergency contacts |
| `*` | `/api/checkins` | JWT | Daily wellness check-ins |
| `*` | `/api/alerts` | JWT | Emergency SOS alerts |

## Quick Start

1. Create `.env` from `.env.example` and configure your MongoDB connection string (`MONGODB_URI` for local MongoDB or MongoDB Atlas) and a strong `JWT_SECRET`.
2. Install & start:
   ```bash
   cd backend
   npm install
   npm start
   ```
3. Run tests:
   ```bash
   npm test
   ```
