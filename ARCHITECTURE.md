# Architecture

This document describes the layered architecture for the **Guru** and **Trainer** Flutter applications, the **shared** package, and the **token server**. The design keeps UI thin, state explicit, and side effects behind services.

## System context

```mermaid
flowchart LR
  subgraph clients [Flutter Clients]
    GA[guru_app]
    TA[trainer_app]
  end
  SH[shared package]
  TS[token_server]
  HMS[100ms Cloud]

  GA --> SH
  TA --> SH
  GA -->|HTTPS auth token| TS
  TA -->|HTTPS auth token| TS
  GA -->|WebRTC SDK| HMS
  TA -->|WebRTC SDK| HMS
  TS -->|Management API| HMS
```

| Component | Responsibility |
|-----------|----------------|
| `guru_app` | Host UX: create/join room, publish A/V, session controls |
| `trainer_app` | Participant UX: join room, subscribe to guru stream |
| `shared` | Domain models, HMS wrappers, Hive storage, reusable widgets |
| `token_server` | Mint short-lived HMS tokens; holds app secret |
| 100ms | SFU/media routing, room lifecycle |

## Layered model (Flutter)

Each app and `shared` follow the same dependency direction: **views → providers → services → models/external SDKs**. Lower layers never import UI.

```
┌─────────────────────────────────────────┐
│  Views (Widgets / Screens)              │  Presentation
├─────────────────────────────────────────┤
│  Providers (Riverpod 2.x)               │  State & orchestration
├─────────────────────────────────────────┤
│  Services                               │  Side effects, I/O
├─────────────────────────────────────────┤
│  Models + Utils                         │  Data & pure helpers
└─────────────────────────────────────────┘
```

### Views

- **Location:** `guru_app/lib/views/`, `trainer_app/lib/views/`, `shared/lib/widgets/`
- **Rules:**
  - `ConsumerWidget` / `ConsumerStatefulWidget` only; no direct SDK calls.
  - Receive data via `ref.watch` and dispatch intents via `ref.read(...notifier)`.
  - Role-specific flows stay in each app; generic controls live in `shared`.

Example responsibilities:

| Screen | App | Concerns |
|--------|-----|----------|
| Splash / onboarding | both | Navigation only |
| Pre-call (room ID, name) | both | Form validation display |
| In-call | both | Video tiles, mute, leave |
| Host dashboard | guru | Start/stop session, participant list |

### Providers

- **Location:** `*/lib/providers/`
- **Technology:** [Riverpod](https://riverpod.dev/) 2.x (`flutter_riverpod`, code-gen optional).
- **Rules:**
  - One provider per cohesive concern (session, call, connectivity).
  - `AsyncNotifier` / `Notifier` for mutable session state; `Provider` for immutable deps.
  - Providers call **services**, never HTTP or HMS SDK directly from widgets.

| Provider (example) | Type | Role |
|--------------------|------|------|
| `tokenServiceProvider` | `Provider` | DI for `TokenApiService` |
| `hmsServiceProvider` | `Provider` | DI for `HmsCallService` |
| `sessionProvider` | `AsyncNotifier` | Room join lifecycle |
| `callControlsProvider` | `Notifier` | Mute, camera, speaker |

Data flow:

```
User tap → View → ref.read(sessionProvider.notifier).join(roomId)
                 → SessionNotifier → HmsCallService + TokenApiService
                 → state update → View rebuilds via ref.watch
```

### Services

- **Location:** `shared/lib/services/`, thin app-specific adapters in `*/lib/services/` if needed.
- **Rules:**
  - All I/O: REST (token server), 100ms SDK, Hive boxes.
  - Return domain models or throw typed failures; no `BuildContext`.
  - Mockable interfaces for unit tests.

| Service | Layer | Description |
|---------|-------|-------------|
| `TokenApiService` | shared | `POST /token`, parse JWT + metadata |
| `HmsCallService` | shared | Join/leave room, tracks, peer events |
| `LocalStorageService` | shared | Hive read/write for prefs and cache |
| `ConnectivityService` | shared | Optional network reachability |

### Models

- **Location:** `shared/lib/models/`
- Immutable data classes (manual or `freezed`/`json_serializable` when adopted).
- Hive type adapters colocated or under `models/hive/` with generated `*.g.dart`.

Examples: `UserProfile`, `RoomConfig`, `CallState`, `PeerTrack`.

### Utils

- **Location:** `shared/lib/utils/`
- Pure functions: validators, formatters, theme tokens, error mappers.
- No Flutter bindings unless strictly necessary (prefer `theme.dart` in utils or a small `core/` folder).

## Package boundaries

```
wtf_flutter_test/
├── guru_app/lib/
│   ├── main.dart              # ProviderScope, router
│   ├── providers/
│   ├── services/              # Guru-only orchestration (optional)
│   └── views/
├── trainer_app/lib/           # Same structure as guru
├── shared/lib/
│   ├── models/
│   ├── services/
│   ├── widgets/
│   ├── utils/
│   └── shared.dart            # Barrel exports
└── token_server/              # Node.js, not Dart layers
```

**Dependency rule:** `guru_app` and `trainer_app` depend on `shared`; `shared` does not depend on either app.

## Token server architecture

Minimal Express (or Fastify) service:

```
HTTP POST /token  →  validate body  →  sign JWT with HMS_APP_SECRET
                   →  return { token, ... }
```

Secrets load from environment only (see `.env.example`). The server is stateless; room authority remains in 100ms.

## Call lifecycle (sequence)

```mermaid
sequenceDiagram
  participant V as View
  participant P as SessionProvider
  participant T as TokenApiService
  participant H as HmsCallService
  participant S as token_server
  participant C as 100ms

  V->>P: join(roomId, role)
  P->>T: fetchToken(roomId, userId, role)
  T->>S: POST /token
  S-->>T: JWT
  T-->>P: auth token
  P->>H: join(token)
  H->>C: WebRTC session
  C-->>H: tracks / peers
  H-->>P: CallState updates
  P-->>V: rebuild UI
```

## State ownership

| State | Owner | Persisted |
|-------|-------|-----------|
| Auth token | Session provider (memory) | No |
| Room ID, display name | Hive via `LocalStorageService` | Yes |
| Mute / camera | Call controls provider | Optional last-known in Hive |
| Remote peer tracks | HMS service → provider | No |

## Testing strategy

| Layer | Approach |
|-------|----------|
| Models | Pure unit tests |
| Services | Mockito/fake HTTP and HMS facade |
| Providers | `ProviderContainer` overrides with fakes |
| Views | `WidgetTester` + mocked providers |
| Token server | Supertest against `/token` and `/health` |

## Security notes

- HMS **App Secret** lives only on `token_server`.
- Flutter apps receive **short-lived tokens** per join.
- Use TLS for token server in non-local environments.
- Validate `room_id` and `role` server-side before signing.

## Related documents

- [DECISIONS.md](./DECISIONS.md) — ADRs for Riverpod, Hive, and 100ms
- [README.md](./README.md) — Build and run instructions
- [AI_LEDGER.md](./AI_LEDGER.md) — Change history template
