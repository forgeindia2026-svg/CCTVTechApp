# SK Technology - Technician Mobile Application Documentation

## 1. Development & Engineering Rules

Below are the mandatory development rules established for the SK Technology Technician Mobile Application project.

### Core Architecture & Engineering Principles

1. **Material 3 Design System**: All UI elements strictly follow Material 3 guidelines and derive properties from centralized design tokens.
2. **Clean Architecture**: System layers are isolated into Presentation, Domain, and Data layers. Dependencies point inwards.
3. **Feature-First Organization**: Features are encapsulated into self-contained modules under `lib/features/`.
4. **State Management**: `flutter_bloc` is used exclusively for non-trivial state management. Business logic resides in BLoCs/Cubits, strictly outside UI widgets.
5. **Repository Pattern**: Data domain abstractions define interfaces; implementations bridge remote/local data sources.
6. **Factory & Strategy Patterns**: Utilized for dependency creation, error mapping, and network client interceptors.
7. **Dependency Injection**: Powered by `get_it` service locator with interface abstractions.
8. **Responsive & Adaptive Design**: Dynamic layouts using `MediaQuery`, `LayoutBuilder`, `Flexible`, `Expanded`, and custom responsive utils to support diverse phone form factors.
9. **Localization & Zero Hardcoded Strings**: All user-facing strings are accessed via Flutter localization (`intl` foundation). No magic strings or hardcoded user-facing texts.
10. **SOLID & DRY Principles**: Strictly enforced clean code, single responsibility, open-closed interfaces, and reusable widget abstractions.
11. **Null Safety**: Zero `dynamic` or loose type casting unless explicitly required for low-level JSON parsing.

## 2. Architecture Overview

```text
                        PRESENTATION LAYER
              [ Pages / Widgets ] ◄──► [ BLoC / Cubit ]
                                            │
                                            ▼
                           DOMAIN LAYER
              [ Use Cases ] ◄──► [ Repository Interfaces ]
                                            ▲
                                            │
                            DATA LAYER
              [ Repository Implementations ] ──► [ Data Sources ]
                                                         │
                                               ┌─────────┴─────────┐
                                               ▼                   ▼
                                         [ Dio Client ]  [ Secure Storage ]
```

### Layer Breakdown

- **Presentation**: UI widgets, state containers (BLoC), responsive layouts.
- **Domain**: Pure Dart business logic, Use Cases, Entities, and Repository contracts/interfaces.
- **Data**: Data transfer objects (DTOs), Repository implementations, Remote (Dio) and Local (FlutterSecureStorage) data sources.
- **Core**: Cross-cutting concerns including DI (`injection_container.dart`), Routing (`app_router.dart`), Centralized Theme (`sk_theme.dart`), Error Handling, Network Interceptors, and Localization.
