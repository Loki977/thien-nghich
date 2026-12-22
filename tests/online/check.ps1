# Local integration only. No existing PostgreSQL cluster is opened or migrated.
param(
    [ValidateSet("check","play","visual","network","db")][string]$Mode = "check",
    [ValidateRange(1,3)][int]$Players = 1,
    [string]$PgBin = $env:TN_PG_BIN,
    [string]$Godot = "$PSScriptRoot\..\..\..\Luminara-tools\godot\Godot_v4.7.2-stable_win64_console.exe"
)
$ErrorActionPreference = 'Stop'
if (!$PgBin) { $PgBin = "$PSScriptRoot\..\..\services\economy\node_modules\@embedded-postgres\windows-x64\native\bin" }
if (!(Get-Command node -ErrorAction SilentlyContinue)) {
    $runtime = Get-AppxPackage -Name 'OpenAI.CodexPrimaryRuntime*' | Sort-Object Version -Descending | Select-Object -First 1
    if (!$runtime) { throw 'Node 24 required' }
    $env:Path = "$($runtime.InstallLocation)\dependencies\node\bin;$env:Path"
}
$godotPath = (Resolve-Path $Godot).Path
$previous = @{}
foreach ($key in "PGHOST","PGPORT","PGUSER","PGDATABASE","PGPASSWORD","GODOT_EXE") { $previous[$key] = [Environment]::GetEnvironmentVariable($key) }
$pgCtl = (Resolve-Path "$PgBin\pg_ctl.exe").Path
$init = (Resolve-Path "$PgBin\initdb.exe").Path
$work = Join-Path ([IO.Path]::GetTempPath()) ("tn-test-" + [guid]::NewGuid().ToString('N'))
$cluster = Join-Path $work 'data'
$started = $false
$junction = $null
Push-Location "$PSScriptRoot\..\.."
try {
    $env:GODOT_EXE = $godotPath
    New-Item -ItemType Directory -Path $work | Out-Null
    # PostgreSQL on Windows re-executes initdb through an ANSI path.
    if ($init -match '[^\x00-\x7F]') {
        $native = Split-Path (Split-Path $init -Parent) -Parent
        $junction = Join-Path $work 'pg'
        New-Item -ItemType Junction -Path $junction -Target $native | Out-Null
        $init = "$junction\bin\initdb.exe"
        $pgCtl = "$junction\bin\pg_ctl.exe"
    }
    $env:PGHOST = '127.0.0.1'
    $env:PGUSER = 'tn_test'
    $env:PGDATABASE = 'postgres'
    $env:PGPORT = Get-Random -Minimum 51000 -Maximum 64000
    $env:PGPASSWORD = [guid]::NewGuid().ToString('N')
    $env:PGPASSWORD | Set-Content "$work\password" -Encoding ascii
    & $init -D $cluster -U tn_test -A scram-sha-256 --no-locale -E UTF8 "--pwfile=$work\password" | Out-Null
    if ($LASTEXITCODE) { throw 'initdb failed' }
    & $pgCtl -D $cluster -l "$work\db.log" -o "-h 127.0.0.1 -p $env:PGPORT" -w start
    if ($LASTEXITCODE) { throw 'postgres failed to start' }
    $started = $true
    if ($Mode -in 'check','db') {
        node --test tests/online/*.test.mjs
        if ($LASTEXITCODE) { throw 'Rules or database test failed' }
    }
    if ($Mode -eq "db") { return }
    if ($Mode -eq 'check') {
        & $env:GODOT_EXE --headless --path . --script tests/online/raid.gd
        if ($LASTEXITCODE) { throw 'Raid simulation failed' }
    }
    node tests/online/network.mjs $Mode $Players
    if ($LASTEXITCODE) { throw 'ENet test failed' }
} finally {
    Pop-Location
    foreach ($key in $previous.Keys) { [Environment]::SetEnvironmentVariable($key,$previous[$key]) }
    if ($started) {
        & $pgCtl -D $cluster -m fast -w stop
        if ($LASTEXITCODE) { throw "Check postgres at $cluster" }
    }
    if ($junction -and (Test-Path -LiteralPath $junction)) {
        [IO.Directory]::Delete($junction)
    }
    $resolved = (Resolve-Path -LiteralPath $work).Path
    if ((Split-Path $resolved -Parent) -eq (Resolve-Path ([IO.Path]::GetTempPath())).Path.TrimEnd('\') -and
        (Split-Path $resolved -Leaf) -match '^tn-test-[0-9a-f]{32}$') {
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}