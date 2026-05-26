# WTF Flutter — Guru & Trainer Apps

Monorepo for two Flutter clients (**Guru** and **Trainer**) that share a common package and connect to live sessions through [Agora](https://www.agora.io/). A small Node.js **token server** mints short-lived RTC tokens so the App Certificate never ships in mobile binaries.

## Repository layout

| Path | Description |
|------|-------------|
| `guru_app/` | Flutter app for the guru (host) role |
| `trainer_app/` | Flutter app for the trainer (participant) role |
| `shared/` | Shared models, services, widgets, and utilities |
| `token_server/` | Node.js service that issues Agora RTC tokens |

## Prerequisites

- **Flutter** SDK ≥ 3.7 (Dart `^3.7.0`)
- **Android Studio** or **Xcode** for device emulators / physical builds
- **Node.js** ≥ 18 and **npm** (for `token_server`)
- An [Agora](https://console.agora.io/) project with **App ID** and **App Certificate**

Verify tooling:

```bash
flutter --version
node --version
npm --version
```

## Initial setup

Clone the repository and install dependencies for every package:

```bash
# From repository root
cd shared && flutter pub get && cd ..
cd guru_app && flutter pub get && cd ..
cd trainer_app && flutter pub get && cd ..
cd token_server && npm install && cd ..
```

### Environment variables (token server)

Copy the example env file in `token_server/` and fill in your Agora credentials from [console.agora.io](https://console.agora.io/):

```bash
cd token_server
cp .env.example .env
```

Edit `token_server/.env`:

```env
AGORA_APP_ID=<your-agora-app-id>
AGORA_APP_CERTIFICATE=<your-agora-primary-certificate>
PORT=3000
```

The token server reads these at startup. **Never commit `.env`** or put the certificate in Flutter code. The public **App ID** is set in each app as `kAgoraAppId` (or `--dart-define=AGORA_APP_ID=...`).

## Token server

The token server runs locally during development and should be deployed behind HTTPS in staging/production.

```bash
cd token_server
npm install
npm run dev    # or: npm start
```

Default base URL: `http://localhost:3000`

Typical endpoints (implement in `token_server/`):

| Method | Path | Purpose |
|--------|------|---------|
| `GET` | `/health` | Liveness check |
| `GET` | `/token` | Issue Agora RTC token (`userId`, `roomId`, `role` query params) |

Point both Flutter apps at this base URL via app configuration (e.g. `--dart-define=TOKEN_SERVER_URL=http://10.0.2.2:3000` on Android emulator).

### Android emulator networking

The Android emulator maps host `localhost` to `10.0.2.2`. Use:

```text
http://10.0.2.2:3000
```

iOS Simulator can use `http://localhost:3000`.

## Building & running the Flutter apps

Run from each app directory (or pass `-C` / `--directory` from the repo root).

### Guru app

```bash
cd guru_app
flutter pub get
flutter run
```

Release builds:

```bash
flutter build apk --release
flutter build ios --release
```

### Trainer app

```bash
cd trainer_app
flutter pub get
flutter run
```

Release builds:

```bash
flutter build apk --release
flutter build ios --release
```

### Shared package

`shared` is a path dependency consumed by both apps. After changing `shared/lib`, run `flutter pub get` in each app and hot-restart (or full restart) to pick up API changes.

```bash
cd shared
flutter pub get
flutter test
```

### Linking `shared` (when wired in `pubspec.yaml`)

```yaml
dependencies:
  shared:
    path: ../shared
```

## Recommended local workflow

1. Start the **token server** (`cd token_server && npm run dev`).
2. Start **guru_app** on one device/emulator.
3. Start **trainer_app** on a second device/emulator.
4. Join the same 100ms room from both apps using tokens from the server.

## Tests & analysis

```bash
# Per package
flutter analyze
flutter test

# Token server (when tests exist)
cd token_server && npm test
```

## Documentation

| Document | Contents |
|----------|----------|
| [ARCHITECTURE.md](./ARCHITECTURE.md) | Layered design: views, providers, services |
| [DECISIONS.md](./DECISIONS.md) | Architecture decision records (ADRs) |
| [AI_LEDGER.md](./AI_LEDGER.md) | AI-assisted change log (template) |

## Troubleshooting

| Symptom | Check |
|---------|--------|
| Token request fails | `.env` keys, server logs, `PORT` not in use |
| App cannot reach server (Android) | Use `10.0.2.2` instead of `localhost` |
| `flutter pub get` fails on `shared` | Run `pub get` in `shared` first, then in apps |
| HMS join errors | Room/template/role names match 100ms dashboard |

## License

Private — internal use unless otherwise specified.
