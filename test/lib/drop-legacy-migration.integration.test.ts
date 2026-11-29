/*
 * Migration `0031`, the second half of the contract (docs/questions-unify-design.md).
 *
 * The legacy section tables, `unify_ids`, the retired columns, their enums and the
 * trigger that filled `format` from `kind` are gone, and running it again is safe.
 */
import { test } from "node:test";
import assert from "node:assert/strict";
import path from "node:path";
import { rows, seedLoop, setupDatabase } from "../support/app.ts";
import { runMigrationFile } from "../../e2e/support/db.ts";

setupDatabase();

const MIGRATION = path.join(process.cwd(), "drizzle", "0031_drop_legacy.sql");
const LEGACY_TABLES = ["events", "issue_sections", "section_media", "section_replies", "sections", "unify_ids"];
const RETIRED_COLUMNS = [
  "groups.question_cursor",
  "issue_questions.kind",
  "issues.question_cursor",
  "questions.active",
  "questions.kind",
  "questions.skip_next",
  "replies.status",
  "replies.submitted_at",
];

/** The first column of every row, as a plain array. */
const names = async (text: string, params: unknown[] = []) =>
  Array.from(await rows<Record<string, string>>(text, params), (row) => Object.values(row)[0]);

test("0031 leaves no legacy table, retired column, enum or trigger behind, and runs again", async () => {
  await runMigrationFile(MIGRATION);

  assert.deepEqual(
    await names("select table_name from information_schema.tables where table_schema = 'public' and table_name = any($1)", [LEGACY_TABLES]),
    [],
  );
  assert.deepEqual(
    await names(
      "select table_name || '.' || column_name from information_schema.columns where table_schema = 'public' and table_name || '.' || column_name = any($1)",
      [RETIRED_COLUMNS],
    ),
    [],
  );
  assert.deepEqual(
    await names("select typname from pg_type where typname in ('question_kind', 'reply_status', 'section_kind', 'event_kind') order by typname"),
    ["event_kind"],
  );
  assert.deepEqual(await names("select tgname from pg_trigger where not tgisinternal"), []);
  assert.deepEqual(await names("select proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public'"), []);
});

test("after 0031 an item still needs a format", async () => {
  const loop = await seedLoop({ questions: [] });
  await assert.rejects(rows("insert into questions (group_id, text) values ($1, 'No format')", [loop.groupId]), /format/);
});
