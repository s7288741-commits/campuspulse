BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "poll" ADD COLUMN "kind" text NOT NULL DEFAULT 'choice'::text;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "poll_option" ADD COLUMN "isCorrect" boolean NOT NULL DEFAULT false;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "vote" ADD COLUMN "text" text;
ALTER TABLE "vote" ADD COLUMN "points" bigint;
ALTER TABLE "vote" ALTER COLUMN "optionId" DROP NOT NULL;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "vote_choice" (
    "id" bigserial PRIMARY KEY,
    "voteId" bigint NOT NULL,
    "pollId" bigint NOT NULL,
    "optionId" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "vote_choice_vote_option_unique_idx" ON "vote_choice" USING btree ("voteId", "optionId");
CREATE INDEX "vote_choice_poll_option_idx" ON "vote_choice" USING btree ("pollId", "optionId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "vote_choice"
    ADD CONSTRAINT "vote_choice_fk_0"
    FOREIGN KEY("voteId")
    REFERENCES "vote"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "vote_choice"
    ADD CONSTRAINT "vote_choice_fk_1"
    FOREIGN KEY("pollId")
    REFERENCES "poll"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "vote_choice"
    ADD CONSTRAINT "vote_choice_fk_2"
    FOREIGN KEY("optionId")
    REFERENCES "poll_option"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR campuspulse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('campuspulse', '20261221162207877', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261221162207877', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
