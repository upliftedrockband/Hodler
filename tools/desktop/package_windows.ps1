# Builds one Windows desktop edition (Inno Setup installer).
# Usage: powershell -File tools/desktop/package_windows.ps1 -Variant aio -Arch x64
param(
  [ValidateSet("aio", "client")]
  [string]$Variant = "aio",
  [ValidateSet("x64", "arm64")]
  [string]$Arch = "x64"
)

$ErrorActionPreference = "Stop"

if ($Variant -eq "aio") {
  $Define = "all_in_one"
  $EditionName = "Hodler"
  $AppId = "{{6F0C7D8A-4B3A-4E6F-9C2D-1A2B3C4D5E01}"
} else {
  $Define = "client"
  $EditionName = "Hodler Client"
  $AppId = "{{6F0C7D8A-4B3A-4E6F-9C2D-1A2B3C4D5E02}"
}

$Root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$Mobile = Join-Path $Root "Hodler.Mobile"
$OutDir = if ($env:DESKTOP_OUT_DIR) { $env:DESKTOP_OUT_DIR } else { Join-Path $Root "build\desktop-windows" }
$OutDir = [System.IO.Path]::GetFullPath($OutDir).Replace('/', '\').TrimEnd('\')
$Work = Join-Path $OutDir "work-$Variant-$Arch"
$Stage = Join-Path $Work "app"
$Dist = $OutDir

$Pubspec = Get-Content (Join-Path $Mobile "pubspec.yaml") -Raw
if ($Pubspec -notmatch '(?m)^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)') {
  throw "Could not read version from Hodler.Mobile/pubspec.yaml"
}
$Version = $Matches[1]

if (Test-Path $Work) { Remove-Item -Recurse -Force $Work }
New-Item -ItemType Directory -Force -Path $Stage, $Dist | Out-Null

$ArchRestriction = if ($Arch -eq "arm64") { "ArchitecturesAllowed=arm64" } else { "ArchitecturesAllowed=x64compatible" }

Write-Host "==> Building Flutter Windows desktop app ($Variant $Arch $Version)"
Push-Location $Mobile
try {
  flutter pub get
  flutter build windows --release --target lib/main_desktop.dart "--dart-define=HODLER_DESKTOP_VARIANT=$Define"
} finally {
  Pop-Location
}

$BuiltExe = Get-ChildItem (Join-Path $Mobile "build\windows") -Recurse -Filter "hodler.exe" |
  Where-Object { $_.FullName -match 'Release\\hodler\.exe$' } |
  Select-Object -First 1
if (-not $BuiltExe) {
  throw "Flutter Windows build output hodler.exe was not found"
}
Copy-Item -Recurse -Force (Join-Path $BuiltExe.DirectoryName "*") $Stage

if ($Variant -eq "aio") {
  Write-Host "==> Staging API and PostgreSQL"
  python (Join-Path $Root "tools\desktop\stage_backend.py") --rid "win-$Arch" --output (Join-Path $Stage "backend")
  if ($LASTEXITCODE -ne 0) { throw "stage_backend.py failed" }
  python (Join-Path $Root "tools\desktop\stage_postgres.py") --target "windows-$Arch" --output (Join-Path $Stage "postgres")
  if ($LASTEXITCODE -ne 0) { throw "stage_postgres.py failed" }
}
Copy-Item (Join-Path $Root "LICENSE") (Join-Path $Stage "LICENSE")
$Notices = Join-Path $Mobile "THIRD_PARTY_NOTICES.md"
if (Test-Path $Notices) { Copy-Item $Notices (Join-Path $Stage "THIRD_PARTY_NOTICES.md") }

$IssPath = Join-Path $Work "installer.iss"
$OutputBase = "hodler-$Variant-windows-$Arch-setup"
$DefaultDir = if ($Variant -eq "aio") { "{localappdata}\Programs\Hodler" } else { "{localappdata}\Programs\Hodler Client" }
$IconPath = Join-Path $Mobile "windows\runner\resources\app_icon.ico"
$Iss = @"
[Setup]
AppId=$AppId
AppName=$EditionName
AppVersion=$Version
VersionInfoVersion=$Version
DefaultDirName=$DefaultDir
DefaultGroupName=$EditionName
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=$Dist
OutputBaseFilename=$OutputBase
SetupIconFile=$IconPath
UninstallDisplayIcon={app}\hodler.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=no
$ArchRestriction

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"; Flags: unchecked

[Files]
Source: "$Stage\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\$EditionName"; Filename: "{app}\hodler.exe"
Name: "{autodesktop}\$EditionName"; Filename: "{app}\hodler.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\hodler.exe"; Description: "Launch $EditionName"; Flags: nowait postinstall skipifsilent
Filename: "{app}\hodler.exe"; Flags: nowait; Check: WizardSilent
"@
Set-Content -Path $IssPath -Value $Iss -Encoding UTF8

$IsccCandidates = @(
  "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
  "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
)
$Iscc = $IsccCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Iscc) {
  $cmd = Get-Command iscc.exe -ErrorAction SilentlyContinue
  if ($cmd) { $Iscc = $cmd.Source }
}
if (-not $Iscc) { throw "Inno Setup ISCC.exe was not found" }
& $Iscc $IssPath
if ($LASTEXITCODE -ne 0) { throw "ISCC failed with exit code $LASTEXITCODE" }
Write-Host "built $(Join-Path $Dist "$OutputBase.exe")"
