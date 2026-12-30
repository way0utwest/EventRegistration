# Database change log

Newest entries first.

## 2026-12-30: V003 migration for web.GetEventBySlug

Generated `V003_20261230132941__get_event_by_slug_one_result.sql` with the Flyway CLI (`diff` from the schema model, then `generate`). It holds one change: `ALTER PROCEDURE [web].[GetEventBySlug]`, matching the schema model.

- Code analysis: no errors and no SQL Server 2019 version violations. Three style warnings, ST06 (1) and ST09 (2), which are set to warnings.
- Applied to `EventRegistration_Shadow`, now at V003. The procedure there returns the same 48 columns as development, including the 5 JSON columns.
- Development already had the change. The Flyway MCP server finds no difference between development and the schema model.
- Run Flyway from PowerShell with `flyway.cmd`. The Unix `flyway` script in Git Bash cannot load the Windows authentication DLL.
- `*.sarif` code analysis reports are now ignored, like `report.html`.

## 2026-12-30: Jacksonville sample event script

Added `DevScripts/04-SeedDayOfDataJacksonville.sql`: Day of Data Jacksonville 2027 (#1168), the plan's sample event, under the Day of Data brand. It adds the venue (with map, parking and hotel notes), the event, page settings with a Markdown sponsorship plan, links, one organizer, two pre-cons with speakers, four sponsor levels with early-bird prices, and tags. It is a dev script, not a migration, and is safe to run again.

- Times (08:00 to 17:00) and the time zone are assumed. Pre-con descriptions and speaker bios are summaries.
- The source page says registration is "Open" but gives no link and its text says it is not open. The event has no registration URL, so the page shows "Registration not open yet".
- Run twice on development, where the event got ID 7. It shows for Day of Data and returns 404 for SQL Saturday.

## 2026-12-30: web.GetEventBySlug returns one result set

Changed `web.GetEventBySlug` in the schema model and in development. Data API builder returns only the first result set, so the procedure now returns one row: the event, page settings and venue, plus `LinksJson`, `OrganizersJson`, `PreconsJson` (with speakers), `SponsorLevelsJson` (with sponsors) and `TagsJson`, built with `FOR JSON PATH`. A JSON column is NULL when its list is empty. Parameters and permissions are unchanged.

- Applied to development with `sqlcmd` as an `ALTER PROCEDURE` from the schema model file. The Flyway MCP server returned a licensing error, so it was not used.
- No migration yet. Generate it in Flyway Desktop and test it on the shadow database.
- Checked through DAB: one row for #1167 under SQL Saturday, none for the same slug under Day of Data.

## 2026-12-30: Upcoming sample events script

Added `DevScripts/03-SeedUpcomingEvents.sql`: two upcoming events from the sqlsaturday.com event pages, under the SQL Saturday brand. It adds venues, events, page settings, links, organizers, sponsor levels, one sponsor and tags. It is a dev script, not a migration, and is safe to run again.

- #1167 Atlanta (13 Mar 2027, poster layout) and #1166 Richmond (20 Mar 2027, rail layout).
- Registration is "coming soon" on both pages, so neither has a registration link. Both have a call for speakers.
- Times (08:00 to 17:00), time zones and the Atlanta sponsor's name are assumed. Organizer emails are left out.
- Run twice on development, where the events got IDs 5 and 6. `web.GetUpcomingEvents` returns both.

## 2026-12-29: V002 migration for the user links tables

Compared development with the schema model through the Flyway MCP server: no differences, so the model needed no update. Generated `DatabaseCode/migrations/V002_20261229124009__user_links.sql` with the Flyway command line (`diff` from the schema model to the migrations, built on shadow, then `generate`). Flyway named it `V002.`; it was renamed to `V002_` to match `V001`.

- It creates `tblUserLink`, `tblUserLinkType`, their keys and index, the eight procedures and the foreign keys, then inserts the 9 link types.
- Migrated the shadow database with it: success, and `tblUserLinkType` has 9 rows.
- `flyway check -code -check.scope=all`: no violations in `V002`. The only warnings are the 10 already known in `V001`.
- Development already had these objects, so V002 was marked as applied there with `migrate -skipExecutingMigrations=true`. Dev is now at `002.20261229124009`.

## 2026-12-29: User links tables

Added two tables to the schema model and applied them to development with the Flyway MCP server: `tblUserLinkType` and `tblUserLink`, a key and value store for each user's profile links. They are the first objects named to the `sql-naming-standards` skill (`tbl` prefix, `<Entity>ID`, `<Entity>PK`, `FK_<Parent>_<Child>_<Column>`). Added the four `spGET_`, `spINS_`, `spUPD_` and `spDEL_` procedures for each. No migrations were generated.

- `tblUserLinkType` is the list of keys and is static data, now listed in `flyway.toml`. It has 9 rows: LinkedIn, X, Bluesky, Mastodon, YouTube, GitHub, Blog, Website and Sessionize. `UrlPrefix` is set where a profile URL has a fixed start.
- `tblUserLink` holds one row per link: `UserID`, `UserLinkTypeID` and `LinkValue` (a URL or a handle, up to 500 characters). A user can have several links of one type, but not the same value twice.
- `UserID` references `Users.ID`, which has no `IDENTITY` and a system-named primary key (see the phase 3 fixes in `plan.md`).
- Capturing the static data also listed the `Brands` and `Status` data files in `RedGateDatabaseInfo.xml`, which had a count of 0.
- Tested the insert procedure in a rolled-back transaction. Comparing dev with the schema model afterwards found no differences.

## 2026-12-29: Sample events script

Added `DevScripts/02-SeedEvents.sql`: three past events from the sqlsaturday.com past events list, under the SQL Saturday brand. It adds venues, events, page settings, a website link and tags for each. It is a dev script, not a migration, and is safe to run again.

- #1165 Lima (19 Dec 2026), #1162 Houston (5 Dec 2026), #1155 Seattle (13 Nov 2026).
- Times (08:00 to 17:00) and the Lima currency (PEN) are assumed. Each event uses a different layout.
- Tested twice on `EventRegistration_Shadow`. `web.GetPastEvents` returns all three. Then run on development, where the events got IDs 2 to 4.

## 2026-12-29: SQL Server 2019 code analysis rules

Added the SS22 and SS25 SQLFluff packs from [FlywayCodeAnalysis](https://github.com/way0utwest/FlywayCodeAnalysis) to `DatabaseCode/codeanalysis`, plus `sqlfluff.cfg` and `[flyway.check]` settings. No database changes.

- A test script using `GREATEST`, `JSON_OBJECT` and `REGEXP_REPLACE` raised one error for each.
- `V001` has no version violations. It has 10 from the standard rules: ST09 (8), ST06 (1) and RG07 (1). Those three rules are set to warnings.
- `large_file_skip_byte_limit` is 0, so large migrations are not skipped.

## 2026-12-29: First migration generated

Created `EventRegistration_Shadow` on localhost and generated `DatabaseCode/migrations/V001_20261229102357__initial_schema.sql` with the Flyway command line. It holds the whole schema model, including the `Status` and `Brands` data.

- Migrated the empty shadow database with it, then compared the schema model with shadow: no differences.
- Development already had these objects, so it was not migrated. It was baselined at version `001.20261229102357`, which added `flyway_schema_history`.
- The local server is version 17.0 (SQL Server 2025), so the script is not yet tested on SQL Server 2019.

## 2026-12-29: Table procedures added to development

Added 64 procedures to the schema model and applied them to development with the Flyway MCP server: `spGET_`, `spINS_`, `spUPD_` and `spDEL_` for each of the 16 tables, following the `sql-naming-standards` skill. No migrations were generated.

- They are in `dbo`, so the `web_app` role cannot run them.
- `spINS_Status`, `spINS_User` and `spINS_Registration` take the ID, because those tables have no `IDENTITY`. `spINS_EventPageSetting` and `spINS_EventTag` take their key values.
- `EventTags` has only key columns, so `spUPD_EventTag` moves a row to `@NewTagID`.
- `spUPD_` procedures replace every non-key column, so callers must pass them all.
- `Status` and `Brands` are static data. Changes made with these procedures are overwritten by the next Flyway deployment unless saved to the schema model.

## 2026-12-24: Phase 1 schema model applied to development

Applied the schema model in `DatabaseCode/schema-model` to the development database (`EventRegistration` on localhost) with the Flyway MCP server. The update used the `develop_state` toolset: compare the schema model with development, review the diff, then apply all 25 changes. No migrations were generated.

### Checks before applying

- `Events`, `Status`, `Users` and `Registration` all had 0 rows, so the `Events` rebuild lost no data.
- `Status` was empty, so no rows were removed when Flyway matched it to the schema model.

### Changes applied

| Object | Change |
| --- | --- |
| `dbo.Events` | Rebuilt. Added `IDENTITY` on `ID`, `BrandID`, `EventNumber`, `Slug`, `TimeZoneId`, `IsVirtual`, `VenueID`, `LunchPrice` and `Currency`. Description is now `nvarchar(max)`, dates are `datetime2(0)`, and `Capacity` and `Deadline` are nullable. Added primary key, unique keys on brand and slug and on brand and event number, check constraints, three indexes, and foreign keys to `Brands`, `Status` and `Venues`. |
| `dbo.Status` | Added a named primary key. |
| `dbo.Brands` | New. One row per event brand. |
| `dbo.Venues` | New. |
| `dbo.EventPageSettings` | New. One row per event: layout, colors, registration, sponsor and Sessionize settings. |
| `dbo.EventLinks` | New. |
| `dbo.EventOrganizers` | New. |
| `dbo.Precons` | New. |
| `dbo.PreconSpeakers` | New. |
| `dbo.SponsorLevels` | New. |
| `dbo.Sponsors` | New. |
| `dbo.Tags`, `dbo.EventTags` | New. |
| `dbo.ExternalEvents` | New. |
| `web` schema, `web_app` role | New. `web_app` has `EXECUTE` on the `web` schema and no table access. |
| `web.GetBrandByHostName`, `web.GetUpcomingEvents`, `web.GetReservedEvents`, `web.GetPastEvents`, `web.GetEventBySlug`, `web.GetExternalEvents` | New read procedures. |
| Static data | `Status`: Draft, Reserved, Published, Cancelled. `Brands`: Day of Data, SQL Saturday. |

### Result

- 16 tables and 6 `web` procedures in development.
- `Status` has 4 rows and `Brands` has 2.

### Not changed

- `dbo.Users` and `dbo.Registration` are unchanged until phase 3. They still have the original design: no `IDENTITY`, `Registration.Email varchar(50)`, `Payment numeric(4,4)`, `Currency int`, system-named primary keys and no foreign keys.
- The retention procedure `maintenance.PurgeAttendeeData` and its totals table are not built. They are phase 3.

### Open items

- The `Brands` static data has placeholder values. Both brands use `admin@sqlsaturday.com` as the contact email, and the SQL Saturday privacy and code of conduct URLs are guesses. Confirm before anything goes public.
- The plan lists a Volunteers section, but no table or setting holds a volunteer link or text. If it is a link, add a column such as `VolunteerUrl` to `EventPageSettings`.
- Create the `EventRegistration_Shadow` database and its `shadow` environment in `flyway.user.toml`.
- Generate the first migrations in Flyway Desktop and test them on the shadow database. The `migrations` folder is still empty.
- `flyway.toml` points at a `callbacks` folder that does not exist. Create it or remove the reference.
- Commit the schema model and migrations together.
