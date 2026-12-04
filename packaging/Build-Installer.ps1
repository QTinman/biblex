# Builds Biblex and wraps it in a Windows installer.
#
#     powershell -ExecutionPolicy Bypass -File packaging\Build-Installer.ps1
#     powershell -ExecutionPolicy Bypass -File packaging\Build-Installer.ps1 -Version 0.2.1
#
# Needs the Qt 6.5.2 MinGW kit, Inno Setup 6 and, the first time, the GitHub CLI
# for the lexicon zips
# (winget install -e --id JRSoftware.InnoSetup). Output: packaging\dist.
param(
    [string]$Version = "0.2.0",
    [string]$Qt = "C:\Qt\6.5.2\mingw_64",
    [string]$Tools = "C:\Qt\Tools"
)

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$build = Join-Path $root "build"
$stage = Join-Path $PSScriptRoot "stage"

if ($Version -notmatch '^\d+(\.\d+){1,3}$') { throw "Version '$Version' must be numeric, like 0.2.1." }
$env:PATH = "$Qt\bin;$Tools\mingw1120_64\bin;" + $env:PATH

Write-Host "Biblex $Version" -ForegroundColor Cyan

# ------------------------------------------------------------------ compile
New-Item -ItemType Directory -Force $build | Out-Null
Push-Location $build
try {
    & "$Qt\bin\qmake.exe" (Join-Path $root "biblex.pro") -spec win32-g++ "CONFIG+=release" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "qmake failed." }
    & mingw32-make -f Makefile.Release -j8
    if ($LASTEXITCODE -ne 0) { throw "Build failed." }
} finally { Pop-Location }

# -------------------------------------------------------------------- stage
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory $stage | Out-Null
Copy-Item (Join-Path $build "release\biblex.exe") $stage

# No --release: windeployqt misreads MinGW plugins as debug builds and then
# deploys none of them, leaving a program that cannot find its platform plugin.
& "$Qt\bin\windeployqt.exe" --qtpaths "$Qt\bin\qtpaths.exe" --no-translations `
    --no-system-d3d-compiler --no-opengl-sw --compiler-runtime (Join-Path $stage "biblex.exe") | Out-Null
if ($LASTEXITCODE -ne 0) { throw "windeployqt failed." }

# The Greek and Hebrew lexicons ship with the program, unpacked next to it in
# lexicons\greek and lexicons\hebrew. They are not in git: the two zips come
# from the v0.1.3 release and are kept in packaging\lexicons, so they are only
# downloaded once.
$lexZips = Join-Path $PSScriptRoot "lexicons"
New-Item -ItemType Directory -Force $lexZips | Out-Null
foreach ($name in "greek", "hebrew") {
    $zip = Join-Path $lexZips "$name.zip"
    if (-not (Test-Path $zip)) {
        & "$env:ProgramFiles\GitHub CLI\gh.exe" release download v0.1.3 -R QTinman/biblex -p "$name.zip" -D $lexZips
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path $zip)) { throw "Could not download $name.zip from the v0.1.3 release." }
    }
    Expand-Archive -Path $zip -DestinationPath (Join-Path $stage "lexicons") -Force
}

foreach ($f in "biblex.exe", "Qt6Core.dll", "Qt6PrintSupport.dll", "platforms\qwindows.dll", "libstdc++-6.dll",
               "lexicons\greek\1.htm", "lexicons\hebrew\1.htm") {
    if (-not (Test-Path (Join-Path $stage $f))) { throw "Staging is missing $f - not packaging it." }
}

# ---------------------------------------------------------------- installer
$iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
          "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { throw "Inno Setup 6 was not found. Install it with: winget install -e --id JRSoftware.InnoSetup" }

& $iscc /Q "/DAppVersion=$Version" (Join-Path $PSScriptRoot "Biblex.iss")
if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }

$out = Join-Path $PSScriptRoot "dist\Biblex-Setup-$Version.exe"
Write-Host ""
Write-Host ("{0}  ({1:N1} MB)" -f $out, ((Get-Item $out).Length / 1MB)) -ForegroundColor Green
Write-Host "SHA-256: $((Get-FileHash $out -Algorithm SHA256).Hash)"
Write-Host "Unsigned, so Windows SmartScreen will warn about it."
