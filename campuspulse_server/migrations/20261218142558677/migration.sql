BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "participant" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "nickname" text NOT NULL,
    "tokenHash" text NOT NULL,
    "joinedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "participant_token_hash_unique_idx" ON "participant" USING btree ("tokenHash");
CREATE UNIQUE INDEX "participant_room_nickname_unique_idx" ON "participant" USING btree ("roomId", "nickname");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "room" (
    "id" bigserial PRIMARY KEY,
    "roomCode" text NOT NULL,
    "roomName" text NOT NULL,
    "hostTokenHash" text NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "endedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "room_code_unique_idx" ON "room" USING btree ("roomCode");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "participant"
    ADD CONSTRAINT "participant_fk_0"
    FOREIGN KEY("roomId")
    REFERENCES "room"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261218142558677', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218142558677', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
