# ThamanyahPodcast

A clean SwiftUI iOS app demonstrating layered architecture (Presentation → Domain → Data → Core) with networking, caching, dark-mode–friendly UI, and a custom tab bar. The project is built to showcase attention to detail for an iOS assignment and production-ready structure.

> **Highlights**
> - Clean Architecture + MVVM
> - Swift Concurrency (async/await) + Combine for state
> - Robust decoding for inconsistent JSON 
> - Reusable UI components & theming 
> - Unit & UI Tests scaffolding

---

## Table of Contents
- [Requirements](#requirements)
- [Project Structure](#project-structure)
- [Architecture](#architecture)
- [App Features](#app-features)
- [Setup & Run](#setup--run)
- [Configuration](#configuration)
- [Fonts: IBM Plex Sans Arabic](#fonts-ibm-plex-sans-arabic)
- [Networking & Decoding Notes](#networking--decoding-notes)
- [Caching Strategy](#caching-strategy)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)
- [Roadmap / Ideas](#roadmap--ideas)

---

## Requirements
- Xcode 16+
- iOS 17.0+ (deployment target can be adjusted)
- Swift 6 language mode enabled (Concurrency checks)
- No third‑party dependencies required (SPM ready if you want to add any)

---

## Project Structure

```
ThamanyahPodcast/
├─ App/
│  └─ (App entry, AppDelegate/Scene, environment setup)
├─ Core/
│  ├─ Cache/                     # In‑memory/disk caches & policies
│  ├─ Networking/
│  │  ├─ APIRouters/             # Endpoints, paths, query builders
│  │  ├─ RequestConfigs/         # BaseURL, headers, timeouts, interceptors
│  │  ├─ APIServices/            # HTTP client, decoding, retry, logging hooks
│  │  └─ AppLog/                 # Unified logging helpers
│  ├─ Resources/                 # Assets, Colors, Fonts (IBM Plex Sans Arabic)
│  ├─ UI/Shared/                 # Reusable UI atoms (buttons, loaders, styles)
│  └─ Utils/
│     ├─ Debouncer/              # Debounce helpers (e.g., search)
│     └─ Extensions/             # Swift/SwiftUI/Foundation extensions
├─ Data/
│  ├─ DTOs/                      # Codable models from API
│  ├─ Mappers/                   # DTO ↔ Domain entity mapping
│  ├─ Repositories/              # Repository implementations (network/cache)
│  └─ Sources/                   # RemoteDataSource / LocalDataSource
├─ Domain/
│  ├─ Entities/                  # Pure domain models (no UI/JSON types)
│  ├─ Repositories/              # Repository protocols
│  └─ UseCases/                  # Business use cases (interfaces + impl)
├─ Presentation/
│  ├─ Features/
│  │  ├─ Components/             # Feature-level reusable views
│  │  └─ Home/
│  │     ├─ View/                # HomeView, SearchView
│  │     └─ ViewModel/           # HomeViewModel, SearchViewModel
│  ├─ Root/
│  │  ├─ Components/             # Root-wide components (e.g., Tab bar)
│  │  └─ MainTabView.swift
│  └─ Shared/                    # Modifiers, themes, layout helpers
├─ Info/                         # Info.plist & build configs
├─ ThamanyahPodcastTests/        # Unit tests
└─ ThamanyahPodcastUITests/      # UI tests
```

---

## Architecture

**Unidirectional dependencies** — higher layers depend on lower ones only:

```
Presentation → Domain → Data → Core
```

- **Presentation (SwiftUI, Combine)**: `View` + `ViewModel` (MVVM). ViewModels talk to **UseCases** only.
- **Domain (Pure Swift)**: Entities, UseCase protocols/impls, Repository **protocols**.
- **Data (Adapters)**: Repository **implementations**, DTOs, mappers, data sources.
- **Core (Infrastructure)**: Networking client, caching, logging, resources, utils.

**Typical Flow**

```
HomeView
  └─ HomeViewModel
     └─ GetHomeSectionsUseCase (Domain)
        └─ HomeRepository (protocol)
           └─ HomeRepositoryImpl (Data)
              ├─ RemoteDataSource (Core/Networking)
              ├─ LocalDataSource  (Core/Cache)
              └─ Mappers (DTO ↔ Entity)
```

---

## App Features
- **Home** screen rendering dynamic sections (grid layouts like “big square”, “two‑column”, etc.).
- **Search** screen mirrors Home rendering rules and filters by query (debounced).
- **Custom Tab Bar** via `MainTabView` with safe area insets so content never hides under the bar.
- **Dark Mode** support by default; shared colors & typography in `Resources`.
- **Resilient error UI** with a reusable “Try Again” component.

---

## Setup & Run
1. Open `ThamanyahPodcast.xcodeproj` (or the workspace if present).
2. Select **ThamanyahPodcast** scheme, an iOS 17+ simulator or device.
3. **Run**: `⌘ + R`.

> Tip: If you see fonts not applying, double‑check **Fonts provided by application** in the target’s Info and the font filenames in `Resources/Fonts`.

---

## Configuration
- **Base URL / Endpoints**: `Core/Networking/RequestConfigs` & `APIRouters`.  
  You can switch envs via build configs or a lightweight `AppConfig` struct.
- **Logging**: `Core/Networking/AppLog` (reduced in Release with flags).
- **Search debounce**: adjust interval in `Utils/Debouncer`.

---

## Networking & Decoding Notes

Some backend fields may arrive with **variable types** (e.g., sometimes `String`, other times `Int`) — for example `order`, `episode_count`, or `content_type`. To avoid crashes:

- Keep tolerant wrappers in **DTOs** (e.g., `RelaxedString` that decodes `String | Int | Double | Bool` into `.description`).
- Map DTO → **Domain** to normalize types before reaching the UI.
- Centralize decoding strategies (e.g., `convertFromSnakeCase`) in the HTTP client.

---

## Caching Strategy
- Repository attempts **disk cache** first for fast launch.
- On success, UI shows cached data; a background refresh updates the store.
- On failure (network or decoding), cached entities are used as **graceful fallback**.
- Cache implementations live in `Core/Cache` with a simple policy abstraction.

---

## Testing
- **Unit Tests** (`ThamanyahPodcastTests`)
  - Test **UseCases** with mocked repositories.
  - Test **Repositories** with mocked data sources or `URLProtocol` stubs.
  - Test **Mappers** for DTO ↔ Entity correctness and type‑tolerance cases.
- **UI Tests** (`ThamanyahPodcastUITests`)
  - Includes a launch performance test. Add smoke tests for Home/Search flows.

**Run tests**: `⌘ + U` in Xcode, or via CLI:
```bash
xcodebuild \
  -scheme ThamanyahPodcast \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test | xcpretty
```

---

## Troubleshooting
- **Content under Tab Bar**: ensure screens use `.safeAreaInset(edge: .bottom)` and/or `.contentMargins(.bottom, kTabBarHeight, for: .scrollContent)`.
- **Decoding errors (`keyNotFound`, `typeMismatch`)**: confirm DTO fields and apply relaxed wrappers; map to Domain.
- **Dark Mode contrasts**: verify colors come from the shared palette in Resources.

---

## Roadmap / Ideas
- Offline write‑through cache + background sync.
- Image pipeline with prefetching and disk caching.
- Feature modularization via SPM packages.
- Accessibility audit (Dynamic Type, VoiceOver labels).
- Snapshot tests for common views.

---

## Arabic Summary (ملخص بالعربية)

تطبيق **SwiftUI** بهيكل نظيف (Presentation → Domain → Data → Core)، مع شبكات وكاشينج وثيم موحّد وخط **IBM Plex Sans Arabic**.  
الشاشة الرئيسية تعرض أقسامًا ديناميكية، والبحث بنفس قواعد العرض مع **Debounce**.  
التعامل مع الـ JSON المتغيّر (String/Int) تم عبر **أنواع متسامحة** في طبقة الـ DTO ثم تحويلها لنماذج المجال (Domain).  
الاختبارات تشمل UseCases وRepositories وMappers، مع إمكانية إضافة اختبارات UI ودخان للتدفق الأساسي.

---

Made with care for code quality, readability, and interview‑readiness.
