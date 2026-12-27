# Paga Aquí

**An offline-first, community-powered map of businesses and places in Cuba that accept bank transfers.**

Paga Aquí is an Android application built with Flutter and Kotlin. It combines a native offline vector map of Cuba with a cloud-synchronized directory of community-maintained places, allowing users to discover locations where they can pay by bank transfer.

Distributed through Apklis, Cuba's Android app store, the project addresses a practical problem in a market where mobile connectivity, data costs, and device capabilities impose real engineering constraints.

This repository is presented as an engineering case study. It documents the product, the architectural decisions behind it, the alternatives considered, and the trade-offs introduced by those decisions. Technical claims are based on the repository's source code, configuration, tests, and Git history.

> **License:** This repository is available for portfolio presentation, educational review, and evaluation only. No rights to use, reproduce, modify, distribute, or commercialize the software are granted. See [LICENSE](LICENSE).

---

## 1. The Problem

Bank transfers, including payments through Transfermóvil, are a common alternative to cash in Cuba. However, finding physical businesses that accept these payment methods can be difficult because there is no reliable, community-maintained directory covering the country.

Paga Aquí addresses this problem with a map-based directory where users can discover, contribute, update, and report places.

Building it required solving more than a mapping problem:

- **Unreliable connectivity:** The map must remain usable without an internet connection, while previously synchronized place data must remain available.
- **Expensive mobile data:** Synchronization should transfer only what has changed rather than repeatedly downloading the entire directory.
- **Mid-range Android hardware:** Map rendering must remain responsive without depending on a high-end GPU or continuous network access.
- **Community-generated content:** Public submissions require validation, moderation, reporting, and server-side authorization.
- **Store-dependent monetization:** Access is controlled through Apklis licensing and a server-authoritative device trial, with explicit handling of connectivity and verification failures.
- **Environment isolation:** Development and production data must not leak into one another, including through persistent local caches.

The product is intentionally Android-first and Cuba-focused. Its implementation prioritizes these constraints rather than attempting to support platforms that are not part of the current product scope.

## 2. Product Capabilities

| Area                    | Implemented capabilities                                                                                            |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Offline maps            | Bundled Mapsforge vector map of Cuba, native Android rendering, map interaction, markers, labels, and user location |
| Place discovery         | Place search, category filters, map markers, favorites, and camera persistence                                      |
| Community contributions | Google-authenticated place creation, editing, hiding, and reporting                                                 |
| Synchronization         | Incremental Supabase synchronization, server-time cursor, local encrypted snapshot, and full-refresh recovery       |
| Content moderation      | Local validation, OpenAI moderation, Gemini policy evaluation, and field-level attribution                          |
| Reporting               | Unique per-user reports, threshold-based grace period, and scheduled soft-hide                                      |
| Access control          | Free browsing, Google sign-in for contributions, Apklis license verification, and a 72-hour device trial            |
| Operations              | Remote maintenance mode, in-app updates, and contact flow                                                           |
| Localization            | Spanish and English                                                                                                 |
| Theming                 | Light and dark themes, including corresponding native map rendering themes                                          |


## 3. Technology Stack

The stack is organized around explicit responsibilities rather than technology breadth.


| Technology                              | Responsibility                                | Why it is used                                                                                |
| --------------------------------------- | --------------------------------------------- | --------------------------------------------------------------------------------------------- |
| Flutter / Dart                          | Application UI and shared business logic      | Provides a unified application layer while allowing native Android integration where required |
| flutter\_bloc + Freezed                 | State management and immutable state modeling | Makes asynchronous workflows and state transitions explicit and testable                      |
| go\_router                              | Navigation and startup gates                  | Centralizes redirects for maintenance, onboarding, licensing, and connection failures         |
| get\_it                                 | Dependency injection                          | Provides an explicit composition root and testable dependency boundaries                      |
| Supabase                                | PostgreSQL, Auth, Storage, and Edge Functions | Provides managed persistence, identity, content storage, and server-side operations           |
| Mapsforge 0.29.0                        | Native offline vector map rendering           | Renders a bundled map without relying on online tile services                                 |
| Kotlin + PlatformView + MethodChannel   | Native Android map integration                | Connects Flutter application state to native map rendering and device capabilities            |
| Apklis + apklis\_license\_validator     | Distribution and license verification         | Integrates access control with the application's distribution platform                        |
| Deno Edge Functions                     | Server-side moderation and account deletion   | Keeps privileged operations and untrusted-content processing outside the client               |
| OpenAI + Gemini                         | Content moderation                            | Provides complementary moderation checks in the server-side submission pipeline               |
| flutter\_secure\_storage + cryptography | Local encryption                              | Stores the encryption key in platform secure storage and protects cached place data           |
| Git LFS                                 | Large binary asset management                 | Keeps the bundled map outside normal Git object storage                                       |
| shared\_preferences                     | Lightweight local preferences                 | Stores viewport, locale, theme, onboarding state, and lightweight favorites data              |


