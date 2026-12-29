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
    & $flyway @Arguments "-workingDirectory=$project"
    if ($LASTEXITCODE -ne 0) { throw "Flyway failed in step '$Name' (exit code $LASTEXITCODE)." }
}

# Connection settings that come from pipeline variables rather than flyway.toml.
function Get-EnvironmentArgs([string]$Name, [string]$Url, [string]$User, [string]$Password) {
    if (-not $Url) { throw "No JDBC URL is set for the '$Name' environment." }
    $result = @("-environments.$Name.url=$Url")
    if ($User) { $result += "-environments.$Name.user=$User" }
    if ($Password) { $result += "-environments.$Name.password=$Password" }
    $result
}

function Get-DriftArgs {
    @('check', '-drift', '-environment=prod', '-check.failOnDrift=true',
        "-check.driftResolutionFolder=$(Join-Path $ReportDir 'drift-resolution')")
}

switch ($Stage) {
    'TestCheck' {
        # The build database is wiped on every run.
        $build = @(Get-EnvironmentArgs 'build' $env:BUILD_JDBC_URL)
        $build += '-environments.build.provisioner=clean'
        Invoke-FlywayCommand 'test-code-and-changes' (@('check', '-code', '-changes', '-environment=test',
                '-check.buildEnvironment=build', '-check.code.failOnError=true') + $build)
    }
    'TestDeploy' {
        Invoke-FlywayCommand 'test-migrate' @('migrate', '-environment=test', '-migrate.saveSnapshot=true')
    }
    'ProdDrift' {
        $prod = Get-EnvironmentArgs 'prod' $env:PROD_JDBC_URL $env:PROD_USER $env:PROD_PASSWORD
        Invoke-FlywayCommand 'prod-drift' ((Get-DriftArgs) + $prod)
    }
    'ProdDeploy' {
        $prod = Get-EnvironmentArgs 'prod' $env:PROD_JDBC_URL $env:PROD_USER $env:PROD_PASSWORD
        # Check again: production may have changed while waiting for approval.
        Invoke-FlywayCommand 'prod-drift-predeploy' ((Get-DriftArgs) + $prod)
        # The saved snapshot is what the next drift check compares against.
        Invoke-FlywayCommand 'prod-migrate' (@('migrate', '-environment=prod', '-migrate.saveSnapshot=true') + $prod)
    }
}
