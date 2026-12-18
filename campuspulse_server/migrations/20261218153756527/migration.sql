BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "poll" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "question" text NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "startedAt" timestamp without time zone,
    "revealedAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "poll_room_status_idx" ON "poll" USING btree ("roomId", "status");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "poll_option" (
    "id" bigserial PRIMARY KEY,
    "pollId" bigint NOT NULL,
    "optionText" text NOT NULL,
    "displayOrder" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "poll_option_poll_order_unique_idx" ON "poll_option" USING btree ("pollId", "displayOrder");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "poll"
    ADD CONSTRAINT "poll_fk_0"
    FOREIGN KEY("roomId")
    REFERENCES "room"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "poll_option"
    ADD CONSTRAINT "poll_option_fk_0"
    FOREIGN KEY("pollId")
    REFERENCES "poll"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261218153756527', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218153756527', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
