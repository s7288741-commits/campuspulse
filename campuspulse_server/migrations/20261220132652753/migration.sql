BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "room" ADD COLUMN "description" text;

--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261220132652753', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220132652753', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
