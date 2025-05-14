# VENTIM_V1

Social Media Event App built with Flutter and Firebase using Clean Architecture.


## Features

- User Profile, Friends, Event Creation (Ventim & Officials)
- Clean Architecture Structure (data/domain/presentation)
- Firebase Ready (Auth + Firestore)

## Setup

1. Clone the repo
2. Run `flutter pub get`
3. Setup Firebase project and integrate Firebase Auth & Firestore
4. Run the app


flutter run -d chrome --web-port=5173


## Structure

- `lib/features/user` → User related logic
- `lib/features/events` → Event logic
- `lib/core` → Shared utilities and constants

Happy coding 🎉