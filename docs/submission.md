# CampusPulse: hackathon submission text

LightHouse × Serverpod Hackathon, Challenge 01 "Here, Together".
Every claim below is backed by a test in [`implementation_report.md`](implementation_report.md).

---

## Tagline

**One room. Many devices. One live experience.**

## Problem

In a lecture hall or club meeting, most people never speak up. Hands-up polls are slow and
biased toward the loudest people, and the tools that fix this often need an account, an app
install, or a paid plan before the first question can be asked.

## What we built

CampusPulse turns any room into a live, shared session. A host opens a room on the web; everyone
else joins from their phone by scanning a QR code or typing a six-character code, with no
account and no install. The host runs polls and quizzes, results appear on every screen at the
same moment, and afterwards the host gets analytics and a full CSV of every answer, all counted
by the server from stored data.

## Features

- **Join in seconds**: QR code (opens straight in the phone's browser) or a six-character code; just a nickname, no account. Duplicate names are refused without case ("Ada" and "ada").
- **Five question types**: single choice, multiple answers, rating scale (0-10), word cloud and quiz.
- **Quiz mode with real scoring**: the right answer stays hidden on phones until the host reveals it; the server awards points and keeps a ranked leaderboard.
- **Live everywhere**: polls, vote counts and results reach every phone at once over a live connection.
- **Host control**: timers (pause, resume), saved polls you can edit, reorder and delete, **Next poll**, lock the room, remove a participant, end the session.
- **Audience Q&A**: questions, upvotes, pinning and moderation.
- **Analytics and export**: response rates, engagement, per-poll figures, a CSV of every answer (poll, type, nickname, answer, quiz points, times) and a PDF report that also prints Hindi and Marathi. Participants are told before joining that the host can see and export their answers.
- **Survives a refresh**: reloading the page brings hosts and participants back to where they were.
- **Built to be safe**: every rule is enforced on the server; credentials are random 256-bit keys stored only as hashes; rate limits on every endpoint; CSV files are guarded against spreadsheet formula injection.
- **Honest about connection trouble**: a "Reconnecting…" banner when the connection drops, and clear screens when a room ends, is locked, or a session expires.
- **Load-tested with 50 simulated participants on the live server**: all 50 joined, received every poll and result, and every count matched what was sent.

## How it works

1. The host creates a room and shows the QR code or room code.
2. Participants scan or type the code, pick a nickname and join; the host sees them arrive.
3. The host launches a poll or quiz (or the next saved one). It appears on every phone at once.
4. Answers are checked and stored by the server; the host sees the count rise live.
5. The host reveals results: every screen shows the same final figures; quiz points go to the leaderboard.
6. After the session, the host opens analytics or downloads the CSV, built by the server from stored answers.

## Tech stack

- **Serverpod 4.2** (Dart) backend: endpoints, live streams, code generation, Serverpod Cloud hosting
- **PostgreSQL** for rooms, participants, polls, votes and questions
- **Flutter 3.50** web app with **Riverpod** for state and **GoRouter** for navigation
- GitHub Actions: format, analyze and tests on every push; deploy from the `deploy` branch

## Still in progress

- Host sign-in with Google or email (needs an OAuth client and an email provider; today a host is identified by a secure room key on their device)
- The first visit after a quiet period can take around 10 seconds while the server wakes up; a loading screen is shown meanwhile
- QR scanning has been verified by decoding the QR and opening its link, not yet with a physical phone camera

## Links

- Live demo: https://campuspulse-live.serverpod.space/
- Code: https://github.com/s7288741-commits/campuspulse
- Video: _[add the demo video link]_
- Team: _[add team member names and roles]_

---

## Safe version (shorter, nothing that needs explaining)

**CampusPulse: One room. Many devices. One live experience.**

CampusPulse lets a host run live polls and quizzes for a room full of people. Participants join
from their phone's browser with a QR code or a six-character code, with no account or app, and
every screen shows the same results at the same moment.

**Features:** five question types (single choice, multiple answers, rating, word cloud, quiz);
quiz scoring and a leaderboard calculated by the server; live vote counts; timers, saved polls
and "Next poll"; room lock and participant removal; audience Q&A; analytics and a CSV export of
every answer from stored data; rate limits and server-side checks throughout. Load-tested with
50 simulated participants on the live server.

**Built with:** Serverpod 4.2, PostgreSQL, Flutter web, Riverpod, GoRouter; hosted on Serverpod Cloud.

**Try it:** https://campuspulse-live.serverpod.space/ (open it as host on one device and join
from another) · Code: https://github.com/s7288741-commits/campuspulse
