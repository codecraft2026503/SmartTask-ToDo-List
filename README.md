# 🧠 SmartTask-AI

> An AI-powered to-do SaaS with **smart prioritization**, **energy-aware time blocking** and **voice control**, available as a web dashboard and an Android app.

![status](https://img.shields.io/badge/status-in%20development-7c5cff)
![backend](https://img.shields.io/badge/backend-Flask-16d6c4)
![mobile](https://img.shields.io/badge/mobile-Flutter-ff5ca8)
![database](https://img.shields.io/badge/database-MySQL-ffb84d)

---

## ✨ Features

| Feature | Description |
|---|---|
| 🎯 **Smart Prioritization** | Every task gets an AI score from importance, deadline and effort. |
| ⚡ **Energy Mode** | Pick Low / Mid / High energy and the plan reshuffles: deep work at your peak, easy wins when tired. |
| 🗓️ **Auto Time Blocking** | Tasks are placed into your day as colourful time blocks automatically. |
| 🎤 **Voice Control** | Say *"add meeting urgent"* and the task is created and prioritized. |
| 🪐 **Focus Orbit** | A 25-minute focus timer with an orbiting-planet animation. |
| 🏆 **XP & Levels** | Finish tasks and focus sessions to earn XP and level up. |
| 📊 **Analytics** | Weekly productivity charts. |
| 💳 **SaaS Plans** | Free and Pro subscriptions with multi-user accounts. |
| 🌗 **Dark / Light theme** | Glassmorphism UI with a vibrant gradient design. |

---

## 🏗️ Architecture

```
Android App (Flutter)  +  Web App (React.js)
                 │
        Python Flask REST API
     (authentication, tasks, business logic)
                 │
          AI Processing Engine
 (smart priority + scheduling + voice commands)
                 │
            MySQL Database
 (users, tasks, schedules, productivity data)
```

## 🧰 Tech Stack

- **Web:** React.js, HTML + CSS, Chart.js, FullCalendar, Web Speech API
- **Mobile:** Flutter, speech_to_text
- **Backend:** Python, Flask, SQLAlchemy, JWT
- **Database:** MySQL

## 📁 Project Structure

```
SmartTask-AI/
├── backend/      # Flask API, models, routes, AI services
├── web/          # React dashboard
├── mobile/       # Flutter Android app
├── database/     # smarttask_schema.sql
├── docs/         # report, diagrams, screenshots
└── README.md
```

## 🗄️ Database

Main tables: `users`, `tasks`, `categories`, `schedules`, `time_blocks`, `notifications`, `voice_logs`, `subscriptions`, `productivity`.

---

## 🚀 Getting Started

### 1. Clone

```bash
git clone https://github.com/<your-username>/SmartTask-AI.git
cd SmartTask-AI
```

### 2. Backend

```bash
cd backend
python -m venv venv
venv\Scripts\activate          # Windows
pip install -r requirements.txt
copy .env.example .env         # then fill in your own values
python run.py                  # API runs at http://localhost:5000
python -m pytest               # run the tests
```

By default it uses SQLite so it works instantly. For MySQL, import `database/smarttask_schema.sql` and set `DATABASE_URL` in `.env`.

**API overview**

| Area | Endpoints |
|---|---|
| Auth | `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me` |
| Tasks | `GET/POST /api/tasks`, `PUT/DELETE /api/tasks/<id>`, `POST /api/tasks/<id>/complete` |
| Categories | `GET/POST /api/categories`, `DELETE /api/categories/<id>` |
| Priority / Energy | `PUT /api/priority/energy`, `POST /api/priority/recalculate` |
| Scheduler | `POST /api/scheduler/generate`, `GET /api/scheduler/today` |
| Voice | `POST /api/voice/command` |
| Analytics | `GET /api/analytics/summary` |
| Plans | `GET /api/subscriptions/plans`, `POST /api/subscriptions/subscribe` |
| Notifications | `GET /api/notifications`, `POST /api/notifications/check` |

### 3. Web

```bash
cd web
npm install
npm start
```

### 4. Mobile (Android)

```bash
cd mobile
flutter pub get
flutter run
```

> Add the `RECORD_AUDIO` and `INTERNET` permissions to `AndroidManifest.xml` for voice control.

---

## 🧠 How the AI Priority Score Works

```
score = importance × 14
      + deadline urgency
      + (4 − effort) × 3
      + energy adjustment
```

Higher score means higher priority. Tasks are then placed into time blocks in that order.

## 🛣️ Roadmap

- [x] Dashboard UI prototype
- [x] Flutter app prototype
- [x] Flask REST API + JWT auth
- [x] MySQL schema and models
- [ ] Connect web and mobile to the API
- [ ] ML-based priority learning
- [ ] Payments for Pro plan
- [ ] Push notifications

---

## 🔐 Security

Never commit `.env`, secret keys or database passwords. Use `.env.example` as a template.

## 📄 License

© SmartTask-AI. **All rights reserved.**
This project is proprietary. Copying, redistribution or commercial use without written permission is not allowed.
