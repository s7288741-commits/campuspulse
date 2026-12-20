# CampusPulse

**One room. Many devices. One live experience.**

A real-time campus polling platform built for the LightHouse × Serverpod Hackathon
(Challenge 01: *Here, Together*). A host creates a room, participants join from their
phones with a room code or QR code, the host runs polls, and results update live on every device.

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
| 6. Serverpod Cloud deployment | planned |

See [`docs/api_contract.md`](docs/api_contract.md) for the endpoint contract and
[`docs/backend_evidence.md`](docs/backend_evidence.md) for what was built and how it was tested.
