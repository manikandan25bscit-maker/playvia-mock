# Playvia

> **Platform:** Android / Cross-Platform (Flutter & Dart)  
> **Latest Release:** Automated via GitHub Actions → [Releases](https://github.com/manikandan25bscit-maker/playvia-mock/releases)  
> **Download APK:** [playvia-release.apk (Latest Release)](https://github.com/manikandan25bscit-maker/playvia-mock/releases/latest/download/playvia-release.apk)

---

## Application Name

**Playvia** — Gamified Civic Learning & Engagement Platform

## Application ID

`com.playvia.app` *(configured in `Source-Code/android/`)*

---

## Application Features

- **Authentication & Security:** Login, registration, email/password validation, forgot-password flow, and two-step Gmail verification (6-digit code) on account creation.
- **Language Selection & Multilingual Support:** Post-login language picker with seamless **English** and **Tamil (தமிழ்)** switching and persistent preferences.
- **Interactive Onboarding:** Guided multi-step introduction explaining how Playvia works and letting users pick their daily learning pace.
- **Personalized Dashboard:** Responsive hub with an interactive XP/accuracy performance chart, daily goals checklist, learning statistics, activity history, and live theme/language toggles.
- **Civic Knowledge Quiz Engine:** Randomized questions and shuffled options, Easy/Medium/Hard difficulty levels, countdown timers, instant explanations, detailed answer review, and retry option.
- **Gamified Civic Challenges:** Category-filtered challenges across Democracy, Rights, Services, Responsibilities, and Awareness with live XP tracking.
- **Daily Challenge:** Randomized daily question with a 30-second countdown timer, speed-bonus XP rewards, and persistent streak tracking.
- **Scenario-Based Learning Game:** Interactive real-world civic decision scenarios with a live Community Trust meter and impact summary.
- **Category-Based Learning Library:** Structured bite-sized lessons with illustration banners, key summaries, and practice questions.
- **AI Civic Learning Assistant:** Interactive tutor offering topic explanations, quick prompts, and smart recommendations based on missed answers and learning history.
- **Multiplayer Quiz Battle:** Quick-match opponent pairing, room codes, live head-to-head scoreboard, round timers, and battle history with win-rate statistics.
- **Real-Time Leaderboard:** Live-updating rankings filterable by Overall score, Points, Quiz Accuracy, and Completed Challenges.
- **Badges, Rewards & Streaks:** Claimable milestone rewards, daily streak bonuses, unlockable levels, and animated celebration dialogs.
- **Community Hub:** Discussion rooms with posts, likes, and comments, plus user-generated quiz submissions and participation.
- **Customizable Profile & Settings:** Editable username and bio, avatar presets, profile themes, achievement frames, statistics, and privacy/notification settings.
- **In-App Notification Centre:** Categorized inbox (Challenges, Rewards, Reminders, Announcements), read/dismiss controls, and reminder time preferences.
- **Visual Progress Analytics:** Weekly report card, circular accuracy ring, XP bar chart, and learning history.
- **Offline Learning:** Downloadable lesson and quiz packs persisted locally for internet-free access.
- **Admin Dashboard:** 6-tab management console for Analytics Reports (with export), Users (active/paused toggle), Questions, Categories, Challenges, and Announcements.
- **Themes & Production Polish:** Material 3 Dark, Light, and Auto (system) themes with persistent preferences, HTTPS-only API client, reusable loading/error states, and a global error boundary.

---

## End Users

- **Students & Young Citizens:** Learning about democracy, fundamental rights, civic duties, and public services through bite-sized quizzes, scenarios, and games.
- **General Public / Lifelong Learners:** Building everyday civic awareness, fact-checking skills, and familiarity with digital government services in English or Tamil.
- **Friends & Peer Groups:** Competing in head-to-head multiplayer quiz battles, tracking streaks, and climbing the live leaderboard together.
- **Educators & Community Administrators:** Managing civic questions, categories, challenges, announcements, and viewing engagement analytics via the Admin Dashboard.

---

## Technical Flow

```mermaid
flowchart TD
    A[App Launch: main.dart] --> B[PlayviaApp: Theme, Locale & DB Init]
    B --> C[AuthScreen: Login / Register / Forgot Password]
    C -->|New User| D[2-Step Gmail Verification]
    D --> E[LanguageSelectScreen: English / Tamil]
    C -->|Returning User| E
    E -->|New User| F[OnboardingScreen]
    F --> G[DashboardScreen]
    E -->|Returning User| G

    G --> H[Quiz Engine & Daily Challenge]
    G --> I[Civic Challenges & Scenario Game]
    G --> J[Learning Library & Offline Packs]
    G --> K[AI Civic Assistant & Recommendations]
    G --> L[Multiplayer Battle & Leaderboard]
    G --> M[Community Rooms & User Quizzes]
    G --> N[Rewards, Badges & Progress Analytics]
    G --> O[Profile, Notifications & Admin Dashboard]

    H & I & J & L & N --> P[Local Services: PlayviaDatabase, SharedPreferences & PlayviaApiClient]
```

### Architecture Summary
- **UI & Framework:** Flutter & Dart (Material 3, responsive layouts for mobile, tablet, and desktop).
- **State & Preferences:** `ChangeNotifier` controllers (`ThemeController`, `LocaleController`) with `shared_preferences` persistence.
- **Data & Auth Layer:** `PlayviaDatabase` (versioned local JSON tables for users, questions, scores, achievements, and progress) and `AuthService` (salted password hashing, input validation, 6-digit verification/reset codes).
- **Networking & Resilience:** `PlayviaApiClient` (HTTPS enforcement, bearer token support, 10s timeouts, structured `ApiResponse<T>`), `LoadingStateView` / `ErrorStateView`, and global `ErrorWidget.builder`.
- **CI/CD & Release:** GitHub Actions workflow (`.github/workflows/build-apk.yml`) using lightweight **Eclipse Temurin Java 17** and Flutter stable to build and publish `playvia-release.apk` directly to GitHub Releases.
