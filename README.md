# BateraDev App

A Flutter mobile application with a Matrix-inspired visual style, authentication screens, feed interactions, profile storage, and a simple project/dashboard experience.

This repository contains only the Flutter client. It does not include a production backend, private API credentials, signing keys, Firebase configuration files, or store release artifacts.

## Features

- Flutter Material app with custom Matrix-style theme
- Splash, login, registration, main, feed, dashboard, and profile screens
- HTTP API service layer with bearer-token support
- Local session persistence with `shared_preferences`
- Android, iOS, Web, Windows, Linux, and macOS Flutter project targets

## Backend Configuration

The app uses a placeholder API URL by default:

```dart
https://api.example.com
```

For local testing or private deployments, pass the real backend URL at build/run time:

```bash
flutter run --dart-define=APP_BASE_URL=https://your-api.example.com/api
```

Do not commit real backend URLs, API keys, signing credentials, service account files, or production secrets to this repository.

## Getting Started

Install dependencies:

```bash
flutter pub get
```

Run the app:

```bash
flutter run
```

Build a debug APK:

```bash
cd android
./gradlew assembleDebug
```

## Security Notes

Before publishing changes, review the repository for:

- `.env` files
- keystores and signing configs
- Firebase or Google service config files
- real API endpoints
- personal emails, phone numbers, and private usernames
- database names, admin routes, and service credentials

The `.gitignore` is configured to exclude common local secrets, signing assets, database dumps, backups, and generated build artifacts.

