# Architecture Decision Records

This log captures significant technical decisions for the WTF Flutter monorepo. Format follows [Michael Nygard's ADR style](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions).

---

## ADR-001: Use Riverpod 2.x for application state

### Status

Accepted

### Context

Both `guru_app` and `trainer_app` need predictable state for async flows: fetching HMS tokens, joining rooms, tracking mute/camera, and reacting to peer updates. The codebase is multi-package (`shared` + two apps), so state management must compose cleanly across packages and remain testable without a global singleton or inherited widget tree fragility.

Alternatives considered:

- **Provider (original)** — Already familiar in Flutter, but less ergonomic for compile-safe overrides and `@riverpod` codegen.
- **BLoC** — Strong for event-driven UIs; adds ceremony (events, states, mappers) for relatively small call-centric screens.
- **GetX** — Fast to prototype; implicit globals and weaker test boundaries for a team monorepo.

We need: dependency injection, `AsyncValue` for loading/error UI, override-friendly tests, and no `BuildContext` in business logic.

### Decision

Adopt **Riverpod 2.x** (`flutter_riverpod` ^2.x) with:

- `ProviderScope` at the root of each app (`main.dart`).
- `Notifier` / `AsyncNotifier` for session and call state.
- Plain `Provider` for service wiring (`TokenApiService`, `HmsCallService`, `LocalStorageService`).
- Views as `ConsumerWidget` / `ConsumerStatefulWidget` that only `watch` / `read` providers.

Optional: `riverpod_annotation` + code generation where provider count grows.

### Consequences

**Positive**

- Clear layering: widgets never touch HMS or HTTP directly.
- Easy test overrides via `ProviderContainer`.
- `AsyncValue` standardizes loading and error UI for token/join flows.

**Negative**

- Learning curve for developers new to Riverpod.
- Requires discipline to avoid putting logic in widgets.

**Neutral**

- `shared` stays free of `ProviderScope`; apps own composition root.

---

## ADR-002: Use Hive for on-device storage

### Status

Accepted

### Context

Apps must persist lightweight data locally: last room ID, display name, optional call preference flags (speaker, last camera state), and small cached API payloads. We do not need relational queries or a large offline dataset. Startup time and binary size matter on mid-range Android devices.

Alternatives considered:

- **SharedPreferences** — Simple key-value only; poor fit for structured models and lists without manual serialization.
- **sqflite / Drift** — Powerful relational storage; overhead unjustified for a handful of keys and small objects.
- **Isar** — High performance; heavier dependency and codegen setup for minimal schema needs.

### Decision

Use **Hive** (`hive`, `hive_flutter`) in `shared/lib/services/`:

- Initialize in app `main()` before `runApp` (`Hive.initFlutter()` + `registerAdapter`).
- One box for user/session prefs (e.g. `session_box`).
- Typed adapters for domain models that are persisted (codegen via `hive_generator` + `build_runner` when models stabilize).
- Access only through `LocalStorageService`; providers never open boxes directly.

### Consequences

**Positive**

- Fast reads/writes, no native SQL setup.
- Typed adapters keep persistence aligned with `shared` models.
- Works offline for prefs and cached non-sensitive data.

**Negative**

- Not suitable for large media blobs or complex relational data.
- Schema migrations require adapter versioning discipline.

**Neutral**

- Sensitive tokens remain in memory only; Hive stores non-secret prefs (see ADR-003).

---

## ADR-003: 100ms RTC strategy (token server + HMS SDK)

### Status

Accepted

### Context

Guru and Trainer need real-time audio/video with role differentiation (host vs participant), acceptable latency on mobile networks, and minimal operational burden. Building a custom SFU/TURN stack is out of scope. Credentials must not ship in client binaries.

100ms provides managed rooms, templates/roles, and Flutter SDK support. Auth requires server-signed tokens using the app secret.

### Decision

**RTC strategy:**

1. **Media plane:** [100ms Flutter SDK](https://www.100ms.live/docs/flutter/v2/foundation/setup) in both apps, wrapped by `HmsCallService` in `shared`.
2. **Auth plane:** Node.js `token_server` at repo root mints JWT auth tokens via 100ms management/signing APIs using `HMS_APP_ACCESS_KEY` and `HMS_APP_SECRET` from environment (see `.env.example`).
3. **Roles:** Map app personas to 100ms template roles — e.g. `host` (guru) and `participant` (trainer). Server validates `role` + `room_id` before signing.
4. **Join flow:** App → `TokenApiService` → `POST /token` → receive JWT → `HmsCallService.join(token)` → subscribe/publish per role.
5. **Environments:** Dev uses local token server; staging/prod use HTTPS endpoint configured per flavor (`dart-define` or config file without secrets).

**Non-goals (initial release):**

- Recording, RTMP out, or server-side webhooks (can be added later via 100ms dashboard/API).
- Storing HMS secrets in Flutter.

### Consequences

**Positive**

- Production-grade SFU without operating TURN/SFU infrastructure.
- Clear security boundary: secret on server, short-lived tokens on device.
- Shared `HmsCallService` reduces duplicate SDK code between apps.

**Negative**

- Vendor coupling to 100ms pricing, dashboard, and SDK release cadence.
- Token server is a required dependency for every join; must be deployed and monitored.

**Neutral**

- Network quality and device permissions still require robust UX (reconnect prompts, permission rationale screens).

---

## ADR index

| ID | Title | Status |
|----|-------|--------|
| ADR-001 | Riverpod 2.x for application state | Accepted |
| ADR-002 | Hive for on-device storage | Accepted |
| ADR-003 | 100ms RTC strategy | Accepted |
