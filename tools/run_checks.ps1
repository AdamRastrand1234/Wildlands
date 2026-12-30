# Full automated verification harness for Wildlands Online (Windows).
# Always cleans up temporary test folders and spawned server processes on exit.

param([string]$Nvgt = "C:\nvgt\nvgt.exe")

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$TmpData = Join-Path $Root "tools\_tmp_net_test"
$TmpCliSmoke = Join-Path $Root "tools\_tmp_game profile"
$TmpProd = Join-Path $Root "tools\_tmp_prod_srv"
$TestPort = 7199
$ServerProc = $null

# Only clean named, freshly created test directories inside this checkout.
$TestPaths = @($TmpData, $TmpCliSmoke, $TmpProd)
foreach ($name in @("_tmp_client_e2e_prof", "_tmp_auth_test", "_tmp_profile_test", "_tmp_offline_test")) {
    $TestPaths += Join-Path $PSScriptRoot $name
}
foreach ($path in $TestPaths) {
    if (Test-Path -LiteralPath $path) { throw "Test directory already in use: $path" }
}

function Clear-TestProfiles {
    foreach ($path in $TestPaths) {
        if (!(Test-Path -LiteralPath $path)) { continue }
        $dir = Get-Item -LiteralPath $path -Force
        if (!$dir.PSIsContainer -or $dir.Parent.FullName -ne $PSScriptRoot -or $dir.Name -notlike "_tmp_*" -or
            ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unexpected test path $path"
        }
        Remove-Item -LiteralPath $dir.FullName -Recurse -Force
    }
}

function Invoke-ClientSmoke {
    param([string]$Path, [string[]]$Options)
    $arguments = @("--smoke-test", "--profile-dir", ('"' + $TmpCliSmoke + '"')) + $Options
    $proc = Start-Process -FilePath $Path -ArgumentList $arguments -WorkingDirectory $Root -WindowStyle Hidden -PassThru
    if (!$proc.WaitForExit(30000)) {
        Stop-Process -InputObject $proc -Force
        throw "Timed out testing $Path"
    }
    if ($proc.ExitCode -ne 0) { throw "Failed testing $Path (exit $($proc.ExitCode))" }
}

function Build-GameBinary([string]$Name) {
    # NVGT can produce either an executable or a zip. Never smoke-test the
    # older executable from the checkout when this build produced a zip.
    $base = Join-Path $Root "$Name\$Name"
    $start = [DateTime]::UtcNow
    & $Nvgt -c "$base.nvgt"
    if ($LASTEXITCODE -ne 0) { throw "$Name compile failed" }
    if ((Test-Path "$base.zip") -and (Get-Item "$base.zip").LastWriteTimeUtc -ge $start) {
        Expand-Archive -LiteralPath "$base.zip" -DestinationPath (Split-Path $base) -Force
    } elseif (!(Test-Path "$base.exe") -or (Get-Item "$base.exe").LastWriteTimeUtc -lt $start) {
        throw "No new binary for $Name"
    }
}

function Start-TestServer {
    param([int]$Port = $TestPort, [string]$DataDir = $TmpData, [string]$MapsDir = "", [switch]$ProdMode)
    $srvExe = Join-Path $Root "server\server.exe"
    $useMaps = if ($MapsDir.Length -gt 0) { $MapsDir } else { Join-Path $Root "server\maps" }
    $primaryMap = Join-Path $useMaps "wildlands_valley.map"
    $args = @("--headless", "--port", "$Port", "--data-dir", ('"' + $DataDir + '"'), "--maps-dir", ('"' + $useMaps + '"'), "--map", ('"' + $primaryMap + '"'), "--bots", "1")
    if (-not $ProdMode) { $args = @("--test-mode") + $args }
    $script:ServerProc = Start-Process -FilePath $srvExe -ArgumentList $args -WorkingDirectory $Root -PassThru -WindowStyle Hidden
    $deadline = (Get-Date).AddSeconds(3)
    while ((Get-Date) -lt $deadline) {
        if ($script:ServerProc.HasExited) {
            throw "Test server exited prematurely with code $($script:ServerProc.ExitCode)"
        }
        Start-Sleep -Milliseconds 120
    }
}

