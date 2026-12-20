BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "question" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "authorParticipantId" bigint NOT NULL,
    "text" text NOT NULL,
    "textKey" text NOT NULL,
    "status" text NOT NULL,
    "pinned" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL,
    "moderatedAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "question_room_status_idx" ON "question" USING btree ("roomId", "status");
CREATE INDEX "question_room_key_idx" ON "question" USING btree ("roomId", "textKey");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "question_upvote" (
    "id" bigserial PRIMARY KEY,
    "questionId" bigint NOT NULL,
    "participantId" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "question_upvote_unique_idx" ON "question_upvote" USING btree ("questionId", "participantId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "question"
    ADD CONSTRAINT "question_fk_0"
    FOREIGN KEY("roomId")
    REFERENCES "room"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "question"
    ADD CONSTRAINT "question_fk_1"
    FOREIGN KEY("authorParticipantId")
    REFERENCES "participant"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "question_upvote"
    ADD CONSTRAINT "question_upvote_fk_0"
    FOREIGN KEY("questionId")
    REFERENCES "question"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "question_upvote"
    ADD CONSTRAINT "question_upvote_fk_1"
    FOREIGN KEY("participantId")
    REFERENCES "participant"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261220131620746', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220131620746', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
