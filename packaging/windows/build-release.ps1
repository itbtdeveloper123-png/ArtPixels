<#
.SYNOPSIS
    One-click Commercial GitHub Release packager for ArtPixels Launcher.
    Produces:
      1. ArtPixels-Launcher-Setup-v<ver>.exe                 (NSIS Commercial-Free Installer)
      2. artcraft-launcher-<ver>-windows-x64-portable.zip    (Self-update portable package)
      3. SHA256SUMS.txt                                      (Checksum manifest)
#>
param(
    [switch]$Rebuild,
    [string]$NsisPath = "E:\NSIS\nsis-3.11\makensis.exe"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path "$PSScriptRoot\..\.."
$CargoToml = Get-Content (Join-Path $RepoRoot "Cargo.toml") -Raw
if ($CargoToml -match 'version\s*=\s*"([^"]+)"') {
    $Version = $Matches[1]
} else {
    throw "Could not read workspace version from launcher/Cargo.toml"
}

Write-Host "=== ArtPixels Launcher GitHub Release Packager v$Version ===" -ForegroundColor Cyan

if ($Rebuild) {
    Write-Host "[1/4] Building artpixels.exe..." -ForegroundColor Yellow
    Get-Process artpixels -ErrorAction SilentlyContinue | Stop-Process -Force
    $env:PATH = "E:\.cargo\bin;E:\cargo\bin;$env:USERPROFILE\.cargo\bin;$env:PATH"
    Push-Location $RepoRoot
    try {
        cargo build --release -p artpixels
        if ($LASTEXITCODE -ne 0) { throw "cargo build failed" }
    } finally {
        Pop-Location
    }
}

$ExePath = Join-Path $RepoRoot "target\release\artpixels.exe"
if (-not (Test-Path $ExePath)) {
    throw "Missing $ExePath. Run with -Rebuild first."
}

New-Item -ItemType Directory -Path (Join-Path $RepoRoot "RELEASES") -Force | Out-Null
$OutDir = Join-Path $RepoRoot "RELEASES\github-v$Version"
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# 1. Build NSIS Installer
if (-not (Test-Path $NsisPath)) { throw "NSIS not found at $NsisPath" }
Write-Host "[2/4] Compiling NSIS Installer..." -ForegroundColor Yellow
& $NsisPath (Join-Path $RepoRoot "packaging\windows\artpixels.nsi")
if ($LASTEXITCODE -ne 0) { throw "NSIS compile failed" }

$InstallerName = "ArtPixels-Launcher-Setup-v$Version.exe"
$InstallerSrc = Join-Path $RepoRoot "RELEASES\$InstallerName"
Copy-Item $InstallerSrc (Join-Path $OutDir $InstallerName) -Force
if (Test-Path "E:\clone ps\RELEASES") {
    Copy-Item $InstallerSrc "E:\clone ps\RELEASES\$InstallerName" -Force
}

# 2. Build self-update portable zip (artcraft-launcher-<ver>-windows-x64-portable.zip)
Write-Host "[3/4] Creating self-update portable zip..." -ForegroundColor Yellow
$ZipName = "artcraft-launcher-$Version-windows-x64-portable.zip"
$ZipPath = Join-Path $OutDir $ZipName
$Stage = Join-Path $env:TEMP "artpixels-launcher-gh-stage-$Version"
if (Test-Path $Stage) { Remove-Item -Recurse -Force $Stage }
New-Item -ItemType Directory -Path $Stage -Force | Out-Null

Copy-Item $ExePath (Join-Path $Stage "artpixels.exe") -Force
Set-Content (Join-Path $Stage "portable.txt") "ArtPixels Launcher portable mode`r`n"
foreach ($f in @("LICENSE-MIT", "LICENSE-APACHE", "NOTICE", "ATTRIBUTION.md", "README.md")) {
    $p = Join-Path $RepoRoot $f
    if (Test-Path $p) { Copy-Item $p (Join-Path $Stage $f) -Force }
}

if (Test-Path $ZipPath) { Remove-Item -Force $ZipPath }
Compress-Archive -Path "$Stage\*" -DestinationPath $ZipPath -CompressionLevel Optimal
Remove-Item -Recurse -Force $Stage

# 3. Generate SHA256SUMS.txt
Write-Host "[4/4] Generating SHA256SUMS.txt..." -ForegroundColor Yellow
$SumsPath = Join-Path $OutDir "SHA256SUMS.txt"
$Lines = @()
foreach ($fname in @($InstallerName, $ZipName)) {
    $hash = (Get-FileHash (Join-Path $OutDir $fname) -Algorithm SHA256).Hash.ToLowerInvariant()
    $Lines += "$hash  $fname"
}
[System.IO.File]::WriteAllText($SumsPath, ($Lines -join "`n") + "`n", [System.Text.UTF8Encoding]::new($false))

Write-Host "`nDone! GitHub Release bundle ready at: $OutDir" -ForegroundColor Green
Get-ChildItem $OutDir | Select-Object Name, @{N='MB';E={[math]::Round($_.Length/1MB,2)}}, LastWriteTime
