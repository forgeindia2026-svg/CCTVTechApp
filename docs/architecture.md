# SK Technology - Architecture Specification

## Clean Architecture & Feature-First Directory Structure

```text
lib/
├── core/
│   ├── constants/        # App constants, environment settings
│   ├── di/               # Service locator (GetIt) setup
│   ├── error/            # Exceptions & Failures domain definitions
│   ├── network/          # Dio HTTP client, options, interceptors
│   ├── routes/           # GoRouter definitions & route constants
│   ├── services/         # Secure storage & system services
│   ├── theme/            # Material 3 tokens: colors, spacing, radius, typography, shadows, theme
│   ├── utils/            # Responsive helpers, formatters, extensions
│   └── widgets/          # Core reusable UI components (Buttons, Cards, Loaders, ErrorViews, TextFields)
├── shared/
│   ├── enums/            # Shared enum definitions
│   ├── extensions/       # Shared Dart/BuildContext extensions
│   ├── models/           # Shared domain models
│   └── widgets/          # App-wide shared layout widgets
└── features/             # Feature-first modular packages
    ├── auth/
    ├── dashboard/
    ├── orders/
    ├── order_details/
    ├── work_progress/
    ├── reports/
    ├── notifications/
    ├── chat/
    └── profile/
```

## Architectural Patterns & Data Flow

### 1. Clean Architecture Layers

- **Presentation Layer**: Flutter UI widgets and BLoCs/Cubits. Subscribes to states and dispatches events.
- **Domain Layer**: Core business logic containing Use Cases, Entities, and Repository Interfaces (contracts). Pure Dart with no Flutter UI dependencies.
- **Data Layer**: DTOs, Repository Implementations, Remote Data Sources (Dio), and Local Data Sources (`FlutterSecureStorage`).

### 2. Feature-First Architecture

The codebase is modularized by feature (`lib/features/<feature_name>`). Each feature module contains its isolated `presentation`, `domain`, and `data` subfolders as business scope grows.

### 3. BLoC (Business Logic Component)

State management isolates UI from business logic. Widgets emit events, BLoCs execute Use Cases, and emit immutable states.

### 4. Repository & Factory Patterns

- **Repository Pattern**: Hides data source complexity behind simple interfaces.
- **Factory Pattern**: Utilized in dependency injection, network client initialization, and exception mapping.

### 5. Dependency Injection (GetIt)

All singletons, repositories, use cases, and BLoCs are registered in `lib/core/di/injection_container.dart` using `get_it`. Components receive interfaces rather than concrete implementations.

### 6. Routing (GoRouter)

Declarative routing configured in `lib/core/routes/app_router.dart` supporting initial splash, guards/redirects, and nested bottom navigation shells.

### 7. Design System

Centralized tokens (`SkColors`, `SkSpacing`, `SkRadius`, `SkTypography`, `SkShadows`) power the global Material 3 `SkTheme`.

## Data Flow Pipeline

1. **User Action / Event**: User interacts with a Presentation Widget.
2. **BLoC Event Dispatch**: Widget dispatches an event to the BLoC.
3. **Use Case Execution**: BLoC invokes the corresponding Domain Use Case.
4. **Repository Abstraction**: Use Case calls a Repository Interface method.
5. **Data Source Fetching**: Repository Implementation calls Remote API (Dio) or Local Storage (`FlutterSecureStorage`).
6. **Either Failure or Success**: Result is passed back upstream using typed error abstractions (`Failure` / `Exception`).
7. **State Emission**: BLoC receives response and emits a new Presentation State to update UI.
