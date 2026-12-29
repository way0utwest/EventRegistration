# Database pipeline

`.github/workflows/database.yml` deploys the database to test and then production. It runs on pushes to `main` that change the database, and can be started by hand from the Actions tab (on `main` only).

| Job | Does |
| --- | --- |
| Check and deploy to test | Code analysis (errors stop the run) and a change report against test, then deploys to test |
| Production drift report | Compares production with the snapshot saved at its last deployment. Drift fails the run. |
| Deploy to production | Waits for approval, checks drift again, then deploys and saves a new snapshot |

Reports are attached to each run as artifacts. Until production has had one pipeline deployment there is no snapshot, so the drift report passes with a warning.

## Setup

### 1. Protect the runner first

This repository is public and the jobs run on your own machine. In **Settings > Actions > General**, require approval for workflows from all outside contributors. Never approve a run from a fork without reading its workflow changes, and never add a `pull_request` trigger to this workflow.

### 2. Add a self-hosted runner

In **Settings > Actions > Runners**, add a Windows runner with the extra label `flyway`. It needs:

- Flyway Enterprise 13 and Git
- network access to the test and production SQL Servers
- a Windows account with rights to deploy to test (and to production, if that uses Windows sign-in) and to the build database
- PowerShell allowed to run local scripts

### 3. Create the build database

The change report builds the migrations in a scratch database, which is **wiped on every run**:

```sql
CREATE DATABASE EventRegistration_Build;
```

### 4. Create the GitHub environments

In **Settings > Environments**:

- `test`
- `production`, with **required reviewers**, limited to the `main` branch. Without reviewers, production deploys with no pause.

### 5. Add variables and secrets

In **Settings > Secrets and variables > Actions**, at repository level (the drift report runs before approval, so it cannot read `production` environment secrets):

| Name | Type | Value |
| --- | --- | --- |
| `FLYWAY_EMAIL`, `FLYWAY_TOKEN` | Secret | Flyway licence sign-in |
| `BUILD_JDBC_URL` | Variable | `jdbc:sqlserver://localhost;databaseName=EventRegistration_Build;encrypt=mandatory;integratedSecurity=true;trustServerCertificate=true` |
| `PROD_JDBC_URL` | Variable | JDBC URL of the production database |
| `PROD_USER`, `PROD_PASSWORD` | Secret | Only if production uses SQL sign-in |
| `FLYWAY_CMD` | Variable | Full path to `flyway.cmd`, such as `C:\Utilities\flyway13.0.0\flyway.cmd` |

Variables are visible in the logs of a public repository. Make `PROD_JDBC_URL` a secret instead (and change `vars.` to `secrets.` in the workflow) if the server name should stay private.

The test connection comes from `[environments.test]` in `DatabaseCode/flyway.toml`.
