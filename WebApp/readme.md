# Event Registration web app

ASP.NET Core Razor Pages on .NET 10. The app never signs in to SQL Server: it reads events from Data API builder (DAB), which runs the `web` stored procedures. See section 6 of `plan.md` for the design.

## Run against development

Needs the .NET 10 SDK and the DAB command-line tool (`dotnet tool install -g Microsoft.DataApiBuilder`).

1. Start DAB from `DataApi`. It uses Windows authentication against the local `EventRegistration` database:

   ```powershell
   $env:DAB_ENVIRONMENT = "Development"
   $env:DAB_CONNSTRING = "Server=localhost;Database=EventRegistration;Integrated Security=true;TrustServerCertificate=true;Application Name=dab-dev"
   dab start
   ```

   Swagger is at http://localhost:5000/swagger in development mode.

2. Start the app from `WebApp`:

   ```powershell
   dotnet run --project src/EventRegistration.Web
   ```

   Open http://localhost:5080. `localhost` is not a brand host name, so `Brands:DefaultHostName` in `appsettings.Development.json` picks the brand (SQL Saturday). To open a particular brand, put `.localhost` after its host name: http://dayofdata.org.localhost:5080 or http://sqlsaturday.com.localhost:5080.

3. Run the tests with `dotnet test`.

## Run in containers (production on this machine)

From the repository root, copy `.env.example` to `.env`, set `DAB_SQL_PASSWORD`, then run `docker compose up --build` and open http://localhost:8080. Only the web app publishes a port.

DAB signs in as the SQL login `EventDataApi`, which must exist on `sql2025-51433` and be the only member of the `web_app` role.

## Pages

| Route | Shows |
| --- | --- |
| `/` | Upcoming events, reserved dates, other events |
| `/past` | Past events, 24 a page (`?p=2`) |
| `/events/{slug}` | Event page, Poster layout. Side rail and Tabs come later, so every event uses Poster for now. |
| `/coc`, `/data` | Code of conduct and privacy notice, from Markdown in `Content` |
| `/health` | Healthy when DAB and its database answer |
