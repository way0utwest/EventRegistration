# Database Code
This is the location for all database related code.

## ToDo
Setup initial dev and test databases
Get CI running

## Flyway MCP server
Lets an AI tool compare and update the schema model and the dev database. It is a Flyway preview feature.

1. Install Flyway 13.0.0 or later. Run `flyway version`: the first line must name an Enterprise edition.
2. Create the shadow database on localhost: `CREATE DATABASE EventRegistration_Shadow;`. Flyway wipes this database, so keep nothing in it.
3. Add the shadow environment to `DatabaseCode/flyway.user.toml`. This file is not in git, so each developer needs their own:

       [environments.shadow]
       url = "jdbc:sqlserver://localhost;databaseName=EventRegistration_Shadow;encrypt=mandatory;integratedSecurity=true;trustServerCertificate=true"
       displayName = "Shadow database"
       provisioner = "clean"

4. Test both connections from `DatabaseCode`: `flyway testConnection -environment=development`, then the same with `shadow`.
5. Register the server:
   - Claude Code: start it in the repo root and approve `flyway`. It reads `.mcp.json`.
   - Claude desktop app: Settings > Developer > Edit Config, and add the `flyway` entry from `.mcp.json`. Set `command` to the full path of `flyway.cmd` with doubled backslashes (`where.exe flyway` shows it). Restart the app.
6. Ask it to load the Flyway project in `Database/DatabaseCode` and compare the schema model with development. Review the list before applying: the update tool is forced and skips the usual deployment checks.

## Code analysis

Flyway checks migrations with its usual rules plus the SS22 and SS25 rules, which flag T-SQL too new for SQL Server 2019. The settings are in `DatabaseCode/flyway.toml` and `DatabaseCode/sqlfluff.cfg`, and the rules are in `DatabaseCode/codeanalysis`.

From `DatabaseCode`:

    flyway check -code -environment=shadow

That checks pending migrations only. Add `-check.scope=all` to check every script. The custom rules do not look inside `EXEC('...')` or `sp_executesql` strings.

## Deployment pipeline

GitHub Actions deploys to test and then production. See [pipeline.md](pipeline.md).
