BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "poll" ADD COLUMN "closedAt" timestamp without time zone;
ALTER TABLE "poll" ADD COLUMN "eligibleCount" bigint NOT NULL DEFAULT 0;
ALTER TABLE "poll" ADD COLUMN "timerDurationMs" bigint;
ALTER TABLE "poll" ADD COLUMN "timerEndsAt" timestamp without time zone;
ALTER TABLE "poll" ADD COLUMN "timerPausedRemainingMs" bigint;

--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261220130321385', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220130321385', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
