# NutriNet - Nutrition & Fitness App

A Flutter mobile application for nutrition tracking and fitness management.

## Features

- User authentication (Sign up/Sign in)
- Browse nutrition packages
- Shopping cart with quantity management
- Order history with delivery tracking
- Diet plans and meal planning
- Profile management with camera integration
- Device capabilities: Camera, GPS, Accelerometer
- Firebase Realtime Database backend
- SQLite local database for offline support

## Technology Stack

- Flutter 3.29.1
- Firebase (Auth, Realtime Database, Storage)
- SQLite for local storage
- Provider for state management

## Setup

1. Install Flutter SDK
2. Clone the repository
3. Run `flutter pub get`
4. Configure Firebase (google-services.json already included)
5. Run `flutter run`

## Project Structure

- `lib/pages/` - UI screens
- `lib/providers/` - State management
- `lib/services/` - Firebase services
- `lib/database/` - SQLite repositories
- `lib/widgets/` - Reusable components