**Development and tooling**

- Flutter SDK 3.44.4, pinned through `.fvmrc`; Dart SDK constraint `^3.10.0`.
- `flutter_lints` and `flutter analyze`.
- Dart `build_runner` for Freezed, JSON serialization, route generation, and generated assets.
- Python 3 for version-bump automation.
- Deno for Edge Function tests.
- JUnit for Kotlin bridge tests.
- GitHub Actions for CI and release automation.

---

## 4. Architecture

The application follows a layered, feature-oriented architecture.

```
lib/
├── core/
│   ├── environment and flavor configuration
│   ├── error handling and localization
│   ├── theme and platform utilities
│   └── shared state abstractions
│
├── data/
│   ├── models/
│   ├── providers/
│   └── repositories/
│
├── features/
│   ├── map/
│   ├── auth/
│   ├── license/
│   ├── favorites/
│   ├── profile/
│   ├── onboarding/
│   ├── maintenance/
│   ├── location/
│   ├── app_update/
│   ├── contact/
│   └── connection_error/
│
└── main.dart
```

Each feature owns its state-management and presentation concerns. Data access is kept behind providers and repositories, while shared concerns live in `core`.

The Android layer contains the Mapsforge `PlatformView` and its supporting native components. Supabase Edge Functions, migrations, and transactional SQL smoke tests are maintained separately under `supabase/`.

### System architecture

```
flowchart TB
    subgraph Device["Android device"]
        UI["Flutter UI"]
        BLoC["BLoC / Cubit"]
        Repo["Repositories"]
        Local["Local storage<br/>SharedPreferences<br/>Secure storage<br/>Encrypted places cache"]
        Bridge["PlatformView<br/>MethodChannel"]
        Native["Mapsforge MapView<br/>Markers and labels<br/>User location layer"]
        Asset["Bundled Cuba map<br/>~62 MiB"]
    end

    subgraph Backend["Supabase"]
        PG[("PostgreSQL<br/>Places and reports<br/>Row Level Security")]
        Auth["Authentication<br/>Google Sign-In"]
        Storage["Storage<br/>Appcast"]
        Functions["Edge Functions<br/>Moderation and deletion"]
    end

    UI --> BLoC --> Repo
    Repo --> Local
    Repo --> PG
    Repo --> Auth
    Repo --> Storage
    Repo --> Functions
    UI --> Bridge --> Native --> Asset
    Functions --> PG
```

### Offline map integration

The map is rendered natively on Android rather than rasterized in Dart.

```
sequenceDiagram
    participant Page as MapPage
    participant Bloc as MapBloc
    participant Repo as PlacesRepository
    participant Cache as PlacesLocalCache
    participant Channel as MethodChannel
    participant Native as Mapsforge PlatformView

    Page->>Bloc: started
    Bloc->>Repo: loadCached()
    Repo->>Cache: read encrypted snapshot
    Cache-->>Bloc: cached places or empty result

    alt Cache empty
        Bloc->>Repo: sync()
        Repo-->>Bloc: snapshot and change stream
    end

    Page->>Channel: setMarkerStyle / setPlaces
    Channel->>Native: native map operations
    Native-->>Channel: mapReady / mapTap / markerTap
    Channel-->>Page: callbacks

    Bloc-->>Page: PlaceMapPatch
    Page->>Channel: upsertPlace / removePlace / rebindPlaceId
```

### Startup and access control

Startup is coordinated through a centralized navigation gate. The native splash remains visible until the required checks settle, avoiding intermediate screens being displayed during initialization.

