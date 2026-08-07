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

Requisitos: Flutter SDK (ver `.fvmrc` si usas FVM).

Crea un archivo `.env` en la raíz del proyecto (está en `.gitignore`):

```
SUPABASE_URL=
SUPABASE_ANON_KEY=
GOOGLE_WEB_CLIENT_ID=
```

`GOOGLE_WEB_CLIENT_ID` is the **Web** OAuth **Client ID** from Google Cloud (ends with `.apps.googleusercontent.com`). It is also used as `serverClientId` for Android ID tokens.


```bash
flutter pub get
flutter run
```

### Auth setup (Supabase free plan)

Auth is for **community identity** (who adds places). Apklis license is separate.

**Decision (for now):** Google Sign-In only. Email/password and email OTP were dropped so we keep **verified emails** without custom SMTP (built-in Supabase email is ~2 messages/hour; OTP would need paid SMTP). Free plan still allows up to **50k MAU**. Put the OAuth consent screen in **Production** (not Testing) so Google’s 100-test-user cap does not apply for basic `email`/`profile` scopes.

#### 1. Supabase Auth providers

In the [Supabase dashboard](https://supabase.com/dashboard) → **Authentication → Providers**:

1. **Google** — enable and paste:
   - Client ID = Web client ID from Google Cloud
   - Client Secret = Web client secret from Google Cloud
2. **Email** — optional to leave enabled in the dashboard; the app does not use email/password or OTP.

#### 2. Google Cloud OAuth clients

In [Google Cloud Console](https://console.cloud.google.com/) → APIs & Services → Credentials:

1. Create an **OAuth 2.0 Client ID** of type **Web application**. Copy its Client ID into:
   - Supabase Google provider (Client ID)
   - `.env` as `GOOGLE_WEB_CLIENT_ID`
2. Create an **OAuth 2.0 Client ID** of type **Android**:
   - Package name: `com.asddev.paga_aqui` (see `android/app/build.gradle.kts`)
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

## Offline map

The Cuba basemap is **bundled** as Shortbread **vector** MBTiles (`assets/maps/cuba.mbtiles`, ~156 MB, zoom 0–14, UI overzoom to 18) with VersaTiles Neutrino styling. The map does not download tiles at runtime; when online, only place data is fetched from Supabase.

Fetch / size / Git LFS: [`scripts/offline_cuba_basemap.md`](scripts/offline_cuba_basemap.md).

## Board

Seguimiento en el [Project Paga Aquí](https://github.com/users/andrySD/projects/2) (`Blocked` · `Todo` · `In Progress` · `Done`).
