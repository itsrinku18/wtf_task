# AI Development Ledger

Chronological record of AI-assisted work on this repository. One entry per session or coherent change set.

**How to use:** Copy the [Entry template](#entry-template) for new work. Keep entries in numeric order. Mark **Status** when human review is complete.

---

## Entry template

```markdown
### Entry NNN — <short title>

| Field | Value |
|-------|-------|
| **ID** | NNN |
| **Date** | YYYY-MM-DD |
| **Author** | Human name or team |
| **Agent** | Tool + model (e.g. Cursor, Claude) |
| **Intent** | What problem this change addressed |
| **Scope** | `guru_app` \| `trainer_app` \| `shared` \| `token_server` \| `root` |
| **Files** | Comma-separated paths or `—` if none yet |
| **Outcome** | `done` \| `partial` \| `reverted` |
| **Validation** | Commands run, manual checks, or `pending` |
| **Review** | `pending` \| `approved` \| `changes-requested` |
| **Notes** | Risks, follow-ups, links to PR/issue |
```

---

## Entries

### Entry 001 — Repository scaffold

| Field | Value |
|-------|-------|
| **ID** | 001 |
| **Date** | 2026-05-26 |
| **Author** | — |
| **Agent** | Cursor |
| **Intent** | Initialize monorepo with guru, trainer, shared, and token server folders |
| **Scope** | `root` |
| **Files** | `guru_app/`, `trainer_app/`, `shared/`, `token_server/` |
| **Outcome** | `done` |
| **Validation** | `flutter create` for apps and package; folder layout verified |
| **Review** | `pending` |
| **Notes** | Default Flutter template in each app; shared layers created as empty dirs |

### Entry 002 — Root documentation

| Field | Value |
|-------|-------|
| **ID** | 002 |
| **Date** | 2026-05-26 |
| **Author** | — |
| **Agent** | Cursor |
| **Intent** | Add README, architecture, ADRs, ledger, gitignore, env example |
| **Scope** | `root` |
| **Files** | `README.md`, `ARCHITECTURE.md`, `DECISIONS.md`, `AI_LEDGER.md`, `.gitignore`, `.env.example` |
| **Outcome** | `done` |
| **Validation** | Markdown review; paths match repo layout |
| **Review** | `pending` |
| **Notes** | Documents intended stack before full implementation |

### Entry 003 — Shared package public API

| Field | Value |
|-------|-------|
| **ID** | 003 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Define `shared.dart` exports for models, services, widgets |
| **Scope** | `shared` |
| **Files** | `shared/lib/shared.dart`, `shared/lib/models/`, `shared/lib/services/` |
| **Outcome** | `partial` |
| **Validation** | `cd shared && flutter analyze && flutter test` |
| **Review** | `pending` |
| **Notes** | Replace placeholder `Calculator` with domain exports |

### Entry 004 — Riverpod app shell

| Field | Value |
|-------|-------|
| **ID** | 004 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Wrap both apps with `ProviderScope` and base providers |
| **Scope** | `guru_app`, `trainer_app` |
| **Files** | `*/lib/main.dart`, `*/lib/providers/` |
| **Outcome** | `partial` |
| **Validation** | Cold start both apps; no provider override errors |
| **Review** | `pending` |
| **Notes** | See ADR-001 in `DECISIONS.md` |

### Entry 005 — Hive local storage

| Field | Value |
|-------|-------|
| **ID** | 005 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Persist session prefs and offline cache via Hive boxes |
| **Scope** | `shared` |
| **Files** | `shared/lib/services/storage/`, generated `*.g.dart` adapters |
| **Outcome** | `partial` |
| **Validation** | Unit tests for read/write; clear app data and re-run |
| **Review** | `pending` |
| **Notes** | See ADR-002; run `build_runner` after model changes |

### Entry 006 — Token server implementation

| Field | Value |
|-------|-------|
| **ID** | 006 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Implement HMS token minting with env-based secrets |
| **Scope** | `token_server` |
| **Files** | `token_server/package.json`, `token_server/src/`, `.env.example` |
| **Outcome** | `partial` |
| **Validation** | `curl -X POST localhost:3000/token` returns JWT; `/health` 200 |
| **Review** | `pending` |
| **Notes** | Never log `HMS_APP_SECRET` |

### Entry 007 — 100ms join flow (Guru)

| Field | Value |
|-------|-------|
| **ID** | 007 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Guru creates/joins room as host; UI for pre-call and in-call |
| **Scope** | `guru_app` |
| **Files** | `guru_app/lib/views/`, `guru_app/lib/services/hms_service.dart` |
| **Outcome** | `partial` |
| **Validation** | Join room from emulator; publish audio/video |
| **Review** | `pending` |
| **Notes** | Host role must match 100ms template |

### Entry 008 — 100ms join flow (Trainer)

| Field | Value |
|-------|-------|
| **ID** | 008 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Trainer joins existing room as participant |
| **Scope** | `trainer_app` |
| **Files** | `trainer_app/lib/views/`, `trainer_app/lib/services/hms_service.dart` |
| **Outcome** | `partial` |
| **Validation** | Two-device test with guru_app |
| **Review** | `pending` |
| **Notes** | See ADR-003 for RTC strategy |

### Entry 009 — Shared widgets & theme

| Field | Value |
|-------|-------|
| **ID** | 009 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Unify branding, buttons, and call controls in `shared` |
| **Scope** | `shared` |
| **Files** | `shared/lib/widgets/`, `shared/lib/utils/theme.dart` |
| **Outcome** | `partial` |
| **Validation** | Widget tests; visual check on both apps |
| **Review** | `pending` |
| **Notes** | Keep role-specific screens in each app |

### Entry 010 — Error handling & logging

| Field | Value |
|-------|-------|
| **ID** | 010 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Standardize API/HMS errors and user-visible messages |
| **Scope** | `shared`, both apps |
| **Files** | `shared/lib/utils/errors.dart`, provider error states |
| **Outcome** | `partial` |
| **Validation** | Simulate token failure and network offline |
| **Review** | `pending` |
| **Notes** | Map HMS error codes to friendly copy |

### Entry 011 — CI and analyze pipeline

| Field | Value |
|-------|-------|
| **ID** | 011 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | Add workflow for `flutter analyze`, `test`, and token server lint |
| **Scope** | `root` |
| **Files** | `.github/workflows/` |
| **Outcome** | `partial` |
| **Validation** | Green CI on default branch |
| **Review** | `pending` |
| **Notes** | Cache pub and npm dependencies |

### Entry 012 — Release hardening

| Field | Value |
|-------|-------|
| **ID** | 012 |
| **Date** | — |
| **Author** | — |
| **Agent** | — |
| **Intent** | ProGuard/R8 rules, iOS permissions, production token server URL |
| **Scope** | `guru_app`, `trainer_app`, `token_server` |
| **Files** | `android/`, `ios/`, env-specific config |
| **Outcome** | `partial` |
| **Validation** | Release APK/IPA smoke test; token server on HTTPS |
| **Review** | `pending` |
| **Notes** | Rotate keys if ever exposed in a build log |

---

## Index

| ID | Title | Scope | Status |
|----|-------|-------|--------|
| 001 | Repository scaffold | root | Review pending |
| 002 | Root documentation | root | Review pending |
| 003 | Shared package public API | shared | Not started |
| 004 | Riverpod app shell | apps | Not started |
| 005 | Hive local storage | shared | Not started |
| 006 | Token server implementation | token_server | Not started |
| 007 | 100ms join flow (Guru) | guru_app | Not started |
| 008 | 100ms join flow (Trainer) | trainer_app | Not started |
| 009 | Shared widgets & theme | shared | Not started |
| 010 | Error handling & logging | shared, apps | Not started |
| 011 | CI and analyze pipeline | root | Not started |
| 012 | Release hardening | all | Not started |