```
flowchart TD
    Splash["Native splash"] --> Maintenance{"Maintenance check"}
    Maintenance -->|Network error| Connection["Connection error"]
    Maintenance -->|Enabled| MaintPage["Maintenance page"]
    Maintenance -->|Disabled| Onboarding{"Onboarding complete?"}

    Onboarding -->|No| OnbPage["Onboarding"]
    Onboarding -->|Yes| License{"Apklis + device trial"}

    License -->|Verification failure| Connection
    License -->|Paid or trial active| Map["Map"]
    License -->|Trial available| Trial["Trial introduction"]
    License -->|Locked| Paywall["License page"]
```

`resolveAppGateRedirect`, located in `lib/features/app/navigation/app_routes.dart`, is the single redirect authority for this flow.

---

## 5. Key Engineering Decisions

The following decisions illustrate the main engineering challenges, the implemented solutions, and their consequences.

### 5.1 Native Mapsforge rendering instead of Dart-side vector tiles

**Problem**

The application needed a fully offline, interactive map of Cuba that remained responsive on mid-range Android devices.

An earlier implementation used a cropped Shortbread vector MBTiles basemap rendered in Dart through `vector_map_tiles`. The retired implementation notes in `scripts/offline_cuba_basemap.md` document persistent rendering lag on a Samsung A23 5G, even after cache and concurrency tuning (issue #26).

**Decision**

Replace the Dart rendering path with a bundled Mapsforge binary map:

- Map asset: `android/app/src/main/assets/maps/cuba.map`.
- Approximate size: 62 MiB.
- Native renderer: Mapsforge `MapView`.
- Flutter integration: Android `PlatformView`.
- Communication: per-view `MethodChannel`.
- Native layers: markers, labels, user location, and heading rotation.

The channel follows the naming convention:

```
com.asddev.paga_aqui/mapsforge_map_<viewId>
```

**Why this approach**

- Vector tile decoding and rendering happen in native code rather than the Dart rendering path.
- A bundled map removes the dependency on online tile services.
- Android's `SensorManager` drives the user-location heading arrow inside the native layer, avoiding continuous per-frame channel traffic.
- Touch handling and zoom interactions remain close to the native rendering implementation.

**Alternatives considered**

- **Dart-side vector rendering:** Easier to keep cross-platform, but the previous implementation did not meet the target-device responsiveness requirement.
- **Online map SDKs and tiles:** Offer richer capabilities but introduce network, account, and API dependencies that conflict with the offline requirement.
- **Raster tiles:** Simpler to render but lose vector sharpness across zoom levels and introduce a different asset-size trade-off.

**Trade-offs and consequences**

- The map is Android-only in practice. Other platforms display an explicit placeholder.
- The `.map` asset must be managed through Git LFS.
- The APK stores the map uncompressed (`noCompress += "map"`), and the application streams it to a seekable file before opening it through Mapsforge.
- The Flutter-to-Kotlin bridge is an explicit contract. `MapsforgeBridgeContractTest` protects important method names and payload assumptions.
- The documented performance acceptance gate required at least a 25% reduction in jank/p95 frame time, with no more than a 10% regression in time-to-first-map. The repository does not contain post-cutover device measurements, so this remains an acceptance criterion rather than a verified performance result.

### 5.2 Encrypted local cache with isolate-based processing

**Problem**

The map must remain useful offline, including after application restarts. At the same time, the local snapshot contains place information and coordinates that should not be stored as plaintext JSON.

**Decision**

Persist the places snapshot as an AES-256-GCM encrypted blob:

```
places_cache.enc
```

The encryption key is generated on first use and stored through `FlutterSecureStorage`. JSON serialization and cryptographic operations run inside `Isolate.run`, implemented in:

```
lib/data/providers/places/places_local_cache.dart
```

Writes use a temporary file followed by an atomic rename.

**Why this approach**

- Protects the local snapshot without requiring a backend round-trip.
- Avoids embedding the encryption key in the application binary.
- Keeps potentially expensive serialization and cryptographic work off the UI isolate.
- Reduces the risk of leaving a partially written snapshot after a crash or process termination.
- Exposes explicit cache states: `valid`, `missing`, and `corrupt`.

**Alternatives considered**

- **Plain JSON or SharedPreferences:** Simpler, but leaves the snapshot readable on disk.
- **SQLite with Drift or sqflite:** Better suited to query-heavy local storage, but the current use case primarily needs a complete snapshot and incremental updates.
- **No local cache:** Would make offline browsing dependent on a successful network request.

**Trade-offs and consequences**

- A corrupt or unreadable snapshot triggers recovery through a full synchronization.
- The cache is bound to the backend URL. Switching between development and production environments invalidates the previous environment's snapshot.
- A missing backend identifier from an older application version preserves the ciphertext, clears the cursor, and allows the next synchronization to rebuild a consistent snapshot.
- Losing the secure-storage key makes the existing encrypted snapshot unreadable, but the application can recover through a full refresh.

### 5.3 Incremental synchronization with server-time cursors

**Problem**

The places directory is a shared, mutable dataset. Downloading every place on every refresh wastes mobile data. However, incremental synchronization must also recover correctly from deletions, backend changes, and missing or corrupted local snapshots.

**Decision**

The application synchronizes through a Supabase RPC:

```
sync_places
```

The RPC accepts an optional `since` timestamp and returns:

- Changed or inserted records.
- Deleted place IDs.
- The server timestamp associated with the synchronization result.

The repository follows this process:

1. Reads the last successful server timestamp.
2. Requests a full snapshot when the cursor is missing, a full refresh is forced, or the local snapshot is missing or corrupt.
3. Applies incremental changes through `applySyncDelta` when a valid cursor exists.
4. Persists the new server timestamp after successful synchronization.
5. Emits granular `PlacesChange` events: `replaced`, `upserted`, and `removed`.

`MapBloc` and `FavoritesBloc` subscribe to the same change stream.

**Why this approach**

- Reduces data transfer on expensive or slow mobile connections.
- Uses server time instead of trusting potentially inaccurate device clocks.
- Provides a recovery path for stale or incomplete local snapshots.
- Allows subscribers to update only the data affected by a synchronization.

**Alternatives considered**

- **Client-side** `updated_at` **comparisons:** Vulnerable to clock skew and incomplete server-side state transitions.
- **Realtime subscriptions:** Could reduce synchronization latency, but would add connection-state complexity without eliminating the need for initial snapshots and recovery.
- **Always downloading a full snapshot:** Simpler, but unnecessarily expensive for routine refreshes.

**Trade-offs and consequences**

- The backend RPC response is part of the application contract and must include the server timestamp.
- The UI must handle cached data, full snapshots, and incremental changes coherently.
- Cache recovery, cross-environment isolation, and incremental synchronization are covered by repository tests.

### 5.4 Delta marker updates across the native bridge

**Problem**

Sending the entire places list across the MethodChannel after every change creates unnecessary bridge traffic and can cause visible marker churn.

Place creation introduces another requirement: a marker should appear immediately at the selected map location and remain visually stable after the server confirms the new record.

**Decision**

Represent map updates through a closed `PlaceMapPatch` union:

- `removed`
- `upserted`
- `replaced`
- `draftCommitted`

The map page translates these events into the smallest required native operation:


| Patch            | Native operation |
| ---------------- | ---------------- |
| `removed`        | `removePlace`    |
| `upserted`       | `upsertPlace`    |
| `replaced`       | `setPlaces`      |
| `draftCommitted` | `rebindPlaceId`  |


New places initially use a client-only draft identifier:

```
__create_draft__
```

When the server returns the persisted record, the native layer rebinds the existing marker to its real ID rather than removing and recreating it.

**Why this approach**

- Keeps bridge traffic proportional to the changes.
- Prevents marker flicker during place creation.
- Makes map updates an explicit and testable contract between `MapBloc` and `MapPage`.

**Trade-offs**

- `MapBloc` owns additional transition logic for filtering, draft handling, and selection.
- The bridge must support and preserve the semantics of the patch operations.
- The full-list operation remains necessary for initial loading and complete replacement.

### 5.5 Server-side moderation of community submissions

**Problem**

Place names and descriptions are public user-generated content. Client-side validation alone cannot enforce a trustworthy moderation boundary because clients can be modified or bypassed.

**Decision**

Place submissions pass through a server-side moderation pipeline implemented in the `moderate-place` Supabase Edge Function.

The pipeline combines:

1. Local validation and rules.
2. OpenAI moderation.
3. Gemini policy evaluation.
4. Field-level attribution for rejected content.

The Edge Function verifies the authenticated user, validates the submission structure and coordinates, and performs privileged writes on the server.

**Why this approach**

- Keeps privileged database operations out of the client.
- Allows multiple moderation checks to be applied consistently.
- Gives the UI information about which field caused a rejection.
- Makes moderation behavior independently testable through Deno tests.

**Operational behavior**

The repository also implements reporting and repeated-blocking-content handling:

- Reports are unique per user and place.
- Users cannot report their own places.
- A report threshold starts a 30-day grace period before scheduled soft-hide.
- Creating content resets the relevant report state.
- Repeated blocked submissions contribute to account-level moderation behavior.

Provider failures follow the implemented fail-soft policy: an unavailable moderation provider does not automatically block a submission, but the content is marked for review.

**Trade-offs**

- Moderation quality depends on external providers and policy configuration.
- The fail-soft behavior improves availability but makes subsequent review important.
- External model outputs are not treated as trusted instructions or privileged database operations.

### 5.6 Server-authoritative trial and Apklis licensing

**Problem**

The application combines free browsing with controlled access to the full map. A trial must be device-bound and resistant to simple client-side manipulation, while paid access must integrate with the distribution platform.

**Decision**

Use Apklis license verification together with a server-authoritative 72-hour device trial.

Trial records are stored in:

```
private.device_trials
```

The raw Android ID is not stored. A SHA-256 digest is used as the device identifier.

The private trial data is inaccessible to `anon` and `authenticated` roles. Privileged functions use `SECURITY DEFINER` with an empty `search_path`.

**Why this approach**

- Keeps trial authority on the server rather than trusting a client-side timer.
- Connects paid access to the actual store used to distribute the application.
- Keeps private trial records outside normal client access.
- Allows trial lifecycle and privilege assumptions to be checked through SQL smoke tests.

**Trade-offs and limitations**

- Trial entitlement cannot be newly verified offline.
- Access depends on Apklis being installed and the user being authenticated there.
- Device identity has accepted limitations, including factory resets, alternate Android users, signing-key changes, rooted devices, and spoofing.
- A bounded resume grace window prevents transient verification failures from immediately locking an already-unlocked map.

### 5.7 Release artifact correctness and reproducible builds

**Problem**

The repository records several release-related failure modes:

- A local Flutter build could reuse stale Dart AOT output and omit merged Dart changes from a store APK (issue #130).
- R8 release minification failed on optional OkHttp TLS classes that were not present in the Android runtime (issue #94).
- Retried version-bump operations could apply a double semantic-version increment when working with a dirty `pubspec.yaml`.

**Decision**

- Store APKs are built through the CI workflow on a fresh runner.
- The version-bump script resets to `origin/main` on each retry.
- ProGuard rules explicitly ignore the optional OkHttp JVM TLS classes.
- Python unit tests validate the version-bump script.

**Outcome**

The release process encodes safeguards for the failure modes found during development instead of relying on local build state or manual intervention.

---

## 6. Testing and Quality Engineering

The repository uses multiple test layers. Counts below are static inventories of committed test files and cases; they are not coverage percentages.


| Layer                      | Location                                        | Scope                                                                                                 | Execution                                                  |
| -------------------------- | ----------------------------------------------- | ----------------------------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| Dart unit and widget tests | `test/` — 73 files                              | BLoCs/Cubits, repositories, caches, models, routing, dialogs, map bridge behavior                     | `flutter test`                                             |
| Static analysis            | Project-wide                                    | Dart analyzer and lint rules                                                                          | `flutter analyze`                                          |
| Kotlin JVM tests           | `android/app/src/test/` — 2 files, 26 tests     | Bridge contracts, camera/rebind/bounce methods, marker payload order, bounce motion                   | `./gradlew testDebugUnitTest`                              |
| Deno tests                 | `supabase/functions/moderate-place/` — 34 tests | Moderation rules, evasion patterns, cascade decisions, policy behavior, fail-soft handling, ban tally | `deno test supabase/functions/moderate-place/`             |
| SQL smoke tests            | `supabase/tests/` — 2 suites                    | Device-trial lifecycle, idempotency, security privileges, and contact behavior                        | Transactional execution against Supabase                   |
| Python unit tests          | `scripts/bump_pubspec_version_test.py`          | Version parsing and semantic-version behavior                                                         | `python3 -m unittest scripts/bump_pubspec_version_test.py` |


### CI pipeline

`.github/workflows/ci.yml` runs on pull requests and pushes to `main`.

The workflow performs:

1. Python tests for version-bump automation.
2. Creation of placeholder flavor environment files.
3. Dependency installation.
4. `flutter analyze`.
5. `flutter test`.

The CI workflow does not require repository secrets, allowing forked pull requests to run safely.

Production signing and release configuration are isolated in the manual `build-prod-apk.yml` workflow.

### What the tests emphasize

- **State transitions:** Tests use fake repositories and providers to verify observable behavior rather than internal implementation details.
- **Adversarial moderation cases:** Tests include obfuscated profanity, policy evasion, false positives, and field-attribution correctness.
- **Recovery behavior:** Cache tests cover missing, corrupt, and cross-backend snapshots. Synchronization tests cover full snapshots, incremental deltas, and failed refreshes that must preserve cached data.
- **Native bridge contracts:** Kotlin tests pin method names and payload assumptions used by Dart.
- **Startup gates:** Routing tests cover maintenance, onboarding, licensing, resume behavior, and trial-expiry transitions.

### Known testing gaps

- No end-to-end instrumentation tests render the complete Mapsforge view on a physical device or emulator.
- Kotlin tests validate JVM-level contracts and motion logic, not full native rendering.
- SQL smoke suites are not wired into CI and require a Supabase database.
- Deno tests depend on remote standard-library imports and are not wired into CI.
- No coverage threshold or coverage report is enforced.

These gaps are documented rather than represented as completed verification.

---

## 7. Performance, Security, and Reliability

### Performance-oriented decisions

- **Native rendering:** Mapsforge moves vector rendering away from the Dart rendering path.
- **Incremental synchronization:** Only changed place records need to be transferred during normal synchronization.
- **Delta marker patches:** Native map updates avoid repeatedly sending the entire directory.
- **Isolate-based cache processing:** JSON and cryptographic work run outside the UI isolate.
- **Controlled widget rebuilds:** `buildWhen` and `listenWhen` reduce unnecessary BLoC-driven rebuilds and reactions.
- **Location event coalescing:** A paint-generation token prevents stale asynchronous location operations from repainting or moving the camera.
- **Theme-aware tile caching:** `MapsforgeRenderTheme.tileCacheId(ASSET_VERSION, darkTheme)` separates cache entries by basemap asset version and theme.

These are implementation-level optimizations. The repository does not contain a benchmark suite or verified before-and-after performance measurements.

### Security boundaries

- **Server-side content validation:** The moderation function verifies the user, validates the input, and performs privileged writes.
- **Row Level Security:** Database policies constrain access to user-owned reports and prevent users from reporting their own places.
- **Private trial storage:** Trial records are stored in a private schema inaccessible to normal client roles.
- **Hashed device identifiers:** The raw `ANDROID_ID` is not persisted on the server.
- **No service-role key in the client:** Privileged credentials are restricted to server-side functions and release tooling.
- **Encrypted local data:** The places snapshot is protected with AES-256-GCM and a key stored in platform secure storage.
- **Release secrets:** Signing credentials are supplied through GitHub Actions secrets for the manual release workflow.

The Flutter environment files are bundled assets and must contain only public configuration values:

- Supabase URL.
- Supabase anonymous key.
- Google Web client ID.

They must never contain a Supabase `service_role` key or other privileged credentials.

### Reliability and graceful degradation

- Cached places and the bundled basemap support offline browsing.
- Failed session refreshes preserve read access while marking write operations unavailable.
- Failed trial and location operations expose explicit retry paths.
- A resume grace window prevents transient license failures from immediately locking an already-unlocked map.
- Moderation provider errors follow the documented fail-soft behavior.
- Appcast fetch failures do not lock the application.
- Atomic cache writes and full-snapshot recovery protect against partial or stale local data.
- Startup gates settle before the map is shown.
- Error codes map to localized messages in both supported languages.

---

## 8. Results and Verifiable Evidence

The following are implemented capabilities or repository-verifiable facts, not estimates of business impact.

### Implemented product capabilities

- Offline interactive vector map of Cuba rendered natively on Android.
- Place markers, labels, category filters, search, favorites, user location, and camera persistence.
- Google-authenticated place creation, editing, and hiding.
- Encrypted local snapshot and incremental Supabase synchronization.
- Three-stage moderation pipeline with field-level attribution.
- Unique user reports, scheduled soft-hide, and repeated-blocking-content handling.
- Server-authoritative 72-hour device trial and Apklis license gate.
- Maintenance mode, in-app updates, onboarding, and contact flow.
- Spanish and English localization.
- Light and dark themes, including native map rendering.
- Automated CI and a manual signed-release workflow.

### Repository evidence


| Evidence          | Verified repository detail                                                                         |
| ----------------- | -------------------------------------------------------------------------------------------------- |
| Dart tests        | 73 test files                                                                                      |
| Kotlin tests      | 26 JUnit tests across 2 files                                                                      |
| Deno tests        | 34 moderation tests                                                                                |
| SQL smoke tests   | 2 transactional suites                                                                             |
| Python tests      | 1 version-bump test module                                                                         |
| CI                | Python tests, Flutter analysis, and Flutter tests                                                  |
| Offline map asset | 64,879,503 bytes, approximately 62 MiB                                                             |
| Map integrity     | SHA-256 documented in the basemap documentation and LFS-pointer validation in the release workflow |
| Release process   | Signed production APK published through a GitHub Release workflow                                  |
| In-app updates    | Appcast XML maintained separately from the APK release workflow                                    |


### Expected benefits that have not been measured

The architecture is designed to improve responsiveness, reduce data transfer, and reduce manual moderation work. However:

- No post-cutover map-rendering benchmark is stored in the repository.
- No production telemetry quantifies synchronization savings.
- No operational statistics quantify moderation workload reduction.
- No production user counts, revenue figures, or coverage percentages are claimed.

This distinction matters: the repository demonstrates the implementation and its safeguards, but not every expected product benefit has been measured.

---

## 9. Developer Ownership and Third-Party Components

This is a single-developer product repository. The Git history contains approximately 86 commits organized around issue-scoped feature and fix branches merged into `main`.

The work documented in the repository covers:

- Product and architecture decisions.
- Flutter application development.
- Kotlin native map integration.
- Supabase database schema and Edge Functions.
- Local persistence and synchronization.
- Authentication, moderation, and access-control flows.
- Testing and release automation.
- Offline basemap integration and supporting documentation.

Third-party components remain subject to their own licenses and terms. Relevant components include Mapsforge (LGPL-3.0), OpenStreetMap-derived map data (ODbL), `apklis_license_validator`, and the Flutter, Dart, and Supabase ecosystems.

The repository license governs the project's original work, not the independent rights associated with third-party dependencies and data.

---

## 10. Project Structure

```
.
├── android/
│   └── app/src/main/kotlin/com/asddev/paga_aqui/map/
│       ├── MapsforgeMapPlatformView.kt
│       ├── MapsforgeMapAssetInstaller.kt
│       ├── MapsforgePlaceMarkerLayer.kt
│       ├── MapsforgeUserLocationLayer.kt
│       ├── MapsforgeRenderTheme.kt
│       └── MarkerBounceMotion.kt
│
├── assets/
│   └── Branding, icons, animations, fonts, onboarding
│
├── docs/
│   └── appcast/appcast.xml
│
├── lib/
│   ├── core/
│   ├── data/
│   │   ├── models/
│   │   ├── providers/
│   │   └── repositories/
│   ├── features/
│   ├── generated/
│   ├── l10n/
│   └── main.dart
│
├── scripts/
│   └── Basemap documentation, version bump, Appcast tooling
│
├── supabase/
│   ├── functions/
│   │   ├── moderate-place/
│   │   └── delete-account/
│   ├── migrations/
│   └── tests/
│
├── test/
├── .github/workflows/
│   ├── ci.yml
│   ├── bump-version.yml
│   └── build-prod-apk.yml
│
├── .fvmrc
├── pubspec.yaml
├── l10n.yaml
└── LICENSE
```

---

## 11. Getting Started

### Prerequisites

- Flutter SDK 3.44.4, pinned in `.fvmrc`.
- Dart SDK constraint `^3.10.0`.
- Android toolchain with minSdk 26, compileSdk 37, and Java 17.
- Git LFS.
- A Supabase project configured with the required schema and authentication.
- Optional Google OAuth credentials for sign-in.
- Deno for Edge Function tests.
- Python 3 for version-bump tests and scripts.

### Clone the repository

```
git clone <your-repository-url> paga-aqui
cd paga-aqui

git lfs install
git lfs pull
```

The bundled map must be the actual binary file:

```
android/app/src/main/assets/maps/cuba.map
```

It should be approximately 62 MiB, not an LFS pointer file.

### Configure environments

The flavor environment files are gitignored Flutter assets.

```
cp .env.example .env.dev
cp .env.example .env.prod
```

Configure the required values:

```
SUPABASE_URL=
SUPABASE_ANON_KEY=
GOOGLE_WEB_CLIENT_ID=
```

`SUPABASE_URL` and `SUPABASE_ANON_KEY` are required. `GOOGLE_WEB_CLIENT_ID` may be empty when only map browsing is needed.

Never place a Supabase `service_role` key or other privileged credentials in these files.

### Run the application

```
flutter pub get

flutter run \
  --flavor dev \
  --dart-define=FLAVOR=dev
```

For the production flavor:

```
flutter run \
  --flavor prod \
  --dart-define=FLAVOR=prod
```

With FVM:

```
fvm flutter pub get

fvm flutter run \
  --flavor dev \
  --dart-define=FLAVOR=dev
```

For local UI development without a paid Apklis license, the debug-only bypass is available:

```
flutter run \
  --flavor dev \
  --dart-define=FLAVOR=dev \
  --dart-define=SKIP_APKLIS_LICENSE=true
```

This bypass is restricted to debug builds through `kDebugMode` and must never be used in a distributed APK.

### Build a release APK

```
flutter build apk \
  --release \
  --flavor prod \
  --dart-define=FLAVOR=prod
```

Release signing requires `android/key.properties` and a keystore, both excluded from Git.

The repository also provides a manual GitHub Actions workflow for signed production releases.

### Run tests and checks

```
# Dart static analysis and unit/widget tests
flutter analyze
flutter test

# Version-bump automation tests
python3 -m unittest scripts/bump_pubspec_version_test.py

# Kotlin JVM tests
cd android
./gradlew testDebugUnitTest
cd ..

# Moderation Edge Function tests
deno test supabase/functions/moderate-place/
```

The SQL smoke suites under `supabase/tests/` must be executed transactionally against a configured Supabase database. They are not currently part of CI.

---

## 12. Configuration and Operational Notes

- **Environment isolation:** Development and production use separate Supabase projects. The local cache is bound to the Supabase URL to prevent data from one environment appearing in another.
- **Database migrations:** Checked-in migrations cover reporting, automatic hiding, and the account-deletion foreign-key change. Other required schema objects are exercised through the smoke tests and must be applied and verified in the target project.
- **Maintenance mode:** A singleton record in `app_config.maintenance_mode` controls the maintenance screen.
- **Appcast:** `docs/appcast/appcast.xml` is the canonical in-app update feed. The updater reads it from public Supabase Storage. Critical updates use `sparkle:criticalUpdate`; fetch failures follow a fail-open policy.
- **Apklis:** License verification runs when the application opens or resumes. The application maps relevant Apklis statuses to distinct user-facing messages.
- **Development safety:** Development commands and configuration must not target production projects unintentionally.

---

## 13. Known Limitations and Future Work

The current implementation has deliberate scope boundaries and documented gaps.

### Platform support

- The native map is implemented for Android.
- Non-Android platforms display a placeholder.
- The iOS project scaffold exists, but map rendering and licensing integration are not implemented.

### Access and device identity

- The device-bound trial uses a hashed Android ID.
- Factory resets, alternate Android users, signing-key changes, rooted devices, and spoofing remain accepted limitations.
- A new trial entitlement cannot be verified without connectivity.

### Verification and performance

- No post-cutover device benchmark is included.
- No end-to-end instrumentation test renders the complete native map.
- SQL smoke suites and Deno tests are not integrated into CI.
- No coverage threshold or report is enforced.
- Production usage and business metrics are not tracked in the repository.

### Product and operations

- The application remains Android-first.
- The native map depends on a bundled map asset and its Git LFS workflow.
- External moderation providers introduce availability and policy dependencies.
- `CONTRIBUTING.md`, `SECURITY.md`, issue/PR templates, and a code of conduct have not been added.

These limitations are included to make the project's current verification and support boundaries explicit.

---

## 14. License

Paga Aquí is **not licensed as open-source software for reuse**.

All rights to the original project code and assets are reserved by the copyright holder. The repository is published exclusively for portfolio presentation, educational review, and evaluation.

No permission is granted to use, reproduce, copy, modify, adapt, distribute, publish, sublicense, sell, or commercially exploit the software without prior written authorization.

The software is provided **AS IS**, without warranty.

Third-party dependencies, libraries, and map data remain subject to their respective licenses and terms. See [LICENSE](LICENSE) for the complete conditions.