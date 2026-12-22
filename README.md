# CampusPulse

**One room. Many devices. One live experience.**

A real-time campus polling platform built for the LightHouse × Serverpod Hackathon
(Challenge 01: *Here, Together*). A host creates a room, participants join from their
phones with a room code or QR code, the host runs polls, and results update live on every device.

**Live app:** https://campuspulse-live.serverpod.space/ (Serverpod Cloud; API at
`https://campuspulse-live.api.serverpod.space/`). Open it on one device as the host and on others to join.
The project is on the Starter plan, so the server sleeps after about 5 minutes without visitors and the first
visit after that takes a few seconds longer while it wakes.

## Frontend

The Flutter app (host and participant screens, charts, QR, exports) lives in [`CampusPulse_Frontend`](CampusPulse_Frontend). Its README explains what it does, how to run it and how the code is laid out, including how to run it **live** against this server (`--dart-define=CAMPUSPULSE_SERVER=...`).

## Stack
| Layer | Technology |
|---|---|
| Backend | Serverpod 4.2 (Dart) |
| Database | PostgreSQL via Serverpod ORM |
| Real-time | Serverpod Streaming |
| App | Flutter (web + mobile) with Riverpod |
| Deployment | Serverpod Cloud |

## Repository layout
| Folder | Contents | Owner |
|---|---|---|
| `campuspulse_server/` | Endpoints, models (`*.spy.yaml`), migrations, tests | Backend |
| `campuspulse_client/` | **Generated** typed client. Never edit by hand | generated |
| `campuspulse_flutter/` | Flutter app | Frontend |
| `docs/` | API contract, backend plan, engineering evidence | Backend |

## Run locally
Requires the Flutter SDK and the Serverpod CLI 4.2.0. No Docker is needed: Serverpod
runs an embedded PostgreSQL for development and tests.

```bash
cd campuspulse_server
serverpod start
```

Run the backend tests:

```bash
cd campuspulse_server
dart test
```

`config/passwords.yaml` is generated locally and is **never committed**.

## Deploy
The server and the web app deploy to the Serverpod Cloud project `campuspulse-live` with the
**Deploy to Serverpod Cloud** workflow, on every push to the `deploy` branch:

```bash
git push origin main:deploy
```

It needs the repository secret `SERVERPOD_CLOUD_TOKEN` (a personal access token from the Cloud
console). Before deploying, the workflow builds the exact upload package and stops if it contains a password
file, a local override or an environment config, or lacks the web app, migrations or generated code. Cloud
supplies the database and its password; nothing secret is in the repository. See
[`docs/backend_evidence.md`](docs/backend_evidence.md) (Phase 6) for what was checked on the live server.

## Status
| Phase | Status |
|---|---|
| 0. Project setup | ✅ done |
| 1. Rooms & participants (`createRoom`, `joinRoom`, `getRoomState`) | ✅ done |
| 2. Polls (`createPoll`, `startPoll`) | ✅ done |
| 3. Voting (`submitVote`) | ✅ done |
| 4. Results, streaming, end room (`revealResults`, `endRoom`, `streamRoom`) | ✅ done (105 tests passing in total) |
| 5a. Poll timers, `launchPoll`, `endPoll` | ✅ done |
| 5b. Q&A (`submitQuestion`, `listQuestions`, `upvoteQuestion`, `moderateQuestion`) | ✅ done (201 tests passing in total) |
| 5c. Connect the Flutter frontend (`previewRoom`, `getPollResults`, room description, case-insensitive nicknames) | ✅ done (214 server tests, 47 frontend tests, live end-to-end test, browser walkthrough) |
| 6. Serverpod Cloud deployment | ✅ done: live at https://campuspulse-live.serverpod.space/ and tested there (218 server tests) |
| 7. Completion pass: poll types, quiz scoring, server analytics and CSV, lock/remove, Next poll, rate limits, connection and session screens, QR links | ✅ done, deployed and tested (275 server tests, 67 frontend tests, 50-participant load test on Cloud); host sign-in BLOCKED, see the report |

See [`docs/implementation_report.md`](docs/implementation_report.md) for the completion pass:
what was built, every test result (PASS / FAIL / NOT RUN / BLOCKED) and the remaining issues.
See [`docs/api_contract.md`](docs/api_contract.md) for the endpoint contract and
[`docs/backend_evidence.md`](docs/backend_evidence.md) for what was built and how it was tested.
