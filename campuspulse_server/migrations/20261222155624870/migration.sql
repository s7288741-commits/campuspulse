BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "poll" ADD COLUMN "queuePosition" bigint NOT NULL DEFAULT 0;

--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261222155624870', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261222155624870', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