function Stop-TestServer {
    if ($null -ne $script:ServerProc -and -not $script:ServerProc.HasExited) {
        Stop-Process -Id $script:ServerProc.Id -Force -ErrorAction SilentlyContinue
        $script:ServerProc.WaitForExit(3000) | Out-Null
    }
    $script:ServerProc = $null
}

Push-Location -LiteralPath $Root
try {
    Write-Host "=== 1. Offline Unit Checks ==="
    # A typo in a spoken shortcut would read the placeholder to the player.
    $bindings = [regex]::Matches((Get-Content -Raw -LiteralPath 'client\includes\profile.nvgt'), 'KeyBind\("([a-z_]+)"') |
        ForEach-Object { $_.Groups[1].Value }
    $bindings += @(0..6 | ForEach-Object { "belt_$_" })
    $sources = @('client\client.nvgt', 'common\expeditions.nvgt') +
        @(Get-ChildItem -LiteralPath 'server\includes' -Filter '*.nvgt' -File | ForEach-Object { 'server\includes\' + $_.Name }) +
        @(Get-ChildItem -LiteralPath 'client\includes' -Filter '*.nvgt' -File | Select-Object -ExpandProperty FullName)
    foreach ($source in $sources) {
        $hints = Get-Content -LiteralPath $source | Where-Object {
            $_.Contains('key_hint(') -or $source -eq 'common\expeditions.nvgt' -or
                ($source.StartsWith('server\includes\') -and $_ -match '"[^"]*\{[a-z0-9_]+\}[^"]*"')
        }
        foreach ($token in [regex]::Matches(($hints -join " "), '\{([a-z0-9_]+)\}')) {
            if ($bindings -cnotcontains $token.Groups[1].Value) { throw "Unknown key $token in $source" }
        }
    }
    Write-Host "PASS spoken controls and remapping references"
    foreach ($chk in @("tools\common_check.nvgt", "tools\map_check.nvgt", "tools\auth_check.nvgt", "tools\asset_check.nvgt", "tools\client_profile_check.nvgt", "tools\offline_check.nvgt", "tools\expedition_check.nvgt", "tools\field_check.nvgt")) {
        Write-Host "Running $chk..."
        & $Nvgt $chk
        if ($LASTEXITCODE -ne 0) { throw "Check failed: $chk (exit $LASTEXITCODE)" }
    }

    # Restrict simulated events to the test process and restore the caller's SDL settings.
    $drivers = @('SDL_VIDEODRIVER','SDL_VIDEO_DRIVER','SDL_AUDIODRIVER','SDL_AUDIO_DRIVER')
    $savedDrivers = @{}
    try {
        foreach ($driver in $drivers) {
            $savedDrivers[$driver] = [Environment]::GetEnvironmentVariable($driver, 'Process')
            [Environment]::SetEnvironmentVariable($driver, 'dummy', 'Process')
        }
        & $Nvgt 'tools\menu_input_check.nvgt'
        if ($LASTEXITCODE -ne 0) { throw 'Virtual keyboard test failed' }
    } finally {
        foreach ($driver in $savedDrivers.Keys) {
            [Environment]::SetEnvironmentVariable($driver, $savedDrivers[$driver], 'Process')
        }
    }

    & $Nvgt "tools\sound_pack_check.nvgt" -- --full
    if ($LASTEXITCODE -ne 0) { throw "Sound library verification failed" }

    Write-Host "`n=== 2. Compile Server & Client Binaries ==="
    Build-GameBinary server
    Build-GameBinary client
    Copy-Item -LiteralPath "client\client.exe" -Destination "Wildlands.exe" -Force
    Write-Host "Running standalone Wildlands.exe before starting any server..."
    Invoke-ClientSmoke -Path (Join-Path $Root "Wildlands.exe") -Options @("--headless", "--offline", "--verify-pack")
    if (!(Test-Path -LiteralPath "$TmpCliSmoke\offline\accounts.dat")) { throw "No offline save was created" }

    Write-Host "`n=== 3. Dedicated Server and Multi-Client Checks ==="
    New-Item -ItemType Directory -Path $TmpData -Force | Out-Null
    $TmpMaps = Join-Path $TmpData "maps"
    New-Item -ItemType Directory -Path $TmpMaps -Force | Out-Null
    Copy-Item "server\maps\*.map" $TmpMaps -Force
    Copy-Item "server\data\motd.txt" (Join-Path $TmpData "motd.txt") -Force
    Copy-Item "server\data\changelog.txt" (Join-Path $TmpData "changelog.txt") -Force
    Set-Content -Path (Join-Path $TmpData "devs.txt") -Value "TestDev`n"

    Start-TestServer -MapsDir $TmpMaps
    & $Nvgt "tools\net_integration_check.nvgt" -- --phase 1 --port $TestPort
    if ($LASTEXITCODE -ne 0) { throw "Integration Phase 1 failed (exit $LASTEXITCODE)" }
    Stop-TestServer

    Write-Host "`n=== 4. E2E Persistence Across Restart, Graceful Shutdown & Real Client.exe Smoke Tests ==="
    Start-TestServer -MapsDir $TmpMaps
    & $Nvgt "tools\net_integration_check.nvgt" -- --phase 2 --port $TestPort
    if ($LASTEXITCODE -ne 0) { throw "Integration Phase 2 failed (exit $LASTEXITCODE)" }
    if (-not $script:ServerProc.WaitForExit(3500)) {
        throw "Server did not exit cleanly after STAFF|lifecycle|shutdown"
    }
    if ($script:ServerProc.ExitCode -ne 0) {
        throw "Server lifecycle shutdown returned non-zero exit code $($script:ServerProc.ExitCode)"
    }
    $script:ServerProc = $null

    Start-TestServer -MapsDir $TmpMaps
    $cliExe = Join-Path $Root "client\client.exe"
    Write-Host "Running live compiled client.exe E2E smoke test..."
    Invoke-ClientSmoke -Path $cliExe -Options @("--headless", "--host", "127.0.0.1", "--port", "$TestPort")

    Write-Host "Running compiled client.exe offline audio test..."
    Invoke-ClientSmoke -Path $cliExe -Options @("--offline", "--verify-pack")
    Stop-TestServer

    Write-Host "`n=== 5. Client E2E + 18s Form Keepalive Regression Check (Production Mode Server) ==="
    New-Item -ItemType Directory -Path $TmpProd -Force | Out-Null
    Copy-Item "server\data\motd.txt" (Join-Path $TmpProd "motd.txt") -Force
    Copy-Item "server\data\changelog.txt" (Join-Path $TmpProd "changelog.txt") -Force
    Set-Content -Path (Join-Path $TmpProd "devs.txt") -Value "TestDev`n"

    Start-TestServer -Port 7198 -DataDir $TmpProd -ProdMode
    & $Nvgt "tools\client_ui_e2e_check.nvgt" -- --port 7198
    if ($LASTEXITCODE -ne 0) { throw "Client E2E keepalive/subsystem check failed (exit $LASTEXITCODE)" }
    Stop-TestServer

    Write-Host "`n=== ALL CHECKS PASSED ==="
} catch {
    if ($null -ne $script:ServerProc -and $script:ServerProc.HasExited) { Write-Host "Test server exited with $($script:ServerProc.ExitCode)" }
    foreach ($tmp in @($TmpData, $TmpProd)) {
        $log = Join-Path $tmp "server.log"
        if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log -Tail 10 }
    }
    throw
} finally {
    Stop-TestServer
    Pop-Location
    Clear-TestProfiles
}
