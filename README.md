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
| Auth | Supabase Auth (Google + email/password) |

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

#### 1. Supabase Auth providers

In the [Supabase dashboard](https://supabase.com/dashboard) → **Authentication → Providers**:

1. **Email** — enabled. On the Free plan, turn **Confirm email** **off** so signup works without the built-in SMTP rate limits. (Password reset via email is not wired in the app yet for the same reason.)
2. **Google** — enable and paste:
   - Client ID = Web client ID from Google Cloud
   - Client Secret = Web client secret from Google Cloud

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

3. (Optional, iOS later) Create an iOS client and pass its ID to `GoogleSignIn.initialize(clientId: …)`.

#### 3. What the app gates

- Map **browsing** works without login.
- **Adding a place** requires a signed-in session; otherwise the app prompts you and opens **Profile**.
- Profile: Google as primary CTA, email/password as fallback; session persists across restarts via `supabase_flutter`.

## Board

Seguimiento en el [Project Paga Aquí](https://github.com/users/andrySD/projects/2) (`Blocked` · `Todo` · `In Progress` · `Done`).
