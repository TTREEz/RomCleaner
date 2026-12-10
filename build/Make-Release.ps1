<#
  Makes the files for a GitHub release in dist\ :

    RomCleaner.exe           the window version, one file
    Clean-Roms.bat           the terminal version, one file
    RomCleaner-portable.zip  both as readable scripts (no .exe), for people who
                             would rather not run an unsigned .exe
    SHA256SUMS.txt           checksums of the three

  Checks both scripts parse and the rules self-test passes first (Build-Exe and
  -MakePortable both do). Version comes from $AppVersion in Clean-Roms.bat.

    powershell -ExecutionPolicy Bypass -File build\Make-Release.ps1
#>
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
$dist = Join-Path $root 'dist'
if (Test-Path -LiteralPath $dist) { Remove-Item -LiteralPath $dist -Recurse -Force }
New-Item -ItemType Directory -Path $dist | Out-Null

$version = ([regex]::Match([IO.File]::ReadAllText((Join-Path $root 'Clean-Roms.bat')), "\`$AppVersion\s*=\s*'([^']+)'")).Groups[1].Value
if (-not $version) { throw 'Could not read $AppVersion from Clean-Roms.bat.' }

& (Join-Path $here 'Build-Exe.ps1') -OutDir $dist
if ($LASTEXITCODE) { throw 'Build-Exe.ps1 failed.' }

# The zip comes from the program's own packer, which writes next to the scripts.
$cmd = Join-Path $env:WINDIR 'System32\cmd.exe'
& $cmd /c "`"$(Join-Path $root 'Clean-Roms.bat')`" -MakePortable < NUL" | Out-Host
$zip = Join-Path $root 'RomCleaner-portable.zip'
if (-not (Test-Path -LiteralPath $zip)) { throw 'The portable zip was not made.' }
Move-Item -LiteralPath $zip -Destination $dist
Copy-Item -LiteralPath (Join-Path $root 'Clean-Roms.bat') -Destination $dist

# LF line endings, so `sha256sum -c SHA256SUMS.txt` also works on Linux/macOS.
$sums = Get-ChildItem -LiteralPath $dist -File | Where-Object Name -ne 'SHA256SUMS.txt' | Sort-Object Name | ForEach-Object {
    '{0}  {1}' -f (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLower(), $_.Name
}
[IO.File]::WriteAllText((Join-Path $dist 'SHA256SUMS.txt'), (($sums -join "`n") + "`n"), [Text.Encoding]::ASCII)

Write-Host ''
Write-Host "Release files for v$version in $dist :" -ForegroundColor Green
Get-ChildItem -LiteralPath $dist -File | ForEach-Object { '  {0,-26} {1,9:N0} KB' -f $_.Name, [math]::Ceiling($_.Length / 1KB) }
Write-Host "Tag it:  git tag v$version ; git push origin v$version   then attach these files to the release."
