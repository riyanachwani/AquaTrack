# AquaTrack

A Flutter hydration tracker that works out a personal daily water goal from your profile, lets you log every drink in a tap, and keeps your history in Firebase.

<p align="center">
  <img src="docs/screenshots/home.png" width="230" alt="Home screen">
  <img src="docs/screenshots/history.png" width="230" alt="History screen">
  <img src="docs/screenshots/home-dark.png" width="230" alt="Home screen in dark mode">
</p>

## Overview

After signing up, you answer three short questions: a few details about yourself, your sleep schedule and your daily goal. AquaTrack turns your weight, height, gender and daily exercise into a suggested intake, which you can accept or fine-tune. The home screen shows today's progress as a wave filling a ring, and every drink is saved with its time and size.

## Features

- **Accounts**: email and password sign-up and log in, Google Sign-In, and a "Forgot password" link that emails a reset link (Firebase Auth). Your session is restored from Firebase when you reopen the app, and logging out signs you out properly.
- **Guided setup**: a three-step flow with progress, back navigation that keeps your answers, unit-labelled number fields and clear validation messages.
- **Personal daily goal**: starts at body weight (kg) x 30 ml, adds 300 ml for taller users (above 175 cm for men, 165 cm for everyone else), increases the amount by 20% for men, and adds 300 ml for 30 to 60 minutes of daily exercise or 500 ml for more than 60 minutes. The result is kept between 500 and 6000 ml, and you can adjust it with a slider or tap "Use it" to take the suggestion.
- **Today at a glance**: a greeting, a progress ring with the amount still to go, and cards for what you've drunk, your goal and the number of drinks.
- **Quick logging**: tap "Add drink" and pick a size: Sip 100 ml, Glass 250 ml, Bottle 500 ml, Jar 750 ml, Big bottle 1 L or Jug 2 L.
- **Undo mistakes**: swipe a drink to the left to remove it, with an Undo option in case you didn't mean to.
- **History**: a seven-day bar chart against your goal, with your daily average, streak, best day and number of drinks logged.
- **Drink schedule**: choose how often you'd like to drink and see a plan for the day, spread between your wake-up time and bedtime, with the next drink shown on the home screen.
- **Settings**: edit your daily goal, wake-up time, bedtime, gender, age, height, weight and daily exercise; switch between light and dark mode.
- **Share and feedback**: share the app through the system share sheet and send feedback by email.
- **Privacy policy** page.

## Design

The app has its own visual identity, **Iris & Coral**: a deep iris violet for structure and water, a warm coral for actions and progress, and a fresh mint for success states.

| Role | Light | Dark |
| --- | --- | --- |
| Primary (iris) | `#5B4BDB` | `#8E7CFF` |
| Accent (coral) | `#FF6F61` | `#FF897D` |
| Success (mint) | `#2EC4A6` | `#5DE0C4` |
| Text (ink) | `#1E1A3C` | `#EDEAFF` |
| Background | `#FBFAFF` | `#121027` |

- **Fonts**: Fredoka for headings and numbers, Manrope for body text. Both are bundled in `assets/fonts`, so the app works offline.
- **Shared pieces**: the palette lives in `lib/widgets/app_colors.dart`, the Material 3 light and dark themes in `lib/widgets/themes.dart`, and reusable widgets (logo, bubble backdrop, buttons, auth layout) in `lib/widgets/brand.dart`.

<p align="center">
  <img src="docs/screenshots/landing.png" width="180" alt="Landing screen">
  <img src="docs/screenshots/login.png" width="180" alt="Log in screen">
  <img src="docs/screenshots/profile-setup.png" width="180" alt="Profile setup">
  <img src="docs/screenshots/daily-goal.png" width="180" alt="Daily goal step">
</p>
<p align="center">
  <img src="docs/screenshots/settings.png" width="180" alt="Settings screen">
  <img src="docs/screenshots/drink-schedule.png" width="180" alt="Drink schedule screen">
</p>

## Tech stack

| Area | Details |
| --- | --- |
| Framework | Flutter, Dart SDK `^3.6.0` |
| State management | `provider` (theme) |
| Backend | Firebase Core, Firebase Auth, Cloud Firestore, Google Sign-In |
| Key packages | `wave` (progress animation), `shared_preferences` (theme and schedule choices), `share_plus`, `url_launcher`, `intl` |
| Fonts | Fredoka, Manrope (bundled) |

## Project structure

```
lib/
├── main.dart                    # App entry, Firebase init, theme provider, routes
├── onboarding/                  # Splash screen, landing page
├── auth/                        # Log in, sign up, forgot password
├── user_info/                   # Three-step profile setup
├── dashboard/
│   ├── dashboard.dart           # Bottom navigation (Today, History, Settings)
│   ├── home.dart                # Progress ring, add drink sheet, today's drinks
│   ├── history.dart             # Seven-day chart and stats
│   ├── listview.dart            # Drink list with swipe to remove
│   └── settings/                # Settings, drink schedule, feedback, privacy policy, share
├── models/                      # User profile, drink entry, drink sizes, daily totals
├── services/                    # Firebase auth and Firestore hydration repository
├── utils/                       # Goal calculator, validators, schedule planner, routes
└── widgets/                     # Colors, themes and shared brand widgets
test/                            # Unit and widget tests
docs/screenshots/                # Screenshots used in this README
```

### Data in Firestore

Each user has a document at `users/{uid}` holding their profile and goal. Drinks are stored in `users/{uid}/waterRecords`, and today's total is worked out from those records, so it stays correct after an app restart or a removed drink. Your Firestore security rules should let a signed-in user read and write only their own `users/{uid}` document and its sub-collection.

## Getting started

### Prerequisites

- Flutter SDK (Dart 3.6 or newer)
- Android Studio or VS Code with the Flutter extension
- A Firebase project with **Authentication** (Email/Password and Google providers) and **Cloud Firestore** enabled

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/riyanachwani/AquaTrack.git
   cd AquaTrack
   ```
2. Connect your Firebase project. `lib/firebase_options.dart`, `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` are not committed, so generate them with the FlutterFire CLI:
   ```bash
   flutterfire configure
   ```
3. Install dependencies and run:
   ```bash
   flutter pub get
   flutter run
   ```

### Running the tests

```bash
flutter test
```

The tests cover the goal calculator, validators, the drink schedule planner, daily totals and the profile model, plus widget tests for log in, profile setup and the home screen. The widget tests use an in-memory repository, so they don't need Firebase.

## Author

**Riya Nachwani** - [github.com/riyanachwani](https://github.com/riyanachwani)
