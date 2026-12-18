BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "vote" (
    "id" bigserial PRIMARY KEY,
    "pollId" bigint NOT NULL,
    "participantId" bigint NOT NULL,
    "optionId" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "vote_poll_participant_unique_idx" ON "vote" USING btree ("pollId", "participantId");
CREATE INDEX "vote_poll_option_idx" ON "vote" USING btree ("pollId", "optionId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "vote"
    ADD CONSTRAINT "vote_fk_0"
    FOREIGN KEY("pollId")
    REFERENCES "poll"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "vote"
    ADD CONSTRAINT "vote_fk_1"
    FOREIGN KEY("participantId")
    REFERENCES "participant"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "vote"
    ADD CONSTRAINT "vote_fk_2"
    FOREIGN KEY("optionId")
    REFERENCES "poll_option"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261218154650428', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218154650428', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
