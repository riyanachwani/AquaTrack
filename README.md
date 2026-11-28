# AquaTrack

A Flutter hydration tracker that works out a personal daily water goal from your profile, lets you log every drink in a tap, and keeps your history in Firebase.

<p align="center">
  <img src="docs/screenshots/home.png" width="230" alt="Today: the measuring glass">
  <img src="docs/screenshots/history.png" width="230" alt="Week: seven tubes">
  <img src="docs/screenshots/home-dark.png" width="230" alt="Today in dark mode">
</p>

## Overview

After signing up, you answer three short questions: a few details about yourself, your sleep schedule and your daily goal. AquaTrack turns your weight, height, gender and daily exercise into a suggested intake, which you can accept or fine-tune. The whole Today screen is a measuring glass: water rises up a scale as you drink, with your goal drawn as a dashed line across it. Every drink is saved with its time and size.

## Features

- **Accounts**: email and password sign-up and log in, Google Sign-In, and a "Forgot password" link that emails a reset link (Firebase Auth). Your session is restored from Firebase when you reopen the app, and logging out signs you out properly.
- **Guided setup**: three steps shown as a pipe filling with water. Body details are entered as large readings, your waking hours are drawn as a band across the day, and back navigation keeps your answers.
- **Personal daily goal**: starts at body weight (kg) x 30 ml, adds 300 ml for taller users (above 175 cm for men, 165 cm for everyone else), increases the amount by 20% for men, and adds 300 ml for 30 to 60 minutes of daily exercise or 500 ml for more than 60 minutes. The result is kept between 500 and 6000 ml. You set it by dragging a measuring tube, using the slider, or tapping "Use it" to take the suggestion.
- **Today as a measuring glass**: the water level is today's total, with a scale in millilitres, your goal line, how much is left and the next planned sip.
- **On schedule or behind**: a small mark on the glass shows where your drink schedule says you should be by now, and the text tells you whether you're keeping up.
- **Quick logging**: tap a container on the shelf to pour it: Sip 100 ml, Glass 250 ml, Bottle 500 ml, Jar 750 ml, Big bottle 1 L or Jug 2 L.
- **Any amount, any time**: hold a container or tap "Other amount" to pour exactly what you drank, and log it for now, 30 minutes, 1 or 2 hours ago, or a time you pick earlier today.
- **Today's log as a timeline**: each drink sits at the time you had it, with the running total by then. Tap a drink to change its amount or time, or swipe it away, with Undo if you didn't mean to.
- **Goal celebration**: a short message the moment you reach your daily goal.
- **Week view**: seven tubes filled to each day's total against the goal line, plus your daily average, streak, best day and drinks logged. Tap a tube to see that day's drinks.
- **Last four weeks**: a calendar of 28 wells, each filled to that day's total, with how many days met the goal.
- **Drink schedule**: choose how often you'd like to drink and see the day's plan as a timeline between your wake-up time and bedtime.
- **Export**: share the last 90 days of drinks as a CSV file.
- **You tab**: your goal, wake-up time, bedtime, gender, age, height, weight and daily exercise, laid out as a numbered sheet. Choose light, dark, or match your phone's setting.
- **Share and feedback**: share the app through the system share sheet and send feedback by email.
- **Privacy policy** page.

## Design

The app is built around one idea: **water filling a measuring glass**. Today is a glass with a scale, the week is a rack of test tubes, the last four weeks are a grid of wells, and setup progress is a pipe filling up. The visual identity is called **Lagoon**.

| Role | Light | Dark |
| --- | --- | --- |
| Water (turquoise) | `#2BD9C6` | `#2BD9C6` |
| Primary (lagoon) | `#066A70` | `#7FF2E3` |
| Ink | `#06292D` | `#E6F6F3` |
| Background | `#EFF8F5` (foam) | `#031A1E` (abyss) |
| Schedule marks (sun) | `#FFCF3F` | `#FFCF3F` |

- **Fonts**: Barlow Condensed for numbers and headings, so readings look like the marks on a measuring scale, and Barlow for body text. Both are bundled in `assets/fonts`, so the app works offline.
- **Shared pieces**: the palette lives in `lib/widgets/app_colors.dart`, the Material 3 light and dark themes in `lib/widgets/themes.dart`, the water, scale and container drawings in `lib/widgets/water.dart`, and the logo, buttons and sign-in layout in `lib/widgets/brand.dart`.

<p align="center">
  <img src="docs/screenshots/landing.png" width="180" alt="Landing screen">
  <img src="docs/screenshots/login.png" width="180" alt="Log in screen">
  <img src="docs/screenshots/profile-setup.png" width="180" alt="Profile setup">
  <img src="docs/screenshots/daily-goal.png" width="180" alt="Daily goal step">
</p>
<p align="center">
  <img src="docs/screenshots/sleep-schedule.png" width="180" alt="Waking hours step">
  <img src="docs/screenshots/today-log.png" width="180" alt="Today's log">
  <img src="docs/screenshots/pour-sheet.png" width="180" alt="Pour a custom amount">
  <img src="docs/screenshots/day-details.png" width="180" alt="One day's drinks">
</p>
<p align="center">
  <img src="docs/screenshots/four-weeks.png" width="180" alt="Last four weeks">
  <img src="docs/screenshots/settings.png" width="180" alt="You tab">
  <img src="docs/screenshots/drink-schedule.png" width="180" alt="Drink schedule screen">
</p>

## Tech stack

| Area | Details |
| --- | --- |
| Framework | Flutter, Dart SDK `^3.6.0` |
| State management | `provider` (theme and repository) |
| Backend | Firebase Core, Firebase Auth, Cloud Firestore, Google Sign-In |
| Key packages | `shared_preferences` (theme and schedule choices), `share_plus` (sharing and CSV export), `url_launcher`, `intl` |
| Fonts | Barlow, Barlow Condensed (bundled) |

## Project structure

```
lib/
├── main.dart                    # App entry, Firebase init, theme provider, routes
├── onboarding/                  # Splash screen, landing page
├── auth/                        # Log in, sign up, forgot password
├── user_info/                   # Three-step profile setup
├── dashboard/
│   ├── dashboard.dart           # Today, Week and You tabs
│   ├── home.dart                # Measuring glass, container shelf, today's log
│   ├── pour_sheet.dart          # Pour a custom amount, or edit a drink
│   ├── history.dart             # Seven tubes, stats, day details, four-week calendar
│   ├── listview.dart            # Today's drinks as a timeline
│   └── settings/                # Settings, drink schedule, feedback, privacy policy, share
├── models/                      # User profile, drink entry, drink sizes, daily totals
├── services/                    # Firebase auth and Firestore hydration repository
├── utils/                       # Goal calculator, validators, schedule planner, CSV export, routes
└── widgets/                     # Colors, themes, water drawings and shared brand widgets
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

The tests cover the goal calculator, validators, the drink schedule planner, daily totals, CSV export and the profile model, plus widget tests for log in, profile setup, the home screen (pouring, editing and removing drinks) and the week view. The widget tests use an in-memory repository, so they don't need Firebase.

## Author

**Riya Nachwani** - [github.com/riyanachwani](https://github.com/riyanachwani)
