BEGIN;

--
-- ACTION ALTER TABLE
--
DROP INDEX "participant_room_nickname_unique_idx";
ALTER TABLE "participant" ADD COLUMN "nicknameKey" text;
CREATE UNIQUE INDEX "participant_room_nickname_key_unique_idx" ON "participant" USING btree ("roomId", "nicknameKey");

--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261220134401897', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220134401897', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
