<div align="center">

# 🧠 SmartTask-AI

### An AI-powered to-do app that plans your day around your energy

Smart priority · Energy Mode · Voice add · Focus timer · XP levels

![Status](https://img.shields.io/badge/status-active-16d6c4?style=for-the-badge)
![Web](https://img.shields.io/badge/web-HTML%20%7C%20CSS%20%7C%20JS-7c5cff?style=for-the-badge)
![Backend](https://img.shields.io/badge/backend-Flask-ff5ca8?style=for-the-badge)
![Mobile](https://img.shields.io/badge/mobile-Flutter-02569B?style=for-the-badge)
![Database](https://img.shields.io/badge/database-MySQL-ffb84d?style=for-the-badge)

[🌐 Live Demo](https://codecraft2026503.github.io/SmartTask-ToDo-List/web/smarttask-ai-final.html) ·
[📱 Download APK](https://github.com/codecraft2026503/SmartTask-ToDo-List/releases) ·
[🐞 Report an issue](https://github.com/codecraft2026503/SmartTask-ToDo-List/issues)

</div>

---

## 📖 About

**SmartTask-AI** is a to-do list that does more than store tasks. It scores every task by **deadline, importance and effort**, adjusts the plan to how much **energy** you have today, and turns the result into **time blocks** for your day.

It was built during the **Full Stack Development Internship at CodeOrbit Tech**, and grew from the *To-Do List Web App* task into a full project with a web dashboard, a REST API, a database schema and an Android app.

---

## ✨ Features

| | Feature | What it does |
|---|---|---|
| 🎯 | **Smart priority** | Every task gets an AI score from importance, deadline and effort. |
| ⚡ | **Energy Mode** | Pick Low, Mid or High energy. High energy puts deep work first, low energy puts easy wins first. |
| 🗓️ | **Auto time blocks** | The day is planned automatically, highest score first. |
| ✏️ | **Add, edit, delete** | Full task management with undo-friendly delete. |
| 💾 | **Saved in the browser** | Tasks are stored with `localStorage`, so they survive a refresh. |
| 🎤 | **Voice add** | Say *"add meeting urgent"* and the task is created. |
| 🪐 | **Focus Orbit** | A 25-minute focus timer with an orbiting-planet animation. |
| 🏆 | **XP and levels** | Finish tasks and focus sessions to earn XP and unlock badges. |
| 📊 | **Analytics** | Weekly productivity chart and category breakdown. |
| 🌗 | **Dark and light theme** | Glassmorphism design that works on phone and desktop. |

The web dashboard has **16 pages**: Login, Register, Dashboard, Tasks, Planner, Calendar, Voice Assistant, Focus Orbit, Analytics, Categories, Notifications, Achievements, Plans, Profile, Settings and Help.

---

## 🖼️ Screenshots

> Add your screenshots to `docs/screenshots/` and link them here.

<!--
![Dashboard](docs/screenshots/dashboard.png)
![Tasks](docs/screenshots/tasks.png)
-->

---

## 🏗️ Architecture

```
 Android app (Flutter)   +   Web dashboard (HTML, CSS, JavaScript)
                    │
           Flask REST API  (auth, tasks, scheduling)
                    │
           AI engine  (priority score, time blocks, voice parser)
                    │
              MySQL database
```

> The web dashboard and the Android app currently keep their data on the device. Connecting them to the Flask API is the next step.

---

## 🧰 Tech stack

- **Web:** HTML, CSS, JavaScript, Web Speech API, `localStorage`
- **Mobile:** Flutter, `speech_to_text`, `shared_preferences`
- **Backend:** Python, Flask, SQLAlchemy, JWT
- **Database:** MySQL (SQLite for quick local start)
- **CI:** GitHub Actions builds the APK

---

## 📁 Project structure

```
SmartTask-AI/
├── backend/     # Flask API, models, routes, AI services, tests
├── web/         # Web dashboard (smarttask-ai-final.html)
├── mobile/      # Flutter Android app
├── database/    # smarttask_schema.sql
├── docs/        # report, diagrams, screenshots
├── .github/     # GitHub Actions workflow (APK build)
└── README.md
```

---

## 🚀 Getting started

### 1. Run the web dashboard (no install needed)

Open `web/smarttask-ai-final.html` in Chrome or Edge. Click **Sign in** (demo login) to enter the dashboard.

### 2. Run the backend

```bash
cd backend
python -m venv venv
venv\Scripts\activate            # Windows
pip install -r requirements.txt
copy .env.example .env           # fill in your own values
python run.py                    # http://localhost:5000
python -m pytest                 # run the tests
```

It uses SQLite by default. For MySQL, import `database/smarttask_schema.sql` and set `DATABASE_URL` in `.env`.

### 3. Run the Android app

```bash
cd mobile
flutter pub get
flutter run
```

Add the `RECORD_AUDIO` and `INTERNET` permissions to `AndroidManifest.xml` for voice input.

### 4. Install the APK

Download `app-release.apk` from the [Releases](https://github.com/codecraft2026503/SmartTask-ToDo-List/releases) page and install it on an Android phone. Allow *install unknown apps* if asked.

---

## 🧠 How the priority score works

```
score = importance × 14
      + deadline urgency
      + (4 − effort) × 3
      + energy adjustment
```

A higher score means a higher priority. The planner then places tasks into time blocks in that order. In **High energy** mode hard tasks get a boost, in **Low energy** mode easy tasks do.

---

## 🔌 API overview

| Area | Endpoints |
|---|---|
| Auth | `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me` |
| Tasks | `GET/POST /api/tasks`, `PUT/DELETE /api/tasks/<id>`, `POST /api/tasks/<id>/complete` |
| Categories | `GET/POST /api/categories`, `DELETE /api/categories/<id>` |
| Priority | `PUT /api/priority/energy`, `POST /api/priority/recalculate` |
| Scheduler | `POST /api/scheduler/generate`, `GET /api/scheduler/today` |
| Voice | `POST /api/voice/command` |
| Analytics | `GET /api/analytics/summary` |
| Plans | `GET /api/subscriptions/plans`, `POST /api/subscriptions/subscribe` |
| Notifications | `GET /api/notifications`, `POST /api/notifications/check` |

---

## 🛣️ Roadmap

- [x] Web dashboard with 16 pages
- [x] Add, edit, delete and `localStorage`
- [x] Flask REST API with JWT login and tests
- [x] MySQL schema
- [x] Flutter Android app
- [ ] Connect the dashboard and the app to the API
- [ ] Real login and per-user data
- [ ] Payments for the Pro plan
- [ ] Push notifications

---

## 🔐 Security

Never commit `.env`, secret keys or database passwords. Use `.env.example` as a template.

---

## 👩‍💻 Author

**Saniya Pathan**
Full Stack Development Intern at **CodeOrbit Tech**

- GitHub: [@codecraft2026503](https://github.com/codecraft2026503)


---

## 📄 License

© 2026 SmartTask-AI. **All rights reserved.**
This project is proprietary. Copying, redistribution or commercial use without written permission is not allowed.

<div align="center">


</div>
