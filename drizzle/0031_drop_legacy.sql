-- expand-contract: yes
--
-- Contract, second half (docs/questions-unify-design.md, PR D). `0030` and the code
-- that shipped with it stopped naming the legacy section tables, `unify_ids` and the
-- retired columns; that release is the one serving now, so nothing deployed reads or
-- writes any of what this drops. Production held no rows in the legacy tables.
--
-- Every insert now sets `format`, so the trigger that filled it from `kind` (and kept
-- `kind` in step for a rollback) goes first, then the tables (each before the ones it
-- points at), the columns and the enums only they used. `event_kind` stays:
-- `questions.date_kind` uses it.
--
-- Safe to run again.
DROP TRIGGER IF EXISTS "questions_fill_format" ON "questions";--> statement-breakpoint
DROP TRIGGER IF EXISTS "issue_questions_fill_format" ON "issue_questions";--> statement-breakpoint
DROP FUNCTION IF EXISTS "fill_format_from_kind"();--> statement-breakpoint
DROP TABLE IF EXISTS "section_media" CASCADE;--> statement-breakpoint
DROP TABLE IF EXISTS "section_replies" CASCADE;--> statement-breakpoint
DROP TABLE IF EXISTS "issue_sections" CASCADE;--> statement-breakpoint
DROP TABLE IF EXISTS "events" CASCADE;--> statement-breakpoint
DROP TABLE IF EXISTS "sections" CASCADE;--> statement-breakpoint
DROP TABLE IF EXISTS "unify_ids" CASCADE;--> statement-breakpoint
ALTER TABLE "groups" DROP COLUMN IF EXISTS "question_cursor";--> statement-breakpoint
ALTER TABLE "issue_questions" DROP COLUMN IF EXISTS "kind";--> statement-breakpoint
ALTER TABLE "issues" DROP COLUMN IF EXISTS "question_cursor";--> statement-breakpoint
ALTER TABLE "questions" DROP COLUMN IF EXISTS "active";--> statement-breakpoint
ALTER TABLE "questions" DROP COLUMN IF EXISTS "skip_next";--> statement-breakpoint
ALTER TABLE "questions" DROP COLUMN IF EXISTS "kind";--> statement-breakpoint
ALTER TABLE "replies" DROP COLUMN IF EXISTS "status";--> statement-breakpoint
ALTER TABLE "replies" DROP COLUMN IF EXISTS "submitted_at";--> statement-breakpoint
DROP TYPE IF EXISTS "public"."question_kind";--> statement-breakpoint
DROP TYPE IF EXISTS "public"."reply_status";--> statement-breakpoint
DROP TYPE IF EXISTS "public"."section_kind";
