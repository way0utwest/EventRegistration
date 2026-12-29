# Runs one stage of the database pipeline. See Database/pipeline.md.
param(
    [Parameter(Mandatory)]
    [ValidateSet('TestCheck', 'TestDeploy', 'ProdDrift', 'ProdDeploy')]
    [string]$Stage,

    [Parameter(Mandatory)]
    [string]$ReportDir
)

$ErrorActionPreference = 'Stop'

$flyway = if ($env:FLYWAY_CMD) { $env:FLYWAY_CMD } else { 'flyway' }
$project = (Resolve-Path (Join-Path $PSScriptRoot '..\..\Database\DatabaseCode')).Path
New-Item -ItemType Directory -Force $ReportDir | Out-Null
$ReportDir = (Resolve-Path $ReportDir).Path

function Invoke-FlywayCommand([string]$Name, [string[]]$Arguments) {
    $Arguments += "-reportFilename=$(Join-Path $ReportDir $Name)"
    # Some flyway.toml paths, such as check.sqlfluffCustomRulesPath, resolve from
    # the current folder, not -workingDirectory, so run Flyway from the project.
    Push-Location $project
    try {
        & $flyway @Arguments "-workingDirectory=$project"
        $exitCode = $LASTEXITCODE
    }
    finally {
        Pop-Location
    }
    if ($exitCode -ne 0) { throw "Flyway failed in step '$Name' (exit code $exitCode)." }
}

# The production URL is in flyway.toml. Its sign-in comes from pipeline secrets.
function Get-ProdCredentialArgs {
    if (-not $env:PROD_USER -or -not $env:PROD_PASSWORD) { throw 'Set the PROD_USER and PROD_PASSWORD secrets.' }
    "-environments.prod.user=$env:PROD_USER"
    "-environments.prod.password=$env:PROD_PASSWORD"
}

function Get-DriftArgs {
    @('check', '-drift', '-environment=prod', '-check.failOnDrift=true',
        "-check.driftResolutionFolder=$(Join-Path $ReportDir 'drift-resolution')")
}

switch ($Stage) {
    'TestCheck' {
        # The build environment in flyway.toml is wiped on every run.
        Invoke-FlywayCommand 'test-code-and-changes' @('check', '-code', '-changes', '-environment=test',
            '-check.buildEnvironment=build', '-check.code.failOnError=true')
    }
    'TestDeploy' {
        Invoke-FlywayCommand 'test-migrate' @('migrate', '-environment=test', '-migrate.saveSnapshot=true')
    }
    'ProdDrift' {
        $prod = @(Get-ProdCredentialArgs)
        Invoke-FlywayCommand 'prod-drift' ((Get-DriftArgs) + $prod)
    }
    'ProdDeploy' {
        $prod = @(Get-ProdCredentialArgs)
        # Check again: production may have changed while waiting for approval.
        Invoke-FlywayCommand 'prod-drift-predeploy' ((Get-DriftArgs) + $prod)
        # The saved snapshot is what the next drift check compares against.
        Invoke-FlywayCommand 'prod-migrate' (@('migrate', '-environment=prod', '-migrate.saveSnapshot=true') + $prod)
    }
}
