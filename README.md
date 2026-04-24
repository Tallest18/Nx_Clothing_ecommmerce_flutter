# NX Shop — Flutter E-Commerce App

A complete Flutter e-commerce app with **Firebase** backend and **Riverpod** state management, featuring role-based authentication for Admin and User roles.

## Quick Start

```bash
flutter pub get
flutterfire configure   # Generates firebase_options.dart
flutter run
```

## Features

| Feature | Admin | User |
|---|---|---|
| Role-based Auth | ✅ | ✅ |
| Browse Products | ✅ | ✅ |
| Filter by Category | ✅ | ✅ |
| Upload Products | ✅ | ❌ |
| Delete Products | ✅ | ❌ |
| View All Orders | ✅ | ❌ |
| Update Order Status | ✅ | ❌ |
| Buy Products | ❌ | ✅ |
| Add to Cart | ❌ | ✅ |
| Favorites | ❌ | ✅ |
| Payment Methods | ❌ | ✅ |
| Order History | ❌ | ✅ |

## Tech Stack

- **Flutter** — UI framework
- **Firebase Auth** — Authentication
- **Cloud Firestore** — Database
- **Firebase Storage** — Image storage
- **Riverpod 2.x** — State management

## Documentation

See `docs/DOCUMENTATION.md` for the full guide including setup, architecture, database schema, and security rules.
