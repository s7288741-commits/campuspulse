# CampusPulse — Backend Engineering Evidence Record

Every entry lists what was built, how it was verified, and the actual result.
Nothing is recorded as passing unless the command was run and its output observed.

---

## Phase 0 — Project setup & architecture alignment ✅

**Date:** 2026-12-18

### What was built
- Serverpod **4.2.0** full-stack project generated with `serverpod create`:
  - `campuspulse_server/`: backend (Person 2)
  - `campuspulse_client/`: **generated** typed client (never hand-edited)
  - `campuspulse_flutter/`: Flutter app (Person 1)
- Options: PostgreSQL **on**; Redis **off** (single instance); auth module **off** (login is out of MVP scope; room tokens are used instead); server hosts the Flutter web build.

### Toolchain (verified versions)
| Tool | Version |
|---|---|
| Serverpod / serverpod_cli / serverpod_test | 4.2.0 |
| Flutter | 3.50.3 (Dart 3.14.3) |
| Project SDK constraint | `^3.12.2` |

### Generated vs hand-maintained files
| Generated (never edit) | Hand-maintained |
|---|---|
| `campuspulse_server/lib/src/generated/**` | `*.spy.yaml` model files |
| whole `campuspulse_client/` package | `*_endpoint.dart`, business logic |
| `test/integration/test_tools/serverpod_test_tools.dart` | `lib/server.dart`, `config/*.yaml` |
| `migrations/**` (except data-preserving edits to `migration.sql`) | tests under `test/` |

### Secret hygiene (verified)
| Check | Result |
|---|---|
| `config/passwords.yaml` gitignored | ✅ `git ls-files` → 0 matches |
| Template hardcoded DB passwords in `tests.yml`, `.vscode/tasks.json`, `docker-compose.yaml` | ✅ removed; scan of all 193 committed files → **0** hardcoded password values |
| Local dev/test DB passwords | ✅ rotated (they had appeared in a tool log) |

### Tests executed
| Command | Result |
|---|---|
| `dart test` (server, embedded PostgreSQL) | ✅ `+1: All tests passed!` (template greeting test) |

### Sandbox note (not part of the product)
The cloud dev container used to build this has **no IPv6** and runs as root.
To run tests *there only*: tests run as an unprivileged user (PostgreSQL refuses root), and a
gitignored `pubspec_overrides.yaml` points to a Serverpod copy that binds IPv4 instead of `::`.
Neither is committed. Normal laptops and Serverpod Cloud need neither.

### What to explain to judges
- Why Serverpod: one Dart codebase; models in YAML generate the DB schema, server classes **and** a typed Flutter client, so the contract can't drift.
- Generated vs hand-written code, and why generated code is never edited.
- Secrets never enter Git; Cloud secrets are set with `scloud`.
