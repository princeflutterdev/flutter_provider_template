# Flutter Provider Template

A production-ready Flutter starter template built on **Flutter 3.50+ / Dart 3.14+** using a **Feature-First MVVM + Repository** architecture with **Provider (`ChangeNotifier`)**, **GoRouter**, **Dio**, and **FlutterSecureStorage**.

## Tech Stack

- **State Management:** [`provider`](https://pub.dev/packages/provider) (`^6.1.2`) + `ChangeNotifier`
- **Routing:** [`go_router`](https://pub.dev/packages/go_router) (`^17.0.0`) with reactive auth redirects (`refreshListenable`)
- **Networking:** [`dio`](https://pub.dev/packages/dio) (`^5.8.0`) with token injection and `401` handling
- **Secure Storage:** [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) (`^10.0.0`)
- **UI:** Material 3 (`material_ui`) with light and dark themes
- **Linting:** [`flutter_lints`](https://pub.dev/packages/flutter_lints) (`^6.0.0`) with `strict-casts`, `strict-inference`, and `strict-raw-types`

## Directory Structure

```text
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart      # Environment config & timeouts
│   ├── network/
│   │   ├── api_client.dart         # Configured Dio client & auth interceptor
│   │   └── api_exception.dart      # Normalized error mapping from DioException
│   ├── router/
│   │   └── app_router.dart         # GoRouter config with auth redirect logic
│   ├── storage/
│   │   └── token_storage.dart      # Secure token persistence wrapper
│   └── theme/
│       └── app_theme.dart          # Material 3 light & dark themes
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── auth_repository.dart
│   │   ├── domain/
│   │   │   └── auth_user.dart
│   │   └── presentation/
│   │       ├── auth_provider.dart
│   │       └── login_screen.dart
│   └── home/
│       ├── data/
│       │   └── home_repository.dart
│       ├── domain/
│       │   └── item_model.dart
│       └── presentation/
│           ├── home_viewmodel.dart
│           └── home_screen.dart
└── main.dart
scripts/
└── create_feature.sh               # Feature scaffolding script
test/
└── features/
    └── auth/
        └── auth_provider_test.dart
```

## Getting Started

### Prerequisites

- Flutter `3.50.0` or higher (Dart `3.14.0+`)

### Install Dependencies

```bash
flutter pub get
```

### Run the App

The base API URL is configured through `--dart-define` (defaults to `https://jsonplaceholder.typicode.com`):

```bash
flutter run --dart-define=API_BASE_URL=https://jsonplaceholder.typicode.com
```

> **Note on iOS:** If the `ios/` directory is not yet generated in your clone, run `flutter create . --platforms=ios` and select your Apple development signing certificate.

## Architecture Highlights

- **Reactive Auth Routing (`AppRouter`):** `AuthProvider` is passed directly as `refreshListenable` to `GoRouter`. While `isInitializing` is `true`, routing waits for `restoreSession()`. Unauthenticated users are redirected to `/login`; authenticated users on `/login` are redirected to `/home`.
- **Network Layer (`ApiClient` & `ApiException`):**
  - Attaches `Authorization: Bearer <token>` on requests when a token is stored.
  - Clears the stored token on `401` responses.
  - Maps all `DioExceptionType` cases (including `transformTimeout`) and server `message` fields into user-friendly `ApiException` messages.
- **Disposal Safety:** Async state updates in `AuthProvider` and `HomeViewModel` guard post-`await` calls with `_isDisposed`.
- **Optimistic Updates:** `HomeViewModel.toggleItem` updates the UI immediately and rolls back with an error message if the repository call fails.
- **Live Sample Data (JSONPlaceholder):** The Home screen fetches todos from `GET /todos?_limit=20` and sends optimistic updates to `PATCH /todos/:id` using `https://jsonplaceholder.typicode.com` by default.
- **Reference Login Flow:** Mock auth accepts any valid email and a password of at least 6 characters.

## Wiring Live Endpoints

- [lib/features/home/data/home_repository.dart](lib/features/home/data/home_repository.dart) — already wired to JSONPlaceholder (`GET /todos?_limit=20` and `PATCH /todos/:id`).
- [lib/features/auth/data/auth_repository.dart](lib/features/auth/data/auth_repository.dart) — replace the `// TODO:` placeholders with your live `/me` and `/auth/login` endpoints.

## Scaffolding a New Feature

Use the included script to generate a new `domain`/`data`/`presentation` module:

```bash
./scripts/create_feature.sh user_profile
```

This creates:

```text
lib/features/user_profile/
├── data/user_profile_repository.dart
├── domain/user_profile_model.dart
└── presentation/
    ├── user_profile_screen.dart
    └── user_profile_viewmodel.dart
```

Remember to register the new repository in `MultiProvider` in `lib/main.dart` and add its route in `lib/core/router/app_router.dart`.

## Verification

Run static analysis and unit tests:

```bash
flutter analyze
flutter test
```
