# ResepKu App (`resepku-app`)

Flutter mobile application for **ResepKu**, built with a **Feature-First Clean Architecture**, reactive state management using BLoC/Cubit, and functional error handling.

---

## Tech Stack

* **Framework:** Flutter (Dart SDK `^3.13.7`)
* **State Management & Side Effects:** `flutter_bloc`, `bloc_presentation`, `freezed`
* **Dependency Injection:** `get_it`
* **Routing:** `go_router`
* **Networking & HTTP Debugging:** `dio`, `alice_lightweight`
* **Functional Error Handling:** `dart_either` (`Either<BaseException, T>`)
* **Form Validation:** `formz`
* **Code Generation & Serialization:** `build_runner`, `freezed`, `json_annotation`, `json_serializable`, `flutter_gen_runner`
* **Local Storage & Utilities:** `shared_preferences`, `package_info_plus`, `gap`, `flutter_svg`, `very_good_infinite_list`

---

## Architecture

`resepku-app` combines a **Feature-First** structure with **Clean Architecture** layer separation (*Presentation*, *Domain*, *Data*), supported by shared global modules in `core/` and `shared/`.

```mermaid
flowchart LR
    UI["Presentation Layer\n(Screens, Widgets, Cubit, Listener)"] -->|calls| UC["Domain Layer\n(Use Cases, Models, Repository Interfaces)"]
    DATA["Data Layer\n(Repository Impl, Services, DTO Models, Mappers)"] -->|implements| UC
    UI -.->|shared tokens & widgets| SHARED["shared/\n(Theme, Spacing, Components, Assets)"]
    UI -.->|core cubits & router| CORE["core/\n(DI, Network, Storage, Exceptions, Formz)"]
    DATA -.->|network, storage, exceptions| CORE
```

### Module Breakdown (`lib/`)

```text
lib/
├── main.dart                     # Entry point: WidgetsFlutterBinding & RegisterDi.init()
├── app/
│   ├── main_app.dart             # Root MaterialApp.router, global SessionCubit & AppTheme
│   └── register_di.dart          # DI orchestration: _initCore(), FeatureInjection, CubitInjection
├── dependencies/
│   └── dependencies.dart         # Centralized barrel export for all third-party packages
├── core/
│   ├── constants/                # Global app constants (AppConstant)
│   ├── cubits/                   # Global Cubit (SessionCubit) & CubitInjection
│   ├── di/                       # Global GetIt instance (`di`)
│   ├── env/                      # Environment configuration via `--dart-define` (AppEnv)
│   ├── events/                   # Shared presentation events & listener (FormSubmissionEvent)
│   ├── exceptions/               # BaseException hierarchy, DioExceptionMapper, ExceptionWrapper
│   ├── formz/                    # Reusable Formz-based input validators
│   ├── network/                  # AppApiClient (Dio), interceptors, BaseResponse, ListMapResponse
│   ├── router/                   # GoRouter configuration (AppRoutes, router)
│   ├── services/                 # Global service abstractions & implementations (Storage, PackageInfo, Alice)
│   ├── state/                    # Generic async UI state (`DataState<T>`)
│   └── utils/                    # General utilities (ValueParser, IsValid)
├── shared/
│   ├── assets/                   # Generated asset bindings via flutter_gen (`assets.gen.dart`)
│   ├── components/               # Reusable UI components (builders, buttons, misc, snackbar, text_field)
│   ├── extension/                # Dart/Flutter extensions (BuildContextExtension)
│   └── styling/                  # Design tokens: AppTheme & AppSpacing (4pt grid)
└── features/
    ├── feature_injection.dart    # Parallel DI initialization across all features
    ├── auth/                     # Authentication (data, domain, DI; no screen)
    ├── splash/                   # Splash screen & initial session loading
    ├── login/                    # Login screen, LoginCubit, LoginInjection
    ├── register/                 # Register screen, RegisterCubit, RegisterInjection
    ├── home/                     # Home screen, RecipeCubit, HomeInjection
    └── recipe/                   # Recipe domain & data layer (models, mappers, service, repo)
```

Each feature follows a standard 3-layer structure:

```text
features/<feature>/
├── <feature>_injection.dart      # Registers the feature's services, repositories, use cases, and cubits
├── data/
│   ├── mappers/                  # Extension mappers converting DTOs (*Model) <-> Domain Models
│   ├── models/                   # DTOs for JSON serialization (`snake_case` -> Dart camelCase)
│   ├── repositories/             # Repository implementations wrapping calls with Either
│   └── services/                 # Remote/Local data sources (no try-catch)
├── domain/
│   ├── constants/                # Feature-specific domain constants
│   ├── models/                   # Clean, non-nullable domain entities/models
│   ├── repositories/             # Abstract repository contracts/interfaces
│   └── use_cases/                # Isolated business logic (callable classes)
└── presentation/
    ├── screens/                  # UI pages (BlocProvider + View)
    └── view_models/              # Cubit, Freezed State, & event listeners
```

---

## Approach & Design Patterns

### 1. Separating Persistent State from One-Off Presentation Events
* **Persistent State (`DataState<T>`):** Async state is represented by `sealed class DataState<T>` in `lib/core/state/data_state.dart` with 4 variants: `initial`, `loading(message, previous)`, `success(data)`, and `failure(message)`.
  * Keeping `previous` during `loading` allows the UI to preserve existing data while refreshing.
  * The `DataStateMultiItemBuilder` helper widget handles list state rendering (initial, loading, empty, error, as well as `RefreshIndicator` + `InfiniteList`).
