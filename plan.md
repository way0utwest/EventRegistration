# Event Registration: Build Plan

A .NET web app on SQL Server that lists community data events for several brands, shows a page for each one, and later takes registrations. The model is [dayofdata.org](https://dayofdata.org/), with [Day of Data Jacksonville 2027 (#1168)](https://dayofdata.org/2027-05-15-dayofdata1168/) as the sample event. Event pages follow the Poster, Side rail and Tabs layouts in [Jeff Taylor's post](https://www.jefftaylor.io/post/new-layouts-for-day-of-data).

**Status:** phase 1 is done and meets its test on development (2026-12-30): home, past and event pages run through Data API builder, the Jacksonville page shows the right sections before, on and after its date, and brands stay separate. The `V003` migration for the changed `web.GetEventBySlug` is generated and tested on the shadow database. Phase 0 still lacks the `EventDataApi` login and a web app build in the pull request pipeline.

## 1. Decisions

Items marked *assumed* are defaults to confirm or change.

| Area | Choice | Why |
| --- | --- | --- |
| Runtime | .NET 10 (LTS) | Supported to November 14, 2028. .NET 11 ends the same day, so it gains no support time. |
| UI | ASP.NET Core Razor Pages *(assumed)* | Mostly read-only pages. Server rendering suits search and sharing. |
| Data access | Data API builder (DAB) over the `web` stored procedures. The app calls its REST endpoints with `HttpClient` | The app holds no database login. SQL stays in the Flyway project. |
| Data API builder | Runs as a container from Microsoft's image, version pinned, config in `DataApi/dab-config.json` | Requirement. |
| Schema changes | Edit the schema model, then Flyway updates dev and generates the migrations | No hand-written migration scripts. The app never changes the schema. |
| Database | SQL Server 2019, compatibility level 150 | Requirement. |
| Hosting | Azure App Service | Requirement. |
| Local running | Windows 10 and 11. Development uses the local SQL Server; production is the container `sql2025-51433` | Requirement. A container for the web app is *assumed*; DAB runs in a container in production. |
| Brands | Day of Data and SQL Saturday first, in one app and one database | Requirement. |
| Registration | Built-in registration sits beside Zeffy and Eventbrite | Requirement. Each event picks one *(assumed)*. |
| First release | Show events; registration links out or embeds Zeffy *(assumed)* | Built-in registration follows in phase 3. |
| Attendee data | Removed 3 years after the event ends | Requirement. |
| Past events | No import from the current site | Start clean. |

## 2. Where we are

- Dev has 16 tables and 6 `web` procedures: the phase 1 design, the `web` schema and `web_app` role, and static data for `Brands` (2 rows) and `Status` (4 rows).
- `Users` and `Registration` are unchanged until phase 3.
- `migrations` holds `V001` (whole schema), `V002` (user links) and `V003` (`web.GetEventBySlug` returns one row with JSON columns). Shadow is at `V003`; development matches the schema model. `flyway.toml` also points at `callbacks`, which does not exist.
- `flyway.user.toml` defines `development` and `shadow`. Flyway wipes `EventRegistration_Shadow`, so keep nothing in it.
- `WebApp` has the Razor Pages solution: home, past, event (Poster layout), code of conduct, privacy and health pages, with 84 tests. Page tests run the whole app against a fake DAB with a fixed clock. `DataApi` has the DAB config for all six read procedures.
- Sample data in development: Day of Data has Jacksonville #1168. SQL Saturday has Lima, Houston and Seattle (past) and Atlanta and Richmond (upcoming). Scripts are in `Database/DevScripts`.
- Locally, `dayofdata.org.localhost:5080` and `sqlsaturday.com.localhost:5080` open each brand.
- The SQL login `EventDataApi` does not exist yet on any server, so `docker compose up` has not run against production.
- The code of conduct and privacy pages have draft wording.

### Next

1. Finish phase 0: create `EventDataApi` on `sql2025-51433`, run `docker compose up`, and build and test the web app and DAB in the pull request pipeline.
2. Phase 2: Side rail and Tabs layouts, Sessionize, RSS.

### Open items

- `Brands` static data has placeholders: both brands use `admin@sqlsaturday.com`, and the SQL Saturday privacy and code of conduct URLs are guesses. Confirm before anything goes public.
- The page plan lists a Volunteers section, but no table or setting holds its link or text. If it is a link, add a column such as `VolunteerUrl` to `EventPageSettings`.
- Create the `callbacks` folder or remove the reference in `flyway.toml`.
- Replace the draft code of conduct and privacy wording in `WebApp/src/EventRegistration.Web/Content`.

### Still to fix (phase 3)

| Finding | Impact | Fix |
| --- | --- | --- |
| `Payment` is `numeric(4,4)` | Largest value is 0.9999, so a $15 lunch fails | `decimal(10,2)` |
| No foreign keys on `Users` or `Registration` | Orphaned rows | Add them |
| No `IDENTITY` on their IDs | App must invent IDs | Rebuild while tables are empty |
| `Registration.Email` is 50 characters, `Users.email` is 300 | Long addresses fail | Replace with `UserID`, as in the original data model |
| `Currency` is an `int` with no lookup | Meaning unknown | ISO code, `char(3)` |
| System-named primary keys | Names differ per environment, causing false drift | Name every constraint |

Code analysis will block features newer than SQL Server 2019. Steve is setting that up, so it is outside this plan.

## 3. Database plan

### Target tables

| Table | Purpose | Key columns |
| --- | --- | --- |
| `Status` (exists) | Event lifecycle | Draft, Reserved, Published, Cancelled. "Past" is calculated, not stored. |
| `Brands` | One row per event brand | Name, slug, host name, logo, default colors, contact email, privacy and code of conduct URLs |
| `Events` (rebuild) | Core event | `BrandID`, `EventNumber`, `Slug`, title, dates, `TimeZoneId`, capacity, lunch price, `VenueID` |
| `Venues` | Location | Name, address, map URL, parking and hotel notes |
| `EventPageSettings` | One row per event | Layout, four colors, logo, registration, sponsor and Sessionize settings |
| `EventLinks` | Website and social links | Type, URL, sort order |
| `EventOrganizers` | Contacts | Name, email, X, LinkedIn, website |
| `Precons` | Paid training | Title, description, price, early-bird price and end date |
| `PreconSpeakers` | One or more per pre-con | Name, photo URL, bio |
| `SponsorLevels` | Levels for each event | Name, price, early-bird price, benefits, sort order |
| `Sponsors` | Event sponsors | Name, logo, URL, level |
| `Tags`, `EventTags` | City, region, year | Name |
| `ExternalEvents` | "Other events" list for each brand | `BrandID`, name, URL, logo, dates |
| `Users`, `Registration` (rebuild, phase 3) | Attendees | See section 5 |

Speakers, sessions and schedules stay in Sessionize. The app reads its JSON and caches it, so they need no tables yet.

### How changes flow

1. Edit the files in `schema-model`. This is the source of truth for table design.
2. Compare it with dev and review every change.
3. Apply the changes to dev, through the Flyway MCP server or Flyway Desktop.
4. Generate migrations in Flyway Desktop and test them on the shadow database.
5. Commit the schema model and migrations together.

Changes made directly in dev also work: save them back to the schema model at step 2.

The first apply to dev is done. Before generating the first migrations:

- **Baseline only if needed.** If any database besides dev already has the four original tables, baseline it first. Otherwise the first migration can create everything.
- **Static data:** Flyway makes `Status` and `Brands` match the schema model and removes other rows.

Phase 3 adds `Users`, `Registration` and the retention procedure. Keep sample data out of the schema model, so it cannot reach production.

### Flyway MCP server

`.mcp.json` registers it with the `develop_state` toolset. That lets an AI agent compare and update the schema model and the dev database, but not write migrations. Setup steps are in `Database/readme.md`. The server is in preview, so tool names may change.

### Read procedures

| Procedure | Returns |
| --- | --- |
| `web.GetBrandByHostName @HostName` | Brand name, logo, colors and links |
| `web.GetUpcomingEvents @BrandID, @AsOfDate` | Published events not yet over |
| `web.GetReservedEvents @BrandID, @AsOfDate` | Reserved dates |
| `web.GetPastEvents @BrandID, @AsOfDate, @Page, @PageSize` | Past events, newest first |
| `web.GetEventBySlug @BrandID, @Slug` | Published or cancelled event: event with settings and venue, then links, organizers, pre-cons, pre-con speakers, sponsor levels, sponsors, tags |
| `web.GetExternalEvents @BrandID, @AsOfDate` | Other events |

The `web_app` role gets `EXECUTE` on the `web` schema and no direct table access. DAB's login is its only member; the web app has no login at all.

### Data API builder

DAB publishes each `web` procedure as a REST endpoint. The web app calls DAB, and DAB is the only thing that signs in to SQL Server.

```text
Browser -> Web app (8080) -> DAB (5000, REST) -> SQL Server
```

Config, in `DataApi/dab-config.json`:

- **Data source:** `mssql`, connection string read with `@env('DAB_CONNSTRING')`, so no secret sits in the file.
- **Entities:** one per procedure, `source.type` `stored-procedure`, REST method `GET` only, parameters in the query string. For example, `GET /api/EventBySlug?BrandID=1&Slug=2027-05-15-dayofdata1168`.
- **No tables or views** are exposed, so DAB cannot read around the procedures.
- **Permissions:** role `anonymous`, action `execute`, read procedures only. DAB is reachable only from the web app, never from the internet (see section 6).
- **GraphQL:** off *(assumed)*. REST is enough for fixed procedures.
- **Host mode:** `development` locally, which turns on Swagger at `/swagger`; `production` everywhere else.
- **CORS:** none. Only the server calls DAB, not the browser.

Changes the procedures need:

- **One result set each.** DAB returns only the first result set, and `web.GetEventBySlug` returns nine. Change it to return one row with the event, settings and venue, plus a JSON column for each child list (`FOR JSON PATH`, which SQL Server 2019 supports). The page still needs one call. Splitting it into nine procedures also works but costs nine calls.
- **Describable results.** DAB reads each procedure's columns with `sys.dm_exec_describe_first_result_set`. Avoid temp tables and dynamic SQL in `web` procedures. Code analysis could enforce this.
- **Dates:** pass `AsOfDate` as `yyyy-MM-dd`.

Writes in phase 3 (`internal` registration) also go through DAB, as `POST` on separate procedures, with a role that needs a token. Decide how the web app proves itself to DAB before phase 3: an Entra ID token in Azure, or a shared network with no public route locally.

## 4. Web app plan

### Structure

```text
WebApp/
  EventRegistration.sln
  src/EventRegistration.Web/
    Pages/            Index, Past, Events/Details, Error
    Pages/Shared/     _Layout, Layouts/ (_Poster, _Rail, _Tabs), Sections/ (one partial each)
    Data/             IEventRepository, EventRepository (typed HttpClient for DAB)
    Services/         SessionizeClient, EventVisibility, MarkdownRenderer, BrandResolver
    wwwroot/          css, js, img
  tests/EventRegistration.Tests/
DataApi/
  dab-config.json
  Dockerfile          FROM the DAB image, pinned, copies dab-config.json
compose.yaml          web and dab services for production on this machine
```

### Pages

| Route | Shows |
| --- | --- |
| `/` | Upcoming events, reserved dates, other events |
| `/past` | Completed events |
| `/events/{slug}` | Event page, such as `/events/2027-05-15-dayofdata1168` |
| `/feed.xml` | RSS |
| `/health` | App, DAB and database check |

### Brands

- The host name picks the brand, so each brand has its own address on the same app *(assumed)*.
- Each brand has its own home page, past events, feed, logo and colors. An event can override the colors.
- Every query takes a `BrandID`, so one brand never shows another's events. Test this.
- An unknown host name returns 404. In development, a setting picks the brand.

### Event layouts

Every layout is one long page. Menu items are anchor links to sections on that page, and all sections stay visible. The layouts share the same section partials; only the shell changes.

| Layout | Shell |
| --- | --- |
| Poster (default, build first) | Colored header with name, date, capacity, lunch, logo and action buttons. Section menu sticks to the top. Status panel beside the details. |
| Side rail | Logo, date, buttons and menu fixed on the left, with status and counts in the menu. |
| Tabs | Compact header with buttons on the right, then a menu styled as tabs, with counts. Each tab jumps to its section. |

Section order: Details, Register, Location, Pre-cons, Schedule, Speakers, Sessions, Sponsors, Sponsorship plans, Volunteers, Contact, Code of conduct, Privacy.

The four colors become CSS variables. Text on the primary and button colors switches between dark and white for contrast. On phones the menu stacks above the content.

### What shows and when

Keep these rules in `EventVisibility` with unit tests, using the event's own time zone.

| Item | Shown when |
| --- | --- |
| Register now | Event day has not ended, deadline has not passed, and a registration URL is set |
| Call for speakers | URL is set and end date has not passed |
| View schedule | Schedule URL is set |
| Sessions | Sessions URL is set and schedule URL is blank |
| Speakers | Speakers URL is set |
| Pre-cons, Sponsors | At least one exists. Keep "Become a sponsor" while a payment URL is set and the event is upcoming. |

### Outside services

- **Sessionize:** call it from the server, cache for about 15 minutes, and serve the last good copy if it fails. Never let it break the page.
- **Zeffy:** embed in an iframe. Accept only `https://www.zeffy.com/embed/` addresses and allow that host in the content security policy.
- **Markdown and Sessionize text:** sanitize before display.

### Sample data

Hand-enter Jacksonville 2027 plus the other three events on the current home page, for dev only. Give SQL Saturday one made-up event to test separation. Two things to handle:

- Day of Data lists the Brouwersdam event as #1140, but its address and the SQL Saturday site both say 1169. Use 1169.
- Jacksonville's text says registration isn't open, while its status says Open. Calculate status from data and do not trust free text.

Use placeholder organizer emails in sample data.

## 5. Registration plan (phase 3)

Built-in registration is one more option beside Zeffy and Eventbrite:

| Type | Page shows | Attendee data held here |
| --- | --- | --- |
| `eventbrite`, `link` | Register now button that links out | None |
| `zeffy` | Embedded form | None |
| `internal` | Our own form | Yes |

Capacity and waitlist rules apply only to `internal`, because the app cannot see sign-ups made elsewhere.

Built-in flow:

1. Attendee enters name, email, lunch choice, volunteer interest and consent to share data with sponsors.
2. App saves a pending registration and emails a verification link. Store only a hash of the token, with an expiry.
3. Clicking the link confirms the place, or adds the person to the waitlist if the event is full.
4. Attendee can cancel from a link; the next person on the waitlist is offered the place.

Database rules:

- `Registration` references `Events` and `Users`, with one active registration per person per event.
- Confirm inside a transaction that locks the event row, so two people cannot take the last place.
- Record when consent was given and which wording was shown.
- The app takes no payment. Paid items, such as lunch, use a Zeffy or other provider link. Never store card details.

### Attendee data retention

- Three years after an event ends, delete its registrations.
- Then delete any user with no registrations left, except organizers who sign in.
- Before deleting, save the event's registered and attended totals, which hold no personal data.
- `maintenance.PurgeAttendeeData` does this in small batches and logs row counts only. Run it nightly.
- Backups and exported lists need their own expiry, or the data outlives the rule.

Organizer sign-in, event editing, attendee export and badge check-in come after this.

## 6. Local running, Azure and delivery

### Run locally (Windows 10 and 11)

| | Development | Production |
| --- | --- | --- |
| Database | `EventRegistration` on the local SQL Server, `localhost` | `EventRegistration` in the container `sql2025-51433`, `localhost,51433` |
| Web app | `dotnet run` | Container built from `WebApp/Dockerfile` (.NET 10) *(assumed)*, `http://localhost:8080` |
| Data API builder | `dab start` from the DAB command-line tool, `http://localhost:5000` *(assumed)* | Container built from `DataApi/Dockerfile`, reachable only from the web container |
| DAB sign-in to SQL Server | Windows authentication | SQL login `EventDataApi`, member of `web_app` |
| Web app sign-in to SQL Server | None | None |
| Sample data | Yes | Never |

- **Compose:** `compose.yaml` starts `dab` and `web` on one Docker network. Only `web` publishes a port. The web app reads `DataApi__BaseUrl=http://dab:5000/api`, and DAB reads `DAB_CONNSTRING` from `.env`.
- **Development DAB:** the command-line tool runs on Windows, so it can use Windows authentication, which a Linux container can't. Run it with the same `dab-config.json`. The DAB container can only point at development once a SQL login exists there.
- **Production server:** from the DAB container it is `host.docker.internal,51433`. Despite its name, `sql2025-51433` runs the SQL Server 2019 image.
- **Password:** DAB's password is the only one. It is kept outside git, in a `.env` file that git ignores. The repository is public.
- **Version:** pin the DAB image tag and test before upgrading, because config options change between releases.
- **Versions differ:** development is SQL Server 2025 at compatibility level 170, and production is 2019. Code analysis flags newer T-SQL. Test each release against a 2019 database before production.
- **Testing the containers against development:** needs a SQL login on the local server. None exists yet.
- **Brands:** `localhost` is not a brand host name, so a development setting picks the brand.

### Azure and delivery

- **Test deployments:** run Flyway deployments on this machine first, against a separate test database, before any Azure environment.
- **Database host:** to be decided after local testing. Azure SQL Database is not SQL Server 2019. To run 2019 in Azure, use SQL Server on an Azure VM and connect App Service through virtual network integration. If 2019 is only a compatibility target, Azure SQL Database at level 150 is simpler to run.
- **Data API builder:** deploy the same image to Azure Container Apps with internal ingress only, on the virtual network App Service already joins *(assumed)*. App Service can also run it as a second container, but Container Apps keeps it off the internet more simply.
- **Secrets:** Key Vault, read with DAB's managed identity. SQL Server 2019 does not support Microsoft Entra sign-in, so DAB needs a SQL login. Azure SQL Database can use the managed identity directly. The web app needs no database secret.
- **Monitoring:** Application Insights and an alert on `/health`.
- **Pull request pipeline:** build, unit tests, code analysis, then run the generated migrations on an empty database.
- **Release pipeline:** Flyway check and approval, migrate, deploy DAB, deploy the web app to a staging slot, smoke test, swap.
- **DAB config:** build the DAB image in the pull request pipeline and start it against the build database, so a renamed procedure or parameter fails there, not in production.
- **Migrations:** keep them compatible with the previous app version, because swapping back does not undo a schema change.

## 7. Phases

| Phase | Work | Done when |
| --- | --- | --- |
| 0. Foundation | Shadow and test databases, Flyway baseline, solution skeleton, DAB config, web app and DAB containers, pull request pipeline | Flyway deploys to an empty test database on this machine; the app runs with `dotnet run` and `dab start` against development, and with `docker compose up` on Windows 10 and 11 |
| 1. Show events (done) | Apply the schema model, sample data, home and past pages, Poster layout | Jacksonville page shows the right sections before and after its date; brands stay separate |
| 2. Finish pages | Sessionize, Side rail, Tabs, RSS, Azure deployment of the web app and DAB | All three layouts work live on desktop and phone |
| 3. Registration | `Users`, `Registration`, sign-up, email verification, waitlist, retention job | Concurrent sign-ups never exceed capacity; data past 3 years is removed |
| 4. Organizer tools | Sign-in, event editor, export, check-in | An organizer can run an event without a developer |

## 8. Answered questions

1. An event belongs to one brand only. It is not shared.
2. Early deletion requests are out of scope for now.
