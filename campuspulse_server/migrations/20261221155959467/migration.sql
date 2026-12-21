BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "participant" ADD COLUMN "removedAt" timestamp without time zone;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "room" ADD COLUMN "locked" boolean NOT NULL DEFAULT false;

--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261221155959467', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261221155959467', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
