# Ayurvedic Centre Patient Management App

A Flutter application for managing Ayurvedic Centre patients, built with Clean Architecture principles and BLoC state management.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [API Documentation](#api-documentation)
- [Build & Release](#build--release)

## 🎯 Overview

This application provides a comprehensive solution for managing Ayurvedic Centre patients, including user authentication, patient registration, treatment management, and PDF report generation.

**Base URL:** `https://flutter-amr.noviindus.in/api/`

**Figma Design:** [View Design](https://www.figma.com/file/JxD3JWZHGKsoeZy1Q3tnRE/Flutter-Machine-Test-Design)

## ✨ Features

### 1. Authentication
- Secure login with username and password
- Token-based authentication (Bearer Token)
- Auto-redirect based on authentication status
- Secure token storage using Flutter Secure Storage

### 2. Patient Management
- View list of all patients
- Pull-to-refresh functionality
- Empty state handling with custom UI
- Patient details display with treatment information

### 3. Patient Registration
- Comprehensive patient registration form
- Treatment selection with male/female count
- Branch selection
- Location dropdown (Kozhikode, Kannur, Kochi, Thrissur, Palakkad)
- Payment method selection (Cash, Card, UPI)
- Date and time picker for appointments
- Auto-calculation of total amount, discount, and balance
- PDF generation with patient details and treatment summary

### 4. Additional Features
- Offline-first approach with local storage
- Error handling with user-friendly messages
- Loading states for better UX
- Custom app theme with brand colors
- Responsive UI design

## 🏗️ Architecture

The application follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                      # Core utilities and shared components
│   ├── common/               # Shared widgets, cubits, entities
│   ├── errors/               # Custom exceptions and failures
│   ├── services/             # API, Storage, PDF services
│   └── use_case/             # Base use case interface
├── config/                    # App configuration
│   ├── constants/            # App constants and endpoints
│   ├── routes/               # Navigation configuration
│   └── theme/                # App theme and colors
└── features/                  # Feature modules
    ├── auth/                 # Authentication feature
    ├── patient_list/         # Patient list feature
    └── patient_registration/ # Patient registration feature
```

### Feature Structure (Clean Architecture Layers)

Each feature follows this structure:

```
feature/
├── data/
│   ├── data_sources/         # Remote & Local data sources
│   ├── models/               # Data models with JSON serialization
│   └── repositories/         # Repository implementations
├── domain/
│   ├── entities/             # Business entities
│   ├── repositories/         # Repository interfaces
│   └── use_cases/            # Business logic
└── presentation/
    ├── bloc/                 # State management (BLoC)
    ├── pages/                # UI screens
    └── widgets/              # Feature-specific widgets
```

## 🛠️ Tech Stack

### Core
- **Flutter SDK:** ^3.9.2
- **Dart:** Latest stable version

### State Management
- **flutter_bloc:** ^9.1.0 - BLoC pattern for state management
- **get_it:** ^8.0.3 - Dependency injection

### Networking & Storage
- **http:** ^1.4.0 - HTTP requests
- **flutter_secure_storage:** ^9.2.4 - Secure token storage
- **connectivity_plus:** ^6.1.4 - Network connectivity check

### Navigation
- **go_router:** ^15.1.1 - Declarative routing with authentication guard

### Utilities
- **fpdart:** ^1.1.1 - Functional programming (Either for error handling)
- **intl:** ^0.20.2 - Date and time formatting
- **flutter_dotenv:** ^5.2.1 - Environment variables
- **uuid:** ^4.5.1 - UUID generation
- **logger:** ^2.5.0 - Logging
- **device_info_plus:** ^11.4.0 - Device information
- **package_info_plus:** ^8.3.0 - App information

### PDF & Printing
- **pdf:** ^3.11.1 - PDF generation
- **printing:** ^5.13.2 - PDF viewing and printing
- **path_provider:** ^2.1.4 - File system paths

### Development Tools
- **flutter_lints:** ^5.0.0 - Linting rules
- **package_rename:** ^1.10.0 - Package renaming
- **flutter_launcher_icons:** ^0.14.4 - App icon generation
- **flutter_native_splash:** ^2.4.6 - Splash screen generation

## 📁 Project Structure

```
ayurvedic_centre_patients_app/
├── android/                   # Android native code
├── ios/                      # iOS native code
├── web/                      # Web platform code
├── lib/
│   ├── config/               # Configuration files
│   │   ├── constants/        # App constants, endpoints
│   │   ├── routes/           # Router configuration
│   │   └── theme/            # App theme
│   ├── core/
│   │   ├── common/           # Shared components
│   │   │   ├── cubits/       # Global state (auth)
│   │   │   ├── entities/     # Shared entities
│   │   │   ├── models/       # Shared models
│   │   │   └── widgets/      # Reusable widgets
│   │   ├── errors/           # Error handling
│   │   ├── injection_container/ # Dependency injection
│   │   ├── services/         # Services (API, Storage, PDF)
│   │   ├── use_case/         # Base use case
│   │   └── utils/            # Utilities
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── patient_list/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   └── patient_registration/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   └── main.dart             # App entry point
├── assets/                   # Images, fonts
├── docs/                     # Documentation
├── .env                      # Environment variables
└── pubspec.yaml              # Dependencies
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (^3.9.2)
- Dart SDK
- Android Studio / VS Code
- Xcode (for iOS development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ayurvedic_centre_patients_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup environment variables**

   Create a `.env` file in the root directory:
   ```env
   BASE_URL=https://flutter-amr.noviindus.in/api/
   ```

4. **Generate app icons** (if modified)
   ```bash
   dart run flutter_launcher_icons
   ```

5. **Generate splash screen** (if modified)
   ```bash
   dart run flutter_native_splash:create
   ```

6. **Run the app**
   ```bash
   flutter run
   ```

### Login Credentials

```
Username: test_user
Password: 12345678
```

## 📡 API Documentation

### Base URL
```
https://flutter-amr.noviindus.in/api/
```

### Endpoints

#### 1. Login [POST]
**Endpoint:** `/Login`

**Request (FormData):**
```
username: test_user
password: 12345678
```

**Response:**
```json
{
  "token": "Bearer <token>",
  "user": { ... }
}
```

#### 2. Patient List [GET]
**Endpoint:** `/PatientList`

**Headers:**
```
Authorization: Bearer <token>
```

**Response:**
```json
{
  "status": true,
  "message": "Success",
  "patient": [ ... ]
}
```

#### 3. Patient Update [POST]
**Endpoint:** `/PatientUpdate`

**Headers:**
```
Authorization: Bearer <token>
```

**Request (FormData):**
- `name` (String) - Patient name
- `excecutive` (String) - Executive name
- `payment` (String) - Payment method
- `phone` (String) - Phone number
- `address` (String) - Address
- `total_amount` (double) - Total amount
- `discount_amount` (double) - Discount amount
- `advance_amount` (double) - Advance amount
- `balance_amount` (double) - Balance amount
- `date_nd_time` (String) - Format: "01/02/2024-10:24 AM"
- `id` (String) - Pass empty string for new patient
- `male` (String) - Comma-separated treatment IDs (e.g., "2,3,4")
- `female` (String) - Comma-separated treatment IDs
- `branch` (String) - Branch ID
- `treatments` (String) - Comma-separated treatment IDs

#### 4. Branch List [GET]
**Endpoint:** `/BranchList`

**Headers:**
```
Authorization: Bearer <token>
```

#### 5. Treatment List [GET]
**Endpoint:** `/TreatmentList`

**Headers:**
```
Authorization: Bearer <token>
```

### Important Notes
- All API requests (except login) require Bearer token authentication
- FormData must be used for POST requests
- Date format: `DD/MM/YYYY-HH:MM AM/PM`
- Treatment IDs are comma-separated strings

## 🔧 Build & Release

### Android

**Debug Build:**
```bash
flutter build apk --debug
```

**Release Build:**
```bash
flutter build apk --release
```

**App Bundle:**
```bash
flutter build appbundle --release
```

### iOS

**Debug Build:**
```bash
flutter build ios --debug
```

**Release Build:**
```bash
flutter build ios --release
```

### Web

```bash
flutter build web --release
```

## 📦 Key Implementation Details

### 1. Dependency Injection
- Uses `get_it` for service locator pattern
- All dependencies registered in `injection_container.dart`
- Singleton and factory patterns for different service lifetimes

### 2. State Management
- BLoC pattern for business logic
- Separate BLoCs for each feature
- Global `AuthCubit` for authentication state

### 3. Error Handling
- Custom exceptions for different error types
- Either type from `fpdart` for functional error handling
- User-friendly error messages

### 4. Routing
- Declarative routing with `go_router`
- Authentication guard for protected routes
- Auto-redirect based on auth state

### 5. Data Layer
- Repository pattern for data abstraction
- Separate remote and local data sources
- Model-Entity separation for clean architecture

### 6. PDF Generation
- Custom PDF service for generating patient reports
- Includes patient details, treatment list, and billing information
- Watermark and signature support

## 🎨 Customization

### Theme Colors
Edit `lib/config/theme/app_colors.dart` to customize app colors.

### App Icon
1. Replace `assets/logo.png`
2. Run `dart run flutter_launcher_icons`

### Splash Screen
1. Replace `assets/splash_screen.png`
2. Run `dart run flutter_native_splash:create`

### Package Name
Update in `pubspec.yaml`:
```yaml
package_rename_config:
  android:
    app_name: "Your App Name"
    package_name: "com.yourcompany.appname"
  ios:
    app_name: "Your App Name"
    bundle_name: "com.yourcompany.appname"
```

## 📝 Development Standards

### Code Style
- Follow Flutter/Dart style guide
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions small and focused

### Git Workflow
- Create feature branches for new features
- Write meaningful commit messages
- Make incremental commits, not single large commits
- Create pull requests for code review

### Testing
- Write unit tests for business logic
- Write widget tests for UI components
- Maintain test coverage above 80%


---

**Developed with ❤️ using Flutter**