* **One-Off Events (`bloc_presentation`):** Ephemeral actions such as route navigation, showing `RspSnackbar`, or signaling invalid forms are not stored in state; instead, they are emitted via `BlocPresentationMixin`:
  * `SessionCubit` emits `SessionCubitEvent` (`ChangedToAuthenticated`, `ChangedToUnauthenticated`, `ChangedToGuest`), handled by `SessionEventListener` at the root (`MainApp`).
  * Form-based features (`LoginCubit`, `RegisterCubit`) use `FormSubmissionEvent` (`FormStillInvalid`, `SubmissionFailed`, `SubmissionSuccess`) with a reusable `FormSubmissionEventListener`.

### 2. Data Models vs Domain Models (with `freezed` & `build.yaml`)
* **Data Models (`data/models/*_model.dart`):** Use `abstract class` + `factory ... = _...` with `fromJson`, nullable fields for resilient deserialization, and a global `field_rename: snake` configuration in `build.yaml` to match the backend's *snake_case* JSON payloads.
* **Domain Models (`domain/models/*.dart`):** Use Freezed *primary constructors* (`class Name({...}) with _$Name;`) with domain/UI-ready types (e.g., `Duration` for `prepTime`/`cookTime`, `RecipeCategory` enum, non-nullable fields).
* **Mappers (`data/mappers/`):** Conversions between layers are isolated in Dart `extension`s (e.g., `RecipeModelToRecipe`, `UserModelToUser`, `UserAndTokenModelToUserAndToken`), keeping the domain layer decoupled from JSON/API details.

### 3. Functional Error Handling (`Either` + Dio Interceptor)
The app avoids scattered `try-catch` blocks across services and presentation layers. See [docs/error_handling.md](docs/error_handling.md) for full details:
1. **Service layer** lets errors throw naturally (`DioException` or other Dart exceptions).
2. **`ErrorInterceptor`** (registered on `AppApiClient`) normalizes HTTP/network errors into `BaseNetworkException` subclasses via `DioExceptionMapper`.
3. **Repository layer** wraps service calls with `Either.tryCatchAsync(..., errorMapper: ExceptionWrapper().call)`, guaranteeing an `Either<BaseException, T>` return type.
4. **Use Cases** can chain sequential `Future<Either>` operations using `thenFlatMapEither` / `thenMapEither` (*automatic short-circuiting* if any step fails).
5. **Cubits** handle outcomes using `.fold(ifLeft: ..., ifRight: ...)`.

### 4. Form Validation (`Formz`)
Input validation is encapsulated in `FormzInput` classes under `lib/core/formz/` (`RequiredFormz`, `EmailFormz`, `PasswordFormz`, `ConfirmPasswordFormz`, `PhoneFormz`, `MinLengthFormz`) exposing a `displayErrorText` getter wired directly into `RspTextFormField(forceErrorText: ...)`, backed by the local `IsValid` validation utility.

### 5. Modular Dependency Injection (`get_it`)
* The global `di = GetIt.instance` container is initialized from `main()` via `RegisterDi.init()` in 3 sequential phases:
  1. `_initCore()` — registers `AppLocalStorage` (`SharedPreferencesLocalStorage`), `AppPackageInfo` (`AppPackageInfoPlus`), `AppAlice`, and `AppApiClient`.
  2. `FeatureInjection.init()` — runs `<Feature>Injection.init()` in parallel (`AuthInjection`, `LoginInjection`, `RegisterInjection`, `RecipeInjection`, `HomeInjection`).
  3. `CubitInjection.init()` — registers the global `SessionCubit` singleton.
* Infrastructure services such as `AppLocalStorage` and `AppPackageInfo` are backed by abstract interfaces so implementations can be swapped or mocked easily.

### 6. Networking & HTTP Inspector
* `AppApiClient` configures `Dio` with `baseUrl` from `AppEnv.apiBaseUrl` (`String.fromEnvironment('API_BASE_URL')`) and attaches 3 interceptors:
  1. `AuthInterceptor` — automatically injects the `Authorization: Bearer <token>` header from `AppLocalStorage`.
  2. `AppAlice.getDioInterceptor()` — HTTP inspector accessible by tapping the app version label (`AppVersionText`).
  3. `ErrorInterceptor` — maps network errors to `BaseNetworkException`.
* Responses are wrapped in `BaseResponse`, which extracts `mapData`, `listData`, `listMapData` (via `ListMapResponse`), and `errorData` in a null-safe manner using `ValueParser`.

### 7. Barrel Exports & Centralized Dependencies
* Each folder/module exposes its public API through `index.dart` to keep imports concise and prevent internal implementation details from leaking across layers.
* All external packages are re-exported centrally from `lib/dependencies/dependencies.dart`.

---

## Development & Tooling

### Prerequisites & Setup
1. Install dependencies:
   ```sh
   flutter pub get
   ```
2. Generate Freezed, JSON Serializable, and FlutterGen files (`*.freezed.dart`, `*.g.dart`, and `*.gen.dart` are ignored by `.gitignore`):
   ```sh
   make gen
   # or: dart run build_runner build
   ```
3. Run the app with `API_BASE_URL` defined (see `.env.example`):
   ```sh
   flutter run --dart-define=API_BASE_URL=http://localhost:3000/api/
   ```

### Feature Generator Script
The project includes a scaffolding script to generate a new feature following the conventions above:

```sh
make gen-feature
# or pass the feature name directly:
./scripts/gen_feature.sh recipe_detail
# pass --gitkeep if you want empty folders tracked by Git
```

This script automatically creates the `data/`, `domain/`, and `presentation/` folders, a `<feature>_screen.dart` boilerplate, barrel `index.dart` files, and registers the export in `lib/features/index.dart`. Afterward, add the route constant and `GoRouter` entry in `lib/core/router/`.
