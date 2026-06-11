# 🌸 Memoir — Smart Digital Memory Diary

A warm, elderly-friendly mobile app for preserving memories, tracking finances, managing health, and storing passwords securely.

**Tech Stack:** Flutter (mobile) + .NET 8 Web API (backend) + Supabase (PostgreSQL) + Render (hosting)

---

## 📱 Screens

| Sign In | Home | Diary |
|:---:|:---:|:---:|
| ![Sign In](screenshots/auth.png) | ![Home](screenshots/home.png) | ![Diary](screenshots/diary.png) |

| Money | Health | Safe |
|:---:|:---:|:---:|
| ![Money](screenshots/money.png) | ![Health](screenshots/health.png) | ![Safe](screenshots/safe.png) |

---

## 📁 Project Structure

```
memoir-project/
├── backend/MemoirApi/          ← .NET 8 Web API
│   ├── Controllers/            ← API endpoints (Auth, Memories, Finance, Health, Vault, Dashboard)
│   ├── Models/                 ← Entity models (User, Memory, FinanceRecord, Medicine, etc.)
│   ├── DTOs/                   ← Request/Response data transfer objects
│   ├── Data/                   ← EF Core DbContext
│   ├── Services/               ← Auth (JWT + BCrypt) & Encryption (AES for vault)
│   ├── Program.cs              ← App configuration
│   ├── Dockerfile              ← For Render deployment
│   └── render.yaml             ← Render service config
│
└── flutter/memoir_app/         ← Flutter mobile app
    ├── lib/
    │   ├── main.dart           ← App entry + splash screen
    │   ├── models/             ← Data models matching API
    │   ├── services/           ← API client (Dio + JWT interceptor)
    │   ├── providers/          ← State management (ChangeNotifier)
    │   ├── screens/            ← All 8 screens
    │   ├── widgets/            ← Bottom sheets for adding data
    │   └── utils/              ← Theme, colors, constants
    └── pubspec.yaml
```

---

## 🚀 Setup Guide

### Step 1: Supabase Database

1. Go to [supabase.com](https://supabase.com) → Create a new project
2. Once created, go to **Settings → Database**
3. Copy the **Host** (e.g., `db.xxxxx.supabase.co`) and **Password**
4. You'll use these in the backend config

### Step 2: Backend (.NET API)

#### Local Development
```bash
cd backend/MemoirApi

# Update appsettings.json with your Supabase credentials:
# - Replace YOUR_SUPABASE_HOST with your host
# - Replace YOUR_SUPABASE_PASSWORD with your password
# - Change the Jwt:Key to a strong random string (32+ chars)
# - Change the Encryption:Key to another strong random string

# Install EF Core tools (if not installed)
dotnet tool install --global dotnet-ef

# Create and apply migrations
dotnet ef migrations add InitialCreate
dotnet ef database update

# Run locally
dotnet run
# API will be at http://localhost:5000
# Swagger UI at http://localhost:5000/swagger
```

#### Deploy to Render
1. Push the `backend/MemoirApi` folder to a GitHub repo
2. Go to [render.com](https://render.com) → New → Web Service
3. Connect your GitHub repo
4. Set:
   - **Runtime:** Docker
   - **Dockerfile Path:** `./Dockerfile`
5. Add **Environment Variables:**
   - `ConnectionStrings__Supabase` = `Host=YOUR_HOST;Port=5432;Database=postgres;Username=postgres;Password=YOUR_PASSWORD;SSL Mode=Require;Trust Server Certificate=true`
   - `Jwt__Key` = `your-secret-jwt-key-min-32-characters`
   - `Jwt__Issuer` = `MemoirApi`
   - `Jwt__Audience` = `MemoirApp`
   - `Encryption__Key` = `your-encryption-key-for-passwords`
6. Deploy! Note your Render URL (e.g., `https://memoir-api.onrender.com`)

### Step 3: Flutter App

```bash
# Create a new Flutter project
flutter create memoir_app
cd memoir_app

# Replace lib/ folder with the one from this project
# Replace pubspec.yaml with the one from this project

# Update the API URL in lib/utils/constants.dart:
# Change 'https://your-memoir-api.onrender.com/api' to your actual Render URL

# Get dependencies
flutter pub get

# Run on your device
flutter run
```

---

## 🔌 API Endpoints

### Auth
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Create account |
| POST | `/api/auth/login` | Login (returns JWT) |
| POST | `/api/auth/change-password` | Change password 🔒 |

### Memories (🔒 All require JWT)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/memories?type=PersonalMemory` | List (optional filter) |
| GET | `/api/memories/{id}` | Get one |
| POST | `/api/memories` | Create |
| PUT | `/api/memories/{id}` | Update |
| DELETE | `/api/memories/{id}` | Delete |

### Finance (🔒)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/finance` | List records |
| GET | `/api/finance/summary` | Income/Expense/Lent/Borrowed totals |
| POST | `/api/finance` | Create |
| PUT/DELETE | `/api/finance/{id}` | Update/Delete |

### Health (🔒)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health/medicines?activeOnly=true` | List medicines |
| POST/PUT/DELETE | `/api/health/medicines/{id}` | CRUD |
| GET | `/api/health/contacts` | List contacts |
| POST/PUT/DELETE | `/api/health/contacts/{id}` | CRUD |

### Vault (🔒 — passwords encrypted with AES)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/vault` | List (decrypted on read) |
| POST | `/api/vault` | Create (encrypted on save) |
| PUT/DELETE | `/api/vault/{id}` | Update/Delete |

### Dashboard (🔒)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/dashboard/summary` | Stats + medicine alerts |
| GET | `/api/dashboard/timeline` | All data chronologically |
| GET | `/api/dashboard/search?keyword=x&month=1` | Cross-entity search |

---

## 🎨 App Features

| Screen | Features |
|--------|----------|
| **Home** | Greeting, date, medicine alerts, stats grid, latest memory |
| **Memories** | Filter by type, mood emojis, swipe-to-delete |
| **Finance** | Summary card (income/expense/lent/borrowed), color-coded records |
| **Health** | Medicines tab + Emergency Contacts tab, call button |
| **Vault** | Tap-to-reveal passwords, copy-to-clipboard |
| **Timeline** | Month-grouped, color-coded vertical timeline |
| **Search** | Keyword search + month filter across all data |

---

## 🔐 Security

- **Passwords:** BCrypt hashed (user auth) + AES encrypted (vault)
- **JWT:** 30-day token with auto-refresh interceptor
- **Secure Storage:** Tokens stored via flutter_secure_storage (Keychain/Keystore)
- **User Isolation:** All data scoped by UserId — users can only see their own data
