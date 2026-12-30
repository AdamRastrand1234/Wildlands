# Package the tested Windows builds without copying server accounts or logs.
# Run tools/run_checks.ps1 first. The destination must be a new file.
param([string]$Name = "Wildlands-Windows.zip")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
if ($Name -notmatch '^[A-Za-z0-9][A-Za-z0-9_.-]*\.zip$') { throw 'Supply a simple ZIP file name.' }
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$output = Join-Path $dist $Name
if (Test-Path -LiteralPath $output) { throw "Choose a new -Name. File exists at $output" }

$client = Get-FileHash -LiteralPath (Join-Path $root 'Wildlands.exe')
if ($client.Hash -ne (Get-FileHash -LiteralPath (Join-Path $root 'client/client.exe')).Hash) {
    throw 'The root and client builds do not match. Run tools/run_checks.ps1.'
}
$files = @('Wildlands.exe', 'README.md', 'server/server.exe', 'server/data/motd.txt', 'server/data/changelog.txt')
$files += @(Get-ChildItem -LiteralPath (Join-Path $root 'client/sounds') -File -Recurse |
    Where-Object Extension -In '.ogg','.wav','.mp3','.md','.txt' |
    ForEach-Object { $_.FullName.Substring($root.Length + 1).Replace('\', '/') })
$files += @(Get-ChildItem -LiteralPath (Join-Path $root 'server/maps') -Filter '*.map' -File |
    ForEach-Object { 'server/maps/' + $_.Name })
$files += @(Get-ChildItem -LiteralPath (Join-Path $root 'docs') -Filter '*.md' -File |
    ForEach-Object { 'docs/' + $_.Name })
$files += @(0..32 | ForEach-Object { 'client/banks/sounds-{0:d2}.dat' -f $_ })
foreach ($file in $files) {
    if (!(Test-Path -LiteralPath (Join-Path $root $file) -PathType Leaf)) { throw "Missing $file" }
}

$package = [IO.Compression.ZipFile]::Open($output, [IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($file in $files) {
        $mode = if ($file -match '\.(dat|ogg|mp3)$') {
            [IO.Compression.CompressionLevel]::NoCompression
        } else {
            [IO.Compression.CompressionLevel]::Optimal
        }
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $package, (Join-Path $root $file), "Wildlands/$file", $mode) | Out-Null
    }
} finally {
    $package.Dispose()
}

# Launch from an unrelated working directory. No source directory, standalone
# sounds.dat, user save or cached client data is present in the extracted game.
$test = Join-Path $dist ("test release " + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $test | Out-Null
try {
    [IO.Compression.ZipFile]::ExtractToDirectory($output, $test)
    $game = Join-Path $test 'Wildlands'
    foreach ($file in $files) {
        $from = (Get-FileHash -LiteralPath (Join-Path $root $file)).Hash
        $to = (Get-FileHash -LiteralPath (Join-Path $game $file)).Hash
        if ($from -ne $to) { throw "Archive mismatch for $file" }
    }
    $profile = Join-Path $test 'fresh profile'
    $opts = @('--headless', '--smoke-test', '--verify-pack', '--offline', '--profile-dir', ('"' + $profile + '"'))
    $proc = Start-Process -FilePath (Join-Path $game 'Wildlands.exe') -ArgumentList $opts -WorkingDirectory $test -WindowStyle Hidden -PassThru
    if (!$proc.WaitForExit(30000)) {
        Stop-Process -InputObject $proc -Force
        throw 'Game launch timed out.'
    }
    if ($proc.ExitCode -ne 0 -or !(Test-Path -LiteralPath (Join-Path $profile 'offline/accounts.dat'))) {
        throw "Packaged game did not start or save successfully (exit $($proc.ExitCode))."
    }
    Write-Output "PASS $output, $($files.Count) files verified, offline launch and save"
} finally {
    $dir = Get-Item -LiteralPath $test -Force
    if ($dir.Parent.FullName -eq $dist -and $dir.Name -match '^test release [a-f0-9]{32}$' -and
        !($dir.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        Remove-Item -LiteralPath $dir.FullName -Force -Recurse
    }
}
