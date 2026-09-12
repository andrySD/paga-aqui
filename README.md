# Paga Aquí

App Flutter para encontrar en un mapa lugares de toda Cuba que aceptan pagos por transferencia.

## Qué hace

Los usuarios abren el mapa, ven puntos en el país y consultan dónde pueden pagar por transferencia — sin depender solo de efectivo.

Alcance: **toda Cuba**.

## Stack (definido por ahora)

| Capa | Tecnología |
|------|------------|
| App | Flutter |
| Backend / datos | [Supabase](https://supabase.com) |
| Auth | Supabase Auth (Google Sign-In only) |

## Desarrollo

Requisitos: Flutter SDK (ver `.fvmrc` si usas FVM). Flavors are **Android only**.

### Backends

| Flavor | Android applicationId | Supabase project | Env file |
|--------|----------------------|------------------|----------|
| `dev` (default) | `com.asddev.paga_aqui.dev` | `paga-aqui` (`jbewqnpqcmlzugdyckpj`) | `.env.dev` |
| `prod` | `com.asddev.paga_aqui` (Apklis) | `paga-aqui-prod` (`ymlndmhhupyusajxqoyt`) | `.env.prod` |

Copy [`.env.example`](.env.example) to `.env.dev` and `.env.prod` (gitignored). If you already had a root `.env`, copy it to `.env.dev`.

```
SUPABASE_URL=
SUPABASE_ANON_KEY=
GOOGLE_WEB_CLIENT_ID=
```

`GOOGLE_WEB_CLIENT_ID` is the **Web** OAuth **Client ID** from Google Cloud (ends with `.apps.googleusercontent.com`). It is also used as `serverClientId` for Android ID tokens. Never put a service-role key in these files.

Android `flutter run` **requires** `--flavor` and `--dart-define=FLAVOR=...` (they must match):

```bash
flutter pub get
fvm flutter run --flavor dev --dart-define=FLAVOR=dev
fvm flutter run --flavor prod --dart-define=FLAVOR=prod
```

VS Code / Cursor launch configs: `paga_aqui (dev)`, `paga_aqui (prod)`, plus skip/paywall Apklis variants. Skip payment is debug-only on both flavors.

### Versioning

Store versions live in [`pubspec.yaml`](pubspec.yaml) as `x.y.z+n`. Android (`flutter.versionCode`) and iOS (`FLUTTER_BUILD_NUMBER`) already read from that file.

On every PR merged to `main`, [`.github/workflows/bump-version.yml`](.github/workflows/bump-version.yml) increments `+n` and commits `chore: bump version`. Leave `x.y.z` alone unless the PR has a release label:

| Label | Example |
| --- | --- |
| *(none)* | `0.1.0+5` → `0.1.0+6` |
| `semver:patch` | `0.1.0+5` → `0.1.1+6` |
| `semver:minor` | `0.1.0+5` → `0.2.0+6` |
| `semver:major` | `0.1.0+5` → `1.0.0+6` |

If several `semver:*` labels are present, the highest wins (`major` > `minor` > `patch`). The build number never resets.

If `main` later requires pull requests, allow `github-actions[bot]` to push (or the bump job will fail). A `GITHUB_TOKEN` bump commit does not retrigger other workflows; a future auto-release on bump would need a different token.

### Auth setup (Supabase free plan)

Auth is for **community identity** (who adds places). Apklis license is separate.

**Decision (for now):** Google Sign-In only. Email/password and email OTP were dropped so we keep **verified emails** without custom SMTP (built-in Supabase email is ~2 messages/hour; OTP would need paid SMTP). Free plan still allows up to **50k MAU**. Put the OAuth consent screen in **Production** (not Testing) so Google’s 100-test-user cap does not apply for basic `email`/`profile` scopes.

#### 1. Supabase Auth providers

In the [Supabase dashboard](https://supabase.com/dashboard) → **Authentication → Providers** (repeat for **paga-aqui** and **paga-aqui-prod**):

1. **Google** — enable and paste:
   - Client ID = Web client ID from Google Cloud
   - Client Secret = Web client secret from Google Cloud
2. **Email** — optional to leave enabled in the dashboard; the app does not use email/password or OTP.

#### 2. Google Cloud OAuth clients

In [Google Cloud Console](https://console.cloud.google.com/) → APIs & Services → Credentials:

1. Create an **OAuth 2.0 Client ID** of type **Web application**. Copy its Client ID into:
   - The **Google** provider on **each** Supabase project (`paga-aqui` and `paga-aqui-prod`)
   - `.env.dev` and `.env.prod` as `GOOGLE_WEB_CLIENT_ID`
   - Authorized redirect URIs must include both:
     - `https://jbewqnpqcmlzugdyckpj.supabase.co/auth/v1/callback` (dev)
     - `https://ymlndmhhupyusajxqoyt.supabase.co/auth/v1/callback` (prod)
2. Create **OAuth 2.0 Client IDs** of type **Android** (one per package):
   - Prod / Apklis: `com.asddev.paga_aqui`
   - Dev (side-by-side install): `com.asddev.paga_aqui.dev`
   - SHA-1 and SHA-256: from your debug (or release) keystore, e.g.

```bash
cd android && ./gradlew signingReport
```

Use the `SHA1` / `SHA256` under the `debug` variant while developing.

3. Publish the OAuth consent screen to **Production** (External) with only non-sensitive scopes (`email`, `profile`).
4. (Optional, iOS later) Create an iOS client and pass its ID to `GoogleSignIn.initialize(clientId: …)`.

#### 3. What the app gates

- Map **browsing** works without login.
- **Adding a place** requires a signed-in session; otherwise the app opens the auth screen.
- Auth screen: Google Sign-In only; session persists across restarts via `supabase_flutter`.

### Apklis license (monetization gate)

Paid access uses [Apklis](https://www.apklis.cu) + the [`apklis_license_validator`](https://github.com/z17-cuba/apklis_license_validator) plugin (Android only).

**Flow:** after onboarding and the Supabase maintenance check, the app always
calls `verifyUserLicense` first on startup/resume. If Apklis returns
`paid: true`, Supabase must idempotently mark that device trial as `consumed`
before the map unlocks. Otherwise the app reads the device trial from Supabase:
`unclaimed` offers the intro, `active` unlocks the map with the remaining-days
bar, and `expired`/`consumed` shows the existing license UI for the original
Apklis result. Google auth remains unrelated.

The one-time trial starts only after **Start trial** is tapped and lasts exactly
72 hours according to Postgres UTC time. No device clock or local cache grants
access, so the entitlement flow requires Internet. A failed trial RPC uses the
connection retry screen; a failed `ANDROID_ID` read or `consumed` write uses the
access-verification retry variant and resumes the exact pending operation
without calling Apklis again.

Trial identity comes from [`android_id`](https://pub.dev/packages/android_id).
Supabase stores only a server-side SHA-256 digest, never the raw value.
`ANDROID_ID` is scoped to the signing key, Android user, and device on API 26+;
reinstall/reboot normally preserves it, while factory reset, another Android
profile, signing-key changes, rooted devices, and spoofing remain accepted
limitations.

| Item | Value |
|------|--------|
| Package id | `com.asddev.paga_aqui` |
| License id | `91072004-3696-4c4c-b39b-afcd5b16b903` |
| Public key file | `android/app/src/main/assets/license_private_key.pub` |

**Console:** publish the license group at [console.apklis.cu](https://console.apklis.cu) before production (`verifyUserLicense` returns **404** until published). Publishing is **irreversible**.

**Device requirements:** Apklis app installed and signed in, plus a working connection. Status codes: **402** unpaid, **403** open Apklis and sign in, **404** group not published.

**Release prerequisite:** deploy and verify the device-trial migration/RPCs in
the production Supabase project before distributing an APK with this strict
paid-consume gate. Development applies the migration only to
`jbewqnpqcmlzugdyckpj`; never point a dev validation command at prod.

**Debug bypass (compile-time only):** skip the gate while developing UI without payment (`dev` or `prod` flavor):

```bash
fvm flutter run --flavor dev --dart-define=FLAVOR=dev --dart-define=SKIP_APKLIS_LICENSE=true
fvm flutter run --flavor prod --dart-define=FLAVOR=prod --dart-define=SKIP_APKLIS_LICENSE=true
```

Launch configs: `paga_aqui (dev, skip Apklis)` and `paga_aqui (prod, skip Apklis)`. Only works in debug builds (`kDebugMode`); `paga_aqui (prod, release)` cannot enable it. Never ship a debug APK.

### App updates (Appcast)

Optional / forced updates use [`upgrader`](https://pub.dev/packages/upgrader) with **`UpgraderAppcastStore` only** (never Play Store). The app opens Apklis:

`https://www.apklis.cu/application/com.asddev.paga_aqui`

| Flavor | Appcast URL |
|--------|-------------|
| `dev` | `https://jbewqnpqcmlzugdyckpj.supabase.co/storage/v1/object/public/app-public/appcast.xml` |
| `prod` | `https://ymlndmhhupyusajxqoyt.supabase.co/storage/v1/object/public/app-public/appcast.xml` |

Canonical XML: [`docs/appcast/appcast.xml`](docs/appcast/appcast.xml). Keep `sparkle:version` as valid semver (`MAJOR.MINOR.PATCH`). Baseline matches `pubspec` `1.0.0` so first installs of this release do not prompt.

**Force an update:** inside the `<item>`, add:

```xml
<sparkle:tags>
  <sparkle:criticalUpdate />
</sparkle:tags>
```

That hides Ignore / Later. Network / fetch failures fail open (app still usable).

**Release step (when shipping to Apklis):**

The store APK must come from GitHub Actions (**Build prod APK**), not a local
`flutter build apk` and not the Cursor / VS Code launch config
`paga_aqui (prod, release)`. The Action runner starts empty, so it does not
reuse a stale Dart isolate from a previous local build.

1. **Build the APK:** Actions → **Build prod APK** → **Run workflow** (pick
   the commit / branch). When the job finishes, download
   `paga-aqui-<version>.apk` from the repo **Releases** page (tag
   `v<x.y.z+n>`, e.g. `v1.0.2+28`). There is no Actions artifact. The repo
   is private: only collaborators can download the asset. This is not Apklis
   and does not publish Appcast.
2. Bump `sparkle:version` / description in `docs/appcast/appcast.xml` (add
   `criticalUpdate` only when required). `sparkle:version` must be **greater**
   than the installed app version or no dialog appears.
3. Upload the Appcast (once: copy [`.env.publish.example`](.env.publish.example)
   → `.env.publish` and paste each project’s **service_role** from Dashboard →
   Settings → API). **Do not** put `service_role` in `.env.dev` / `.env.prod`
   — those files are Flutter assets and ship in the APK.

```bash
./scripts/publish_appcast.sh --dev          # only paga-aqui
./scripts/publish_appcast.sh --dev --prod   # both
```

`.env.publish` is gitignored. Env vars already exported in the shell still override / work without the file.

The public Storage bucket `app-public` already exists on **paga-aqui** (dev) and **paga-aqui-prod**. Recreate it in Dashboard → Storage only if missing.

**GitHub Actions secrets** (Settings → Secrets and variables → Actions). The
first run fails until these exist. Never commit the keystore or `.env.prod`.

| Secret | Value |
|--------|--------|
| `ANDROID_KEYSTORE_BASE64` | `base64` of the release `.jks` (no line wrapping needed) |
| `ANDROID_KEY_ALIAS` | `keyAlias` from `android/key.properties` |
| `ANDROID_KEY_PASSWORD` | `keyPassword` |
| `ANDROID_STORE_PASSWORD` | `storePassword` |
| `PROD_SUPABASE_URL` | prod `SUPABASE_URL` |
| `PROD_SUPABASE_ANON_KEY` | prod anon key (not `service_role`) |
| `PROD_GOOGLE_WEB_CLIENT_ID` | prod Web OAuth client id (may be empty) |

Encode the keystore (macOS): `base64 -i path/to/upload-keystore.jks | pbcopy`.

The store `1.0.0` APK (`versionCode` 10, 2026-08-25) has no Appcast parser;
those installs never show the in-app update dialog. Publishing Appcast does
not fix that binary — those users need a later APK from Apklis.

## Offline map

Android ships a bundled **Mapsforge** Cuba basemap
(`android/app/src/main/assets/maps/cuba.map`, ~62 MB) rendered by a native
`MapView` inside a Flutter PlatformView. Initial camera fits Cuba with a floor
of **z6.2** (user can zoom out to z5). See
[`scripts/mapsforge_android_basemap.md`](scripts/mapsforge_android_basemap.md).

## Board

Seguimiento en el [Project Paga Aquí](https://github.com/users/andrySD/projects/2) (`Blocked` · `Todo` · `In Progress` · `Done`).
