<#
  Builds RomCleaner.exe next to the scripts, using the C# compiler that comes
  with Windows (nothing to install). The .exe carries RomCleaner-GUI.ps1 and
  Clean-Roms.bat inside itself, so rebuild it after changing either one.

    powershell -ExecutionPolicy Bypass -File build\Build-Exe.ps1
#>
param([string]$OutDir)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
if (-not $OutDir) { $OutDir = $root }

$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $csc)) { throw "The C# compiler was not found at $csc." }
$sma = Get-ChildItem (Join-Path $env:WINDIR 'Microsoft.NET\assembly\GAC_MSIL\System.Management.Automation') -Recurse -Filter System.Management.Automation.dll |
    Select-Object -First 1
if (-not $sma) { throw 'Windows PowerShell (System.Management.Automation.dll) was not found.' }

# The program's own checks must pass before an .exe is made from it.
$errs = $null
foreach ($f in 'RomCleaner-GUI.ps1', 'Clean-Roms.bat') {
    [void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $root $f), [ref]$null, [ref]$errs)
    if ($errs.Count -gt 0) { throw "$f has a syntax error (line $($errs[0].Extent.StartLineNumber)): $($errs[0].Message)" }
}
$out = (& cmd /c "`"$(Join-Path $root 'Clean-Roms.bat')`" -SelfTest < NUL" 2>&1) -join "`n"
if ($out -notmatch 'All \d+ checks passed') { throw "The rules self-test failed:`n$out" }
Write-Host ($out -split "`n" | Where-Object { $_ -match 'checks passed' })

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$OutDir = (Resolve-Path -LiteralPath $OutDir).Path
$ico = Join-Path $here 'RomCleaner.ico'
$exe = Join-Path $OutDir 'RomCleaner.exe'
$cscArgs = @(
    '/nologo', '/target:winexe', '/optimize+', "/out:$exe",
    "/reference:$($sma.FullName)", '/reference:System.Windows.Forms.dll',
    "/resource:$(Join-Path $root 'RomCleaner-GUI.ps1'),GUI.ps1",
    "/resource:$(Join-Path $root 'Clean-Roms.bat'),Core.bat"
)
if (Test-Path -LiteralPath $ico) { $cscArgs += "/win32icon:$ico" }
$cscArgs += (Join-Path $here 'RomCleanerHost.cs')
& $csc @cscArgs
if ($LASTEXITCODE -ne 0) { throw "csc failed (exit code $LASTEXITCODE)" }
Write-Host ("Built {0}  ({1:N0} KB)" -f $exe, ((Get-Item $exe).Length / 1KB)) -ForegroundColor Green
