# AquaTrack

A Flutter hydration tracker that calculates a personalised daily water goal from your profile and lets you log every drink, with data synced to Firebase.

## Overview

AquaTrack helps users build a healthy hydration habit. After signing up, users complete a short profile (age, gender, height, weight, daily activity and sleep schedule). The app turns this into a recommended daily intake, which can be fine-tuned with a slider. The home screen shows progress as an animated water wave, and each drink is logged with its time and amount.

## Features

- **Authentication**: email/password sign-up and login, plus Google Sign-In (Firebase Auth). Login state is remembered with `shared_preferences`.
- **Onboarding**: splash screen and landing page, followed by a guided profile setup (personal info, sleep schedule, water intake goal).
- **Personalised daily goal**: starts at body weight (kg) x 30 ml, then adds 300 ml for taller users (above 175 cm for men, 165 cm for women), increases the amount by 20% for men, and adds 300 ml for 30-60 minutes of daily activity or 500 ml for more than 60 minutes. The goal can then be adjusted with a slider.
- **Quick logging**: add 100, 250, 500, 750, 1000 or 2000 ml with one tap.
- **Progress view**: animated wave showing the percentage of the goal reached, and the remaining target in ml.
- **Today's log**: list of drinks for the current day (time, container icon, amount), stored in a Firestore `waterRecords` sub-collection.
- **Daily reset**: intake resets automatically at the start of a new day.
- **Settings**: edit gender, age, weight, wake-up time, bedtime and daily goal; switch between light and dark theme.
- **Share and feedback**: share the app via the system share sheet (`share_plus`) and send feedback by email.
- **Privacy policy** page and logout.

> The History and Notifications screens are placeholders and have not been implemented yet.

## Tech stack

| Area | Details |
| --- | --- |
| Framework | Flutter, Dart SDK `^3.6.0` |
| State management | `provider` |
| Backend | Firebase Core, Firebase Auth, Cloud Firestore, Firebase Analytics, Google Sign-In |
| Key packages | `wave` (progress animation), `shared_preferences`, `share_plus`, `url_launcher`, `google_fonts`, `intl` |
| Fonts | Rosebay, Arbutus Slab, Aller (bundled in `assets/fonts`) |

## Project structure

```
lib/
├── main.dart                    # App entry, Firebase init, theme provider, routes
├── onboarding/                  # Splash screen, landing page
├── auth/                        # Login, signup (email + Google)
├── user_info/                   # Profile setup: personal info, sleep schedule, water intake goal
├── dashboard/
│   ├── dashboard.dart           # Custom bottom navigation (Home, History, Settings)
│   ├── home.dart                # Progress wave, quick-add buttons, today's log
│   ├── listview.dart            # Drink log list
│   └── settings/                # Settings, feedback, privacy policy, share dialog
├── models/item.dart             # Drink log entry model
├── utils/                       # Routes, Firestore user service
└── widgets/themes.dart          # Light and dark themes
assets/
├── fonts/
└── images/                      # Icons and backgrounds
```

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

## Author

**Riya Nachwani** - [github.com/riyanachwani](https://github.com/riyanachwani)
