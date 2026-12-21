# CampusPulse Frontend

The Flutter app for **CampusPulse**, a real-time engagement app for campus events.
A host opens a room, shares a code or QR, and everyone joins from their own phone to vote on live polls, ask questions and see results together.

Built for the LightHouse x Serverpod Hackathon, Track 01: *Here, Together*.

---

## What the app does

**Hosts** (best on desktop)
- Create a room and get a join code and a QR to share
- Run a dashboard with live participant count, polls and Q&A in one place
- Build polls with 2 to 8 options, preview them, and launch them
- Set a timer on a poll, then pause, resume or end it
- Reveal results to the whole room when ready
- Moderate questions: approve, hide, pin and mark as answered
- See a points leaderboard and full analytics with charts
- Export a session report as CSV or PDF
- End the room and see a "Session complete" summary

**Participants** (best on mobile)
- Join with a code, or scan the QR with the phone camera
- Pick a nickname (no account needed)
- Wait in a lobby with a live view of everyone in the room
- Vote on live polls with a countdown, then see the results the host reveals
- Ask questions and upvote others
- Follow their own rank and points on the leaderboard
- See a thank-you screen when the room ends

---

## Screens

| Area | Screens |
| --- | --- |
| Public | Landing, Host entry, Join with code, QR scanner, Nickname |
| Host | Home, Create room, Share room, Room dashboard, Participants, Poll creator, Live polls, Active poll, Results, Poll history, Q&A moderation, Leaderboard, Analytics, Export, Session summary |
| Participant | Waiting room, Voting, Vote submitted, Results, Q&A, Leaderboard, Room completed |
| Shared | Invalid code, Room not found, Room ended, Session expired, Page not found, Confirmation dialogs |

---

## Design

- Warm, minimal look: umber background, stone text and a single blush accent
- Editorial serif headlines (Instrument Serif) with clean Inter body text
- A signature **constellation**: every person in the room is a star, and it lights up when they answer
- Smooth page transitions, count-up numbers and a small celebration when a vote is sent
- Responsive: a focused workspace on desktop, a thumb-friendly layout on phones
- Respects reduced-motion settings

---

## Tech

| | |
| --- | --- |
| Framework | Flutter (Dart 3.14) |
| State | Riverpod |
| Routing | go_router, with separate host and participant areas |
| Charts | fl_chart |
| QR | qr_flutter (create), mobile_scanner (scan) |
| Fonts | google_fonts |
| Reports | pdf, plus CSV export |

Backend: the CampusPulse Serverpod server in this repository (PostgreSQL, Serverpod streaming), through the generated `campuspulse_client`.

---

## Run it

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.14 or newer).

```bash
flutter pub get
flutter run -d chrome
```

Other useful commands:

```bash
flutter test                          # run the automatic tests
flutter analyze                       # check the code
flutter build web --release           # build for the web
```

The QR scanner needs a real phone camera and HTTPS, so test it on a device.

### Two modes: sample data or live

Without any setting, the app runs on **sample data** inside the browser tab (the original demo,
with a simulated audience and "demo controls").

Point it at a CampusPulse server and it runs **live**: rooms, joins, polls, votes, timers, reveals
and Q&A all go through the server, and every device sees changes as they happen.

```bash
# terminal 1: the server (from the repository root)
cd campuspulse_server && dart bin/main.dart --apply-migrations

# terminal 2: the app, live
cd CampusPulse_Frontend
flutter run -d chrome --dart-define=CAMPUSPULSE_SERVER=http://localhost:8080/
```

In live mode:
- the simulated audience and the demo controls are off;
- the host's room tokens and a participant's token are kept on that device only (browser local storage),
  so a reload brings the host's rooms back and lets a participant rejoin with the same code;
- the host sees how many people have voted, never who: the server does not share it;
- the **leaderboard** and the per-person parts of **analytics** are still local demo features and are
  labelled as such on screen.

The deployed build (`https://campuspulse-live.serverpod.space/`) uses `CAMPUSPULSE_SERVER=auto`: the app
asks the server that served it for its API address (`assets/config.json`) before the first screen, so one build
works on any host. The server's `flutter_build` script makes this build (`serverpod run flutter_build` in
`campuspulse_server`).

The live layer is in `lib/state/live_session.dart` (calls and the room stream) and
`lib/data/backend/` (mapping server data to the app's models, and the device's credential store).
`test/live/live_session_test.dart` checks a whole session against a running server:

```bash
flutter test test/live --dart-define=CAMPUSPULSE_SERVER=http://localhost:8080/
```

---

## Project layout

```
lib/
  main.dart            App start
  app.dart             Theme and router setup
  core/
    router/            Routes and role-based guards
    theme/             Colours, typography, spacing, breakpoints
    widgets/           Shared UI: buttons, cards, tabs, charts, constellation
    validation/        Input checks (codes, nicknames, poll options)
    utils/             Small helpers
  domain/              Rules: leaderboard points, analytics, CSV and PDF reports
  data/                Models and file export
  state/               Riverpod providers and actions
  features/
    entry/             Landing, join, QR scan, nickname
    host/              Everything a host sees
    participant/       Everything a participant sees
    shell/             Not-found screen
test/                  Automated tests
docs/                  Notes for the backend team
```

---

## Quality

- 47 automatic tests for flows, scoring, timers, Q&A, analytics and exports (sample-data mode)
- 1 end-to-end live test against a real server: a host and two participants through a whole session
- `flutter analyze` reports no issues
- Inputs are checked on the screen, errors show a calm message with no technical detail, and participants only ever see nicknames
- CSV exports are protected against spreadsheet formula tricks

---

## For the backend team

[`docs/BACKEND_HANDOFF_FEATURE_EXPANSION.md`](docs/BACKEND_HANDOFF_FEATURE_EXPANSION.md) lists the models, endpoints, events, permissions and rules the app expects.
