<# :
@echo off
title ROM Cleaner
rem  This one file is the whole program: double-click it.
rem  These first lines start PowerShell and hand it the rest of this file.
set "RC_SELF=%~f0"
rem  A quoted path ("...") would end the -Command string early, so swap its quotes for '...'.
set "RC_ARGS=%*"
if defined RC_ARGS set "RC_ARGS=%RC_ARGS:"='%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "& ([ScriptBlock]::Create([IO.File]::ReadAllText($env:RC_SELF))) -Root (Split-Path -LiteralPath $env:RC_SELF) %RC_ARGS%"
echo.
pause
exit /b
#>
<#
.SYNOPSIS
  Cleans a console's ROM set: USA games only, newest revision of each.

.DESCRIPTION
  Double-click Clean-Roms.bat for a numbered menu. No need to remember options.
  This one file is both the launcher and the program (the lines above this
  comment are for Windows; everything below is PowerShell).

  Behind the menu it runs igir with these rules: keep one copy of each USA
  game (newest revision); skip betas, demos, protos, BIOS, unlicensed,
  aftermarket and modern re-releases (Switch, Limited Run, Early Days).

  Folder layout (this script lives in <Root>):
    <Root>\<console>            raw download
    <Root>\_clean\<console>     the clean result
    <Root>\_dats\<console>      the console's Parent-Clone DAT (.dat or .xml)
    <Root>\_reports             one report per run, only when you ask (-Report)
    <Root>\igir.exe             igir (or pass -Igir)

  Advanced: pass -Console to skip the menu, for example
    Clean-Roms.bat -Console gba -Preview
    Clean-Roms.bat -Console gba -Extract
    Clean-Roms.bat -Console ps2 -Mode move

.PARAMETER Console
  Console folder name. Leave out to get the menu.

.PARAMETER Mode
  copy (default), move, or link. Disc consoles (Redump) default to move,
  because disc games are huge. Move always asks "Are you sure? (y/N)" first.

.PARAMETER Extract
  Unzip games into plain files. Ignored with -Mode link. On by default for
  disc consoles (emulators and EmuDeck's Compression Tool need unzipped discs);
  pass -Extract:$false to keep zips.

.PARAMETER Region
  igir region codes in priority order, default USA,WORLD (World releases are
  sold in the US too; USA is preferred when both exist). Example: USA,WORLD,EUR

.PARAMETER KeepUnlicensed
  Keep unlicensed games (dropped by default).

.PARAMETER KeepAftermarket
  Keep aftermarket games (dropped by default).

.PARAMETER Preview
  Read-only check. Nothing is copied or moved. Also predicts how much disk
  space the full clean set would take (from the sizes listed in the DAT).

.PARAMETER Report
  Save one report for this run in <Root>\_reports: the numbers shown on screen
  plus the full list of games that go (Preview: would go) into _clean, with
  sizes. Without this switch, no report files are written anywhere.

.PARAMETER Yes
  Skip the YES question in move mode.

.PARAMETER Dat
  Use this DAT file instead of looking in <Root>\_dats\<console>

.PARAMETER Send
  Move this console's clean set (_clean\<console>) into EmuDeck's roms folder.
  Games already there (same name in any format, or the same content under
  another name) are skipped; nothing there is overwritten or deleted. Example: Clean-Roms.bat -Console gba -Send

.PARAMETER Compress
  Shrink this console's disc games, like EmuDeck's Compression Tool: CHD for
  PS1/PS2/Saturn/Sega CD/Dreamcast..., RVZ for GameCube/Wii, CSO for PSP.
  Works on the clean set, or on EmuDeck's folder if the clean set has none.
  Each original is deleted once its compressed copy is made. Asks first.
  Example: Clean-Roms.bat -Console psx -Compress

.PARAMETER CheckRoms
  Report on EmuDeck's roms\<console> folder: download folders inside it, zipped
  disc games, the same game twice (by name or content), several versions of one
  game, and files not in the DAT. .cia files and hacks are left alone. Changes
  nothing, except that it offers to move download folders into <Root>\<console>.
  Example: Clean-Roms.bat -Console nds -CheckRoms

.PARAMETER Doctor
  Health check: igir, compression tools, qBittorrent's Web UI, EmuDeck's
  folders, free space and how old each DAT is. Changes nothing.

.PARAMETER ClearLeftovers
  After the clean set is in EmuDeck: permanently delete this console's raw
  download and the duplicates left in _clean, to free the space. Refuses if
  _clean still holds games that are not in EmuDeck. Asks "Are you sure? (y/N)" first.
  Example: Clean-Roms.bat -Console gba -ClearLeftovers

.PARAMETER RomsDir
  EmuDeck's roms folder. Default: the one saved by Setup (cleaner-settings.json),
  else the "roms" folder next to this one.

.PARAMETER Setup
  Find EmuDeck's roms folder, create a matching empty console folder here for
  each of its consoles, and save the location. Runs by itself the first time
  the menu opens.

.PARAMETER Top
  Keep only the N most popular games (ranked by LaunchBox community ratings).
  With -Preview it shows how many games and how much space that would be;
  with a clean it trims the clean set right after (asks first). The rest go
  back to the raw folder under _not-top-N, where Clear leftovers deletes them.
  Example: -Console gba -Preview -Top 100

.PARAMETER FromTorrent
  Download only what you'd keep: picks the clean set (or, with -Top, its N
  most popular) from the DAT, skips games you already have (raw folder,
  _clean, EmuDeck), and ticks just those files of the console's torrent in
  qBittorrent, saving into the raw folder. The torrent is the newest .torrent
  in EmuDeck's roms\<console> folder (or pass -Torrent). Needs qBittorrent's
  Web UI on (Tools > Options > Web UI, with "Bypass authentication for
  clients on localhost"). The selection is set before the torrent starts;
  then it waits until the files arrive (Esc stops waiting) and, once they are
  all on disk, removes the torrent from qBittorrent's list (files kept).
  Example: -Console psx -FromTorrent -Top 100 -Report

.PARAMETER MakePortable
  Rebuild RomCleaner-portable.zip (this program, igir.exe and a README) next
  to this file, for copying to another device.

.PARAMETER UpdateIgir
  Check GitHub for a newer igir and swap it in (needs internet).

.PARAMETER Install
  Install EmuDeck and/or qBittorrent if they are missing: downloads the newest
  installer from the program's official GitHub releases, checks GitHub's
  SHA-256 for it, runs it, and turns on qBittorrent's Web UI (localhost only)
  for Get from torrent. Asks before every step.

.PARAMETER SelfTest
  Check the rules that decide which games are kept (name tags, revisions,
  regions, categories) against small made-up DATs. Changes nothing and needs
  no ROMs, igir or internet. Run it after editing any rule.

.PARAMETER GetDat
  Get or update this console's DAT: opens the right DAT-o-MATIC page, waits
  for your download, checks it is the right DAT and files it in _dats\<console>.
  Example: Clean-Roms.bat -GetDat n3ds
  Several consoles at once (one download): -GetDat gba,nds,snes
  Use -GetDat all to get every console's DAT from one download (the Daily
  P/C pack); each console gets the DAT that matches the ROMs in its folder.

.PARAMETER Igir
  Path to igir. Default is <Root>\igir.exe, then igir on your PATH.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Console,

    [string]$Root = $PSScriptRoot,

    [ValidateSet('copy', 'move', 'link')]
    [string]$Mode = 'copy',

    [string[]]$Region = @('USA', 'WORLD'),

    [switch]$Extract,
    [switch]$KeepUnlicensed,
    [switch]$KeepAftermarket,
    [switch]$Preview,
    [switch]$Report,
    [switch]$Yes,

    [string]$Dat,
    [string]$Igir,

    [string]$GetDat,

    [switch]$Send,
    [switch]$Compress,
    [switch]$CheckRoms,
    [switch]$Doctor,
    [switch]$ClearLeftovers,
    [string]$RomsDir,

    [switch]$Setup,
    [switch]$UpdateIgir,
    [switch]$Install,
    [switch]$SelfTest,
    [switch]$Library,     # load the functions only, run nothing (the GUI uses this)
    [switch]$MakePortable,
    [int]$Top,

    [switch]$FromTorrent,
    [string]$Torrent
)

$ErrorActionPreference = 'Stop'
if (-not $Root) { $Root = (Get-Location).Path }

# =====================================================================
# Settings (saved by Setup, next to this script)
# =====================================================================
$SettingsFile = Join-Path $Root 'cleaner-settings.json'

function Get-Settings {
    if (-not (Test-Path -LiteralPath $SettingsFile)) { return $null }
    try { return (Get-Content -LiteralPath $SettingsFile -Raw | ConvertFrom-Json) } catch { return $null }
}

# Writes the settings file, keeping every entry not passed in $Changes.
function Save-Settings {
    param([hashtable]$Changes)
    $all = [ordered]@{}
    $saved = Get-Settings
    if ($saved) { foreach ($p in $saved.PSObject.Properties) { $all[$p.Name] = $p.Value } }
    foreach ($k in $Changes.Keys) { $all[$k] = $Changes[$k] }
    [pscustomobject]$all | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $SettingsFile -Encoding UTF8
}

# Each console's choices, remembered between runs: which games (the "range":
# regions, unlicensed, aftermarket, top N), the report switch, and how to clean.
# Get from torrent, Preview and Clean all start from these, so the range is set once.
function Get-ConsoleSettings {
    param([string]$Console)
    $isDisc = $RedumpSources.ContainsKey($Console)
    $s = [ordered]@{
        Region = 'USA,WORLD'; KeepUnlicensed = $false; KeepAftermarket = $false; Top = 0; Report = $false
        # Disc games are huge (move: no second copy) and must be unzipped for emulators.
        Mode = $(if ($isDisc) { 'move' } else { 'copy' }); Extract = $isDisc
    }
    $saved = Get-Settings
    if ($saved -and $saved.Consoles -and $saved.Consoles.$Console) {
        foreach ($p in $saved.Consoles.$Console.PSObject.Properties) { if ($s.Contains($p.Name)) { $s[$p.Name] = $p.Value } }
    }
    $s.Top = [int]$s.Top
    return [pscustomobject]$s
}

function Save-ConsoleSettings {
    param([string]$Console, $Values)
    $consoles = [ordered]@{}
    $saved = Get-Settings
    if ($saved -and $saved.Consoles) { foreach ($p in $saved.Consoles.PSObject.Properties) { $consoles[$p.Name] = $p.Value } }
    $consoles[$Console] = $Values
    Save-Settings @{ Consoles = $consoles }
}

# Messages that point at something to press say "press G on the main menu" in the
# terminal and "use the Get / update DAT button" in the window. The window
# (RomCleaner-GUI.ps1) sets $FrontEnd to 'window'.
$FrontEnd = 'terminal'
function Get-Hint {
    param([ValidateSet('getdat', 'igir', 'setup', 'install', 'compress', 'stop')][string]$Name, [switch]$Capital)
    $words = @{
        getdat   = @('press G on the main menu', 'use the Get / update DAT button')
        igir     = @('press U on the main menu', 'use the Update igir button')
        setup    = @('press S on the main menu', 'use the Setup button')
        install  = @('press I on the main menu', 'use the Install EmuDeck / qBittorrent button')
        compress = @('pick 4) Compress on the console''s menu', 'use the Compress button')
        stop     = @('press Esc', 'click Stop')
    }
    $text = $words[$Name][$(if ($FrontEnd -eq 'window') { 1 } else { 0 })]
    if ($Capital) { $text = $text.Substring(0, 1).ToUpper() + $text.Substring(1) }
    return $text
}

# One line describing a console's range, for menus.
function Format-Range {
    param($S)
    $parts = @($S.Region)
    if ($S.Top -gt 0) { $parts += "top $($S.Top) most popular" } else { $parts += 'every game' }
    $parts += $(if ($S.KeepUnlicensed) { 'with unlicensed' } else { 'no unlicensed' })
    $parts += $(if ($S.KeepAftermarket) { 'with aftermarket' } else { 'no aftermarket' })
    return ($parts -join ', ')
}

# =====================================================================
# Which DAT each console needs (for "Get a DAT")
# =====================================================================
# Key = console folder name (EmuDeck style). Id = the system number on
# DAT-o-MATIC (No-Intro). Name = the system name there. Variant = an extra
# choice on the download page that must be picked (3DS: Decrypted).
# To add a console: find it in the system list on datomatic.no-intro.org,
# copy its number from the page address (s=...) and its exact name.
# Disc consoles (PS1, PS2, GameCube...) are Redump, not No-Intro, so they are not here.
$DatSources = @{
    gba             = @{ Id = 23;  Name = 'Nintendo - Game Boy Advance' }
    gb              = @{ Id = 46;  Name = 'Nintendo - Game Boy' }
    gbc             = @{ Id = 47;  Name = 'Nintendo - Game Boy Color' }
    nes             = @{ Id = 45;  Name = 'Nintendo - Nintendo Entertainment System' }
    famicom         = @{ Id = 45;  Name = 'Nintendo - Nintendo Entertainment System' }
    fds             = @{ Id = 31;  Name = 'Nintendo - Family Computer Disk System' }
    snes            = @{ Id = 49;  Name = 'Nintendo - Super Nintendo Entertainment System' }
    sfc             = @{ Id = 49;  Name = 'Nintendo - Super Nintendo Entertainment System' }
    snesna          = @{ Id = 49;  Name = 'Nintendo - Super Nintendo Entertainment System' }
    satellaview     = @{ Id = 77;  Name = 'Nintendo - Satellaview' }
    sufami          = @{ Id = 78;  Name = 'Nintendo - Sufami Turbo' }
    n64             = @{ Id = 24;  Name = 'Nintendo - Nintendo 64' }
    n64dd           = @{ Id = 83;  Name = 'Nintendo - Nintendo 64DD' }
    nds             = @{ Id = 28;  Name = 'Nintendo - Nintendo DS'; Variant = 'Decrypted' }
    n3ds            = @{ Id = 64;  Name = 'Nintendo - Nintendo 3DS'; Variant = 'Decrypted' }
    virtualboy      = @{ Id = 15;  Name = 'Nintendo - Virtual Boy' }
    pokemini        = @{ Id = 14;  Name = 'Nintendo - Pokemon Mini' }
    gameandwatch    = @{ Id = 226; Name = 'Nintendo - Game & Watch' }
    genesis         = @{ Id = 32;  Name = 'Sega - Mega Drive - Genesis' }
    megadrive       = @{ Id = 32;  Name = 'Sega - Mega Drive - Genesis' }
    megadrivejp     = @{ Id = 32;  Name = 'Sega - Mega Drive - Genesis' }
    mastersystem    = @{ Id = 26;  Name = 'Sega - Master System - Mark III' }
    gamegear        = @{ Id = 25;  Name = 'Sega - Game Gear' }
    sega32x         = @{ Id = 17;  Name = 'Sega - 32X' }
    sega32xjp       = @{ Id = 17;  Name = 'Sega - 32X' }
    sega32xna       = @{ Id = 17;  Name = 'Sega - 32X' }
    'sg-1000'       = @{ Id = 19;  Name = 'Sega - SG-1000 - SC-3000' }
    pcengine        = @{ Id = 12;  Name = 'NEC - PC Engine - TurboGrafx-16' }
    tg16            = @{ Id = 12;  Name = 'NEC - PC Engine - TurboGrafx-16' }
    supergrafx      = @{ Id = 13;  Name = 'NEC - PC Engine SuperGrafx' }
    ngp             = @{ Id = 35;  Name = 'SNK - NeoGeo Pocket' }
    ngpc            = @{ Id = 36;  Name = 'SNK - NeoGeo Pocket Color' }
    wonderswan      = @{ Id = 50;  Name = 'Bandai - WonderSwan' }
    wonderswancolor = @{ Id = 51;  Name = 'Bandai - WonderSwan Color' }
    atari2600       = @{ Id = 88;  Name = 'Atari - Atari 2600' }
    atari5200       = @{ Id = 1;   Name = 'Atari - Atari 5200' }
    atari7800       = @{ Id = 74;  Name = 'Atari - Atari 7800' }
    atarilynx       = @{ Id = 30;  Name = 'Atari - Atari Lynx' }
    atarijaguar     = @{ Id = 2;   Name = 'Atari - Atari Jaguar' }
    atari800        = @{ Id = 203; Name = 'Atari - 8-bit Family' }
    atarixe         = @{ Id = 203; Name = 'Atari - 8-bit Family' }
    atarist         = @{ Id = 68;  Name = 'Atari - Atari ST' }
    colecovision    = @{ Id = 3;   Name = 'Coleco - ColecoVision' }
    intellivision   = @{ Id = 105; Name = 'Mattel - Intellivision' }
    vectrex         = @{ Id = 7;   Name = 'GCE - Vectrex' }
    odyssey2        = @{ Id = 9;   Name = 'Magnavox - Odyssey 2' }
    videopac        = @{ Id = 9;   Name = 'Magnavox - Odyssey 2' }
    channelf        = @{ Id = 6;   Name = 'Fairchild - Channel F' }
    arcadia         = @{ Id = 4;   Name = 'Emerson - Arcadia 2001' }
    supervision     = @{ Id = 22;  Name = 'Watara - Supervision' }
    gamecom         = @{ Id = 20;  Name = 'Tiger - Game.com' }
    pv1000          = @{ Id = 59;  Name = 'Casio - PV-1000' }
    crvision        = @{ Id = 21;  Name = 'VTech - CreatiVision' }
    vsmile          = @{ Id = 76;  Name = 'VTech - V.Smile' }
    arduboy         = @{ Id = 414; Name = 'Arduboy Inc - Arduboy' }
    msx             = @{ Id = 10;  Name = 'Microsoft - MSX' }
    msx1            = @{ Id = 10;  Name = 'Microsoft - MSX' }
    msx2            = @{ Id = 11;  Name = 'Microsoft - MSX2' }
    c64             = @{ Id = 42;  Name = 'Commodore - Commodore 64' }
    vic20           = @{ Id = 34;  Name = 'Commodore - VIC-20' }
    amstradcpc      = @{ Id = 250; Name = 'Amstrad - CPC' }
    x1              = @{ Id = 249; Name = 'Sharp - X1' }
    x68000          = @{ Id = 248; Name = 'Sharp - X68000' }
    sgb             = @{ Id = 46;  Name = 'Nintendo - Game Boy' }      # Super Game Boy games are Game Boy carts
    megaduck        = @{ Id = 240; Name = 'Welback - Mega Duck' }
    apple2          = @{ Id = 221; Name = 'Apple - II' }
    macintosh       = @{ Id = 213; Name = 'Apple - Macintosh' }
    amiga           = @{ Id = 40;  Name = 'Commodore - Amiga' }
    amiga600        = @{ Id = 40;  Name = 'Commodore - Amiga' }
    amiga1200       = @{ Id = 40;  Name = 'Commodore - Amiga' }
    pc88            = @{ Id = 242; Name = 'NEC - PC-88' }
    pc98            = @{ Id = 243; Name = 'NEC - PC-98' }
    j2me            = @{ Id = 123; Name = 'Mobile - J2ME' }
    palm            = @{ Id = 125; Name = 'Mobile - Palm OS' }
    symbian         = @{ Id = 124; Name = 'Mobile - Symbian' }
}

# Disc consoles come from Redump instead. Its DATs are plain links, so they download
# by themselves (no browser). Slug = the part after redump.org/datfile/.
# Redump DATs have no parent/clone info; igir works out which discs are the same
# game from their names (it keeps every disc of multi-disc games).
$RedumpSources = @{
    psx           = @{ Slug = 'psx';     Name = 'Sony - PlayStation' }
    ps2           = @{ Slug = 'ps2';     Name = 'Sony - PlayStation 2' }
    ps3           = @{ Slug = 'ps3';     Name = 'Sony - PlayStation 3' }
    psp           = @{ Slug = 'psp';     Name = 'Sony - PlayStation Portable' }
    gc            = @{ Slug = 'gc';      Name = 'Nintendo - GameCube' }
    wii           = @{ Slug = 'wii';     Name = 'Nintendo - Wii' }
    xbox          = @{ Slug = 'xbox';    Name = 'Microsoft - Xbox' }
    xbox360       = @{ Slug = 'xbox360'; Name = 'Microsoft - Xbox 360' }
    dreamcast     = @{ Slug = 'dc';      Name = 'Sega - Dreamcast' }
    saturn        = @{ Slug = 'ss';      Name = 'Sega - Saturn' }
    saturnjp      = @{ Slug = 'ss';      Name = 'Sega - Saturn' }
    segacd        = @{ Slug = 'mcd';     Name = 'Sega - Mega CD & Sega CD' }
    megacd        = @{ Slug = 'mcd';     Name = 'Sega - Mega CD & Sega CD' }
    megacdjp      = @{ Slug = 'mcd';     Name = 'Sega - Mega CD & Sega CD' }
    pcenginecd    = @{ Slug = 'pce';     Name = 'NEC - PC Engine CD & TurboGrafx CD' }
    'tg-cd'       = @{ Slug = 'pce';     Name = 'NEC - PC Engine CD & TurboGrafx CD' }
    pcfx          = @{ Slug = 'pc-fx';   Name = 'NEC - PC-FX' }
    neogeocd      = @{ Slug = 'ngcd';    Name = 'SNK - Neo Geo CD' }
    neogeocdjp    = @{ Slug = 'ngcd';    Name = 'SNK - Neo Geo CD' }
    '3do'         = @{ Slug = '3do';     Name = 'Panasonic - 3DO Interactive Multiplayer' }
    cdimono1      = @{ Slug = 'cdi';     Name = 'Philips - CD-i' }
    amigacd32     = @{ Slug = 'cd32';    Name = 'Commodore - Amiga CD32' }
    cdtv          = @{ Slug = 'cdtv';    Name = 'Commodore - Amiga CDTV' }
    atarijaguarcd = @{ Slug = 'ajcd';    Name = 'Atari - Jaguar CD' }
    fmtowns       = @{ Slug = 'fmt';     Name = 'Fujitsu - FM Towns' }
}
# Not here on purpose: arcade (MAME-style: arcade, mame, fbneo, neogeo...), old
# computers neither covers (zxspectrum, coco, ti99, trs-80...) and folders that
# are not ROM sets (steam, ports, scummvm, doom...).

# =====================================================================
# Size estimate (used by Preview)
# =====================================================================
function Format-Size {
    param([double]$Bytes)
    if ($Bytes -ge 1GB) { return ('{0:N2} GB' -f ($Bytes / 1GB)) }
    if ($Bytes -lt 1MB) { return ('{0:N0} KB' -f [math]::Ceiling($Bytes / 1KB)) }
    return ('{0:N1} MB' -f ($Bytes / 1MB))
}

# "Rev 1" / "Rev A" / "v1.2" in a game name, as numbers we can compare.
# No revision tag counts as oldest (-1).
function Get-RevisionRank {
    param([string[]]$Tags)
    $rev = -1
    $ver = @()
    foreach ($t in $Tags) {
        if     ($t -match '^Rev (\d+)$')      { $rev = [int]$Matches[1] }
        elseif ($t -match '^Rev ([A-Za-z])$') { $rev = [int][char]$Matches[1].ToUpper() - 64 }
        elseif ($t -match '^v(\d+(\.\d+)*)')  { $ver = @($Matches[1].Split('.') | ForEach-Object { [int]$_ }) }
    }
    return @($rev) + $ver
}

function Compare-Rank {
    param([int[]]$A, [int[]]$B)
    $len = [math]::Max($A.Count, $B.Count)
    for ($i = 0; $i -lt $len; $i++) {
        $x = 0; if ($i -lt $A.Count) { $x = $A[$i] }
        $y = 0; if ($i -lt $B.Count) { $y = $B[$i] }
        if ($x -ne $y) { return ($x - $y) }
    }
    return 0
}

# For DATs without parent/clone info (Redump): the "same game" key igir uses.
# Drops only region, language and revision tags, so "Gran Turismo 2 (USA)
# (Arcade Mode)" and "(Simulation Mode)" stay two games, and every "(Disc N)" counts.
function Get-TitleKey {
    param([string]$Name)
    $regions = 'USA|Europe|Japan|World|Asia|Australia|Brazil|Canada|China|France|Germany|Hong Kong|Italy|Korea|Netherlands|Spain|Sweden|Taiwan|UK|United Kingdom|Russia|Scandinavia|Latin America|Mexico|Portugal|Poland|Greece|Denmark|Finland|Norway|Belgium|Austria|Switzerland|India|South Africa|New Zealand|Argentina|Ireland|Israel|Turkey|Croatia|Czech|Hungary|Unknown'
    $key = $Name
    foreach ($m in [regex]::Matches($Name, '\(([^)]*)\)')) {
        $tag = $m.Groups[1].Value.Trim()
        $isRegion = @($tag -split ',\s*' | Where-Object { $_ -notmatch "^($regions)$" }).Count -eq 0
        $isLang   = $tag -match '^[A-Z][a-z](-[A-Z][a-z]+)?(,[A-Z][a-z](-[A-Z][a-z]+)?)*$'
        $isRev    = $tag -match '^(Rev [0-9A-Z.]+|v\d[\d.]*[a-z]?|Alt( \d+)?|Rerelease|EDC)$'
        if ($isRegion -or $isLang -or $isRev) { $key = $key.Replace($m.Value, '') }
    }
    return (($key -replace '\s+', ' ').Trim())
}

# Works out which games the rules would keep (from the DAT alone, ignoring
# what you own) and adds up their sizes. Returns one object with the totals.
function Get-DatEstimate {
    param(
        [string]$Dat,
        [string[]]$RegionNames,   # as written in game names, in priority order
        [string]$JunkRegex,
        [hashtable]$Found         # game name -> file igir matched (from its report)
    )

    # 1. Read every <game> out of the DAT: name, parent, total ROM size.
    $text = [System.IO.File]::ReadAllText($Dat)
    $best = @{}          # parent/clone family -> best game so far
    $totalInDat = 0
    # No parent/clone info (Redump)? Then, like igir, treat releases with the same
    # title as one game (see Get-TitleKey).
    $hasClones = $text.Contains('cloneof')
    $skipCategories = (Get-NameRules).SkippedCategories

    foreach ($m in [regex]::Matches($text, '<game\s+([^>]*)>(.*?)</game>', 'Singleline')) {
        $totalInDat++
        $attrs = $m.Groups[1].Value
        $nameMatch = [regex]::Match($attrs, '\bname="([^"]*)"')
        if (-not $nameMatch.Success) { continue }
        $name = [System.Net.WebUtility]::HtmlDecode($nameMatch.Groups[1].Value)

        # 2. The rules: not junk, right region.
        if ($name -match $JunkRegex -or $name -match '\[b\d*\]') { continue }
        # Redump marks demo/app/prototype discs by category, not always in the name.
        $category = [regex]::Match($m.Groups[2].Value, '<category>([^<]*)</category>').Groups[1].Value
        # Coverdiscs are magazine demo discs; the cleaner drops them too.
        if ($category -in $skipCategories) { continue }

        $tags = @([regex]::Matches($name, '\(([^)]*)\)') | ForEach-Object { $_.Groups[1].Value.Trim() })
        $regionIdx = 99
        foreach ($tag in $tags) {
            foreach ($piece in $tag.Split(',')) {
                $i = [array]::IndexOf($RegionNames, $piece.Trim())
                if ($i -ge 0 -and $i -lt $regionIdx) { $regionIdx = $i }
            }
        }
        if ($regionIdx -eq 99) { continue }

        $size = [long]0
        foreach ($r in [regex]::Matches($m.Groups[2].Value, '<rom\s[^>]*?\bsize="(\d+)"')) {
            $size += [long]$r.Groups[1].Value
        }

        # 3. One game per parent/clone family: best region first, then newest revision.
        $parent = $name
        $cloneMatch = [regex]::Match($attrs, '\bcloneof="([^"]*)"')
        if ($cloneMatch.Success) { $parent = [System.Net.WebUtility]::HtmlDecode($cloneMatch.Groups[1].Value) }
        elseif (-not $hasClones) { $parent = Get-TitleKey $name }

        $game = [pscustomobject]@{
            Name      = $name
            RegionIdx = $regionIdx
            Rank      = Get-RevisionRank $tags
            RawBytes  = $size
        }
        $current = $best[$parent]
        $better = $false
        if ($null -eq $current) { $better = $true }
        elseif ($game.RegionIdx -ne $current.RegionIdx) { $better = ($game.RegionIdx -lt $current.RegionIdx) }
        else { $better = ((Compare-Rank $game.Rank $current.Rank) -gt 0) }   # ties keep the first listed
        if ($better) { $best[$parent] = $game }
    }

    $chosen = @($best.Values | Sort-Object Name)

    # 4. Which of those do you already have? $Found comes from igir's own report
    #    (game name -> the file igir matched), so renamed games still count.
    $haveCount = 0
    $haveRaw = [long]0; $haveZip = [long]0      # only games whose file size we could read
    $needRaw = [long]0
    foreach ($g in $chosen) {
        if ($Found.ContainsKey($g.Name)) {
            $haveCount++
            $path = $Found[$g.Name]
            if (Test-Path -LiteralPath $path -PathType Leaf) {
                $haveRaw += $g.RawBytes
                $haveZip += (Get-Item -LiteralPath $path).Length
            }
        }
        else {
            $needRaw += $g.RawBytes
        }
    }

    # Zipped size of games you lack = their raw size x the ratio seen in the ones you have.
    $needZip = $null
    if ($haveRaw -gt 0) { $needZip = $needRaw * ($haveZip / $haveRaw) }

    $rawTotal = ($chosen | Measure-Object -Property RawBytes -Sum).Sum
    if (-not $rawTotal) { $rawTotal = 0 }

    # Zipped total = real sizes of what you have + estimate for everything else.
    $zipTotal = $null
    if ($haveRaw -gt 0) { $zipTotal = $haveZip + ($rawTotal - $haveRaw) * ($haveZip / $haveRaw) }

    return [pscustomobject]@{
        GamesInDat = $totalInDat
        Games      = $chosen.Count
        Chosen     = $chosen
        Found      = $Found
        RawBytes   = $rawTotal
        ZipBytes   = $zipTotal       # $null if none of your files matched
        HaveCount  = $haveCount
        NeedCount  = $chosen.Count - $haveCount
        NeedRaw    = $needRaw
        NeedZip    = $needZip
    }
}

# =====================================================================
# THE RULES: tags in a game's name that mean "not what we want"
# =====================================================================
# These are the only lists to edit when a console needs a new rule. They apply
# to every console, and a tag a console's DAT never uses simply does nothing.
# Used by the clean, its end-of-run check, and Clear leftovers.
function Get-NameRules {
    param([string[]]$Region = @('USA', 'WORLD'), [switch]$KeepUnlicensed, [switch]$KeepAftermarket)

    # Modern re-releases that classic torrents usually do not contain. If igir
    # preferred one of these as the "newest", the game would vanish (FireRed).
    $rereleaseTags = @('Switch', 'Limited Run', 'Early Days')

    $junkTags = @('Beta', 'Proto', 'Demo', 'Kiosk', 'Sample', 'Debug', 'Program', 'Test Program')
    if (-not $KeepUnlicensed)  { $junkTags += 'Unl'; $junkTags += 'Pirate' }
    if (-not $KeepAftermarket) { $junkTags += 'Aftermarket' }

    # Region codes as they appear in file names.
    $regionNames = @{ USA = 'USA'; EUR = 'Europe'; JPN = 'Japan'; WORLD = 'World' }
    $nameParts = @()
    foreach ($r in $Region) {
        if ($regionNames.ContainsKey($r.ToUpper())) { $nameParts += $regionNames[$r.ToUpper()] }
        else { $nameParts += $r }
    }

    # A junk word counts anywhere inside a tag: "(Wi-Fi Kiosk)", "(Auto Demo)",
    # "(Possible Proto)", "(Kiosk, GameCube)". Re-release tags must start the tag.
    $junkRegex = '\([^)]*\b(' + ($junkTags -join '|') + ')\b[^)]*\)|\[BIOS\]|\((' + ($rereleaseTags -join '|') + ')[^)]*\)'

    return [pscustomobject]@{
        # The same rule in the form igir wants (/regex/i). igir has its own
        # --no-beta, --no-demo... flags, but they miss tags like Pirate, Wi-Fi
        # Kiosk and Kiosk, GameCube, so igir is given this too: what the clean
        # keeps then matches what Preview and the size estimate count.
        ExcludeRegex   = "/$junkRegex/i"
        NameParts      = $nameParts
        RegionRegex    = '\([^)]*\b(' + ($nameParts -join '|') + ')\b[^)]*\)'
        JunkRegex      = $junkRegex
        # Redump sorts discs into categories; these are dropped (demo discs,
        # magazine coverdiscs, apps, prototypes) even when the name has no tag.
        SkippedCategories = @('Demos', 'Applications', 'Preproduction', 'Coverdiscs')
    }
}

# Games a DAT puts in a skipped category (Redump), by name. Empty for DATs
# without categories (No-Intro). Lets the checks tell "dropped on purpose"
# apart from "missing".
function Get-SkippedByCategory {
    param([string]$Dat)
    $names = @{}
    if (-not $Dat -or -not (Test-Path -LiteralPath $Dat)) { return $names }
    $text = [System.IO.File]::ReadAllText($Dat)
    if (-not $text.Contains('<category>')) { return $names }
    $skip = (Get-NameRules).SkippedCategories
    foreach ($m in [regex]::Matches($text, '<game name="([^"]*)">\s*<category>([^<]*)</category>')) {
        if ($m.Groups[2].Value -in $skip) { $names[[System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value)] = $true }
    }
    return $names
}

# The DAT the cleaner would use for a console (newest file in _dats\<console>).
function Get-ConsoleDat {
    param([string]$Console)
    $dir = Join-Path (Join-Path $Root '_dats') $Console
    if (-not (Test-Path -LiteralPath $dir)) { return $null }
    $f = @(Get-ChildItem -LiteralPath $dir -File | Where-Object { $_.Extension -in '.dat', '.xml' } |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1)
    if ($f.Count -gt 0) { return $f[0].FullName }
    return $null
}

# A name with spaces, punctuation and capitals removed, so "Megaman" and
# "Mega Man" compare equal. With -Title, the (tags) are dropped first.
function Get-SimpleName {
    param([string]$Name, [switch]$Title)
    if ($Title) { $Name = $Name -replace '\s*\(.*$', '' }
    return ($Name -replace '[^A-Za-z0-9]', '').ToLower()
}

# The bare title of a download-style name, for files the DAT doesn't know:
# "3588 - Rhythm Heaven (US)(XenoPhobia)" and "Rhythm Heaven (USA)" both give
# "rhythmheaven". (Scene releases are often trimmed, so their content differs too.)
function Get-LooseTitle {
    param([string]$Name)
    return (Get-SimpleName (($Name -replace '^\d{3,5}\s*-\s*', '') -replace '\s*[\(\[].*$', ''))
}

# A console name must be a plain folder name (gba, psx...). Anything else
# (blank, ".", "..\x", "_clean") could point the raw folder at this whole
# folder or outside it - and move / Clear leftovers would then touch everything.
function Assert-ConsoleName {
    param([string]$Console)
    if ([string]::IsNullOrWhiteSpace($Console) -or $Console -match '[\\/:*?"<>|]' -or $Console -like '_*' -or $Console -like '.*') {
        throw "'$Console' is not a console folder name (like gba or psx). Nothing was changed."
    }
}

# One big .7z / .rar that holds many games: igir has to unpack such an archive
# again for every game it takes out (measured: ~11 s per game for 300 games),
# while a .zip is read directly. These are unpacked once before a clean.
# Returns objects with Path, Games (how many titles inside) and Bytes (unpacked size).
function Get-SolidArchives {
    param([string]$Dir)
    $tar = Join-Path $env:SystemRoot 'System32\tar.exe'
    if (-not (Test-Path -LiteralPath $tar)) { return @() }
    $found = @()
    foreach ($a in @(Get-ChildItem -LiteralPath $Dir -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -in '.7z', '.rar' -and $_.FullName -notlike '*\_unpacked\*' })) {
        $entries = @(& $tar -tvf $a.FullName 2>$null | ForEach-Object {
            if ($_ -match '^\S+\s+\S+\s+\S+\s+\S+\s+(\d+)\s+\S+\s+\S+\s+\S+\s+(.+)$') { [pscustomobject]@{ Size = [long]$Matches[1]; Name = $Matches[2] } } })
        # one game = files sharing a title (a disc's .cue and "(Track N).bin" files count once)
        $titles = @($entries | ForEach-Object { [System.IO.Path]::GetFileNameWithoutExtension($_.Name) -replace '\s*\(Track \d+\)', '' } | Sort-Object -Unique)
        if ($titles.Count -gt 1) {
            $found += [pscustomobject]@{ Path = $a.FullName; Games = $titles.Count; Bytes = [long](($entries | Measure-Object -Property Size -Sum).Sum) }
        }
    }
    return $found
}

# One plain-text report per run: _reports\<console> - <action> - <date time>.txt
function Save-RunReport {
    param([string]$Console, [string]$Action, [System.Collections.Generic.List[string]]$Lines)
    $dir = Join-Path $Root '_reports'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $safe = ($Action -replace '[\\/:*?"<>|]', '-')
    $path = Join-Path $dir ("{0} - {1} - {2}.txt" -f $Console, $safe, (Get-Date).ToString('yyyy-MM-dd HHmmss'))
    [System.IO.File]::WriteAllLines($path, $Lines, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Report saved: $path" -ForegroundColor Green
}

# A numbered game list for the report: rank, name, size, ratings (when known).
function Add-GameList {
    param([System.Collections.Generic.List[string]]$Lines, $Games, [switch]$WithRatings)
    $i = 0
    foreach ($g in $Games) {
        $i++
        $line = '{0,5}. {1}  ({2})' -f $i, $g.Name, (Format-Size $g.Bytes)
        if ($WithRatings) { $line += ('  - {0} ratings, {1:N1}*' -f [math]::Max(0, $g.Count), $g.Rating) }
        $Lines.Add($line)
    }
}

# =====================================================================
# The cleanup itself
# =====================================================================
function Invoke-Clean {
    param(
        [string]$Console,
        [string]$Root,
        [string]$Mode = 'copy',
        [string[]]$Region = @('USA', 'WORLD'),
        [switch]$Extract,
        [switch]$KeepUnlicensed,
        [switch]$KeepAftermarket,
        [switch]$Preview,
        [switch]$Report,
        [int]$Top,
        [switch]$Yes,
        [string]$Dat,
        [string]$Igir
    )

    # ------------------------------------------------------------ paths
    Assert-ConsoleName $Console
    $inputDir  = Join-Path $Root $Console
    $outputDir = Join-Path (Join-Path $Root '_clean') $Console
    $reportDir = Join-Path $Root '_reports'

    if (-not (Test-Path -LiteralPath $inputDir)) {
        # The raw folder is just where downloads go; an empty one is fine (Preview can
        # still predict the size from the DAT before you download anything).
        New-Item -ItemType Directory -Path $inputDir | Out-Null
        Write-Host "Note: the raw folder was missing, so an empty one was made: $inputDir"
    }

    # ------------------------------------------------------------ DAT
    if (-not $Dat) {
        $datDir = Join-Path (Join-Path $Root '_dats') $Console
        if (-not (Test-Path -LiteralPath $datDir)) {
            throw "No DAT folder yet. Create $datDir and put this console's Parent-Clone DAT (.dat or .xml) inside."
        }
        $found = @(Get-ChildItem -LiteralPath $datDir -File |
            Where-Object { $_.Extension -in '.dat', '.xml', '.zip' } |
            Sort-Object LastWriteTime -Descending)
        if ($found.Count -eq 0) {
            throw "No .dat or .xml file in $datDir"
        }
        $Dat = $found[0].FullName
    }
    if (-not (Test-Path -LiteralPath $Dat)) {
        throw "Can't find the DAT: $Dat"
    }
    $datStart = Read-TextStart ([System.IO.File]::OpenRead($Dat)) 1MB
    if ($datStart -notmatch 'cloneof') {
        if ($datStart -match 'redump\.org') {
            Write-Host 'Note: Redump DATs have no parent/clone info; igir works out which discs are the same game from their names.'
        }
        else {
            Write-Warning "This DAT has no parent/clone info, so igir has to guess which releases are the same game. For No-Intro consoles, get the P/C XML version instead ($(Get-Hint getdat))."
        }
    }

    # ------------------------------------------------------------ igir
    if (-not $Igir) {
        $local = Join-Path $Root 'igir.exe'
        if (Test-Path -LiteralPath $local) {
            $Igir = $local
        }
        elseif (Get-Command igir -ErrorAction SilentlyContinue) {
            $Igir = 'igir'
        }
        else {
            throw "Can't find igir. $(Get-Hint igir -Capital) to download it (or put igir.exe in $Root)."
        }
    }

    # ------------------------------------------------------------ the rules
    $regionList = ($Region -join ',')

    # The name rules live in Get-NameRules (one place for every console).
    $rules = Get-NameRules -Region $Region -KeepUnlicensed:$KeepUnlicensed -KeepAftermarket:$KeepAftermarket
    $excludeRegex = $rules.ExcludeRegex

    $filters = @(
        '--filter-region', $regionList,
        '--filter-regex-exclude', $excludeRegex,
        '--no-bios', '--no-beta', '--no-demo', '--no-sample',
        '--no-prototype', '--no-debug', '--no-program', '--no-bad'
    )
    if (-not $KeepUnlicensed)  { $filters += '--no-unlicensed' }
    if (-not $KeepAftermarket) { $filters += '--no-aftermarket' }
    # Redump DATs sort discs into categories; drop "Coverdiscs" (magazine demo discs).
    # Only when the DAT has categories: on DATs without them (No-Intro) this
    # filter would drop every game.
    if ($datStart -match '<category>') { $filters += @('--filter-category-regex', '/^(?!Coverdiscs$)/') }

    $picks = @('--single', '--prefer-region', $regionList, '--prefer-revision', 'newer')

    # (the top-N bookkeeping file in the raw folder is ours, not a ROM)
    $filters += @('--input-exclude', (Join-Path $inputDir $TopKeptFile))
    $common = @('--dat', $Dat, '--input', $inputDir) + $filters + $picks

    # Names as they appear in file names, for the checks at the end.
    $nameParts   = $rules.NameParts
    $regionRegex = $rules.RegionRegex
    $junkRegex   = $rules.JunkRegex

    Write-Host ''
    Write-Host "Console:  $Console"
    Write-Host "Raw:      $inputDir"
    Write-Host "DAT:      $Dat"
    Write-Host "Region:   $regionList (newest revision of each game)"

    # ============================================================ PREVIEW
    if ($Preview) {
        # igir's own CSV tells us what matched; it is a temp file, deleted right after.
        $csv = Join-Path ([System.IO.Path]::GetTempPath()) "romclean-$Console-preview.csv"
        if ($Report) { Write-Host 'Preview:  read-only; a report will be saved in _reports' }
        else { Write-Host 'Preview:  read-only' }
        Write-Host ''

        $solidPreview = @(Get-SolidArchives $inputDir)
        foreach ($a in $solidPreview) {
            Write-Host ("Note: {0} holds {1} games in one {2}. A clean will unpack it once first (needs about {3}), because igir would otherwise unpack it again for every game." -f (Split-Path $a.Path -Leaf), $a.Games, [System.IO.Path]::GetExtension($a.Path), (Format-Size $a.Bytes)) -ForegroundColor Yellow
        }
        & $Igir report @common --report-output $csv
        if ($LASTEXITCODE -ne 0) { throw "igir report failed (exit code $LASTEXITCODE)" }

        $rows = @(Import-Csv -LiteralPath $csv)
        Remove-Item -LiteralPath $csv -Force
        $foundCount  = @($rows | Where-Object { $_.Status -eq 'FOUND' }).Count
        $unusedCount = @($rows | Where-Object { $_.Status -eq 'UNUSED' }).Count

        # Normal-looking games for the chosen region that the DAT lists but your files lack.
        $gap = @($rows | Where-Object {
            $_.Status -eq 'MISSING' -and
            $_.'Game Name' -match $regionRegex -and
            $_.'Game Name' -notmatch $junkRegex -and
            $_.'Retail Release' -eq 'True' -and
            $_.BIOS -eq 'False' -and
            $_.Beta -eq 'False' -and
            $_.Demo -eq 'False' -and
            $_.Prototype -eq 'False' -and
            $_.Bad -eq 'False'
        })

        Write-Host ''
        Write-Host "Games found in your files:        $foundCount"
        Write-Host "Files igir could not match (ok):  $unusedCount"
        Write-Host "Normal-looking games not in your files: $($gap.Count)"
        if ($Top -gt 0 -and $gap.Count -gt 0) {
            # Only the gaps inside your top N matter; they're listed further down.
            Write-Host "  (not listed: you keep only the top $Top; the ones among those are shown below)"
        }
        elseif ($gap.Count -gt 0) {
            Write-Host ''
            Write-Host 'These are in the DAT but not in your download. If one is a game you expected, check it by hand:'
            $gap | Select-Object -First 25 | ForEach-Object { Write-Host "  $($_.'Game Name')" }
            if ($gap.Count -gt 25) { Write-Host "  ...and $($gap.Count - 25) more (turn on Save reports to get the full list)" }
        }
        # ---- How much space would the full clean set take? (from the DAT)
        try {
            $foundFiles = @{}
            $rows | Where-Object { $_.Status -eq 'FOUND' } | ForEach-Object { $foundFiles[$_.'Game Name'] = $_.'ROM Files' }
            $est = Get-DatEstimate -Dat $Dat -RegionNames $nameParts -JunkRegex $junkRegex -Found $foundFiles

            Write-Host ''
            Write-Host '---------------------------------------------'
            Write-Host 'How much space would the full clean set take?'
            Write-Host "(every game the DAT lists that passes your rules, whether or not you have it)"
            Write-Host ''
            Write-Host "Games in the DAT:                  $($est.GamesInDat)"
            Write-Host "Games in the clean set:            $($est.Games)"
            Write-Host "  you already have:                $($est.HaveCount)"
            Write-Host "  you do not have:                 $($est.NeedCount)"
            Write-Host ''
            Write-Host ("Unzipped (plain ROM files):        {0}   (exact, from the DAT)" -f (Format-Size $est.RawBytes))
            if ($null -ne $est.ZipBytes) {
                if ($est.NeedCount -eq 0) {
                    Write-Host ("Zipped (like your download):       {0}   (the real size of your files)" -f (Format-Size $est.ZipBytes))
                }
                else {
                    Write-Host ("Zipped (like your download):       about {0}   (your real file sizes + an estimate for the rest)" -f (Format-Size $est.ZipBytes))
                }
            }
            else {
                Write-Host 'Zipped (like your download):       n/a - none of your files matched, so nothing to base an estimate on'
            }

            if ($est.NeedCount -gt 0) {
                Write-Host ''
                if ($null -ne $est.NeedZip) {
                    Write-Host ("The {0} games you do not have would add about {1} zipped ({2} unzipped)." -f $est.NeedCount, (Format-Size $est.NeedZip), (Format-Size $est.NeedRaw))
                }
                else {
                    Write-Host ("The {0} games you do not have would add {1} unzipped." -f $est.NeedCount, (Format-Size $est.NeedRaw))
                }
            }
            $topSel = $null
            if ($Top -gt 0) { $topSel = Show-TopNEstimate -Est $est -Top $Top }   # prints, and keeps the selection for the report

            # Which of the top N (across the whole DAT, as Get from torrent picks
            # them) you don't have yet.
            if ($Top -gt 0) {
                $wide = Get-TopNSelection -Est ([pscustomobject]@{ Chosen = $est.Chosen; Found = @{}; ZipBytes = $null; RawBytes = $null }) -Top $Top
                if ($wide) {
                    $topMissing = @($est.Chosen | Where-Object { $wide.KeepKeys.ContainsKey([RomCleanerRank]::MatchKey($_.Name)) -and -not $est.Found.ContainsKey($_.Name) })
                    Write-Host ''
                    if ($topMissing.Count -eq 0) { Write-Host "You have every one of the top $Top most popular." -ForegroundColor Green }
                    else {
                        Write-Host "Of the top $Top most popular, not in your files ($($topMissing.Count)) - 1) Get from torrent can fetch them:" -ForegroundColor Yellow
                        $topMissing | Select-Object -First 25 | ForEach-Object { Write-Host "  $($_.Name)" }
                        if ($topMissing.Count -gt 25) { Write-Host "  ...and $($topMissing.Count - 25) more" }
                    }
                }
            }

            if ($Report) {
                # ---- the one report for this Preview
                $r = New-Object System.Collections.Generic.List[string]
                $r.Add('ROM Cleaner report - PREVIEW (nothing was changed)')
                $r.Add('=' * 60)
                $r.Add("Date:      $((Get-Date).ToString('yyyy-MM-dd HH:mm'))")
                $r.Add("Console:   $Console")
                $r.Add("DAT:       $(Split-Path $Dat -Leaf)")
                $r.Add("Raw:       $inputDir")
                $r.Add("Region:    $regionList (newest revision of each game)")
                if ($Top -gt 0) { $r.Add("Keep only: the $Top most popular (LaunchBox ratings)") }
                $r.Add('')
                $r.Add('SUMMARY')
                $r.Add("  Games in the clean set (from the DAT): $($est.Games)")
                $r.Add("  You have:                              $($est.HaveCount)")
                $r.Add("  Not in your files:                     $($est.NeedCount)")
                $r.Add("  Files igir could not use:              $unusedCount")
                $r.Add("  Whole clean set, unzipped:             $(Format-Size $est.RawBytes)")
                if ($null -ne $est.ZipBytes) { $r.Add("  Whole clean set, zipped (about):       $(Format-Size $est.ZipBytes)") }
                if ($topSel) { $r.Add(("  Top {0} only:                           {1} unzipped{2}" -f $topSel.Keep.Count, (Format-Size $topSel.KeepRaw), $(if ($topSel.KeepZip -gt 0) { ", about $(Format-Size $topSel.KeepZip) zipped" } else { '' }))) }
                foreach ($a in $solidPreview) { $r.Add(("  Note: {0} holds {1} games in one archive; a clean unpacks it once ({2})." -f (Split-Path $a.Path -Leaf), $a.Games, (Format-Size $a.Bytes))) }
                $r.Add('')

                # Which games would go to _clean, each with its size (your real zip size when you have it).
                $sizeOf = {
                    param($c)
                    if ($est.Found.ContainsKey($c.Name) -and (Test-Path -LiteralPath $est.Found[$c.Name] -PathType Leaf)) { (Get-Item -LiteralPath $est.Found[$c.Name]).Length }
                    else { $c.RawBytes }
                }
                if ($topSel) {
                    $list = @($topSel.Keep | ForEach-Object { [pscustomobject]@{ Name = $_.Name; Bytes = [long]$(if ($_.Zip -gt 0) { $_.Zip } else { $_.Raw }); Count = $_.Count; Rating = $_.Rating } })
                    $what = 'in order of popularity'
                    if (-not $topSel.OwnedOnly) { $what += '; you have none of them yet' }
                    $r.Add("GAMES THAT WOULD GO TO _clean ($($list.Count), $what)")
                    Add-GameList -Lines $r -Games $list -WithRatings
                }
                else {
                    $owned = @($est.Chosen | Where-Object { $est.Found.ContainsKey($_.Name) })
                    $pool = $owned; $what = 'the ones you have'
                    if ($owned.Count -eq 0) { $pool = @($est.Chosen); $what = 'you have none of them yet' }
                    $list = @($pool | Sort-Object Name | ForEach-Object { [pscustomobject]@{ Name = $_.Name; Bytes = [long](& $sizeOf $_) } })
                    $r.Add("GAMES THAT WOULD GO TO _clean ($($list.Count), $what)")
                    Add-GameList -Lines $r -Games $list
                }
                $missing = @($est.Chosen | Where-Object { -not $est.Found.ContainsKey($_.Name) })
                if ($est.HaveCount -gt 0 -and $missing.Count -gt 0) {
                    $r.Add('')
                    $r.Add("IN THE CLEAN SET BUT NOT IN YOUR FILES ($($missing.Count))")
                    $missing | Sort-Object Name | ForEach-Object { $r.Add("  $($_.Name)  ($(Format-Size $_.RawBytes) unzipped)") }
                }
                Write-Host ''
                Save-RunReport -Console $Console -Action 'Preview' -Lines $r
            }
        }
        catch {
            Write-Warning "Could not work out the size estimate: $($_.Exception.Message)"
        }

        Write-Host ''
        Write-Host 'Nothing was copied or moved.'
        return
    }

    # ============================================================ REAL RUN
    $cmds = @($Mode)
    if ($Extract) {
        if ($Mode -eq 'link') { Write-Warning 'Unzip is ignored in link mode (links cannot be unzipped).' }
        else { $cmds += 'extract' }
    }
    else {
        # Is the raw download mostly archives (cartridge systems), or loose files / disc
        # images (CHD, ISO...)? Only archives get the zip step; zipping disc images is wrong.
        $rawFiles = @(Get-ChildItem -LiteralPath $inputDir -Recurse -File)
        $archives = @($rawFiles | Where-Object { $_.Extension -in '.zip', '.7z' }).Count
        $mostlyArchives = ($rawFiles.Count -gt 0 -and $archives -gt ($rawFiles.Count / 2))

        if ($mostlyArchives -and $Mode -eq 'link') {
            Write-Warning 'Link mode cannot rewrite zips, so a game whose zip is named differently from the DAT (for example "Megaman" vs "Mega Man") is skipped. Use copy or move to include those.'
        }
        elseif ($mostlyArchives) {
            # Without this, igir skips any zip whose inside name differs from the DAT's name.
            $cmds += 'zip'
        }
    }
    $cmds += 'test'

    # When unzipping, put every game's files straight in the console folder
    # (no per-game subfolder), the layout EmuDeck and its Compression Tool expect.
    $layout = @()
    if ($cmds -contains 'extract') { $layout = @('--dir-game-subdir', 'never') }

    # ---- Big multi-game .7z/.rar archives get unpacked once (just before igir runs).
    $solid = @(Get-SolidArchives $inputDir)
    $unpackBytes = [long](($solid | Measure-Object -Property Bytes -Sum).Sum)
    foreach ($a in $solid) {
        Write-Host ("Note: {0} holds {1} games in one {2}; it will be unpacked once first ({3})." -f (Split-Path $a.Path -Leaf), $a.Games, [System.IO.Path]::GetExtension($a.Path), (Format-Size $a.Bytes))
    }

    # ---- Keep only the most popular: decide BEFORE cleaning, so only those
    # games get copied / moved / unzipped (the rest stay in the raw folder).
    $runTopSel = $null
    $spaceLine = $null
    $topKeys = $null
    $topDat = $null
    if ($Top -gt 0) {
        Write-Host "Keep only the $Top most popular: checking which games you have..."
        $tmpCsv = Join-Path ([System.IO.Path]::GetTempPath()) ("romclean-$Console-top.csv")
        & $Igir report @common --report-output $tmpCsv *> $null
        $found = @{}
        if (Test-Path -LiteralPath $tmpCsv) {
            Import-Csv -LiteralPath $tmpCsv | Where-Object { $_.Status -eq 'FOUND' } | ForEach-Object { $found[$_.'Game Name'] = $_.'ROM Files' }
            Remove-Item -LiteralPath $tmpCsv -Force
        }
        $topEst = Get-DatEstimate -Dat $Dat -RegionNames $nameParts -JunkRegex $junkRegex -Found $found
        $sel = $null
        if ($found.Count -gt 0) { $sel = Get-TopNSelection -Est $topEst -Top $Top }
        else { Write-Host '  none of your files matched this DAT, so there is nothing to rank.' }
        if ($sel) {
            Write-TopNSummary -Sel $sel -Top $Top
            $runTopSel = $sel
            $topKeys = $sel.KeepKeys
            $topDat = New-TopNDat -Dat $Dat -Keys $topKeys
            $common = @('--dat', $topDat, '--input', $inputDir) + $filters + $picks
        }
        else {
            Write-Warning "Keep top $Top skipped; cleaning every game instead."
        }
        Write-Host ''
    }

    $modeText = $Mode
    if ($cmds -contains 'extract') { $modeText = "$Mode + unzip" }
    Write-Host "Mode:     $modeText"
    Write-Host "Output:   $outputDir"
    Write-Host ''

    # ---- Enough free space? Move and link need almost none (same drive).
    $need = [long]0; $why = ''
    try {
        if ($cmds -contains 'extract') {
            $spaceDat = $Dat
            if ($topDat) { $spaceDat = $topDat }
            $need = (Get-DatEstimate -Dat $spaceDat -RegionNames $nameParts -JunkRegex $junkRegex -Found @{}).RawBytes
            $why = 'at most the unzipped size of the whole clean set'
        }
        elseif ($Mode -eq 'copy' -and $runTopSel -and $runTopSel.KeepZip -gt 0) {
            $need = [long]$runTopSel.KeepZip
            $why = "about the size of the top $Top in your download"
        }
        elseif ($Mode -eq 'copy') {
            $need = (Get-ChildItem -LiteralPath $inputDir -Recurse -File | Measure-Object -Property Length -Sum).Sum
            $why = 'at most the size of your raw download'
        }
    } catch { $need = 0 }
    if ($unpackBytes -gt 0) {
        $need += $unpackBytes
        $why += ', plus unpacking the big archive'
    }
    if ($need -gt 0) {
        $free = (New-Object System.IO.DriveInfo ([System.IO.Path]::GetPathRoot($outputDir))).AvailableFreeSpace
        $spaceLine = ("needs {0} ({1}); {2} free" -f (Format-Size $need), $why, (Format-Size $free))
        Write-Host "Space:    $spaceLine"
        if ($need -gt $free) {
            Write-Host 'That may not fit on this drive. If it runs out halfway, igir stops and _clean is left half done.' -ForegroundColor Yellow
            Write-Host 'Move mode (or freeing space first) avoids this.' -ForegroundColor Yellow
            $answer = (Read-Host 'Start anyway? (y/N)').Trim()
            if ($answer -notmatch '^[Yy]') { if ($topDat) { Remove-Item -LiteralPath $topDat -Force -ErrorAction SilentlyContinue }; Write-Host 'Cancelled. Nothing was changed.'; return }
        }
        Write-Host ''
    }

    if ($Mode -eq 'move' -and -not $Yes) {
        Write-Host 'MOVE mode takes the chosen games out of the raw folder.' -ForegroundColor Yellow
        Write-Host 'If this folder is still seeding in a torrent client, remove the torrent first (keep the files),'
        Write-Host 'or the client may try to download the moved files again.'
        $answer = (Read-Host 'Are you sure? (y/N)').Trim()
        if ($answer -notmatch '^[Yy]') {
            if ($topDat) { Remove-Item -LiteralPath $topDat -Force -ErrorAction SilentlyContinue }
            Write-Host 'Cancelled. Nothing was changed.'
            return
        }
    }

    New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
    $unpackDir = Join-Path $inputDir '_unpacked'
    $exclude = @()
    foreach ($a in $solid) {
        $to = Join-Path $unpackDir ([System.IO.Path]::GetFileNameWithoutExtension($a.Path))
        New-Item -ItemType Directory -Force -Path $to | Out-Null
        Write-Host "Unpacking $(Split-Path $a.Path -Leaf) once..."
        & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $a.Path -C $to
        if ($LASTEXITCODE -ne 0) { throw "Could not unpack $($a.Path)." }
        $exclude += @('--input-exclude', $a.Path)     # igir reads the unpacked files instead
    }
    & $Igir @cmds @common @exclude @layout --output $outputDir
    $igirExit = $LASTEXITCODE
    if ($topDat) { Remove-Item -LiteralPath $topDat -Force -ErrorAction SilentlyContinue }
    if ($igirExit -ne 0) { throw "igir failed (exit code $igirExit). See the messages above." }
    # A move can empty the raw folder; keep it (setup's folder layout stays intact).
    if (-not (Test-Path -LiteralPath $inputDir)) { New-Item -ItemType Directory -Path $inputDir | Out-Null }
    # Remember which titles made the top N, so the games left out on purpose
    # are not reported as missing (here and in Clear leftovers).
    $topFile = Join-Path $inputDir $TopKeptFile
    if ($topKeys) { [System.IO.File]::WriteAllLines($topFile, [string[]]@($topKeys.Keys)) }
    elseif (Test-Path -LiteralPath $topFile) { Remove-Item -LiteralPath $topFile -Force }

    # ============================================================ CHECKS
    $outFiles = @(Get-ChildItem -LiteralPath $outputDir -Recurse -File)
    $outBytes = ($outFiles | Measure-Object -Property Length -Sum).Sum
    if (-not $outBytes) { $outBytes = 0 }

    # Compare names ignoring spaces, punctuation and capitals, because the clean
    # files carry the DAT's names ("Mega Man") and the raw ones may not ("Megaman").
    $keptNames  = @{}
    $keptTitles = @{}
    foreach ($f in $outFiles) {
        $keptNames[(Get-SimpleName $f.BaseName)] = $true
        $keptTitles[(Get-SimpleName $f.BaseName -Title)] = $true
    }

    # Right-region files still in the raw folder that were not kept
    # (discs dropped on purpose by their Redump category don't count).
    $byCategory = Get-SkippedByCategory $Dat
    $left = @(Get-ChildItem -LiteralPath $inputDir -Recurse -File |
        Where-Object {
            $_.Name -match $regionRegex -and
            $_.Name -notmatch $junkRegex -and
            -not $byCategory.ContainsKey($_.BaseName) -and
            (-not $topKeys -or $topKeys.ContainsKey([RomCleanerRank]::MatchKey($_.BaseName))) -and
            -not $keptNames.ContainsKey((Get-SimpleName $_.BaseName))
        })

    # Suspects: games where NOTHING of that title was kept (the FireRed case).
    $suspects = @($left | Where-Object {
        -not $keptTitles.ContainsKey((Get-SimpleName $_.BaseName -Title))
    })

    $leftNote = ''
    $moreNote = '(turn on Save reports to get the full list)'
    if ($Report) { $moreNote = '(full list in the report)' }

    Write-Host ''
    Write-Host '---------------------------------------------'
    Write-Host "Clean files:  $($outFiles.Count)  ($([math]::Round($outBytes / 1MB, 1)) MB)  in $outputDir"
    Write-Host "Left behind (right region, not kept): $($left.Count)$leftNote"
    if ($suspects.Count -eq 0) {
        Write-Host 'Games with NO version kept: 0   (looks good)' -ForegroundColor Green
    }
    else {
        Write-Host "Games with NO version kept: $($suspects.Count)   <- look at these before deleting anything" -ForegroundColor Yellow
        $suspects | Select-Object -First 25 | ForEach-Object { Write-Host "  $($_.Name)" }
        if ($suspects.Count -gt 25) { Write-Host "  ...and $($suspects.Count - 25) more $moreNote" }
    }
    Write-Host ''
    Write-Host 'Left-behind files are normally older revisions of games you did keep.'
    if ($Mode -eq 'move') {
        Write-Host "After you are happy, the rest of $inputDir can be deleted."
    }

    if ($cmds -contains 'extract') { $null = Update-M3u $outputDir }

    if ($Report) {
        # ---- the one report for this clean
        $r = New-Object System.Collections.Generic.List[string]
        $r.Add("ROM Cleaner report - CLEAN ($modeText)")
        $r.Add('=' * 60)
        $r.Add("Date:      $((Get-Date).ToString('yyyy-MM-dd HH:mm'))")
        $r.Add("Console:   $Console")
        $r.Add("DAT:       $(Split-Path $Dat -Leaf)")
        $r.Add("Raw:       $inputDir")
        $r.Add("Clean:     $outputDir")
        $r.Add("Region:    $regionList (newest revision of each game)")
        if ($Top -gt 0) { $r.Add("Keep only: the $Top most popular (LaunchBox ratings)") }
        $r.Add('')
        $r.Add('SUMMARY')
        if ($spaceLine) { $r.Add("  Space before the clean:      $spaceLine") }
        foreach ($a in $solid) { $r.Add(("  Unpacked once first:         {0} ({1} games, {2})" -f (Split-Path $a.Path -Leaf), $a.Games, (Format-Size $a.Bytes))) }
        $r.Add("  Files now in _clean:         $($outFiles.Count)  ($(Format-Size $outBytes))")
        $r.Add("  Left behind (right region):  $($left.Count)")
        $r.Add("  Games with NO version kept:  $($suspects.Count)")
        $r.Add('')

        # The games that went to _clean (a disc's .cue + .bin files count as one entry).
        $groups = @($outFiles | Group-Object { $_.BaseName -replace '\s*\(Track \d+\)', '' } | ForEach-Object {
            [pscustomobject]@{ Name = $_.Name; Bytes = [long](($_.Group | Measure-Object -Property Length -Sum).Sum); Count = -1; Rating = 0 } })
        if ($runTopSel) {
            $rank = @{}; $i = 0
            foreach ($g in $runTopSel.Ranked) { $i++; $rank[$g.Key] = @($i, $g.Count, $g.Rating) }
            foreach ($g in $groups) {
                $k = [RomCleanerRank]::MatchKey($g.Name)
                if ($rank.ContainsKey($k)) { $g.Count = $rank[$k][1]; $g.Rating = $rank[$k][2]; $g | Add-Member -NotePropertyName Rank -NotePropertyValue $rank[$k][0] }
                else { $g | Add-Member -NotePropertyName Rank -NotePropertyValue 99999 }
            }
            $r.Add("GAMES THAT WENT TO _clean ($($groups.Count), in order of popularity)")
            Add-GameList -Lines $r -Games @($groups | Sort-Object Rank, Name) -WithRatings
        }
        else {
            $r.Add("GAMES THAT WENT TO _clean ($($groups.Count))")
            Add-GameList -Lines $r -Games @($groups | Sort-Object Name)
        }
        if ($suspects.Count -gt 0) {
            $r.Add('')
            $r.Add("GAMES WITH NO VERSION KEPT ($($suspects.Count)) - look at these before deleting anything")
            $suspects | Sort-Object Name | ForEach-Object { $r.Add("  $($_.Name)") }
        }
        if ($left.Count -gt 0) {
            $r.Add('')
            $r.Add("LEFT BEHIND IN THE RAW FOLDER ($($left.Count)) - normally older revisions of games you kept")
            $left | Sort-Object Name | ForEach-Object { $r.Add("  $($_.Name)") }
        }
        Write-Host ''
        Save-RunReport -Console $Console -Action "Clean ($modeText)" -Lines $r
    }

    # The unpacked copy was only for igir; the archive itself still has everything.
    if ($solid.Count -gt 0 -and (Test-Path -LiteralPath $unpackDir)) {
        Remove-Item -LiteralPath $unpackDir -Recurse -Force
        Write-Host 'Removed the temporary _unpacked folder.'
    }
}

# =====================================================================
# Get DATs: open the right page, wait for the download, file it
# =====================================================================
# DAT-o-MATIC does not want scripted downloads (its page has a bot trap), so
# the clicks on that page stay with you. Everything around them is automatic.
Add-Type -AssemblyName System.IO.Compression.FileSystem

# What the DAT's own header must say, e.g. "Nintendo - Nintendo 3DS (Decrypted) (Parent-Clone)".
function Get-ExpectedDatName {
    param([hashtable]$Source)
    $n = $Source.Name
    if ($Source.Variant) { $n += " ($($Source.Variant))" }
    return "$n (Parent-Clone)"
}

# The <name> inside a DAT's header, from the start of its text.
function Get-HeaderFromText {
    param([string]$Text)
    $m = [regex]::Match($Text, '<header>[\s\S]*?<name>([^<]*)</name>')
    if ($m.Success) { return [System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value) }
    return $null
}

function Read-TextStart {
    param([System.IO.Stream]$Stream, [int]$Chars = 4096)
    $reader = New-Object System.IO.StreamReader($Stream)
    try {
        $buf = New-Object char[] $Chars
        $len = $reader.Read($buf, 0, $buf.Length)
        if ($len -le 0) { return '' }
        return (-join $buf[0..($len - 1)])
    }
    finally { $reader.Close() }
}

# The <name> inside a DAT file's header (only reads the start of the file).
function Get-DatHeaderName {
    param([string]$Path)
    return (Get-HeaderFromText (Read-TextStart ([System.IO.File]::OpenRead($Path))))
}

# What a file really is, from its first bytes (browsers sometimes save the
# DAT zip with a wrong name such as index.php): zip, dat, html or other.
function Get-FileKind {
    param([string]$Path)
    $fs = [System.IO.File]::OpenRead($Path)
    try {
        $buf = New-Object byte[] 512
        $len = $fs.Read($buf, 0, $buf.Length)
    }
    finally { $fs.Close() }
    if ($len -ge 4 -and $buf[0] -eq 0x50 -and $buf[1] -eq 0x4B -and $buf[2] -eq 3 -and $buf[3] -eq 4) { return 'zip' }
    $text = [System.Text.Encoding]::UTF8.GetString($buf, 0, [math]::Max(0, $len))
    if ($text -match '<datafile|<header>') { return 'dat' }
    if ($text -match '(?i)<!doctype html|<html') { return 'html' }
    return 'other'
}

# Every DAT in a downloaded file (a zip of DATs, or a single .dat/.xml):
# objects with Name (file name) and Header (the name inside it).
function Get-PackDats {
    param([string]$Path)
    $kind = Get-FileKind $Path
    if ($kind -eq 'dat') {
        $header = Get-DatHeaderName $Path
        $leaf = Split-Path $Path -Leaf
        if ($leaf -notmatch '\.(dat|xml)$') { $leaf = "$header.dat" }   # e.g. saved as index.php
        return @([pscustomobject]@{ Name = $leaf; Header = $header })
    }
    if ($kind -ne 'zip') { return @() }
    $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $list = @()
        foreach ($e in $zip.Entries) {
            if ($e.Name -match '\.(dat|xml)$') {
                $list += [pscustomobject]@{ Name = $e.FullName; Header = (Get-HeaderFromText (Read-TextStart $e.Open())) }
            }
        }
        return $list
    }
    finally { $zip.Dispose() }
}

# Full text of one DAT inside a downloaded file.
function Read-PackDat {
    param([string]$Path, [string]$Name)
    if ((Get-FileKind $Path) -ne 'zip') { return [System.IO.File]::ReadAllText($Path) }
    $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $reader = New-Object System.IO.StreamReader($zip.GetEntry($Name).Open())
        try { return $reader.ReadToEnd() } finally { $reader.Close() }
    }
    finally { $zip.Dispose() }
}

# Puts one DAT from a downloaded file into _dats\<console>. Says what it did.
function Save-PackDat {
    param([string]$Path, [string]$Name, [string]$Console)
    $datDir = Join-Path (Join-Path $Root '_dats') $Console
    $leaf   = Split-Path $Name -Leaf
    $target = Join-Path $datDir $leaf
    if (Test-Path -LiteralPath $target) { return 'already current' }

    $before = @()
    if (Test-Path -LiteralPath $datDir) {
        $before = @(Get-ChildItem -LiteralPath $datDir -File | Where-Object { $_.Extension -in '.dat', '.xml', '.zip' })
    }
    New-Item -ItemType Directory -Force -Path $datDir | Out-Null
    if ((Get-FileKind $Path) -eq 'zip') {
        $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
        try { [System.IO.Compression.ZipFileExtensions]::ExtractToFile($zip.GetEntry($Name), $target) }
        finally { $zip.Dispose() }
    }
    else {
        Copy-Item -LiteralPath $Path -Destination $target
    }
    # The cleaner uses the newest file in the folder, so stamp this one now.
    (Get-Item -LiteralPath $target).LastWriteTime = Get-Date

    if ($before.Count -eq 0) { return 'new' }
    return "updated (older one kept: $(($before | ForEach-Object { $_.Name }) -join ', '))"
}

function Get-DownloadsFolder {
    $path = $null
    try { $path = (New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path } catch { }
    if (-not $path) { $path = Join-Path $env:USERPROFILE 'Downloads' }
    return $path
}

# ---- Window helpers: close the DAT-o-MATIC tab we opened, bring this window back.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -TypeDefinition @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class RomCleanerWin {
    public delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc cb, IntPtr l);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);

    public static string Title(IntPtr h) { var sb = new StringBuilder(512); GetWindowText(h, sb, 512); return sb.ToString(); }

    // First visible top-level window whose title starts with the given text.
    public static IntPtr FindByTitleStart(string start) {
        IntPtr found = IntPtr.Zero;
        EnumWindows((h, l) => {
            if (IsWindowVisible(h) && Title(h).StartsWith(start, StringComparison.OrdinalIgnoreCase)) { found = h; return false; }
            return true;
        }, IntPtr.Zero);
        return found;
    }

    // Bring a window to the front. The quick Alt tap lets Windows allow the switch.
    public static bool Focus(IntPtr h) {
        if (h == IntPtr.Zero) return false;
        if (IsIconic(h)) ShowWindow(h, 9);
        keybd_event(0x12, 0, 0, UIntPtr.Zero);
        keybd_event(0x12, 0, 2, UIntPtr.Zero);
        SetForegroundWindow(h);
        return GetForegroundWindow() == h;
    }
}
"@

# Closes the DAT-o-MATIC browser tab (Ctrl+W on the window showing it), but only
# after checking that window really is in front, so the keys never go elsewhere.
function Close-DatomaticTab {
    try {
        $w = [RomCleanerWin]::FindByTitleStart('DAT-o-MATIC')
        if ($w -eq [IntPtr]::Zero) {
            Write-Host '(Could not find the DAT-o-MATIC tab to close - close it yourself if it is still open.)'
            return
        }
        if ([RomCleanerWin]::Focus($w)) {
            Start-Sleep -Milliseconds 300
            if ([RomCleanerWin]::Title([RomCleanerWin]::GetForegroundWindow()) -like 'DAT-o-MATIC*') {
                [System.Windows.Forms.SendKeys]::SendWait('^w')
                Start-Sleep -Milliseconds 300
                Write-Host 'Closed the DAT-o-MATIC tab.'
                return
            }
        }
        Write-Host '(Could not switch to the DAT-o-MATIC tab to close it - close it yourself.)'
    }
    catch { }
}

# Brings this cmd window back to the front (works in the classic console and in Windows Terminal).
function Set-ConsoleFocus {
    try {
        $old = $Host.UI.RawUI.WindowTitle
        $tag = "ROM Cleaner $PID"
        $Host.UI.RawUI.WindowTitle = $tag
        Start-Sleep -Milliseconds 300
        $null = [RomCleanerWin]::Focus([RomCleanerWin]::FindByTitleStart($tag))
        $Host.UI.RawUI.WindowTitle = $old
    }
    catch { }
}

function Clear-KeyBuffer {
    try { while ([Console]::KeyAvailable) { $null = [Console]::ReadKey($true) } } catch { }
}

# True when Esc was pressed (the "stop waiting" key). No real console (input
# redirected): never. The GUI replaces this with its Stop button.
function Test-EscapePressed {
    try { return ([Console]::KeyAvailable -and [Console]::ReadKey($true).Key -eq 'Escape') } catch { return $false }
}

# Waits for a download that $Accept says yes to. Looks at the last hour of
# Downloads first (in case you already downloaded it); only then opens the page.
# $Accept gets the file and returns $true once it has dealt with it.
# Returns $true if something was accepted.
function Wait-ForDownload {
    param([string]$Url, [string[]]$Steps, [scriptblock]$Accept)

    $downloads = Get-DownloadsFolder
    $since     = (Get-Date).AddHours(-1)
    $seen      = @{}
    $giveUp    = (Get-Date).AddMinutes(10)
    $firstPass = $true
    $opened    = $false
    Clear-KeyBuffer   # leftover key presses (e.g. an earlier Esc) must not count

    while ((Get-Date) -lt $giveUp) {
        if (-not $firstPass -and -not $opened) {
            Write-Host 'Opening the DAT-o-MATIC page in your browser. On that page:'
            $Steps | ForEach-Object { Write-Host "  $_" }
            Write-Host ''
            Write-Host "Waiting for it to land in $downloads ..."
            Write-Host "($(Get-Hint stop) to stop waiting)"
            Start-Process $Url
            $opened = $true
        }

        if (Test-EscapePressed) {
            Clear-KeyBuffer
            Write-Host 'Stopped waiting. Nothing was changed.'
            return $false
        }

        $new = @(Get-ChildItem -LiteralPath $downloads -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -notin '.crdownload', '.part', '.partial', '.tmp', '.download' -and $_.LastWriteTime -ge $since -and -not $seen.ContainsKey($_.FullName) })

        foreach ($dl in $new) {
            # Wait until the browser has finished writing it.
            $size = -1
            while ($size -ne (Get-Item -LiteralPath $dl.FullName).Length) {
                $size = (Get-Item -LiteralPath $dl.FullName).Length
                Start-Sleep -Seconds 1
            }
            $seen[$dl.FullName] = $true
            $quiet = $firstPass   # older files from before we started: no complaints about them
            try {
                $kind = Get-FileKind $dl.FullName
                if ($kind -eq 'html' -and -not $quiet) {
                    Write-Host ''
                    Write-Host "Your browser saved a web page ($($dl.Name)), not the DAT zip." -ForegroundColor Yellow
                    if ([System.IO.File]::ReadAllText($dl.FullName) -match 'download_manager\|no_data') {
                        Write-Host 'The site says it had no prepared download for that request. This usually means a'
                        Write-Host 'download manager (for example Free Download Manager) re-sent the link outside your'
                        Write-Host 'browser. Pause its browser integration, then click Request and Download!! again.'
                    }
                    else {
                        Write-Host 'On the download page, click the Download!! button you can see.'
                    }
                    Write-Host "Left $($dl.Name) in Downloads. Still waiting..."
                    continue
                }
                if ($kind -notin 'zip', 'dat') { continue }
                if (& $Accept $dl $quiet) {
                    if ($opened) { Close-DatomaticTab; Set-ConsoleFocus }
                    return $true
                }
            }
            catch {
                if (-not $quiet) { Write-Host "Could not read $($dl.Name): $($_.Exception.Message)" -ForegroundColor Yellow }
            }
        }
        if ($firstPass) { $firstPass = $false } else { Start-Sleep -Seconds 2 }
    }
    Write-Host 'Gave up waiting after 10 minutes. Nothing was changed.'
    return $false
}

# ---------------------------------------------------------------- one console
function Invoke-GetDat {
    param([string]$Console)

    $src = $DatSources[$Console]
    if (-not $src) {
        throw "No DAT source known for '$Console'. Add it to `$DatSources at the top of Clean-Roms.bat, or use 'all consoles at once'."
    }
    $expected = Get-ExpectedDatName $src
    $url      = "https://datomatic.no-intro.org/index.php?page=download&s=$($src.Id)&op=pc_dat"

    Write-Host "Console:    $Console"
    Write-Host "Needs:      $expected"
    Write-Host "Saved to:   $(Join-Path (Join-Path $Root '_dats') $Console)"
    Write-Host ''

    $steps = @()
    if ($src.Variant) { $steps += "1. Pick $($src.Variant). Leave everything else as it is." }
    else              { $steps += '1. Leave the options as they are.' }
    $steps += '2. Click Prepare.'
    $steps += '3. Click Download!! on the next page.'

    $null = Wait-ForDownload -Url $url -Steps $steps -Accept {
        param($f, $quiet)
        $dats = @(Get-PackDats $f.FullName)
        $hit = @($dats | Where-Object { $_.Header -eq $expected }) | Select-Object -First 1
        if (-not $hit) {
            if (-not $quiet) {
                $what = ($dats | ForEach-Object { $_.Header }) -join ', '
                if (-not $what) { $what = 'no DAT inside' }
                Write-Host ''
                Write-Host "Found $($f.Name), but it is not the right DAT ($what)." -ForegroundColor Yellow
                Write-Host "Left it in Downloads. Still waiting for: $expected"
            }
            return $false
        }
        $result = Save-PackDat -Path $f.FullName -Name $hit.Name -Console $Console
        Remove-Item -LiteralPath $f.FullName -Force
        Write-Host ''
        Write-Host "$Console : $(Split-Path $hit.Name -Leaf)  -> $result" -ForegroundColor Green
        Write-Host "Removed $($f.Name) from Downloads."
        return $true
    }
}

# ---------------------------------------------------------------- all consoles
# The fingerprints (CRCs) of the ROMs inside a zip, read from the zip's own
# index at the end of the file. Nothing is unzipped.
function Get-ZipCrcs {
    param([string]$Path, [switch]$WithSize)   # -WithSize: "size:crc" (to tell same-CRC files apart)
    $crcs = @()
    $fs = [System.IO.File]::OpenRead($Path)
    try {
        $tail = [int][math]::Min($fs.Length, 65557)
        $null = $fs.Seek(-$tail, 'End')
        $buf = New-Object byte[] $tail
        $null = $fs.Read($buf, 0, $tail)
        # find the "end of index" record, searching backwards
        $i = $tail - 22
        while ($i -ge 0 -and [BitConverter]::ToUInt32($buf, $i) -ne 0x06054b50) { $i-- }
        if ($i -lt 0) { return @() }
        $cdSize = [BitConverter]::ToUInt32($buf, $i + 12)
        $cdOff  = [BitConverter]::ToUInt32($buf, $i + 16)
        if ($cdOff -eq [uint32]::MaxValue -or $cdSize -gt 16MB) { return @() }   # zip64 or odd: skip
        $null = $fs.Seek($cdOff, 'Begin')
        $cd = New-Object byte[] $cdSize
        $null = $fs.Read($cd, 0, $cdSize)
        $p = 0
        while ($p + 46 -le $cdSize -and [BitConverter]::ToUInt32($cd, $p) -eq 0x02014b50) {
            $crc  = [BitConverter]::ToUInt32($cd, $p + 16)
            $size = [BitConverter]::ToUInt32($cd, $p + 24)
            if ($size -gt 0) { $crcs += $(if ($WithSize) { "${size}:" + $crc.ToString('x8') } else { $crc.ToString('x8') }) }
            $p += 46 + [BitConverter]::ToUInt16($cd, $p + 28) + [BitConverter]::ToUInt16($cd, $p + 30) + [BitConverter]::ToUInt16($cd, $p + 32)
        }
    }
    finally { $fs.Close() }
    return $crcs
}

# A sample of fingerprints for a console's raw folder, as "crc:xxxxxxxx" or "sha1:...".
# Zips: CRCs from up to $Max zips (fast). Loose files (3DS, DS...): SHA1 of the 3
# smallest, because reading whole big files is slow.
function Get-ConsoleFingerprints {
    param([string]$Dir, [int]$Max = 300)
    if (-not (Test-Path -LiteralPath $Dir)) { return @() }
    $files = @(Get-ChildItem -LiteralPath $Dir -Recurse -File -ErrorAction SilentlyContinue)
    $zips  = @($files | Where-Object { $_.Extension -eq '.zip' })
    $loose = @($files | Where-Object { $_.Extension -notin '.zip', '.7z', '.rar', '.txt', '.nfo', '.jpg', '.png', '.xml', '.dat', '.cue', '.m3u' -and $_.Length -gt 0 })

    $fps = @{}
    if ($zips.Count -gt 0) {
        $step = [math]::Max(1, [math]::Floor($zips.Count / $Max))
        for ($i = 0; $i -lt $zips.Count; $i += $step) {
            try { foreach ($c in (Get-ZipCrcs $zips[$i].FullName)) { $fps["crc:$c"] = $true } } catch { }
        }
    }
    elseif ($loose.Count -gt 0) {
        $sha = [System.Security.Cryptography.SHA1]::Create()
        foreach ($f in @($loose | Sort-Object Length | Select-Object -First 3)) {
            $s = [System.IO.File]::OpenRead($f.FullName)
            try { $fps['sha1:' + (-join ($sha.ComputeHash($s) | ForEach-Object { $_.ToString('x2') }))] = $true }
            finally { $s.Close() }
        }
    }
    return @($fps.Keys)
}

# ---------------------------------------------------------------- Redump (disc consoles)
# Plain download, no browser needed. Returns a one-line result for the summary.
function Invoke-GetRedumpDat {
    param([string]$Console)
    $src = $RedumpSources[$Console]
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("romclean-redump-" + [guid]::NewGuid().ToString('N') + '.zip')
    try {
        Invoke-WebRequest -UseBasicParsing -Uri "http://redump.org/datfile/$($src.Slug)/" -OutFile $tmp -UserAgent 'ROM-Cleaner (Clean-Roms.bat)'
        $dats = @(Get-PackDats $tmp)
        if ($dats.Count -ne 1) { return "download did not contain one DAT ($($dats.Count) found)" }
        $result = Save-PackDat -Path $tmp -Name $dats[0].Name -Console $Console
        return "$($dats[0].Header) (Redump)  -> $result"
    }
    catch { return "could not download from redump.org: $($_.Exception.Message)" }
    finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
}

# Gets DATs for a list of consoles (or -All): disc consoles straight from Redump,
# the rest from the No-Intro pack (one browser trip, only if any are left).
function Invoke-GetDats {
    param([string[]]$Consoles, [switch]$All)
    $datsRoot = Join-Path $Root '_dats'

    if ($All) {
        # Redump consoles that have ROMs or already have a _dats folder.
        $disc = @($RedumpSources.Keys | Sort-Object | Where-Object {
            (Test-Path -LiteralPath (Join-Path $datsRoot $_)) -or
            @(Get-ChildItem -LiteralPath (Join-Path $Root $_) -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 1).Count -gt 0
        })
    }
    else {
        $disc = @($Consoles | Where-Object { $RedumpSources.ContainsKey($_) } | Sort-Object -Unique)
    }

    if ($disc.Count -gt 0) {
        Write-Host "Disc consoles (from Redump, no browser needed): $($disc -join ', ')"
        foreach ($c in $disc) { Write-Host ('  {0,-16} {1}' -f $c, (Invoke-GetRedumpDat $c)) }
        Write-Host ''
    }

    if ($All) {
        Invoke-GetAllDats
    }
    else {
        $rest = @($Consoles | Where-Object { -not $RedumpSources.ContainsKey($_) })
        if ($rest.Count -gt 0) { Invoke-GetAllDats -Only $rest }
    }
}

# With -Only, just those consoles: each gets its _dats folder and DAT even if it
# has no ROMs yet. Without it, every console that has ROMs or a _dats folder.
function Invoke-GetAllDats {
    param([string[]]$Only)
    $datsRoot = Join-Path $Root '_dats'

    if ($Only) {
        $names = @($Only | Sort-Object -Unique)
        Write-Host "Get DATs for: $($names -join ', ')  (one download)"
    }
    else {
        # Every raw folder (your ROMs decide which DAT fits), plus known consoles
        # and any that already have a _dats folder.
        $names = @($DatSources.Keys)
        $names += @(Get-ChildItem -LiteralPath $Root -Directory | Where-Object { $_.Name -notlike '_*' } | ForEach-Object { $_.Name })
        if (Test-Path -LiteralPath $datsRoot) {
            $names += @(Get-ChildItem -LiteralPath $datsRoot -Directory | ForEach-Object { $_.Name })
        }
        $names = @($names | Sort-Object -Unique | Where-Object { -not $RedumpSources.ContainsKey($_) })
        Write-Host 'Get DATs for all No-Intro consoles at once (one download).'
    }
    Write-Host ''

    $pack = @{}
    $ok = Wait-ForDownload -Url 'https://datomatic.no-intro.org/index.php?page=download&s=23&op=daily' -Steps @(
        '1. Under the type, pick P/C (the page reloads).',
        '2. Leave everything else as it is and click Request.',
        '3. Click Download!! on the next page.') -Accept {
        param($f, $quiet)
        if ((Get-FileKind $f.FullName) -ne 'zip') { return $false }
        $dats = @(Get-PackDats $f.FullName)
        $pc = @($dats | Where-Object { $_.Header -match 'Parent-Clone' })
        if ($pc.Count -eq 0) {
            if (-not $quiet -and $dats.Count -gt 0) {
                Write-Host ''
                Write-Host "Found $($f.Name) with $($dats.Count) DATs, but none are Parent-Clone. Pick P/C as the type and download again." -ForegroundColor Yellow
            }
            return $false
        }
        $pack.Path = $f.FullName
        $pack.Dats = $pc
        return $true
    }
    if (-not $ok) { return }

    Write-Host ''
    Write-Host "Got the pack: $(Split-Path $pack.Path -Leaf)  ($($pack.Dats.Count) Parent-Clone DATs)"
    Write-Host ''

    # 1. Fingerprints of your files, per console.
    Write-Host 'Reading fingerprints of your ROMs...'
    $owners = @{}     # fingerprint -> consoles that have it
    $sample = @{}     # console -> how many fingerprints we took
    foreach ($c in $names) {
        $fps = @(Get-ConsoleFingerprints (Join-Path $Root $c))
        if ($fps.Count -eq 0) { continue }
        $sample[$c] = $fps.Count
        foreach ($fp in $fps) {
            if (-not $owners.ContainsKey($fp)) { $owners[$fp] = @() }
            $owners[$fp] += $c
        }
    }

    # 2. One pass over every DAT in the pack, counting matches per console.
    $score = @{}      # console -> @{ DAT name -> matches }
    if ($owners.Count -gt 0) {
        Write-Host "Matching against the $($pack.Dats.Count) DATs in the pack..."
        $kinds = @()
        if (@($owners.Keys | Where-Object { $_ -like 'crc:*' }).Count -gt 0)  { $kinds += 'crc' }
        if (@($owners.Keys | Where-Object { $_ -like 'sha1:*' }).Count -gt 0) { $kinds += 'sha1' }
        $pattern = '\b(' + ($kinds -join '|') + ')="([0-9a-fA-F]+)"'
        foreach ($d in $pack.Dats) {
            $hits = @{}
            foreach ($m in [regex]::Matches((Read-PackDat $pack.Path $d.Name), $pattern)) {
                $key = $m.Groups[1].Value + ':' + $m.Groups[2].Value.ToLower()
                if ($owners.ContainsKey($key)) { $hits[$key] = $true }
            }
            foreach ($key in $hits.Keys) {
                foreach ($c in $owners[$key]) {
                    if (-not $score.ContainsKey($c)) { $score[$c] = @{} }
                    $score[$c][$d.Name] = 1 + [int]$score[$c][$d.Name]
                }
            }
        }
    }

    # 3. Decide and file, console by console.
    $byHeader = @{}
    foreach ($d in $pack.Dats) { $byHeader[$d.Header] = $d }

    $rows = @()
    foreach ($c in $names) {
        $pick = $null; $how = ''
        $existingDir = Join-Path $datsRoot $c

        if ($sample.ContainsKey($c)) {
            # Your files decide: the DAT that holds the most of them.
            if ($score.ContainsKey($c)) {
                $best = $score[$c].GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 1
                # Known consoles need 20% of sampled files to match; unknown folders need half,
                # so a mixed folder (like "Unsorted") does not get a DAT by accident.
                $share = 0.2
                if (-not $DatSources.ContainsKey($c)) { $share = 0.5 }
                $need = [math]::Max(1, [math]::Ceiling($share * $sample[$c]))
                if ($best.Value -ge $need) {
                    $pick = $pack.Dats | Where-Object { $_.Name -eq $best.Key } | Select-Object -First 1
                    $how = "matched $($best.Value) of $($sample[$c]) sampled files"
                }
            }
            if (-not $pick -and $DatSources.ContainsKey($c)) {
                $pick = $byHeader[(Get-ExpectedDatName $DatSources[$c])]
                if ($pick) { $how = 'your files did not match any DAT; chosen by folder name - check it' }
            }
            if (-not $pick) {
                $rows += [pscustomobject]@{ Console = $c; Result = 'no match (probably not a No-Intro console, e.g. a disc system)' }
                continue
            }
        }
        elseif (Test-Path -LiteralPath $existingDir) {
            # No ROMs yet, but a DAT already: get the newer version of that same DAT.
            $have = @(Get-ChildItem -LiteralPath $existingDir -File | Where-Object { $_.Extension -in '.dat', '.xml' } |
                Sort-Object LastWriteTime -Descending | Select-Object -First 1)
            if ($have.Count -gt 0) {
                $pick = $byHeader[(Get-DatHeaderName $have[0].FullName)]
                $how = 'no ROMs yet; same DAT as before'
            }
            if (-not $pick -and $DatSources.ContainsKey($c)) {
                $pick = $byHeader[(Get-ExpectedDatName $DatSources[$c])]
                $how = 'no ROMs yet; chosen by folder name'
            }
            if (-not $pick) {
                $rows += [pscustomobject]@{ Console = $c; Result = 'no ROMs, and its DAT is not in the pack' }
                continue
            }
        }
        elseif ($Only -and $DatSources.ContainsKey($c)) {
            # You picked it, so it gets a DAT even without ROMs.
            $pick = $byHeader[(Get-ExpectedDatName $DatSources[$c])]
            $how = 'no ROMs yet; chosen by folder name'
            if (-not $pick) {
                $rows += [pscustomobject]@{ Console = $c; Result = "its DAT ($(Get-ExpectedDatName $DatSources[$c])) is not in the pack" }
                continue
            }
        }
        else {
            if ($Only) { $rows += [pscustomobject]@{ Console = $c; Result = 'not a console this script knows, and no ROMs to match' } }
            continue   # empty console with no DAT folder: leave it alone
        }

        $result = Save-PackDat -Path $pack.Path -Name $pick.Name -Console $c
        $rows += [pscustomobject]@{ Console = $c; Result = "$($pick.Header)  -> $result  ($how)" }
    }

    Remove-Item -LiteralPath $pack.Path -Force
    Write-Host ''
    Write-Host '---------------------------------------------'
    if ($rows.Count -eq 0) {
        Write-Host 'Nothing to do: no console folder has ROMs or a DAT folder yet.'
    }
    foreach ($r in $rows) { Write-Host ('  {0,-16} {1}' -f $r.Console, $r.Result) }
    Write-Host ''
    Write-Host "Removed $(Split-Path $pack.Path -Leaf) from Downloads."
    if (-not $Only) {
        Write-Host 'Consoles with no ROMs and no _dats folder were skipped; pick them by number to include them.'
    }
}

# =====================================================================
# The menu
# =====================================================================

# =====================================================================
# BIOS check: does EmuDeck's bios folder have what each console needs?
# =====================================================================
# Key = console folder name. Each entry is one BIOS the console's emulator
# looks for: Files = the names it looks for (any one is enough, paths relative
# to Emulation\bios), Md5 = known good dumps (a file with one of these hashes is
# found under any name), Optional = games run without it (most or all of them).
# Ps2 = found by what is inside (PCSX2 accepts any name, e.g. .BIN or .ROM0).
$BiosNeeds = @{
    psx           = @(@{ Name = 'PS1 BIOS'; Files = @('scph5501.bin', 'scph1001.bin', 'scph7001.bin', 'scph5500.bin', 'scph5502.bin', 'scph101.bin', 'scph7502.bin', 'scph1000.bin', 'psxonpsp660.bin', 'ps1_rom.bin')
                         Md5 = @('924e392ed05558ffdb115408c263dccf', '490f666e1afb15b7362b406ed1cea246', '1e68c231d0896b7eadcad1d7d8e76129', '8dd7d5296a650fac7319bce665a6a53c', '32736f17079d0b2b7024407c39bd3050', '6e3735ff4c7dc899ee98981385f6f3d0') })
    ps2           = @(@{ Name = 'PS2 BIOS'; Ps2 = $true })
    ps3           = @(@{ Name = 'PS3 firmware (install it in RPCS3 once)'; Files = @('PS3UPDAT.PUP') })
    gb            = @(@{ Name = 'Game Boy boot ROM'; Files = @('gb_bios.bin'); Md5 = @('32fbbd84168d3482956eb3c5051637f5'); Optional = $true })
    gbc           = @(@{ Name = 'Game Boy Color boot ROM'; Files = @('gbc_bios.bin'); Md5 = @('dbfce9db9deaa2567f6a84fde55f9680'); Optional = $true })
    gba           = @(@{ Name = 'GBA BIOS'; Files = @('gba_bios.bin'); Md5 = @('a860e8c0b6d573d191e4ec7db1b1e4f6'); Optional = $true })
    nds           = @(@{ Name = 'DS ARM7 BIOS'; Files = @('bios7.bin', 'biosnds7.rom'); Md5 = @('df692a80a5b1bc90728bc3dfc76cd948'); Optional = $true },
                      @{ Name = 'DS ARM9 BIOS'; Files = @('bios9.bin', 'biosnds9.rom'); Md5 = @('a392174eb3e572fed6447e956bde4b25'); Optional = $true },
                      @{ Name = 'DS firmware'; Files = @('firmware.bin'); Optional = $true })
    fds           = @(@{ Name = 'Disk System BIOS'; Files = @('disksys.rom'); Md5 = @('ca30b50f880eb660a320674ed365ef7a') })
    n64dd         = @(@{ Name = '64DD IPL'; Files = @('64DD_IPL.bin') })
    segacd        = @(@{ Name = 'Sega CD BIOS'; Files = @('bios_CD_U.bin', 'bios_CD_E.bin', 'bios_CD_J.bin') })
    saturn        = @(@{ Name = 'Saturn BIOS'; Files = @('saturn_bios.bin', 'sega_101.bin', 'mpr-17933.bin') })
    dreamcast     = @(@{ Name = 'Dreamcast BIOS'; Files = @('dc\dc_boot.bin', 'dc_boot.bin'); Optional = $true })
    pcenginecd    = @(@{ Name = 'CD System Card 3'; Files = @('syscard3.pce') })
    pcfx          = @(@{ Name = 'PC-FX BIOS'; Files = @('pcfx.rom') })
    '3do'         = @(@{ Name = '3DO BIOS'; Files = @('panafz10.bin', 'panafz1.bin', 'panafz10-norsa.bin', 'goldstar.bin') })
    neogeocd      = @(@{ Name = 'Neo Geo CD BIOS'; Files = @('neocd\neocd_f.rom', 'neocd\neocd_sf.rom', 'neocd\neocd_t.rom', 'neocd\neocd_st.rom', 'neocd\neocd_z.rom', 'neocd\front-sp1.bin', 'neocd\top-sp1.bin', 'neocd\uni-bioscd.rom') })
    atari5200     = @(@{ Name = '5200 BIOS'; Files = @('5200.rom') })
    atari7800     = @(@{ Name = '7800 BIOS'; Files = @('7800 BIOS (U).rom'); Optional = $true })
    atarilynx     = @(@{ Name = 'Lynx boot ROM'; Files = @('lynxboot.img') })
    colecovision  = @(@{ Name = 'ColecoVision BIOS'; Files = @('colecovision.rom') })
    intellivision = @(@{ Name = 'Intellivision EXEC'; Files = @('exec.bin') }, @{ Name = 'Intellivision GROM'; Files = @('grom.bin') })
    odyssey2      = @(@{ Name = 'Odyssey 2 BIOS'; Files = @('o2rom.bin') })
}
# Same hardware, other folder names.
foreach ($pair in @(@('megacd', 'segacd'), @('megacdjp', 'segacd'), @('saturnjp', 'saturn'), @('tg-cd', 'pcenginecd'),
        @('neogeocdjp', 'neogeocd'), @('videopac', 'odyssey2'), @('sgb', 'gb'))) {
    $BiosNeeds[$pair[0]] = $BiosNeeds[$pair[1]]
}
# Consoles whose emulators need no BIOS file (shown as "none needed").
$NoBiosNeeded = @('psp', 'gc', 'wii', 'wiiu', 'xbox360', 'n3ds', 'switch', 'snes', 'sfc', 'snesna', 'nes', 'famicom', 'n64',
    'genesis', 'megadrive', 'megadrivejp', 'mastersystem', 'gamegear', 'sega32x', 'sega32xjp', 'sega32xna', 'sg-1000',
    'pcengine', 'tg16', 'supergrafx', 'ngp', 'ngpc', 'wonderswan', 'wonderswancolor', 'virtualboy', 'atari2600',
    'atarijaguar', 'satellaview', 'sufami', 'gameandwatch', 'vectrex', 'megaduck', 'arduboy', 'pokemini')

function Get-BiosDir { return (Join-Path (Split-Path (Get-RomsDir) -Parent) 'bios') }

$script:Md5Cache = @{}
function Get-Md5 {
    param([System.IO.FileInfo]$File)
    $key = '{0}|{1}|{2}' -f $File.FullName, $File.Length, $File.LastWriteTimeUtc.Ticks
    if (-not $script:Md5Cache.ContainsKey($key)) {
        $script:Md5Cache[$key] = (Get-FileHash -LiteralPath $File.FullName -Algorithm MD5).Hash.ToLowerInvariant()
    }
    return $script:Md5Cache[$key]
}

# A PS2 BIOS (main ROM): 4-8 MB, with a ROMDIR that lists ROMVER and OSDSYS.
# (The DVD player ROM, .ROM1, has a ROMDIR too, but no OSDSYS.)
function Test-Ps2Bios {
    param([System.IO.FileInfo]$File)
    if ($File.Length -lt 4MB -or $File.Length -gt 8MB) { return $false }
    try {
        $fs = [System.IO.File]::OpenRead($File.FullName)
        try { $buf = New-Object byte[] 65536; $n = $fs.Read($buf, 0, $buf.Length) } finally { $fs.Dispose() }
        $t = [System.Text.Encoding]::ASCII.GetString($buf, 0, $n)
        return ($t.Contains('ROMDIR') -and $t.Contains('ROMVER') -and $t.Contains('OSDSYS'))
    }
    catch { return $false }
}

# One line per BIOS the console needs: State = ok / warn / missing / optional.
function Get-BiosStatus {
    param([string]$Console)
    if (-not $BiosNeeds.ContainsKey($Console)) { return @() }
    $dir = Get-BiosDir
    $rootFiles = @()
    if (Test-Path -LiteralPath $dir) { $rootFiles = @(Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue) }
    $out = @()
    foreach ($b in $BiosNeeds[$Console]) {
        $state = $(if ($b.Optional) { 'optional' } else { 'missing' })
        $text = ''
        if ($b.Ps2) {
            $text = 'not found (any 4 MB PS2 BIOS dump, in bios or bios\pcsx2\bios)'
            $hit = @($dir, (Join-Path $dir 'pcsx2\bios'), (Join-Path $dir 'ps2')) |
                Where-Object { Test-Path -LiteralPath $_ } |
                ForEach-Object { Get-ChildItem -LiteralPath $_ -File -ErrorAction SilentlyContinue } |
                Where-Object { Test-Ps2Bios $_ } | Select-Object -First 1
            if ($hit) { $state = 'ok'; $text = "found: $($hit.FullName.Substring($dir.Length).TrimStart('\'))" }
        }
        else {
            $text = "not found (looks for: $($b.Files -join ', '))"
            $md5 = @($b.Md5 | Where-Object { $_ })
            $named = $b.Files | ForEach-Object { Join-Path $dir $_ } | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
            if ($named) {
                $f = Get-ChildItem -LiteralPath (Split-Path $named -Parent) -Filter (Split-Path $named -Leaf) | Select-Object -First 1   # its real spelling
                $rel = $f.FullName.Substring($dir.Length).TrimStart('\')
                if ($md5.Count -eq 0) { $state = 'ok'; $text = "found: $rel" }
                elseif ($md5 -contains (Get-Md5 $f)) { $state = 'ok'; $text = "found: $rel (good dump)" }
                else { $state = 'warn'; $text = "found: $rel, but it is not a known good dump (may still work)" }
            }
            elseif ($md5.Count -gt 0) {
                # Right file under another name? (BIOS files are small, so only small ones are hashed.)
                $other = $rootFiles | Where-Object { $_.Length -le 4MB -and $md5 -contains (Get-Md5 $_) } | Select-Object -First 1
                if ($other -and $Console -eq 'psx') { $state = 'ok'; $text = "found: $($other.Name) (good dump)" }   # DuckStation finds it by content
                elseif ($other -and $b.Optional) { $state = 'ok'; $text = "found as $($other.Name) (good dump; some emulators look for $($b.Files[0]))" }
                elseif ($other) { $state = 'warn'; $text = "found as $($other.Name) (good dump), but emulators look for $($b.Files[0]) - copy it to that name if games won't start" }
            }
        }
        $out += [pscustomobject]@{ Name = $b.Name; State = $state; Text = $text }
    }
    return $out
}

# Short form for the console list.
function Get-BiosSummary {
    param([string]$Console)
    if ($NoBiosNeeded -contains $Console) { return 'none needed' }
    $st = @(Get-BiosStatus $Console)
    if ($st.Count -eq 0) { return '?' }
    if ($st.State -contains 'missing') { return 'MISSING' }
    if ($st.State -contains 'warn') { return 'check' }
    if (@($st | Where-Object { $_.State -ne 'optional' }).Count -eq 0) { return 'optional, none found' }
    if ($st.State -contains 'optional') { return 'ok (optional missing)' }
    return 'ok'
}

function Write-BiosStatus {
    param([string]$Console)
    if ($NoBiosNeeded -contains $Console) { Write-Host 'BIOS:        none needed'; return }
    $st = @(Get-BiosStatus $Console)
    if ($st.Count -eq 0) { Write-Host 'BIOS:        (not known for this console)'; return }
    $label = 'BIOS:'
    foreach ($s in $st) {
        $color = @{ ok = 'Green'; warn = 'Yellow'; missing = 'Red'; optional = 'DarkGray' }[$s.State]
        $tag = @{ ok = 'ok'; warn = 'check'; missing = 'MISSING'; optional = 'optional' }[$s.State]
        Write-Host ('{0,-13}{1,-9}{2} - {3}' -f $label, $tag, $s.Name, $s.Text) -ForegroundColor $color
        $label = ''
    }
}

# =====================================================================
# Multi-disc games: one .m3u playlist per game, so emulators can swap discs
# =====================================================================
# "Final Fantasy VII (USA) (Disc 1).chd" + "(Disc 2)" ... -> "Final Fantasy VII (USA).m3u".
# Each disc is listed once, by its best file (.chd over .cue, .cue over .iso...).
# A playlist that is already there is only rewritten when a file it lists is gone
# (for example after Compress turned the .cue into a .chd), so your own stay as they are.
function Update-M3u {
    param([string]$Dir)
    if (-not (Test-Path -LiteralPath $Dir)) { return 0 }
    $rank = @{ '.chd' = 1; '.rvz' = 2; '.cso' = 3; '.pbp' = 4; '.cue' = 5; '.gdi' = 6; '.ccd' = 7; '.iso' = 8 }
    $discs = @(Get-ChildItem -LiteralPath $Dir -File | Where-Object { $rank.ContainsKey($_.Extension.ToLowerInvariant()) -and $_.BaseName -match '\((Disc|CD) ?\d+[^)]*\)' })
    $made = 0
    $utf8 = New-Object System.Text.UTF8Encoding($false)   # no BOM: some emulators trip on it
    foreach ($game in ($discs | Group-Object { (($_.BaseName -replace '\s*\((Disc|CD) ?\d+[^)]*\)', '') -replace '\s{2,}', ' ').Trim() })) {
        $best = @($game.Group | Group-Object { [int]([regex]::Match($_.BaseName, '\((?:Disc|CD) ?(\d+)').Groups[1].Value) } |
            Sort-Object { [int]$_.Name } |
            ForEach-Object { $_.Group | Sort-Object { $rank[$_.Extension.ToLowerInvariant()] } | Select-Object -First 1 })
        if ($best.Count -lt 2) { continue }
        $m3u = Join-Path $Dir ($game.Name + '.m3u')
        if (Test-Path -LiteralPath $m3u) {
            $old = @(Get-Content -LiteralPath $m3u | Where-Object { $_.Trim() -ne '' -and -not $_.StartsWith('#') })
            $stale = @($old | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Dir $_.Trim())) })
            if ($stale.Count -eq 0) { continue }
        }
        [System.IO.File]::WriteAllLines($m3u, [string[]]@($best | ForEach-Object { $_.Name }), $utf8)
        $made++
    }
    if ($made -gt 0) { Write-Host "Made $made .m3u playlist(s) for multi-disc games in $Dir" }
    return $made
}

# =====================================================================
# Compress: disc images -> CHD / RVZ / CSO (what EmuDeck's Compression Tool does)
# =====================================================================
$ChdConsoles = @('psx', 'ps2', 'saturn', 'saturnjp', 'segacd', 'megacd', 'megacdjp', 'dreamcast', 'pcenginecd', 'tg-cd',
    'pcfx', 'neogeocd', 'neogeocdjp', '3do', 'cdimono1', 'amigacd32', 'cdtv')
$RvzConsoles = @('gc', 'wii')
$CsoConsoles = @('psp')

function Get-CompressKind {
    param([string]$Console)
    if ($ChdConsoles -contains $Console) { return 'chd' }
    if ($RvzConsoles -contains $Console) { return 'rvz' }
    if ($CsoConsoles -contains $Console) { return 'cso' }
    return $null
}

# EmuDeck's copy first, then one next to this script (for devices without EmuDeck), then PATH.
function Find-Tool {
    param([string]$Exe)
    $places = @(
        (Join-Path $env:APPDATA "EmuDeck\backend\tools\chdconv\$Exe"),
        (Join-Path $env:APPDATA "EmuDeck\Emulators\Dolphin-x64\$Exe"),
        (Join-Path $env:USERPROFILE "EmuDeck\EmulationStation-DE\Emulators\Dolphin-x64\$Exe"),
        (Join-Path $Root $Exe)
    )
    foreach ($p in $places) { if (Test-Path -LiteralPath $p) { return $p } }
    $cmd = Get-Command $Exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

# The other files a .cue / .gdi points at (its track files); they go when it goes.
function Get-DiscParts {
    param([System.IO.FileInfo]$File)
    $parts = @()
    foreach ($line in (Get-Content -LiteralPath $File.FullName)) {
        $name = $null
        if ($File.Extension -ieq '.cue' -and $line -match '^\s*FILE\s+(?:"([^"]+)"|(\S+))') { $name = $Matches[1] + $Matches[2] }
        elseif ($File.Extension -ieq '.gdi' -and $line -match '^\s*\d+\s+\d+\s+\d+\s+\d+\s+(?:"([^"]+)"|(\S+))') { $name = $Matches[1] + $Matches[2] }
        if ($name) {
            $p = Join-Path $File.DirectoryName $name
            if (Test-Path -LiteralPath $p) { $parts += $p }
        }
    }
    return $parts
}

function Invoke-Compress {
    param([string]$Console, [switch]$Yes)
    Assert-ConsoleName $Console

    $kind = Get-CompressKind $Console
    if (-not $kind) { Write-Host "$Console has nothing to compress (only disc consoles: CHD, RVZ for GameCube/Wii, CSO for PSP)."; return }
    $exts = @{ chd = @('.cue', '.gdi', '.iso'); rvz = @('.iso', '.gcm', '.wbfs'); cso = @('.iso') }[$kind]
    $exe = @{ chd = 'chdman.exe'; rvz = 'DolphinTool.exe'; cso = 'ciso.exe' }[$kind]
    $tool = Find-Tool $exe
    if (-not $tool) { throw "Can't find $exe (it comes with EmuDeck). Install EmuDeck on this PC, or put $exe next to Clean-Roms.bat." }

    # The clean set first; if that has none (already sent), EmuDeck's folder.
    $dir = Join-Path (Join-Path $Root '_clean') $Console
    $files = @()
    if (Test-Path -LiteralPath $dir) { $files = @(Get-ChildItem -LiteralPath $dir -File | Where-Object { $exts -contains $_.Extension.ToLowerInvariant() }) }
    if ($files.Count -eq 0) {
        $emu = Join-Path (Get-RomsDir) $Console
        $there = @()
        if (Test-Path -LiteralPath $emu) { $there = @(Get-ChildItem -LiteralPath $emu -File | Where-Object { $exts -contains $_.Extension.ToLowerInvariant() }) }
        if ($there.Count -eq 0) {
            Write-Host "Nothing to compress: no $($exts -join ' / ') files in the clean set or in EmuDeck's $Console folder."
            if ((Test-Path -LiteralPath $dir) -and @(Get-ChildItem -LiteralPath $dir -File -Filter *.zip).Count -gt 0) {
                Write-Host '(The clean set has zipped games: clean again with Unzip ON to compress them.)'
            }
            return
        }
        Write-Host "The clean set has nothing to compress, but EmuDeck's $Console folder has $($there.Count) disc images."
        if (-not $Yes) {
            $a = (Read-Host 'Compress those instead? (y/N)').Trim()
            if ($a -notmatch '^[Yy]') { Write-Host 'Cancelled.'; return }
        }
        $dir = $emu; $files = $there
    }

    $sizes = @{}
    foreach ($f in $files) {
        $sizes[$f.FullName] = $f.Length
        if ($f.Extension -in '.cue', '.gdi') { foreach ($p in (Get-DiscParts $f)) { $sizes[$f.FullName] += (Get-Item -LiteralPath $p).Length } }
    }
    $bytes = [long](($sizes.Values | Measure-Object -Sum).Sum)
    $biggest = [long](($sizes.Values | Measure-Object -Maximum).Maximum)
    $free = (New-Object System.IO.DriveInfo ([System.IO.Path]::GetPathRoot($dir))).AvailableFreeSpace

    Write-Host "Console:  $Console  ->  .$kind  (with $(Split-Path $tool -Leaf))"
    Write-Host "Folder:   $dir"
    Write-Host "Discs:    $($files.Count)  ($(Format-Size $bytes))"
    Write-Host 'Each original is deleted right after its compressed copy is made. A failed one is left as it was.'
    if ($free -lt $biggest) {
        Write-Host "Only $(Format-Size $free) free on that drive; the biggest disc may need up to $(Format-Size $biggest) while it is being compressed." -ForegroundColor Yellow
    }
    Write-Host ''
    if (-not $Yes) {
        $a = (Read-Host 'Are you sure? (y/N)').Trim()
        if ($a -notmatch '^[Yy]') { Write-Host 'Cancelled. Nothing was changed.'; return }
    }

    $ok = 0; $failed = @(); $before = [long]0; $after = [long]0; $i = 0
    foreach ($f in $files) {
        $i++
        $out = Join-Path $f.DirectoryName ($f.BaseName + '.' + $kind)
        Write-Host ''
        Write-Host "[$i/$($files.Count)] $($f.Name)" -ForegroundColor Cyan
        $parts = @()
        if ($f.Extension -in '.cue', '.gdi') { $parts = @(Get-DiscParts $f) }
        # The tools print progress on stderr; that is not an error (the exit code says how it went).
        $eap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        try {
            if ($kind -eq 'chd') {
                # PS2 .iso images are DVDs; everything else (and PS2 .cue games) is CD.
                $how = $(if ($f.Extension -ieq '.iso' -and $Console -eq 'ps2') { 'createdvd' } else { 'createcd' })
                & $tool $how -i $f.FullName -o $out -f
            }
            elseif ($kind -eq 'rvz') { & $tool convert -i $f.FullName -o $out -f rvz -b 131072 -c zstd -l 5 }
            else { & $tool 9 $f.FullName $out }
            $exit = $LASTEXITCODE
        }
        finally { $ErrorActionPreference = $eap }
        if ($exit -eq 0 -and (Test-Path -LiteralPath $out) -and (Get-Item -LiteralPath $out).Length -gt 0) {
            $before += $sizes[$f.FullName]; $after += (Get-Item -LiteralPath $out).Length
            foreach ($p in $parts) { Remove-Item -LiteralPath $p -Force }
            Remove-Item -LiteralPath $f.FullName -Force
            $ok++
        }
        else {
            if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Force }
            $failed += $f.Name
            Write-Host "  failed (exit code $exit) - the original is untouched." -ForegroundColor Red
        }
    }

    Write-Host ''
    Write-Host '---------------------------------------------'
    Write-Host "Compressed: $ok of $($files.Count)   $(Format-Size $before) -> $(Format-Size $after)   (saved $(Format-Size ($before - $after)))" -ForegroundColor Green
    if ($failed.Count -gt 0) {
        Write-Host "Failed ($($failed.Count)), left as they were:" -ForegroundColor Yellow
        $failed | ForEach-Object { Write-Host "  $_" }
    }
    $null = Update-M3u $dir
}

# =====================================================================
# Same game under another name: compare by content (size + CRC32)
# =====================================================================
if (-not ('RomCleanerCrc' -as [type])) {
    Add-Type -TypeDefinition @"
using System.IO;
public static class RomCleanerCrc {
    static readonly uint[] T = MakeTable();
    static uint[] MakeTable() {
        var t = new uint[256];
        for (uint i = 0; i < 256; i++) {
            uint c = i;
            for (int k = 0; k < 8; k++) c = (c & 1) != 0 ? 0xEDB88320u ^ (c >> 1) : c >> 1;
            t[i] = c;
        }
        return t;
    }
    public static string OfFile(string path) {
        uint c = 0xFFFFFFFFu;
        var buf = new byte[1 << 20];
        int n;
        using (var fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 16)) {
            while ((n = fs.Read(buf, 0, buf.Length)) > 0)
                for (int i = 0; i < n; i++) c = T[(c ^ buf[i]) & 0xFF] ^ (c >> 8);
        }
        return (c ^ 0xFFFFFFFFu).ToString("x8");
    }
}
"@
}

$script:CrcCache = @{}
function Get-FileCrc {
    param([System.IO.FileInfo]$File)
    $key = '{0}|{1}|{2}' -f $File.FullName, $File.Length, $File.LastWriteTimeUtc.Ticks
    if (-not $script:CrcCache.ContainsKey($key)) { $script:CrcCache[$key] = [RomCleanerCrc]::OfFile($File.FullName) }
    return $script:CrcCache[$key]
}

# What is in a folder, by content, as "size:crc": zips from the CRCs in their own
# index (free); other files by size first, and their CRC only once some file of the
# same size turns up (reading big discs is slow, and equal sizes are rare).
function New-ContentIndex {
    param([System.IO.FileInfo[]]$Files)
    $ix = @{ Keys = @{}; Sizes = @{}; Loose = @{} }
    foreach ($f in $Files) {
        if ($f.Extension -ieq '.zip') {
            try { foreach ($k in (Get-ZipCrcs $f.FullName -WithSize)) { $ix.Keys[$k] = $f.Name; $ix.Sizes[[long]($k -split ':')[0]] = $true } } catch { }
        }
        elseif ($f.Length -gt 0) {
            if (-not $ix.Loose.ContainsKey($f.Length)) { $ix.Loose[$f.Length] = New-Object System.Collections.ArrayList }
            $null = $ix.Loose[$f.Length].Add($f)
            $ix.Sizes[$f.Length] = $true
        }
    }
    return $ix
}

# The name of the file in the index with the same game data as $File (for a zip:
# its biggest file), or $null.
function Find-SameContent {
    param($Index, [System.IO.FileInfo]$File)
    if ($File.Extension -ieq '.zip') {
        $keys = @(try { Get-ZipCrcs $File.FullName -WithSize } catch { })
        if ($keys.Count -eq 0) { return $null }
        $main = $keys | Sort-Object { [long]($_ -split ':')[0] } -Descending | Select-Object -First 1
    }
    else {
        if ($File.Length -eq 0 -or -not $Index.Sizes.ContainsKey($File.Length)) { return $null }
        $main = "$($File.Length):$(Get-FileCrc $File)"
    }
    if ($Index.Keys.ContainsKey($main)) { return $Index.Keys[$main] }
    $size = [long]($main -split ':')[0]
    if ($Index.Loose.ContainsKey($size)) {
        foreach ($g in $Index.Loose[$size]) { $Index.Keys["$($g.Length):$(Get-FileCrc $g)"] = $g.Name }
        $Index.Loose.Remove($size)
        if ($Index.Keys.ContainsKey($main)) { return $Index.Keys[$main] }
    }
    return $null
}

# Which of these clean files EmuDeck's folder already has: the same name (any
# format), or the same content under another name ("3588 - Rhythm Heaven
# (US)(XenoPhobia).nds"). Returns full path -> why. A .cue/.gdi counts as there
# when all its tracks are; a .m3u when a disc it lists will not be there by that
# name (Send makes a fresh playlist in EmuDeck's folder instead).
function Get-AlreadyThere {
    param([System.IO.FileInfo[]]$Files, [string]$To, [string]$Dat)
    $have = @{}
    $inTo = @()
    if (Test-Path -LiteralPath $To) { $inTo = @(Get-ChildItem -LiteralPath $To -Recurse -File) }
    $byName = @{}
    foreach ($f in $inTo) { $byName[$f.BaseName] = $f.Name }
    # Files there that the DAT doesn't know by name (download-style names, often
    # trimmed): matched by bare title, so the official copy isn't sent next to them.
    # Files with official names are not, so a newer revision still goes in.
    $byTitle = @{}
    if ($Dat -and (Test-Path -LiteralPath $Dat)) {
        $dix = Get-DatIndex $Dat
        $skipExt = '.txt', '.torrent', '.m3u', '.cia', '.nfo', '.jpg', '.png'
        foreach ($f in $inTo) {
            if ($dix.Names.ContainsKey($f.BaseName) -or $skipExt -contains $f.Extension.ToLowerInvariant()) { continue }
            $lt = Get-LooseTitle $f.BaseName
            if ($lt) { $byTitle[$lt] = $f.Name }
        }
    }
    $index = $null
    foreach ($f in $Files) {
        if ($byName.ContainsKey($f.BaseName)) { $have[$f.FullName] = "already there as $($byName[$f.BaseName])"; continue }
        if ($f.Extension -in '.cue', '.gdi', '.m3u') { continue }   # decided below
        if (-not $index) { $index = New-ContentIndex $inTo }
        $same = Find-SameContent $index $f
        if ($same) { $have[$f.FullName] = "same game already there as $same"; continue }
        $lt = Get-LooseTitle $f.BaseName
        if ($lt -and $byTitle.ContainsKey($lt)) { $have[$f.FullName] = "probably already there as $($byTitle[$lt]) (download-style name)" }
    }
    foreach ($f in @($Files | Where-Object { $_.Extension -in '.cue', '.gdi' -and -not $have.ContainsKey($_.FullName) })) {
        $parts = @(Get-DiscParts $f)
        if ($parts.Count -gt 0 -and @($parts | Where-Object { -not $have.ContainsKey($_) }).Count -eq 0) { $have[$f.FullName] = 'its tracks are already there' }
    }
    foreach ($f in @($Files | Where-Object { $_.Extension -ieq '.m3u' -and -not $have.ContainsKey($_.FullName) })) {
        $lines = @(Get-Content -LiteralPath $f.FullName | Where-Object { $_.Trim() -ne '' -and -not $_.StartsWith('#') })
        foreach ($l in $lines) {
            $disc = Join-Path $f.DirectoryName $l.Trim()
            $sent = (Test-Path -LiteralPath $disc) -and -not $have.ContainsKey($disc)
            if (-not $sent -and -not (Test-Path -LiteralPath (Join-Path $To $l.Trim()))) { $have[$f.FullName] = 'lists discs EmuDeck has under other names (a fresh playlist is made there)'; break }
        }
    }
    return $have
}

# =====================================================================
# Check EmuDeck's folder: a report (changes nothing unless you say yes)
# =====================================================================
# A DAT as lookups: every ROM's "size:crc" -> game, and every game / ROM name -> game.
$script:DatIndexCache = @{}
function Get-DatIndex {
    param([string]$Dat)
    if ($script:DatIndexCache.ContainsKey($Dat)) { return $script:DatIndexCache[$Dat] }
    $ix = @{ Keys = @{}; Names = @{} }
    $text = [System.IO.File]::ReadAllText($Dat)
    foreach ($g in [regex]::Matches($text, '<game\s[^>]*?\bname="([^"]*)"[^>]*>(.*?)</game>', 'Singleline')) {
        $game = [System.Net.WebUtility]::HtmlDecode($g.Groups[1].Value)
        $ix.Names[$game] = $game
        foreach ($r in [regex]::Matches($g.Groups[2].Value, '<rom\s[^>]*?\bname="([^"]*)"[^>]*?\bsize="(\d+)"[^>]*?\bcrc="([0-9a-fA-F]{8})"')) {
            $ix.Keys["$($r.Groups[2].Value):$($r.Groups[3].Value.ToLowerInvariant())"] = $game
            $ix.Names[[System.IO.Path]::GetFileNameWithoutExtension([System.Net.WebUtility]::HtmlDecode($r.Groups[1].Value))] = $game
        }
    }
    $ix.Loose = @{}
    # Retail before demos / kiosks / betas, USA before other regions.
    foreach ($game in @($ix.Names.Values | Select-Object -Unique | Sort-Object { $_ -match '\((Demo|Kiosk|Beta|Proto|Sample|Promo)' }, { $_ -notmatch '\bUSA\b' })) {
        $lt = Get-LooseTitle $game
        if ($lt -and -not $ix.Loose.ContainsKey($lt)) { $ix.Loose[$lt] = $game }
    }
    $script:DatIndexCache[$Dat] = $ix
    return $ix
}

function Write-ListSection {
    param([string]$Title, [object[]]$Lines, [string]$Color = 'Yellow', [string]$Hint)
    if ($Lines.Count -eq 0) { return }
    Write-Host $Title -ForegroundColor $Color
    $Lines | Select-Object -First 15 | ForEach-Object { Write-Host "  $_" }
    if ($Lines.Count -gt 15) { Write-Host "  ...and $($Lines.Count - 15) more" }
    if ($Hint) { Write-Host "  $Hint" -ForegroundColor DarkGray }
    Write-Host ''
}

function Invoke-CheckRoms {
    param([string]$Console, [switch]$Yes)
    Assert-ConsoleName $Console
    $dir = Join-Path (Get-RomsDir) $Console
    if (-not (Test-Path -LiteralPath $dir)) { Write-Host "EmuDeck has no $Console folder ($dir)."; return }
    $all = @(Get-ChildItem -LiteralPath $dir -Recurse -File)
    Write-Host "Checking $dir  ($($all.Count) files)"
    Write-Host ''

    # 1. Download folders: zipped games in a subfolder, or a torrent's Redump / No-Intro tree.
    $dlTops = [ordered]@{}
    foreach ($f in $all) {
        $rel = $f.FullName.Substring($dir.Length).TrimStart('\')
        if ($rel -notmatch '\\') { continue }
        if ($f.Extension -in '.zip', '.7z', '.rar' -or $rel -match '(^|\\)(Redump|No-Intro)\\') {
            $top = $rel.Split('\')[0]
            if (-not $dlTops.Contains($top)) { $dlTops[$top] = New-Object System.Collections.ArrayList }
            $null = $dlTops[$top].Add($f)
        }
    }
    $inDl = @{}
    foreach ($k in $dlTops.Keys) { foreach ($f in $dlTops[$k]) { $inDl[$f.FullName] = $true } }
    $dlLines = @($dlTops.Keys | ForEach-Object { '{0}\   {1} files, {2}' -f $_, $dlTops[$_].Count, (Format-Size ([long](($dlTops[$_] | Measure-Object -Property Length -Sum).Sum))) })
    Write-ListSection "Download folders inside EmuDeck's folder ($($dlLines.Count)) - emulators don't look inside these" $dlLines -Hint "They belong in $(Join-Path $Root $Console), where a Clean sorts them."

    # What is left are games (and things that are not games, left alone).
    $notGames = '.txt', '.torrent', '.m3u', '.nfo', '.jpg', '.jpeg', '.png', '.xml', '.ini', '.cfg', '.json', '.db', '.sav', '.srm', '.state', '.lnk', '.url'
    $cia = @($all | Where-Object { $_.Extension -ieq '.cia' -and -not $inDl.ContainsKey($_.FullName) })
    $games = @($all | Where-Object { -not $inDl.ContainsKey($_.FullName) -and $notGames -notcontains $_.Extension.ToLowerInvariant() -and $_.Extension -ine '.cia' })

    # 2. Zipped disc games: disc emulators need them unzipped.
    if ($RedumpSources.ContainsKey($Console)) {
        $zipped = @($games | Where-Object { $_.Extension -in '.zip', '.7z', '.rar' } | ForEach-Object { $_.Name })
        Write-ListSection "Zipped disc games ($($zipped.Count)) - disc emulators can't run these" $zipped -Hint "Put them in $(Join-Path $Root $Console) and Clean with Unzip ON."
    }

    # 3. Recognise every game against the DAT: by name, else by content.
    $dat = Get-ConsoleDat $Console
    $known = @(); $renamed = @(); $unknown = @()
    if (-not $dat) { Write-Host "No DAT for $Console, so games can't be recognised ($(Get-Hint getdat) to get one)." -ForegroundColor DarkGray; Write-Host '' }
    else {
        $ix = Get-DatIndex $dat
        # Compressed images (.chd, .rvz...) don't keep the DAT's CRCs: by name only.
        $byNameOnly = '.chd', '.rvz', '.cso', '.wbfs', '.pbp', '.wua', '.nsp', '.xci'
        $toRead = @($games | Where-Object { -not $ix.Names.ContainsKey($_.BaseName) -and $_.Extension -ine '.zip' -and $byNameOnly -notcontains $_.Extension.ToLowerInvariant() -and $_.Length -le 1GB })
        $readSet = @{}
        foreach ($f in $toRead) { $readSet[$f.FullName] = $true }
        $readBytes = [long](($toRead | Measure-Object -Property Length -Sum).Sum)
        if ($readBytes -gt 200MB) { Write-Host "Reading $($toRead.Count) files ($(Format-Size $readBytes)) to recognise them..." -ForegroundColor DarkGray; Write-Host '' }
        foreach ($f in $games) {
            $game = $null; $how = 'name'
            if ($ix.Names.ContainsKey($f.BaseName)) { $game = $ix.Names[$f.BaseName] }
            elseif ($f.Extension -ieq '.zip') {
                $how = 'content'
                foreach ($k in @(try { Get-ZipCrcs $f.FullName -WithSize } catch { })) { if ($ix.Keys.ContainsKey($k)) { $game = $ix.Keys[$k]; break } }
            }
            elseif ($readSet.ContainsKey($f.FullName)) {
                $how = 'content'
                $k = "$($f.Length):$(Get-FileCrc $f)"
                if ($ix.Keys.ContainsKey($k)) { $game = $ix.Keys[$k] }
            }
            if (-not $game) {
                # Last try, by title only: a trimmed or renamed dump of a game the DAT knows.
                $lt = Get-LooseTitle $f.BaseName
                if ($lt -and $ix.Loose.ContainsKey($lt)) { $game = $ix.Loose[$lt]; $how = 'title' }
            }
            $entry = [pscustomobject]@{ File = $f; Game = $game; Key = ($f.BaseName -replace '\s*\(Track \d+\)', ''); How = $how }
            if (-not $game) { $unknown += $entry }
            elseif ($how -ne 'name') { $renamed += $entry; $known += $entry }
            else { $known += $entry }
        }

        Write-ListSection "Download-style names ($($renamed.Count)) - recognised by content, or (~) by title only" @($renamed | ForEach-Object { "$($_.File.Name)  $(if ($_.How -eq 'title') { '~' } else { '=' })  $($_.Game)" }) -Color Cyan `
            -Hint 'Fine to keep. Not renamed on purpose: your saves are named after the file.'

        # 4. The same game more than once (by any name), or in two formats (.chd and .cue).
        $twice = @()
        foreach ($g in ($known | Group-Object Game | Where-Object { @($_.Group.Key | Sort-Object -Unique).Count -gt 1 })) {
            $twice += "$($g.Name):  " + (@($g.Group | Where-Object { $_.File.Extension -notin '.bin' } | ForEach-Object { $_.File.Name }) -join '  +  ')
        }
        foreach ($g in ($known | Group-Object Key | Where-Object { $_.Group.File.Extension -contains '.chd' -and @($_.Group.File.Extension | Where-Object { $_ -in '.cue', '.iso', '.gdi' }).Count -gt 0 })) {
            $twice += "$($g.Name):  both .chd and the uncompressed original"
        }
        Write-ListSection "The same game more than once ($($twice.Count))" $twice -Hint 'Keep the one your saves belong to; the other only takes space.'

        # 5. Several versions of one game (older revision next to a newer one, other regions).
        $versions = @()
        foreach ($t in (@($known | Select-Object -ExpandProperty Game -Unique) | Group-Object { Get-TitleKey $_ } | Where-Object { $_.Count -gt 1 })) {
            $versions += ($t.Group -join '  +  ')
        }
        Write-ListSection "Several versions of one game ($($versions.Count))" $versions -Color Cyan -Hint 'Usually an older revision next to the newest; a Clean keeps only the newest.'

        Write-ListSection "Not in the DAT ($($unknown.Count)) - hacks, translations, homebrew, or files the DAT doesn't list" @($unknown | ForEach-Object { $_.File.Name }) -Color DarkGray -Hint 'Left alone.'
    }

    if ($cia.Count -gt 0) { Write-Host "$($cia.Count) .cia files (3DS installs, e.g. from Super Injector) - left alone." -ForegroundColor DarkGray; Write-Host '' }

    # 6. Disc images that 4) Compress would shrink.
    $kind = Get-CompressKind $Console
    if ($kind) {
        $exts = @{ chd = @('.cue', '.gdi', '.iso'); rvz = @('.iso', '.gcm', '.wbfs'); cso = @('.iso') }[$kind]
        $big = @($games | Where-Object { $exts -contains $_.Extension.ToLowerInvariant() -and $_.DirectoryName -eq $dir })
        if ($big.Count -gt 0) { Write-Host "$($big.Count) disc images could be compressed to .$kind - $(Get-Hint compress)." -ForegroundColor Cyan; Write-Host '' }
    }

    Write-Host "Checked: $($games.Count) games$(if ($dat) { ", $($known.Count) recognised" })." -ForegroundColor Green

    # The one thing this offers to do: move download folders to the raw folder (same drive: instant).
    if ($dlTops.Count -gt 0) {
        $raw = Join-Path $Root $Console
        Write-Host ''
        if (-not $Yes) {
            $a = (Read-Host "Move the download folders into $raw so a Clean can sort them? (y/N)").Trim()
            if ($a -notmatch '^[Yy]') { Write-Host 'Left as they are.'; return }
        }
        $moved = 0; $kept = 0
        foreach ($top in $dlTops.Keys) {
            foreach ($f in $dlTops[$top]) {
                $target = Join-Path $raw $f.FullName.Substring($dir.Length).TrimStart('\')
                if (Test-Path -LiteralPath $target) { $kept++; continue }   # never overwrite
                New-Item -ItemType Directory -Force -Path (Split-Path $target -Parent) | Out-Null
                Move-Item -LiteralPath $f.FullName -Destination $target
                $moved++
            }
            # Remove the folders left empty.
            $topDir = Join-Path $dir $top
            if (Test-Path -LiteralPath $topDir) {
                Get-ChildItem -LiteralPath $topDir -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending |
                    Where-Object { @(Get-ChildItem -LiteralPath $_.FullName -Force).Count -eq 0 } | Remove-Item -Force
                if (@(Get-ChildItem -LiteralPath $topDir -Force).Count -eq 0) { Remove-Item -LiteralPath $topDir -Force }
            }
        }
        Write-Host "Moved $moved files into $raw$(if ($kept) { " ($kept left: a file with that name is already there)" })." -ForegroundColor Green
    }
}

# =====================================================================
# Doctor: is everything this program needs in place?
# =====================================================================
function Write-Check {
    param([bool]$Ok, [string]$What, [string]$Detail, [switch]$Warn)
    $tag = $(if ($Ok) { ' ok ' } elseif ($Warn) { 'note' } else { ' !! ' })
    $color = $(if ($Ok) { 'Green' } elseif ($Warn) { 'Yellow' } else { 'Red' })
    Write-Host ('  [{0}] {1,-26} {2}' -f $tag, $What, $Detail) -ForegroundColor $color
}

function Invoke-Doctor {
    Write-Host 'Health check (changes nothing)'
    Write-Host ''
    Write-Check $true 'PowerShell' "$($PSVersionTable.PSVersion)"
    $probe = Join-Path $Root ('.write-test-' + [guid]::NewGuid().ToString('N'))
    try { [System.IO.File]::WriteAllText($probe, 'x'); Remove-Item -LiteralPath $probe -Force; Write-Check $true 'This folder' "$Root (can write)" }
    catch { Write-Check $false 'This folder' "$Root - can't write here: $($_.Exception.Message)" }

    $igirExe = Join-Path $Root 'igir.exe'
    if (-not (Test-Path -LiteralPath $igirExe)) { $cmd = Get-Command igir -ErrorAction SilentlyContinue; if ($cmd) { $igirExe = $cmd.Source } }
    $ver = Get-IgirVersion $igirExe
    if ($ver) { Write-Check $true 'igir' "v$ver  ($igirExe)" }
    else { Write-Check $false 'igir' "not found - $(Get-Hint igir) to download it" }
    $tar = Join-Path $env:SystemRoot 'System32\tar.exe'
    Write-Check (Test-Path -LiteralPath $tar) 'tar (big .7z/.rar)' $(if (Test-Path -LiteralPath $tar) { $tar } else { 'missing (Windows 10 1803+ has it); big multi-game .7z/.rar archives cannot be unpacked' }) -Warn

    $roms = Get-RomsDir
    if (Test-Path -LiteralPath $roms) { Write-Check $true 'EmuDeck roms folder' "$roms ($(@(Get-ChildItem -LiteralPath $roms -Directory).Count) console folders)" }
    else { Write-Check $false 'EmuDeck roms folder' "$roms is not there - $(Get-Hint setup) to run setup" }
    $bios = Get-BiosDir
    Write-Check (Test-Path -LiteralPath $bios) 'EmuDeck bios folder' $(if (Test-Path -LiteralPath $bios) { $bios } else { "$bios is not there (BIOS checks will say missing)" }) -Warn

    foreach ($t in @(@('chdman.exe', 'CHD (PS1, PS2...)'), @('DolphinTool.exe', 'RVZ (GameCube, Wii)'), @('ciso.exe', 'CSO (PSP)'))) {
        $p = Find-Tool $t[0]
        Write-Check ([bool]$p) "Compress: $($t[0])" $(if ($p) { "$p" } else { "not found - $($t[1]) can't be compressed (comes with EmuDeck)" }) -Warn
    }

    # qBittorrent, for Get from torrent.
    $ini = Join-Path $env:APPDATA 'qBittorrent\qBittorrent.ini'
    if (-not (Test-Path -LiteralPath $ini)) { Write-Check $false 'qBittorrent' "not installed (only needed for Get from torrent; $(Get-Hint install) to install it)" -Warn }
    else {
        $iniText = Get-Content -LiteralPath $ini -Raw
        $webOn = $iniText -match '(?m)^WebUI\\Enabled=true'
        $noAuth = $iniText -match '(?m)^WebUI\\LocalHostAuth=false'
        if (-not $webOn -or -not $noAuth) { Write-Check $false 'qBittorrent Web UI' "$QbitHowTo (Or $(Get-Hint install) and it does it for you.)" }
        elseif (-not (Get-Process qbittorrent -ErrorAction SilentlyContinue)) { Write-Check $true 'qBittorrent Web UI' 'set up right (qBittorrent is closed now; Get from torrent needs it open)' }
        else {
            try { $null = Connect-Qbit; Write-Check $true 'qBittorrent Web UI' "answering at $($script:Qbit.Base)" }
            catch { Write-Check $false 'qBittorrent Web UI' $_.Exception.Message }
        }
    }

    # Free space where the work happens.
    $drives = @([System.IO.Path]::GetPathRoot($Root))
    if (Test-Path -LiteralPath $roms) { $drives += [System.IO.Path]::GetPathRoot($roms) }
    foreach ($d in ($drives | Sort-Object -Unique)) {
        $di = New-Object System.IO.DriveInfo $d
        $pct = [math]::Round(100 * $di.AvailableFreeSpace / [math]::Max([long]1, $di.TotalSize))
        Write-Check ($pct -ge 10) "Free space $d" "$(Format-Size $di.AvailableFreeSpace) of $(Format-Size $di.TotalSize) ($pct%)" -Warn
    }

    # DATs: one per ready console, and how old (new dumps arrive all the time).
    Write-Host ''
    Write-Host '  DATs:'
    $datsRoot = Join-Path $Root '_dats'
    $any = $false
    if (Test-Path -LiteralPath $datsRoot) {
        foreach ($c in @(Get-ChildItem -LiteralPath $datsRoot -Directory | Sort-Object Name | ForEach-Object { $_.Name })) {
            $any = $true
            $d = Get-ConsoleDat $c
            if (-not $d) { Write-Check $false $c "folder but no .dat/.xml in it ($(Get-Hint getdat))"; continue }
            # The date the DAT was made is in its name: (20261006-003425) or (2026-06-15 03-41-38).
            $leaf = Split-Path $d -Leaf
            $made = (Get-Item -LiteralPath $d).LastWriteTime
            $m = [regex]::Match($leaf, '\((\d{4})-?(\d{2})-?(\d{2})[ -]\d')
            if ($m.Success) { $made = Get-Date -Year ([int]$m.Groups[1].Value) -Month ([int]$m.Groups[2].Value) -Day ([int]$m.Groups[3].Value) }
            $age = [int]((Get-Date) - $made).TotalDays
            Write-Check ($age -le 180) $c "made $($made.ToString('yyyy-MM-dd')) ($age days)  $leaf$(if ($age -gt 180) { " - $(Get-Hint getdat) for a newer one" })" -Warn
        }
    }
    if (-not $any) { Write-Check $false 'DATs' "none yet - $(Get-Hint getdat)" }
    if (Test-Path -LiteralPath $RatingsFile) {
        $age = ((Get-Date) - (Get-Item -LiteralPath $RatingsFile).LastWriteTime).Days
        Write-Check ($age -le 180) 'Popularity ratings' "$age days old (LaunchBox; refreshed when you use Keep only the most popular)" -Warn
    }
    else { Write-Check $true 'Popularity ratings' 'not downloaded yet (only needed for Keep only the most popular)' }
}

# =====================================================================
# One action on several consoles, each with its own saved choices
# =====================================================================
# The arguments Preview / Clean / Get from torrent get from a console's saved choices.
function Get-RangeArgs {
    param([string]$Console, $S)
    $range = @{
        Console         = $Console
        Region          = ($S.Region -split ',')
        KeepUnlicensed  = [bool]$S.KeepUnlicensed
        KeepAftermarket = [bool]$S.KeepAftermarket
        Top             = [int]$S.Top
        Report          = [bool]$S.Report
    }
    if ($Dat) { $range['Dat'] = $Dat }
    return $range
}

function Start-SeveralConsoles {
    param([string[]]$Consoles)
    Show-Header
    Write-Host 'One action on several consoles'
    Write-Host ''
    for ($i = 0; $i -lt $Consoles.Count; $i++) { Write-Host ('  {0,2}) {1}' -f ($i + 1), $Consoles[$i]) }
    Write-Host ''
    $pick = (Read-Host 'Which? A for all, or numbers split by spaces (Enter to go back)').Trim()
    if ($pick -eq '') { return }
    $chosen = @()
    if ($pick -match '^[Aa]$') { $chosen = @($Consoles) }
    else {
        foreach ($x in @($pick -split '\s+' | Where-Object { $_ -ne '' })) {
            $xn = 0
            if ([int]::TryParse($x, [ref]$xn) -and $xn -ge 1 -and $xn -le $Consoles.Count) { $chosen += $Consoles[$xn - 1] }
        }
        $chosen = @($chosen | Select-Object -Unique)
    }
    if ($chosen.Count -eq 0) { return }

    Show-Header
    Write-Host "Consoles: $($chosen -join ', ')"
    Write-Host ''
    Write-Host '  1) Preview           changes nothing'
    Write-Host '  2) Clean             each with its saved choices (shown below)'
    Write-Host '  3) Compress          disc consoles only; deletes each original once compressed'
    Write-Host '  4) Send to EmuDeck   skips games already there'
    Write-Host '  5) Check EmuDeck folder   report only'
    Write-Host '  B) Back'
    Write-Host ''
    $a = (Read-Host 'Pick a number').Trim()
    $action = @{ '1' = 'Preview'; '2' = 'Clean'; '3' = 'Compress'; '4' = 'Send to EmuDeck'; '5' = 'Check EmuDeck folder' }[$a]
    if (-not $action) { return }
    if ($action -eq 'Compress') { $chosen = @($chosen | Where-Object { Get-CompressKind $_ }) }
    if ($chosen.Count -eq 0) { Write-Host 'None of these is a disc console; nothing to compress.'; Wait-Enter; return }

    Write-Host ''
    if ($action -in 'Preview', 'Clean') {
        foreach ($c in $chosen) {
            $s = Get-ConsoleSettings $c
            $how = $(if ($action -eq 'Clean') { "   [$($s.Mode)$(if ($s.Extract -and $s.Mode -ne 'link') { ' + unzip' })]" })
            Write-Host ('  {0,-12} {1}{2}' -f $c, (Format-Range $s), $how)
        }
        Write-Host '  (change a console''s choices on its own menu)' -ForegroundColor DarkGray
        Write-Host ''
    }
    if ($action -ne 'Preview' -and $action -ne 'Check EmuDeck folder') {
        $ok = (Read-Host "$action $($chosen.Count) consoles without asking again for each? (y/N)").Trim()
        if ($ok -notmatch '^[Yy]') { Write-Host 'Cancelled.'; Wait-Enter; return }
    }

    $results = [ordered]@{}
    foreach ($c in $chosen) {
        Write-Host ''
        Write-Host ('=' * 50) -ForegroundColor Cyan
        Write-Host "   $c - $action" -ForegroundColor Cyan
        Write-Host ('=' * 50) -ForegroundColor Cyan
        try {
            $s = Get-ConsoleSettings $c
            $range = Get-RangeArgs $c $s
            $range['Root'] = $Root
            if ($Igir) { $range['Igir'] = $Igir }
            switch ($action) {
                'Preview' { Invoke-Clean @range -Preview }
                'Clean' { Invoke-Clean @range -Mode $s.Mode -Extract:([bool]$s.Extract -and $s.Mode -ne 'link') -Yes }
                'Compress' { Invoke-Compress -Console $c -Yes }
                'Send to EmuDeck' { Invoke-SendToEmuDeck -Console $c -Yes -NoClearPrompt }
                'Check EmuDeck folder' { Invoke-CheckRoms -Console $c -Yes:$false }
            }
            $results[$c] = 'done'
        }
        catch {
            Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red
            $results[$c] = "problem: $($_.Exception.Message)"
        }
    }
    Write-Host ''
    Write-Host '---------------------------------------------'
    Write-Host "$action - summary"
    foreach ($k in $results.Keys) {
        Write-Host ('  {0,-12} {1}' -f $k, $results[$k]) -ForegroundColor $(if ($results[$k] -eq 'done') { 'Green' } else { 'Red' })
    }
    Wait-Enter
}

# =====================================================================
# Send to EmuDeck: move the clean set into EmuDeck's roms folder
# =====================================================================
function Invoke-SendToEmuDeck {
    param([string]$Console, [switch]$Yes, [switch]$NoClearPrompt)
    Assert-ConsoleName $Console

    $from = Join-Path (Join-Path $Root '_clean') $Console
    $roms = Get-RomsDir
    $to = Join-Path $roms $Console

    if (-not (Test-Path -LiteralPath $roms)) { throw "Can't find EmuDeck's roms folder: $roms (pass -RomsDir)" }
    if (-not (Test-Path -LiteralPath $from)) { throw "Nothing to send: there is no clean set ($from). Run a Clean first." }
    $files = @(Get-ChildItem -LiteralPath $from -Recurse -File)
    if ($files.Count -eq 0) {
        Write-Host "Everything from the clean set is already in EmuDeck ($from is empty)."
        if (-not $NoClearPrompt) { Request-ClearLeftovers $Console }
        return
    }

    # What EmuDeck's folder already has: by name without extension (so "FireRed.gba"
    # there counts as having "FireRed.zip"), or by content under any other name.
    Write-Host 'Checking which games EmuDeck already has (by name and by content)...'
    $have = Get-AlreadyThere -Files $files -To $to -Dat (Get-ConsoleDat $Console)
    $move = @(); $skip = @()
    foreach ($f in $files) {
        if ($have.ContainsKey($f.FullName)) { $skip += [pscustomobject]@{ File = $f; Why = $have[$f.FullName] } }
        else { $move += $f }
    }
    $bytes = ($move | Measure-Object -Property Length -Sum).Sum
    if (-not $bytes) { $bytes = 0 }

    Write-Host "From:  $from"
    Write-Host "To:    $to"
    Write-Host ''
    Write-Host "Files to move:            $($move.Count)  ($(Format-Size $bytes))"
    Write-Host "Skipped (already there):  $($skip.Count)"
    $skip | Select-Object -First 10 | ForEach-Object { Write-Host "  $($_.File.Name)  - $($_.Why)" }
    if ($skip.Count -gt 10) { Write-Host "  ...and $($skip.Count - 10) more" }
    Write-Host 'Nothing in the EmuDeck folder is overwritten or deleted.'
    Write-Host ''
    if ($move.Count -eq 0) { Write-Host 'Nothing new to move.'; if (-not $NoClearPrompt) { Request-ClearLeftovers $Console }; return }

    if (-not $Yes) {
        $answer = (Read-Host 'Move them now? (y/N)').Trim()
        if ($answer -notmatch '^[Yy]') { Write-Host 'Cancelled. Nothing was moved.'; return }
    }

    New-Item -ItemType Directory -Force -Path $to | Out-Null
    $moved = 0
    foreach ($f in $move) {
        $rel = $f.FullName.Substring($from.Length).TrimStart('\', '/')
        $target = Join-Path $to $rel
        New-Item -ItemType Directory -Force -Path (Split-Path $target -Parent) | Out-Null
        if (Test-Path -LiteralPath $target) { continue }   # never overwrite
        Move-Item -LiteralPath $f.FullName -Destination $target
        $moved++
    }
    Write-Host "Moved $moved files into $to" -ForegroundColor Green
    if ($skip.Count -gt 0) {
        Write-Host "$($skip.Count) skipped files are still in $from (delete them yourself if you don't need them)."
    }
    $null = Update-M3u $to
    if (Get-CompressKind $Console) { Write-Host "Tip: $(Get-Hint compress) to shrink disc games (it works on EmuDeck's folder too)." }
    if (-not $NoClearPrompt) { Request-ClearLeftovers $Console }
}

function Get-RomsDir {
    if ($RomsDir) { return $RomsDir }
    $saved = Get-Settings
    if ($saved -and $saved.RomsDir -and (Test-Path -LiteralPath $saved.RomsDir)) { return $saved.RomsDir }
    return (Join-Path (Split-Path $Root -Parent) 'roms')
}

# =====================================================================
# Setup: find EmuDeck's roms folder, mirror its console folders, save it
# =====================================================================
function Invoke-Setup {
    Write-Host 'Setup: finding EmuDeck''s roms folder.'
    Write-Host ''
    $parent = Split-Path $Root -Parent

    # Candidates: ..\roms first, then any "roms" folder a little deeper in the parent.
    $found = @()
    # ..\roms, or ..\..\roms if this folder sits one level deeper (Emulation\Tools\RomCleaner).
    foreach ($up in @($parent, (Split-Path $parent -Parent))) {
        if (-not $up -or $found.Count -gt 0) { continue }
        $direct = Join-Path $up 'roms'
        if (Test-Path -LiteralPath $direct) { $found += (Resolve-Path -LiteralPath $direct).Path }
    }
    if ($found.Count -eq 0) {
        $found = @(Get-ChildItem -LiteralPath $parent -Directory -Recurse -Depth 2 -Filter 'roms' -ErrorAction SilentlyContinue |
            Where-Object { -not $_.FullName.StartsWith($Root, [System.StringComparison]::OrdinalIgnoreCase) } |
            ForEach-Object { $_.FullName })
    }

    $roms = $null
    if ($found.Count -eq 1) {
        $consolesThere = @(Get-ChildItem -LiteralPath $found[0] -Directory).Count
        Write-Host "Found: $($found[0])  ($consolesThere console folders)"
        $ok = (Read-Host 'Use this one? (Y/n)').Trim()
        if ($ok -notmatch '^[Nn]') { $roms = $found[0] }
    }
    elseif ($found.Count -gt 1) {
        Write-Host 'Found more than one:'
        for ($i = 0; $i -lt $found.Count; $i++) { Write-Host ('  {0}) {1}' -f ($i + 1), $found[$i]) }
        $pick = (Read-Host 'Pick a number (or press Enter to type a path)').Trim()
        $pn = 0
        if ([int]::TryParse($pick, [ref]$pn) -and $pn -ge 1 -and $pn -le $found.Count) { $roms = $found[$pn - 1] }
    }
    else {
        Write-Host "No roms folder found in $parent."
        if (-not (Get-InstalledApp '^EmuDeck')) {
            Write-Host "EmuDeck does not seem to be installed on this PC. Cancel here, then $(Get-Hint install) to install it." -ForegroundColor Yellow
        }
    }
    if (-not $roms) {
        $typed = (Read-Host 'Type the full path of EmuDeck''s roms folder (or press Enter to cancel)').Trim().Trim('"')
        if (-not $typed) { Write-Host 'Setup cancelled. Nothing was changed.'; return }
        if (-not (Test-Path -LiteralPath $typed)) { throw "That folder does not exist: $typed" }
        $roms = (Resolve-Path -LiteralPath $typed).Path
    }

    # Mirror the console folders, so raw downloads go in a folder with the right name.
    $made = 0
    foreach ($d in @(Get-ChildItem -LiteralPath $roms -Directory)) {
        $mine = Join-Path $Root $d.Name
        if (-not (Test-Path -LiteralPath $mine)) { New-Item -ItemType Directory -Path $mine | Out-Null; $made++ }
    }

    Save-Settings @{ RomsDir = $roms; SetupDate = (Get-Date).ToString('yyyy-MM-dd HH:mm') }   # keeps each console's saved choices

    Write-Host ''
    Write-Host "EmuDeck roms folder saved: $roms" -ForegroundColor Green
    Write-Host "Console folders created here: $made (the rest already existed)"
    Write-Host 'Put each raw download in the folder with the same name as its EmuDeck folder (for example gba).'
    if (-not (Test-Path -LiteralPath (Join-Path $Root 'igir.exe'))) {
        Write-Host ''
        Write-Host "igir.exe is missing from this folder. $(Get-Hint igir -Capital) to download it." -ForegroundColor Yellow
    }
}

# =====================================================================
# Update igir from its official GitHub releases
# =====================================================================
function Get-IgirVersion {
    param([string]$Exe)
    if (-not (Test-Path -LiteralPath $Exe)) { return $null }
    $out = (& $Exe --help 2>&1 | Out-String)
    $m = [regex]::Match($out, 'v(\d+\.\d+\.\d+)')
    if ($m.Success) { return [version]$m.Groups[1].Value }
    return $null
}

function Invoke-UpdateIgir {
    $exe = Join-Path $Root 'igir.exe'
    $have = Get-IgirVersion $exe
    if ($have) { Write-Host "Installed igir: v$have" } else { Write-Host 'Installed igir: none' }

    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $rel = Invoke-RestMethod -UseBasicParsing -Uri 'https://api.github.com/repos/emmercm/igir/releases/latest' -Headers @{ 'User-Agent' = 'ROM-Cleaner' }
    $latest = [version]($rel.tag_name.TrimStart('v'))
    Write-Host "Latest igir:    v$latest  (released $(([datetime]$rel.published_at).ToString('yyyy-MM-dd')))"
    if ($have -and $have -ge $latest) { Write-Host 'Already up to date.' -ForegroundColor Green; return }

    $arch = 'x64'
    if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { $arch = 'arm64' }
    $asset = $rel.assets | Where-Object { $_.name -like "*Windows-$arch.zip" } | Select-Object -First 1
    if (-not $asset) { throw "No Windows ($arch) download found in igir v$latest." }

    $answer = (Read-Host "Download $($asset.name) ($([math]::Round($asset.size / 1MB, 1)) MB) and swap it in? (Y/n)").Trim()
    if ($answer -match '^[Nn]') { Write-Host 'Cancelled.'; return }

    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("romclean-igir-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $zip = Join-Path $tmp $asset.name
        Invoke-WebRequest -UseBasicParsing -Uri $asset.browser_download_url -OutFile $zip -Headers @{ 'User-Agent' = 'ROM-Cleaner' }
        # GitHub lists a SHA-256 for each release file: refuse a download that does not match.
        if ($asset.digest -match '^sha256:(?<h>[0-9a-fA-F]{64})$') {
            if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $Matches['h']) { throw "The download does not match GitHub's checksum. Nothing was changed." }
            Write-Host 'Checksum matches the one GitHub lists.' -ForegroundColor Green
        }
        Expand-Archive -LiteralPath $zip -DestinationPath $tmp
        $new = Get-ChildItem -LiteralPath $tmp -Recurse -Filter 'igir.exe' | Select-Object -First 1
        if (-not $new) { throw 'The download did not contain igir.exe.' }
        if ((Get-IgirVersion $new.FullName) -ne $latest) { throw 'The downloaded igir did not start correctly; kept the old one.' }

        # Keep the old one until the new one is in place.
        $old = "$exe.old"
        if (Test-Path -LiteralPath $exe) { Move-Item -LiteralPath $exe -Destination $old -Force }
        try { Move-Item -LiteralPath $new.FullName -Destination $exe }
        catch { if (Test-Path -LiteralPath $old) { Move-Item -LiteralPath $old -Destination $exe -Force }; throw }
        Remove-Item -LiteralPath $old -Force -ErrorAction SilentlyContinue
        Write-Host "igir updated to v$latest." -ForegroundColor Green
    }
    finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

# =====================================================================
# Install EmuDeck and qBittorrent from their official GitHub releases
# =====================================================================
# An installed program's entry in Windows' "Installed apps" list, or $null.
function Get-InstalledApp {
    param([string]$NamePattern)
    foreach ($key in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall',
                       'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall',
                       'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall')) {
        foreach ($item in @(Get-ChildItem -LiteralPath $key -ErrorAction SilentlyContinue)) {
            try { $p = Get-ItemProperty -LiteralPath $item.PSPath -ErrorAction Stop } catch { continue }   # a few entries have odd values
            if ($p.DisplayName -and $p.DisplayName -match $NamePattern) { return $p }
        }
    }
    return $null
}

# Download a release file from GitHub, check its published SHA-256, run the installer.
function Install-GitHubApp {
    param([string]$Name, [string]$Repo, [string]$AssetLike, [string]$SilentArg)
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $rel = Invoke-RestMethod -UseBasicParsing -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ 'User-Agent' = 'ROM-Cleaner' }
    $asset = $rel.assets | Where-Object { $_.name -like $AssetLike -and $_.name -notlike '*lt20*' } | Select-Object -First 1
    if (-not $asset) { throw "No Windows installer found in $Name $($rel.tag_name) on GitHub ($Repo)." }

    Write-Host "Latest $Name`: $($rel.tag_name)  ($($asset.name), $(Format-Size $asset.size))"
    $answer = (Read-Host "Download it from github.com/$Repo and install? (Y/n)").Trim()
    if ($answer -match '^[Nn]') { Write-Host 'Skipped.'; return $false }

    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("romclean-install-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $file = Join-Path $tmp $asset.name
        Write-Host 'Downloading (this can take a minute)...'
        $old = $ProgressPreference; $ProgressPreference = 'SilentlyContinue'   # the progress bar makes big downloads very slow in Windows PowerShell
        try { Invoke-WebRequest -UseBasicParsing -Uri $asset.browser_download_url -OutFile $file -Headers @{ 'User-Agent' = 'ROM-Cleaner' } }
        finally { $ProgressPreference = $old }

        if ($asset.digest -match '^sha256:(?<h>[0-9a-fA-F]{64})$') {
            if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $Matches['h']) { throw "The download does not match GitHub's checksum. Nothing was installed." }
            Write-Host 'Checksum matches the one GitHub lists.' -ForegroundColor Green
        }
        else { Write-Host 'GitHub lists no checksum for this file; skipping that check.' -ForegroundColor Yellow }

        if ($SilentArg) { Write-Host "Installing $Name (Windows may ask for permission)..." }
        else { Write-Host "Starting the $Name installer. Finish it, then this continues." }
        $run = @{ FilePath = $file; Wait = $true; PassThru = $true }
        if ($SilentArg) { $run.ArgumentList = $SilentArg }
        $proc = Start-Process @run
        if ($proc.ExitCode -ne 0) { throw "The $Name installer stopped with code $($proc.ExitCode)." }
    }
    finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
    return $true
}

# qBittorrent's Web UI is how Get from torrent talks to it. Turns it on, with
# "Bypass authentication for clients on localhost", in qBittorrent.ini.
function Test-QbitWebUi {
    $ini = Join-Path $env:APPDATA 'qBittorrent\qBittorrent.ini'
    if (-not (Test-Path -LiteralPath $ini)) { return $false }
    $t = [System.IO.File]::ReadAllText($ini)
    return ($t -match '(?m)^WebUI\\Enabled=true' -and $t -match '(?m)^WebUI\\LocalHostAuth=false')
}

function Set-QbitWebUi {
    if (Get-Process qbittorrent -ErrorAction SilentlyContinue) {
        Write-Host 'qBittorrent is open, and it rewrites its settings when it closes.' -ForegroundColor Yellow
        Write-Host 'Close it first (right-click its tray icon, then Exit).'
        Read-Host 'Press Enter once it is closed' | Out-Null
        if (Get-Process qbittorrent -ErrorAction SilentlyContinue) { throw 'qBittorrent is still open, so its settings were not changed.' }
    }
    $dir = Join-Path $env:APPDATA 'qBittorrent'
    $ini = Join-Path $dir 'qBittorrent.ini'
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    $text = ''
    if (Test-Path -LiteralPath $ini) {
        $text = [System.IO.File]::ReadAllText($ini)
        $bak = "$ini.before-romcleaner"
        if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $ini -Destination $bak }
    }
    $nl = "`r`n"; if ($text -and -not $text.Contains("`r`n")) { $nl = "`n" }
    $lines = New-Object 'System.Collections.Generic.List[string]'
    if ($text) { foreach ($l in ($text -split "`r?`n")) { $lines.Add($l) } }

    $start = $lines.IndexOf('[Preferences]')
    if ($start -lt 0) {
        if ($lines.Count -gt 0 -and $lines[$lines.Count - 1] -ne '') { $lines.Add('') }
        $lines.Add('[Preferences]')
        $start = $lines.Count - 1
    }
    foreach ($kv in @(@('WebUI\Enabled', 'true'), @('WebUI\LocalHostAuth', 'false'))) {
        $end = $start + 1
        while ($end -lt $lines.Count -and -not $lines[$end].StartsWith('[')) { $end++ }
        $at = -1
        for ($i = $start + 1; $i -lt $end; $i++) { if ($lines[$i].StartsWith("$($kv[0])=")) { $at = $i; break } }
        if ($at -ge 0) { $lines[$at] = "$($kv[0])=$($kv[1])" } else { $lines.Insert($start + 1, "$($kv[0])=$($kv[1])") }
    }
    [System.IO.File]::WriteAllText($ini, ($lines -join $nl), (New-Object System.Text.UTF8Encoding($false)))
    Write-Host 'qBittorrent Web UI is on (localhost only, no password needed from this PC).' -ForegroundColor Green
}

function Invoke-InstallTools {
    Write-Host 'Install EmuDeck and qBittorrent (each from its official GitHub releases)'
    Write-Host ''

    # ---- EmuDeck
    $emu = Get-InstalledApp '^EmuDeck'
    $roms = Get-RomsDir
    if ($emu) { Write-Host "EmuDeck:      installed ($($emu.DisplayName))" -ForegroundColor Green }
    else {
        Write-Host 'EmuDeck:      not found on this PC'
        $ask = 'Install EmuDeck now? (Y/n)'; $wantDefault = $true
        if (Test-Path -LiteralPath $roms) {
            Write-Host "              (but there is a roms folder at $roms, so you may already have it)"
            $ask = 'Install EmuDeck anyway? (y/N)'; $wantDefault = $false
        }
        $a = (Read-Host $ask).Trim()
        $want = $wantDefault; if ($a) { $want = ($a -match '^[Yy]') }
        if ($want) {
            if (Install-GitHubApp -Name 'EmuDeck' -Repo 'EmuDeck/emudeck-electron' -AssetLike 'EmuDeck-Setup-*.exe' -SilentArg $null) {
                Write-Host ''
                Write-Host 'Next: open EmuDeck and go through its own setup (pick where Emulation lives).' -ForegroundColor Cyan
                Write-Host 'Then put this RomCleaner folder inside that Emulation folder, next to "roms",'
                Write-Host "and $(Get-Hint setup) so ROM Cleaner finds it."
            }
        }
    }

    # ---- qBittorrent
    Write-Host ''
    $qb = Get-InstalledApp '^qBittorrent'
    if ($qb) { Write-Host "qBittorrent:  installed ($($qb.DisplayName))" -ForegroundColor Green }
    else {
        Write-Host 'qBittorrent:  not found on this PC (only needed for Get from torrent)'
        $a = (Read-Host 'Install qBittorrent now? (y/N)').Trim()
        if ($a -match '^[Yy]') {
            if (Install-GitHubApp -Name 'qBittorrent' -Repo 'qbittorrent/qBittorrent' -AssetLike 'qbittorrent_*_x64_setup.exe' -SilentArg '/S') {
                $qb = Get-InstalledApp '^qBittorrent'
                if ($qb) { Write-Host "qBittorrent installed ($($qb.DisplayName))." -ForegroundColor Green }
                else { Write-Host 'The installer finished, but qBittorrent does not show up yet. Check the Health check (H).' -ForegroundColor Yellow }
            }
        }
    }
    if ($qb) {
        if (Test-QbitWebUi) { Write-Host 'qBittorrent Web UI: already on' -ForegroundColor Green }
        else {
            Write-Host 'qBittorrent Web UI: off. Get from torrent needs it on (localhost only).'
            $a = (Read-Host 'Turn it on for you? (Y/n)').Trim()
            if ($a -notmatch '^[Nn]') { Set-QbitWebUi }
        }
    }
}

function Request-ClearLeftovers {
    param([string]$Console)
    Write-Host ''
    $answer = (Read-Host 'Clear the leftovers now (raw download + duplicates, frees the space)? (y/N)').Trim()
    if ($answer -match '^[Yy]') {
        Write-Host ''
        Invoke-ClearLeftovers -Console $Console
    }
}

# =====================================================================
# Clear leftovers: once the clean set is in EmuDeck, delete what is left
# =====================================================================
# Deletes for good (to actually free the space), but only after checking the
# clean set really is in EmuDeck, and only after you say yes.
function Invoke-ClearLeftovers {
    param([string]$Console)
    Assert-ConsoleName $Console

    $raw   = Join-Path $Root $Console
    $clean = Join-Path (Join-Path $Root '_clean') $Console
    $to    = Join-Path (Get-RomsDir) $Console

    # Safety 0: there must be a clean set (a Clean creates _clean\<console> and
    # Send leaves it there). Without one, the raw download is all you have.
    if (-not (Test-Path -LiteralPath $clean)) {
        $rawLeft = @(Get-ChildItem -LiteralPath $raw -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 1)
        if ($rawLeft.Count -eq 0) { Write-Host 'Nothing to clear.'; return }
        throw "There is no clean set for $Console ($clean). Run a Clean and Send to EmuDeck first; nothing was deleted."
    }

    # Safety 1: EmuDeck's folder must have games in it.
    $inRoms = @()
    if (Test-Path -LiteralPath $to) { $inRoms = @(Get-ChildItem -LiteralPath $to -Recurse -File) }
    if ($inRoms.Count -eq 0) { throw "EmuDeck's $Console folder ($to) is empty. Send the clean set first; nothing was deleted." }
    # Safety 2: everything still in _clean must already be in EmuDeck (a duplicate,
    # by name or by content - the same test Send uses).
    $leftClean = @()
    if (Test-Path -LiteralPath $clean) { $leftClean = @(Get-ChildItem -LiteralPath $clean -Recurse -File) }
    $have = @{}
    if ($leftClean.Count -gt 0) { $have = Get-AlreadyThere -Files $leftClean -To $to -Dat (Get-ConsoleDat $Console) }
    $notSent = @($leftClean | Where-Object { -not $have.ContainsKey($_.FullName) })
    if ($notSent.Count -gt 0) {
        Write-Host "$($notSent.Count) clean games are not in EmuDeck yet, for example:" -ForegroundColor Yellow
        $notSent | Select-Object -First 5 | ForEach-Object { Write-Host "  $($_.Name)" }
        throw 'Send them to EmuDeck first (option 5). Nothing was deleted.'
    }

    $rawFiles = @()
    if (Test-Path -LiteralPath $raw) { $rawFiles = @(Get-ChildItem -LiteralPath $raw -Recurse -File) }
    $all = @($rawFiles) + @($leftClean)

    # Raw files that look like keepers (right region, not junk) but have no game
    # of that title in EmuDeck at all - e.g. a game link mode had to skip.
    # Usually renamed duplicates; worth a look before deleting.
    $rules = Get-NameRules
    $titlesThere = @{}
    $inRoms | ForEach-Object { $titlesThere[(Get-SimpleName $_.BaseName -Title)] = $true }
    $byCategory = Get-SkippedByCategory (Get-ConsoleDat $Console)
    $topKept = $null
    $topFile = Join-Path $raw $TopKeptFile
    if (Test-Path -LiteralPath $topFile) {
        Use-RankHelper
        $topKept = @{}
        [System.IO.File]::ReadAllLines($topFile) | ForEach-Object { $topKept[$_] = $true }
    }
    $orphans = @($rawFiles | Where-Object {
        $_.Name -match $rules.RegionRegex -and $_.Name -notmatch $rules.JunkRegex -and
        -not $byCategory.ContainsKey($_.BaseName) -and
        (-not $topKept -or $topKept.ContainsKey([RomCleanerRank]::MatchKey($_.BaseName))) -and
        $_.FullName -notlike "*\$NotTopFolder\*" -and
        -not $titlesThere.ContainsKey((Get-SimpleName $_.BaseName -Title))
    })
    if ($all.Count -eq 0) { Write-Host 'Nothing to clear.'; return }
    # A hard-linked file's data lives on under its other name (in EmuDeck after
    # link mode), so deleting it here frees nothing.
    $bytes = ($all | Where-Object { $_.LinkType -ne 'HardLink' } | Measure-Object -Property Length -Sum).Sum
    if (-not $bytes) { $bytes = 0 }

    Write-Host "Your clean $Console set is in EmuDeck: $($inRoms.Count) files in $to"
    Write-Host ''
    Write-Host 'This will delete FOR GOOD (not the Recycle Bin):'
    Write-Host "  Raw download $raw : $($rawFiles.Count) files (the folder itself stays, empty)"
    Write-Host "  Duplicates in $clean : $($leftClean.Count) files (already in EmuDeck, by name or content)"
    Write-Host "  Space freed: $(Format-Size $bytes)"
    Write-Host ''
    if ($orphans.Count -gt 0) {
        Write-Host "Careful: $($orphans.Count) of these look like USA games with NO version of that title in EmuDeck:" -ForegroundColor Yellow
        $orphans | Select-Object -First 15 | ForEach-Object { Write-Host "  $($_.Name)" -ForegroundColor Yellow }
        if ($orphans.Count -gt 15) { Write-Host "  ...and $($orphans.Count - 15) more" -ForegroundColor Yellow }
        Write-Host 'Often these are just renamed copies of games you do have (fine to delete). But if one is a' -ForegroundColor Yellow
        Write-Host 'game you want (for example one link mode had to skip), answer N and use copy or move instead.' -ForegroundColor Yellow
        Write-Host ''
    }
    Write-Host 'If the raw download is still in a torrent client, remove the torrent there first,' -ForegroundColor Yellow
    Write-Host 'or the client may download it all again.' -ForegroundColor Yellow
    Write-Host ''
    $answer = (Read-Host 'Are you sure? (y/N)').Trim()
    if ($answer -notmatch '^[Yy]') { Write-Host 'Cancelled. Nothing was deleted.'; return }

    $gone = 0
    foreach ($f in $all) {
        try { Remove-Item -LiteralPath $f.FullName -Force; $gone++ }
        catch { Write-Host "Could not delete $($f.Name): $($_.Exception.Message)" -ForegroundColor Yellow }
    }
    # Tidy the now-empty subfolders (keep the console folder itself).
    foreach ($dir in @($raw, $clean)) {
        if (-not (Test-Path -LiteralPath $dir)) { continue }
        Get-ChildItem -LiteralPath $dir -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending |
            Where-Object { @(Get-ChildItem -LiteralPath $_.FullName -Force).Count -eq 0 } |
            ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
    }
    if ((Test-Path -LiteralPath $clean) -and @(Get-ChildItem -LiteralPath $clean -Force).Count -eq 0) {
        Remove-Item -LiteralPath $clean -Force
    }
    Write-Host "Deleted $gone files, freed about $(Format-Size $bytes)." -ForegroundColor Green
}

# =====================================================================
# Keep top N: keep only the most popular games (LaunchBox community ratings)
# =====================================================================
$RatingsFile = Join-Path (Join-Path $Root '_ratings') 'launchbox.tsv'
$NotTopFolder = '_not-top-N'
$TopKeptFile = '_top-n-kept.txt'    # in a raw folder: titles that made the last top-N clean

# The small C# helper that reads LaunchBox's data quickly. Compiled only when needed.
function Use-RankHelper {
    if ('RomCleanerRank' -as [type]) { return }
    $code = @'
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;

// Popularity data from the LaunchBox Games Database (Metadata.zip).
public static class RomCleanerRank {
    // The key two names must share to count as the same game:
    // tags dropped, ", The" moved to the front, accents and punctuation removed,
    // "&" read as "and", and the word "the" ignored.
    public static string MatchKey(string name) {
        if (name == null) return "";
        int p = name.IndexOf(" (");
        if (p >= 0) name = name.Substring(0, p);
        name = Regex.Replace(name, @"^(.*?), (The|A|An)( - |$)", "$2 $1$3");
        string d = name.Normalize(NormalizationForm.FormD);
        var sb = new StringBuilder();
        foreach (char c in d) if (CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark) sb.Append(c);
        name = sb.ToString().ToLowerInvariant().Replace("&", " and ");
        name = Regex.Replace(name, @"\bthe\b", " ");
        return Regex.Replace(name, @"[^a-z0-9]", "");
    }

    // Reads Metadata.xml straight out of the zip and writes a small ratings file:
    // platform <tab> key <tab> ratingCount <tab> rating <tab> name   (alternate names included)
    public static int Build(string zipPath, string outTsv) {
        var games = new Dictionary<string, string[]>();   // DatabaseID -> platform, name, count, rating
        var alts = new List<string[]>();                   // DatabaseID, alternate name
        using (var zip = ZipFile.OpenRead(zipPath)) {
            var entry = zip.GetEntry("Metadata.xml");
            if (entry == null) throw new Exception("Metadata.xml not found in the download.");
            var settings = new XmlReaderSettings { IgnoreWhitespace = true, IgnoreComments = true, DtdProcessing = DtdProcessing.Ignore };
            using (var s = entry.Open())
            using (var r = XmlReader.Create(s, settings)) {
                r.MoveToContent();
                r.Read();
                while (!r.EOF) {
                    if (r.NodeType == XmlNodeType.Element && r.Depth == 1) {
                        if (r.Name == "Game") {
                            var x = (XElement)XNode.ReadFrom(r);
                            string id = (string)x.Element("DatabaseID");
                            if (id != null) games[id] = new[] {
                                (string)x.Element("Platform") ?? "", (string)x.Element("Name") ?? "",
                                (string)x.Element("CommunityRatingCount") ?? "0", (string)x.Element("CommunityRating") ?? "0" };
                        }
                        else if (r.Name == "GameAlternateName") {
                            var x = (XElement)XNode.ReadFrom(r);
                            alts.Add(new[] { (string)x.Element("DatabaseID") ?? "", (string)x.Element("AlternateName") ?? "" });
                        }
                        else r.Skip();
                    }
                    else r.Read();
                }
            }
        }
        // One row per platform + key, keeping the most-rated entry.
        var best = new Dictionary<string, string[]>();
        Action<string, string, string, string> add = (plat, name, count, rating) => {
            string key = MatchKey(name);
            if (key.Length == 0 || plat.Length == 0) return;
            string k = plat + "\t" + key;
            string[] have;
            if (!best.TryGetValue(k, out have) || ToD(count) > ToD(have[2])) best[k] = new[] { plat, key, count, rating, name };
        };
        foreach (var g in games.Values) add(g[0], g[1], g[2], g[3]);
        foreach (var a in alts) { string[] g; if (games.TryGetValue(a[0], out g)) add(g[0], a[1], g[2], g[3]); }
        using (var w = new StreamWriter(outTsv, false, new UTF8Encoding(false)))
            foreach (var row in best.Values) w.WriteLine(string.Join("\t", row.Select(v => v.Replace("\t", " ").Replace("\n", " ").Replace("\r", ""))));
        return best.Count;
    }

    static double ToD(string s) { double d; return double.TryParse(s, NumberStyles.Float, CultureInfo.InvariantCulture, out d) ? d : 0; }

    // platform -> key -> { ratingCount, rating }
    public static Dictionary<string, Dictionary<string, double[]>> Load(string tsv) {
        var idx = new Dictionary<string, Dictionary<string, double[]>>();
        foreach (var line in File.ReadLines(tsv)) {
            var f = line.Split('\t');
            if (f.Length < 4) continue;
            Dictionary<string, double[]> p;
            if (!idx.TryGetValue(f[0], out p)) { p = new Dictionary<string, double[]>(); idx[f[0]] = p; }
            p[f[1]] = new[] { ToD(f[2]), ToD(f[3]) };
        }
        return idx;
    }

    // The platform whose titles match the most of these keys (found by content, no name table).
    public static string BestPlatform(Dictionary<string, Dictionary<string, double[]>> idx, string[] keys, out int hits) {
        string bestName = null; hits = 0;
        foreach (var kv in idx) {
            int h = 0;
            foreach (var k in keys) if (kv.Value.ContainsKey(k)) h++;
            if (h > hits) { hits = h; bestName = kv.Key; }
        }
        return bestName;
    }
}
'@
    Add-Type -TypeDefinition $code -ReferencedAssemblies System.Xml, System.Xml.Linq, System.IO.Compression, System.IO.Compression.FileSystem, System.Core
}

# Downloads LaunchBox's database once (about 108 MB), keeps only a small ratings
# file (about 15 MB) in _ratings, and deletes the download.
function Update-Ratings {
    Use-RankHelper
    $url = 'https://gamesdb.launchbox-app.com/Metadata.zip'
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("romclean-launchbox-" + [guid]::NewGuid().ToString('N') + '.zip')
    try {
        Write-Host 'Downloading the LaunchBox Games Database (about 108 MB)...'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp -UserAgent 'ROM-Cleaner'
        Write-Host 'Reading ratings out of it...'
        New-Item -ItemType Directory -Force -Path (Split-Path $RatingsFile -Parent) | Out-Null
        $rows = [RomCleanerRank]::Build($tmp, $RatingsFile)
        Write-Host ("Ratings saved: {0:N0} titles in {1} ({2})" -f $rows, $RatingsFile, (Format-Size (Get-Item -LiteralPath $RatingsFile).Length)) -ForegroundColor Green
    }
    finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
}

# Makes sure the ratings file exists (asks before downloading) and offers a refresh when it is old.
function Confirm-Ratings {
    if (-not (Test-Path -LiteralPath $RatingsFile)) {
        Write-Host 'Ranking needs the LaunchBox Games Database (community ratings for every game).'
        $a = (Read-Host 'Download it now? About 108 MB once; only a 15 MB ratings file is kept. (Y/n)').Trim()
        if ($a -match '^[Nn]') { return $false }
        Update-Ratings
        return $true
    }
    $age = ((Get-Date) - (Get-Item -LiteralPath $RatingsFile).LastWriteTime).Days
    if ($age -gt 90) {
        $a = (Read-Host "The ratings are $age days old. Refresh them (about 108 MB)? (y/N)").Trim()
        if ($a -match '^[Yy]') { Update-Ratings }
    }
    return $true
}

# Ranks games by popularity and picks the top N. Ranks the games you HAVE (in
# $Est.Found); if you have none yet, every game in the DAT (to plan a download).
# Returns $null (after saying why) when it can't rank.
function Get-TopNSelection {
    param($Est, [int]$Top)
    if (-not (Confirm-Ratings)) { Write-Host '  skipped - no ratings downloaded.'; return $null }
    Use-RankHelper
    $idx = [RomCleanerRank]::Load($RatingsFile)

    $ratio = $null
    if ($Est.ZipBytes -and $Est.RawBytes) { $ratio = $Est.ZipBytes / $Est.RawBytes }
    $owned = @($Est.Chosen | Where-Object { $Est.Found.ContainsKey($_.Name) })
    $pool = @($Est.Chosen)
    if ($owned.Count -gt 0) { $pool = $owned }
    $games = @{}
    foreach ($c in $pool) {
        $k = [RomCleanerRank]::MatchKey($c.Name)
        if (-not $games.ContainsKey($k)) { $games[$k] = [pscustomobject]@{ Key = $k; Name = $c.Name; Raw = [long]0; Zip = [double]0; Count = -1; Rating = 0 } }
        $g = $games[$k]
        $g.Raw += $c.RawBytes
        if ($Est.Found.ContainsKey($c.Name) -and (Test-Path -LiteralPath $Est.Found[$c.Name] -PathType Leaf)) { $g.Zip += (Get-Item -LiteralPath $Est.Found[$c.Name]).Length }
        elseif ($null -ne $ratio) { $g.Zip += $c.RawBytes * $ratio }
    }

    $hits = 0
    $platform = [RomCleanerRank]::BestPlatform($idx, [string[]]@($games.Keys), [ref]$hits)
    if (-not $platform -or $hits -lt [math]::Max(1, [math]::Ceiling(0.3 * $games.Count))) {
        Write-Host "  skipped - could not tell which console this is in the LaunchBox data ($hits of $($games.Count) titles matched)."
        return $null
    }
    $p = $idx[$platform]
    foreach ($g in $games.Values) { if ($p.ContainsKey($g.Key)) { $g.Count = $p[$g.Key][0]; $g.Rating = $p[$g.Key][1] } }
    $ranked = @($games.Values | Sort-Object @{ Expression = 'Count'; Descending = $true }, @{ Expression = 'Rating'; Descending = $true }, Name)
    $keep = @($ranked | Select-Object -First $Top)
    $keys = @{}
    $keep | ForEach-Object { $keys[$_.Key] = $true }
    return [pscustomobject]@{
        Platform = $platform; Hits = $hits; Ranked = $ranked; Keep = $keep; KeepKeys = $keys; OwnedOnly = ($owned.Count -gt 0)
        KeepRaw = [long](($keep | Measure-Object -Property Raw -Sum).Sum); KeepZip = [double](($keep | Measure-Object -Property Zip -Sum).Sum)
    }
}

# Prints a selection: the top 5, the cut, and the space it takes.
function Write-TopNSummary {
    param($Sel, [int]$Top)
    $from = 'every game in the DAT (you have none of them yet)'
    if ($Sel.OwnedOnly) { $from = 'the games you have' }
    if ($Sel.PSObject.Properties['FromText']) { $from = $Sel.FromText }
    Write-Host "  (LaunchBox: $($Sel.Platform), $($Sel.Hits) of $($Sel.Ranked.Count) games recognised; ranked among $from)"
    $Sel.Ranked | Select-Object -First 5 | ForEach-Object { Write-Host ('  {0,5}  {1:N1}*  {2}' -f $_.Count, $_.Rating, $_.Name) }
    if ($Top -lt $Sel.Ranked.Count) {
        Write-Host '  ...'
        Write-Host ('  #{0,-4} {1}  (last one kept, {2} ratings)' -f $Top, $Sel.Keep[-1].Name, [math]::Max(0, $Sel.Keep[-1].Count))
    }
    Write-Host ''
    Write-Host ("  Top {0} of {1} games:  {2} unzipped" -f $Sel.Keep.Count, $Sel.Ranked.Count, (Format-Size $Sel.KeepRaw)) -NoNewline
    if ($Sel.KeepZip -gt 0) { Write-Host ("  /  about {0} zipped" -f (Format-Size $Sel.KeepZip)) } else { Write-Host '' }
}

# Preview: what keeping only the top N would mean (games, space, where the cut is).
function Show-TopNEstimate {
    param($Est, [int]$Top)
    Write-Host ''
    Write-Host '---------------------------------------------'
    Write-Host "Keeping only the $Top most popular (LaunchBox ratings):"
    $sel = Get-TopNSelection -Est $Est -Top $Top
    if ($sel) { Write-TopNSummary -Sel $sel -Top $Top }
    return $sel
}

# A copy of a DAT with only the games whose title is in $Keys, so igir only
# copies / moves / unzips those. Returns the temp file's path.
function New-TopNDat {
    param([string]$Dat, [hashtable]$Keys)
    Use-RankHelper
    $text = [System.IO.File]::ReadAllText($Dat)
    $first = $text.IndexOf('<game ')
    if ($first -lt 0) { throw 'This DAT has no games in it.' }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append($text.Substring(0, $first))
    foreach ($m in [regex]::Matches($text, '<game\s[^>]*>.*?</game>', 'Singleline')) {
        $nm = [regex]::Match($m.Value, '^<game\s[^>]*\bname="([^"]*)"')
        if ($nm.Success -and $Keys.ContainsKey([RomCleanerRank]::MatchKey([System.Net.WebUtility]::HtmlDecode($nm.Groups[1].Value)))) {
            [void]$sb.Append([char]9).Append($m.Value).Append([char]13).Append([char]10)
        }
    }
    [void]$sb.Append('</datafile>').Append([char]13).Append([char]10)
    $out = Join-Path ([System.IO.Path]::GetTempPath()) ("romclean-top-" + [guid]::NewGuid().ToString('N') + '.dat')
    [System.IO.File]::WriteAllText($out, $sb.ToString())
    return $out
}

# =====================================================================
# Get from torrent: tick only the clean set (or its top N) in qBittorrent
# =====================================================================
# The torrent lives in EmuDeck's roms\<console> folder. Games are picked from
# the DAT with the same rules as a clean, so nothing you'd throw away gets
# downloaded. qBittorrent is driven through its Web UI (Options > Web UI).

# Minimal bencode reader. Strings stay byte[] (piece hashes are not text). The
# top-level "info" value's byte range is kept so the info-hash can be computed.
function Read-BencodeValue {
    param([byte[]]$B, [hashtable]$St, [int]$Depth)
    $c = $B[$St.Pos]
    if ($c -eq 0x69) {                                       # i<number>e
        $e = [Array]::IndexOf($B, [byte]0x65, $St.Pos)
        $n = [long][System.Text.Encoding]::ASCII.GetString($B, $St.Pos + 1, $e - $St.Pos - 1)
        $St.Pos = $e + 1
        return $n
    }
    if ($c -eq 0x6C) {                                       # l ... e
        $St.Pos++
        $list = New-Object System.Collections.ArrayList
        while ($B[$St.Pos] -ne 0x65) { [void]$list.Add((Read-BencodeValue $B $St ($Depth + 1))) }
        $St.Pos++
        return , $list
    }
    if ($c -eq 0x64) {                                       # d ... e
        $St.Pos++
        $dict = @{}
        while ($B[$St.Pos] -ne 0x65) {
            $key = [System.Text.Encoding]::UTF8.GetString((Read-BencodeValue $B $St ($Depth + 1)))
            $start = $St.Pos
            $dict[$key] = Read-BencodeValue $B $St ($Depth + 1)
            if ($Depth -eq 0 -and $key -eq 'info') { $St.InfoStart = $start; $St.InfoEnd = $St.Pos }
        }
        $St.Pos++
        return $dict
    }
    $colon = [Array]::IndexOf($B, [byte]0x3A, $St.Pos)       # <length>:<bytes>
    $len = [int][System.Text.Encoding]::ASCII.GetString($B, $St.Pos, $colon - $St.Pos)
    $s = New-Object byte[] $len
    [Array]::Copy($B, $colon + 1, $s, 0, $len)
    $St.Pos = $colon + 1 + $len
    return , $s
}

# A .torrent's info-hash and file list (Index = qBittorrent's file id).
function Read-TorrentFile {
    param([string]$Path)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $st = @{ Pos = 0; InfoStart = -1; InfoEnd = -1 }
    $t = Read-BencodeValue $bytes $st 0
    $info = $t['info']
    if (-not $info -or -not $info.ContainsKey('pieces')) { throw "$(Split-Path $Path -Leaf) is not a torrent this can read (v2-only torrents are not supported)." }
    $sha1 = [System.Security.Cryptography.SHA1]::Create()
    $hash = -join ($sha1.ComputeHash($bytes, $st.InfoStart, $st.InfoEnd - $st.InfoStart) | ForEach-Object { $_.ToString('x2') })
    $name = [System.Text.Encoding]::UTF8.GetString($info['name'])
    $files = New-Object System.Collections.ArrayList
    if ($info.ContainsKey('files')) {
        $i = 0
        foreach ($f in $info['files']) {
            $parts = @($f['path'] | ForEach-Object { [System.Text.Encoding]::UTF8.GetString($_) })
            [void]$files.Add([pscustomobject]@{ Index = $i; Path = ($parts -join '/'); Size = [long]$f['length'] })
            $i++
        }
    }
    else { [void]$files.Add([pscustomobject]@{ Index = 0; Path = $name; Size = [long]$info['length'] }) }
    return [pscustomobject]@{ Hash = $hash; Name = $name; MultiFile = $info.ContainsKey('files'); Files = $files }
}

# The newest .torrent in EmuDeck's roms\<console> folder. -Quiet: no note
# about extra torrents (the console menu redraws often).
function Find-ConsoleTorrent {
    param([string]$Console, [switch]$Quiet)
    $dir = Join-Path (Get-RomsDir) $Console
    if (-not (Test-Path -LiteralPath $dir)) { return $null }
    $t = @(Get-ChildItem -LiteralPath $dir -Filter *.torrent -File | Sort-Object LastWriteTime -Descending)
    if ($t.Count -eq 0) { return $null }
    if ($t.Count -gt 1 -and -not $Quiet) { Write-Host "Note: $($t.Count) torrents in $dir; using the newest, $($t[0].Name)." -ForegroundColor Yellow }
    return $t[0].FullName
}

# ---- qBittorrent Web UI (one HTTP client for the whole run)
$QbitHowTo = 'In qBittorrent: Tools > Options > Web UI, tick "Web User Interface" and "Bypass authentication for clients on localhost", then try again.'

# The Web UI address (port from qBittorrent's settings, else 8080), checked once.
function Connect-Qbit {
    if ($script:Qbit) { return $script:Qbit }
    Add-Type -AssemblyName System.Net.Http
    $client = New-Object System.Net.Http.HttpClient
    $client.Timeout = [TimeSpan]::FromSeconds(60)
    $port = 8080
    $ini = Join-Path $env:APPDATA 'qBittorrent\qBittorrent.ini'
    if (Test-Path -LiteralPath $ini) {
        $m = Select-String -LiteralPath $ini -Pattern '^WebUI\\Port=(\d+)' | Select-Object -First 1
        if ($m) { $port = [int]$m.Matches[0].Groups[1].Value }
    }
    $base = "http://localhost:$port"
    try { $ver = $client.GetAsync("$base/api/v2/app/version").Result }
    catch { throw "qBittorrent's Web UI is not answering at $base (is qBittorrent open?). $QbitHowTo" }
    if ([int]$ver.StatusCode -in 401, 403) { throw "qBittorrent asks for a login. $QbitHowTo" }
    if (-not $ver.IsSuccessStatusCode) { throw "qBittorrent's Web UI answered $([int]$ver.StatusCode)." }
    $script:Qbit = [pscustomobject]@{ Client = $client; Base = $base }
    return $script:Qbit
}

# GET a Web UI list as a real array. (Windows PowerShell's ConvertFrom-Json hands
# back a JSON list as ONE object, so "[]" would count as one item.)
function Get-QbitList {
    param([string]$Api)
    $q = Connect-Qbit
    $r = $q.Client.GetAsync("$($q.Base)$Api").Result
    $text = $r.Content.ReadAsStringAsync().Result
    if (-not $r.IsSuccessStatusCode) { throw "qBittorrent answered $([int]$r.StatusCode) ($text) to $Api" }
    $parsed = $text | ConvertFrom-Json
    return , @($parsed | ForEach-Object { $_ })
}

# POST a plain form. Returns the response.
function Send-QbitForm {
    param([string]$Api, [hashtable]$Fields)
    $q = Connect-Qbit
    $body = ($Fields.Keys | ForEach-Object { [Uri]::EscapeDataString($_) + '=' + [Uri]::EscapeDataString([string]$Fields[$_]) }) -join '&'
    $content = New-Object System.Net.Http.StringContent($body, [System.Text.Encoding]::UTF8, 'application/x-www-form-urlencoded')
    return $q.Client.PostAsync("$($q.Base)$Api", $content).Result
}

# Adds the torrent stopped (or reuses it if qBittorrent already has it), ticks
# only the files in $Ids, then starts it. Returns where it saves, or $null if
# you said no to changing a torrent qBittorrent already had.
function Set-QbitSelection {
    param([string]$TorrentPath, $Tor, [int[]]$Ids, [string]$SavePath, [switch]$Yes)
    $q = Connect-Qbit
    $hash = $Tor.Hash
    $existing = Get-QbitList "/api/v2/torrents/info?hashes=$hash"
    if ($existing.Count -gt 0) {
        $SavePath = $existing[0].save_path
        Write-Host "qBittorrent already has this torrent (saving to $SavePath)."
        Write-Host 'Its file selection will be replaced; files it already downloaded are not deleted.'
        if (-not $Yes) {
            $a = (Read-Host 'Replace its selection? (Y/n)').Trim()
            if ($a -match '^[Nn]') { return $null }
        }
    }
    else {
        # Added stopped, so nothing downloads before the selection is set.
        $form = New-Object System.Net.Http.MultipartFormDataContent
        $file = New-Object System.Net.Http.ByteArrayContent(, [System.IO.File]::ReadAllBytes($TorrentPath))
        $file.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::Parse('application/x-bittorrent')
        $form.Add($file, 'torrents', [System.IO.Path]::GetFileName($TorrentPath))
        $form.Add((New-Object System.Net.Http.StringContent('true')), 'stopped')   # qBittorrent 5
        $form.Add((New-Object System.Net.Http.StringContent('true')), 'paused')    # qBittorrent 4
        $form.Add((New-Object System.Net.Http.StringContent($SavePath)), 'savepath')
        $r = $q.Client.PostAsync("$($q.Base)/api/v2/torrents/add", $form).Result
        $body = $r.Content.ReadAsStringAsync().Result.Trim()
        # qBittorrent 4 answers "Ok." / "Fails."; 5.x answers JSON with success/failure counts.
        $ok = $r.IsSuccessStatusCode -and ($body -eq 'Ok.' -or ($body -like '{*' -and [int]($body | ConvertFrom-Json).failure_count -eq 0))
        if (-not $ok) { throw "qBittorrent refused the torrent ($([int]$r.StatusCode): $body)." }
    }

    # The torrent and its file list can take a moment to appear after adding
    # (until then qBittorrent answers 404 for it).
    $count = 0
    for ($try = 0; $try -lt 30 -and $count -lt $Tor.Files.Count; $try++) {
        Start-Sleep -Milliseconds 500
        try { $count = (Get-QbitList "/api/v2/torrents/files?hash=$hash").Count }
        catch { if ($try -eq 29) { throw } }
    }
    if ($count -ne $Tor.Files.Count) { throw "qBittorrent lists $count files but the torrent has $($Tor.Files.Count); the selection was not changed." }

    $want = @{}; foreach ($i in $Ids) { $want[$i] = $true }
    $off = @($Tor.Files | Where-Object { -not $want.ContainsKey($_.Index) } | ForEach-Object { $_.Index })
    # Untick first, then tick; in chunks so big torrents (20,000+ files) stay small requests.
    foreach ($set in @(@{ Ids = $off; Prio = '0' }, @{ Ids = @($Ids); Prio = '1' })) {
        for ($i = 0; $i -lt $set.Ids.Count; $i += 500) {
            $chunk = $set.Ids[$i..([math]::Min($i + 499, $set.Ids.Count - 1))] -join '|'
            $r = Send-QbitForm '/api/v2/torrents/filePrio' @{ hash = $hash; id = $chunk; priority = $set.Prio }
            if (-not $r.IsSuccessStatusCode) { throw "qBittorrent rejected the file selection ($([int]$r.StatusCode))." }
        }
    }
    # Start it: "start" in qBittorrent 5, "resume" in 4.
    $r = Send-QbitForm '/api/v2/torrents/start' @{ hashes = $hash }
    if ([int]$r.StatusCode -eq 404) { $r = Send-QbitForm '/api/v2/torrents/resume' @{ hashes = $hash } }
    if (-not $r.IsSuccessStatusCode) { Write-Host 'Could not start the torrent; press Start in qBittorrent.' -ForegroundColor Yellow }
    return $SavePath
}

# Waits until qBittorrent has finished every ticked file, on one progress line.
# Esc stops waiting (qBittorrent keeps downloading). Then checks the files are
# really on disk. Returns $true when everything arrived.
function Wait-ForTorrent {
    param($Job)
    $n = $Job.Ids.Count
    $want = @{}; foreach ($i in $Job.Ids) { $want[[int]$i] = $true }
    Write-Host ''
    Write-Host "Waiting for $n files to arrive in $($Job.SavePath)"
    Write-Host "($(Get-Hint stop) to stop waiting - qBittorrent keeps downloading either way)"
    Clear-KeyBuffer
    $fails = 0
    $width = 78
    try { $width = [math]::Max(40, [Console]::WindowWidth - 2) } catch { }
    while ($true) {
        if (Test-EscapePressed) {
            Clear-KeyBuffer
            Write-Host ''
            Write-Host 'Stopped waiting. The download carries on in qBittorrent; run Preview once it is done.'
            return $false
        }
        try {
            $files = Get-QbitList "/api/v2/torrents/files?hash=$($Job.Hash)"
            $info = (Get-QbitList "/api/v2/torrents/info?hashes=$($Job.Hash)")[0]
            $fails = 0
        }
        catch {
            if (++$fails -ge 10) { Write-Host ''; Write-Host "Lost contact with qBittorrent: $($_.Exception.Message)" -ForegroundColor Yellow; return $false }
            Start-Sleep -Seconds 3; continue
        }
        if (-not $info) { Write-Host ''; Write-Host 'The torrent was removed from qBittorrent. Stopped waiting.' -ForegroundColor Yellow; return $false }

        $done = 0; $got = 0.0; $total = 0.0
        $doneNames = @()
        for ($i = 0; $i -lt $files.Count; $i++) {
            if (-not $want.ContainsKey($i)) { continue }
            $total += $files[$i].size
            $got += $files[$i].size * $files[$i].progress
            if ($files[$i].progress -ge 1) { $done++; $doneNames += $files[$i].name }
        }
        $pct = 0; if ($total -gt 0) { $pct = [math]::Floor(100 * $got / $total) }
        $line = '{0} of {1} files   {2}%   {3} of {4}   {5}/s' -f $done, $n, $pct, (Format-Size $got), (Format-Size $total), (Format-Size $info.dlspeed)
        if ($info.state -match '^(stopped|paused)') { $line += '   (stopped - press Start in qBittorrent)' }
        elseif ($info.state -in 'error', 'missingFiles') { $line += "   (qBittorrent: $($info.state))" }
        elseif ($info.state -match '^(stalled|metaDL)' -and $done -lt $n) { $line += '   (looking for peers)' }
        Write-Host ("`r" + $line.PadRight($width).Substring(0, $width)) -NoNewline

        if ($done -ge $n) {
            Write-Host ''
            # qBittorrent's names are relative to its save folder.
            $onDisk = @($doneNames | Where-Object { Test-Path -LiteralPath (Join-Path $Job.SavePath ($_ -replace '/', '\')) -PathType Leaf }).Count
            if ($onDisk -ne $n) {
                Write-Host "qBittorrent says all $n are done, but only $onDisk are in $($Job.SavePath). Check qBittorrent's save folder." -ForegroundColor Yellow
                return $false
            }
            Write-Host "Done: all $n files are in $($Job.SavePath)." -ForegroundColor Green
            # Everything is safely on disk: take the torrent off qBittorrent's list.
            # deleteFiles=false - the downloaded games stay where they are.
            try {
                $r = Send-QbitForm '/api/v2/torrents/delete' @{ hashes = $Job.Hash; deleteFiles = 'false' }
                if ($r.IsSuccessStatusCode) { Write-Host 'Removed the torrent from qBittorrent''s list (the files stay).' }
                else { Write-Host "Could not remove the torrent from qBittorrent ($([int]$r.StatusCode)); remove it there yourself." -ForegroundColor Yellow }
            }
            catch { Write-Host "Could not remove the torrent from qBittorrent: $($_.Exception.Message)" -ForegroundColor Yellow }
            return $true
        }
        Start-Sleep -Seconds 2
    }
}

function Invoke-TorrentPick {
    param(
        [string]$Console,
        [string[]]$Region = @('USA', 'WORLD'),
        [switch]$KeepUnlicensed,
        [switch]$KeepAftermarket,
        [int]$Top,
        [switch]$Report,
        [switch]$Yes,
        [string]$Dat,
        [string]$Torrent
    )
    Assert-ConsoleName $Console
    $rawDir = Join-Path $Root $Console

    if (-not $Dat) { $Dat = Get-ConsoleDat $Console }
    if (-not $Dat -or -not (Test-Path -LiteralPath $Dat)) { throw "No DAT for $Console yet. $(Get-Hint getdat -Capital) to get one." }
    if (-not $Torrent) { $Torrent = Find-ConsoleTorrent $Console }
    if (-not $Torrent) { throw "No .torrent in $(Join-Path (Get-RomsDir) $Console). Put the console's torrent there (or pass -Torrent)." }
    $null = Connect-Qbit   # fail now, before the slow part, if the Web UI is off

    $rules = Get-NameRules -Region $Region -KeepUnlicensed:$KeepUnlicensed -KeepAftermarket:$KeepAftermarket
    Write-Host "Console:  $Console"
    Write-Host "DAT:      $(Split-Path $Dat -Leaf)"
    Write-Host "Torrent:  $Torrent"
    Write-Host "Region:   $($Region -join ',') (newest revision of each game)"
    Write-Host ''
    Write-Host 'Reading the torrent...'
    $tor = Read-TorrentFile $Torrent

    # ---- Which games: the clean set from the DAT; with -Top, its N most popular
    # (ranked across the whole DAT, not just what you have - this plans a download).
    $est = Get-DatEstimate -Dat $Dat -RegionNames $rules.NameParts -JunkRegex $rules.JunkRegex -Found @{}
    $wanted = @($est.Chosen)
    $sel = $null
    if ($Top -gt 0) {
        Write-Host ''
        Write-Host "Keeping only the $Top most popular (LaunchBox ratings):"
        $sel = Get-TopNSelection -Est $est -Top $Top
        if (-not $sel) { throw "Could not rank the games, so nothing was picked. Run again with Keep only the most popular OFF to get the whole clean set." }
        $sel | Add-Member -NotePropertyName FromText -NotePropertyValue 'every game in the DAT that passes your rules'
        Write-TopNSummary -Sel $sel -Top $Top
        $order = @{}; $n = 0
        foreach ($g in $sel.Keep) { $order[$g.Key] = $n++ }
        $wanted = @($est.Chosen | Where-Object { $sel.KeepKeys.ContainsKey([RomCleanerRank]::MatchKey($_.Name)) } |
            Sort-Object { $order[[RomCleanerRank]::MatchKey($_.Name)] }, Name)
    }

    # ---- What you already have: the raw folder, _clean and EmuDeck's folder (any
    # format, by simple name). Files of this torrent's own download don't count:
    # they stay ticked, so a half-finished one carries on (finished ones cost nothing).
    $torDir = $null
    if ($tor.MultiFile) { $torDir = Join-Path $rawDir $tor.Name }
    $have = @{}
    foreach ($d in @($rawDir, (Join-Path (Join-Path $Root '_clean') $Console), (Join-Path (Get-RomsDir) $Console))) {
        if (-not (Test-Path -LiteralPath $d)) { continue }
        Get-ChildItem -LiteralPath $d -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -ne '.torrent' -and -not ($torDir -and $_.FullName.StartsWith($torDir + '\', [StringComparison]::OrdinalIgnoreCase)) } |
            ForEach-Object { $have[(Get-SimpleName $_.BaseName)] = $_.FullName }
    }

    # ---- Match DAT names to torrent files: same name (any extension, or the
    # game's folder), else the same simple name ("Megaman" = "Mega Man").
    # Last resort, for region tags the DAT renamed ("(USA)" -> "(USA, Australia)"):
    # same title, one of your regions, no junk tags; the shortest name wins.
    $exact = @{}; $loose = @{}; $byTitle = @{}
    foreach ($f in $tor.Files) {
        $parts = $f.Path -split '/'
        $names = @([System.IO.Path]::GetFileNameWithoutExtension($parts[-1]))
        if ($parts.Count -gt 1) { $names += $parts[-2] }
        foreach ($nm in $names) {
            $pairs = @(@($exact, $nm.ToLowerInvariant()), @($loose, (Get-SimpleName $nm)))
            if ($nm -match $rules.RegionRegex -and $nm -notmatch $rules.JunkRegex) { $pairs += , @($byTitle, (Get-SimpleName $nm -Title)) }
            foreach ($pair in $pairs) {
                $map = $pair[0]; $k = $pair[1]
                if (-not $map.ContainsKey($k)) { $map[$k] = New-Object System.Collections.ArrayList }
                if (-not $map[$k].Contains($f)) { [void]$map[$k].Add($f) }
            }
        }
    }
    $picked = New-Object System.Collections.ArrayList
    $pickedIds = @{}
    $owned = @(); $notIn = @(); $looseHits = @()
    foreach ($g in $wanted) {
        if ($have.ContainsKey((Get-SimpleName $g.Name))) { $owned += $g; continue }
        $hits = $exact[$g.Name.ToLowerInvariant()]
        if (-not $hits) {
            $hits = $loose[(Get-SimpleName $g.Name)]
            if (-not $hits) {
                $cands = $byTitle[(Get-SimpleName $g.Name -Title)]
                if ($cands) {
                    # all files of the best-named game (a disc game can have several)
                    $bestName = @($cands | ForEach-Object { [System.IO.Path]::GetFileNameWithoutExtension(($_.Path -split '/')[-1]) } | Sort-Object Length, { $_ })[0]
                    $hits = @($cands | Where-Object { [System.IO.Path]::GetFileNameWithoutExtension(($_.Path -split '/')[-1]) -eq $bestName })
                }
            }
            if ($hits) { $looseHits += "$($g.Name)  ->  $(($hits | ForEach-Object { ($_.Path -split '/')[-1] }) -join ', ')" }
        }
        if (-not $hits) { $notIn += $g; continue }
        foreach ($f in $hits) { if (-not $pickedIds.ContainsKey($f.Index)) { $pickedIds[$f.Index] = $true; [void]$picked.Add($f) } }
    }
    $pickedBytes = [long](($picked | Measure-Object -Property Size -Sum).Sum)
    $torBytes = [long](($tor.Files | Measure-Object -Property Size -Sum).Sum)

    Write-Host ''
    Write-Host '---------------------------------------------'
    Write-Host "Games asked for:                $($wanted.Count)"
    Write-Host "  you already have:             $($owned.Count)"
    Write-Host "  in the torrent, to download:  $($wanted.Count - $owned.Count - $notIn.Count)  ($($picked.Count) files, $(Format-Size $pickedBytes) of the torrent's $(Format-Size $torBytes))"
    Write-Host "  not in the torrent:           $($notIn.Count)"
    if ($looseHits.Count -gt 0) { Write-Host "  ($($looseHits.Count) matched under a slightly different name, e.g. $($looseHits[0]))" }
    $notIn | Select-Object -First 10 | ForEach-Object { Write-Host "    not in torrent: $($_.Name)" -ForegroundColor Yellow }
    if ($notIn.Count -gt 10) { Write-Host "    ...and $($notIn.Count - 10) more (turn on Save a report for the full list)" }

    if ($Report) {
        $r = New-Object System.Collections.Generic.List[string]
        $r.Add('ROM Cleaner report - GET FROM TORRENT')
        $r.Add('=' * 60)
        $r.Add("Date:      $((Get-Date).ToString('yyyy-MM-dd HH:mm'))")
        $r.Add("Console:   $Console")
        $r.Add("DAT:       $(Split-Path $Dat -Leaf)")
        $r.Add("Torrent:   $Torrent")
        $r.Add("Region:    $($Region -join ',') (newest revision of each game)")
        if ($Top -gt 0) { $r.Add("Keep only: the $Top most popular (LaunchBox ratings)") }
        $r.Add('')
        $r.Add('SUMMARY')
        $r.Add("  Games asked for:              $($wanted.Count)")
        $r.Add("  You already have:             $($owned.Count)")
        $r.Add("  Ticked in the torrent:        $($picked.Count) files, $(Format-Size $pickedBytes)")
        $r.Add("  Not in the torrent:           $($notIn.Count)")
        $r.Add('')
        $r.Add("TICKED IN THE TORRENT ($($picked.Count))")
        $picked | Sort-Object Path | ForEach-Object { $r.Add("  $($_.Path)  ($(Format-Size $_.Size))") }
        if ($looseHits.Count -gt 0) {
            $r.Add(''); $r.Add("MATCHED UNDER A DIFFERENT NAME ($($looseHits.Count))")
            $looseHits | ForEach-Object { $r.Add("  $_") }
        }
        if ($notIn.Count -gt 0) {
            $r.Add(''); $r.Add("NOT IN THE TORRENT ($($notIn.Count))")
            $notIn | ForEach-Object { $r.Add("  $($_.Name)") }
        }
        if ($owned.Count -gt 0) {
            $r.Add(''); $r.Add("ALREADY HAVE, NOT TICKED ($($owned.Count))")
            $owned | Sort-Object Name | ForEach-Object { $r.Add("  $($_.Name)  ($($have[(Get-SimpleName $_.Name)]))") }
        }
        Write-Host ''
        Save-RunReport -Console $Console -Action 'Torrent' -Lines $r
    }

    Write-Host ''
    if ($picked.Count -eq 0) { Write-Host 'Nothing to download. qBittorrent was not changed.'; return $null }
    if (-not $Yes) {
        Write-Host "Next: tick these $($picked.Count) files in qBittorrent and start downloading into $rawDir"
        $a = (Read-Host 'Go ahead? (Y/n)').Trim()
        if ($a -match '^[Nn]') { Write-Host 'Cancelled. qBittorrent was not changed.'; return $null }
    }
    New-Item -ItemType Directory -Force -Path $rawDir | Out-Null
    $ids = [int[]]@($picked | ForEach-Object { $_.Index })
    $savedTo = Set-QbitSelection -TorrentPath $Torrent -Tor $tor -Ids $ids -SavePath $rawDir -Yes:$Yes
    if (-not $savedTo) { Write-Host 'Cancelled. qBittorrent was not changed.'; return $null }
    Write-Host "Ticked $($ids.Count) of $($tor.Files.Count) files and started the download." -ForegroundColor Green
    if ($savedTo.TrimEnd('\', '/') -ne $rawDir.TrimEnd('\', '/')) {
        Write-Host "Note: qBittorrent saves this torrent to $savedTo, not the raw folder $rawDir." -ForegroundColor Yellow
        Write-Host '      Use Set location in qBittorrent, or a Clean won''t see the downloads.' -ForegroundColor Yellow
    }
    return [pscustomobject]@{ Hash = $tor.Hash; Ids = $ids; SavePath = $savedTo }
}

# =====================================================================
# Make portable zip: RomCleaner-portable.zip from this program, igir and a README
# =====================================================================
# Run it after any change so the portable copy is never out of date.
function Invoke-MakePortable {
    $self = $env:RC_SELF
    if (-not $self) { $self = Join-Path $Root 'Clean-Roms.bat' }
    $zip = Join-Path $Root 'RomCleaner-portable.zip'

    # Never ship a broken copy: it must parse, and the rules self-test must pass.
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseInput([System.IO.File]::ReadAllText($self), [ref]$null, [ref]$parseErrors)
    if ($parseErrors.Count -gt 0) {
        throw "This copy of the program has a syntax error (line $($parseErrors[0].Extent.StartLineNumber): $($parseErrors[0].Message)). No zip was made."
    }
    Write-Host 'Checking the rules before packing...'
    if (-not (Invoke-SelfTest)) { throw 'The rules self-test failed (see above). No zip was made.' }
    Write-Host ''

    $readme = @'
# ROM Cleaner

Turns a raw ROM download into a clean set: **USA (and World) games only**, the
newest version of each game, no betas, demos, prototypes or other junk. Then
puts it straight into EmuDeck. Windows only.

## What's in here

| File | What it is |
| --- | --- |
| `Clean-Roms.bat` | The whole program, in a terminal window. Double-click it. |
| `RomCleaner.bat` | The same program in a window with buttons (needs `RomCleaner-GUI.ps1` next to it), if it is in the zip. |
| `igir.exe` | Not in the zip. The program offers to download it the first time you run it, from [igir](https://igir.io)'s official GitHub releases (checked against GitHub's SHA-256). |

## Setup (once per device)

1. **Get EmuDeck and qBittorrent** (skip this if you already have them).
   Double-click `Clean-Roms.bat` from wherever you unzipped it and press **I**
   (see [Installing EmuDeck and qBittorrent](#installing-emudeck-and-qbittorrent)).
   Then open EmuDeck and go through its own first-run setup, which creates your
   `Emulation` folder.
2. **Put this `RomCleaner` folder inside your EmuDeck `Emulation` folder**, next
   to the `roms` folder:

   ```text
   Emulation\roms
   Emulation\RomCleaner   <- this folder
   ```

3. **Double-click `Clean-Roms.bat`.** The first time, it finds the roms folder,
   asks you to confirm, and makes one empty folder here for each console (same
   names as in `roms`, e.g. `gba`, `snes`, `psx`). It then asks before
   downloading igir.

If you later move things or the drive letter changes, setup runs again by
itself.

### Installing EmuDeck and qBittorrent

Press **I** on the main menu. For each program it checks whether it is already
on this PC and, if not, offers to install it:

- **EmuDeck** - the newest `EmuDeck-Setup` from
  [EmuDeck's GitHub releases](https://github.com/EmuDeck/emudeck-electron/releases).
  Its installer opens so you can finish it; then continue with EmuDeck's own
  first-run setup.
- **qBittorrent** - the newest 64-bit installer from
  [qBittorrent's GitHub releases](https://github.com/qbittorrent/qBittorrent/releases).
  It installs quietly (Windows may ask for permission). You only need it for
  *Get from torrent*.
- **qBittorrent's Web UI** - if it is installed but the Web UI is off, it offers
  to turn it on for you (see [below](#qbittorrent-setup-for-get-from-torrent)).

It asks before every download. Each file is checked against the SHA-256
checksum GitHub lists for it, and nothing is installed if they differ. The
**H** health check tells you if either program is missing.

## Everyday use

1. Open `Clean-Roms.bat` and press **G** to get the console's DAT (the list of
   every known game). Disc consoles (PS1, PS2, GameCube...) download by
   themselves; cartridge consoles open a No-Intro page where you click
   **Prepare** (or **Request**), then **Download!!** - the rest is automatic.
2. Press **C** and pick the console. The list shows how many files are in the
   raw download, the clean set and EmuDeck, and whether the BIOS the console
   needs is in `Emulation\bios`.

The console's menu shows **Games:** - the range you chose last time (regions,
unlicensed, aftermarket, top N most popular). You set it on the settings
screen of any action below. It is saved per console, so every action uses the
same games without retyping.

### Actions

| # | Action | What it does |
| --- | --- | --- |
| 1 | **Get from torrent** | For when the console's `.torrent` is in `Emulation\roms\<console>`. Ticks only the wanted games in qBittorrent (skipping ones you have), starts the download into `RomCleaner\<console>` and waits until they arrive (**Esc** stops waiting). Then takes the torrent off qBittorrent's list (files kept). You can also put a raw download in `RomCleaner\<console>` yourself. |
| 2 | **Preview** | How many games and how much space. Changes nothing. |
| 3 | **Clean** | Makes the clean set in `_clean`. Choose copy, move or link on its settings screen (disc consoles default to move + unzip). Link saves space but skips games whose download name differs from the official name. |
| 4 | **Compress** | Disc games only: shrinks them to CHD (PS1, PS2, Saturn...), RVZ (GameCube, Wii) or CSO (PSP) with EmuDeck's own tools. Multi-disc games also get an `.m3u` playlist so the emulator can swap discs. |
| 5 | **Send to EmuDeck** | Moves the clean set into `Emulation\roms\<console>`. |
| 6 | **Clear leftovers** | Deletes the raw download and duplicates for good. |
| 7 | **Check EmuDeck** | Report on EmuDeck's folder: download folders, the same game twice, versions, names not in the DAT. |

> Everything that changes or deletes files asks **Are you sure? (y/N)** first,
> and a clean warns you if it may not fit on the drive.

### qBittorrent setup (for *Get from torrent*)

Press **I** on the main menu and it turns the Web UI on for you. If
qBittorrent is open, it asks you to close it first (qBittorrent rewrites its
settings when it exits). Your old settings are kept next to the new ones as
`qBittorrent.ini.before-romcleaner`. The Web UI only answers on this PC, with no
password needed from it.

Or do it by hand: **Tools > Options > Web UI**, tick it and tick
**Bypass authentication for clients on localhost**.

## Other menu options

| Key | Option | What it does |
| --- | --- | --- |
| **C** | Consoles | The consoles that are ready (have a DAT). Press **A** in this list to run one action (Preview, Clean, Compress, Send, Check) on several consoles, each with its own saved choices. |
| **S** | Setup | Run setup again. |
| **I** | Install EmuDeck / qBittorrent | Downloads and installs whichever you don't have from GitHub, and turns on qBittorrent's Web UI. Asks before each step. |
| **U** | Update igir | Get the newest igir from the internet. |
| **P** | Make portable zip | Rebuild `RomCleaner-portable.zip` from this copy. |
| **D** | Troubleshooting | Consoles that are not ready yet, and why. |
| **H** | Health check | igir, compression tools, qBittorrent and its Web UI, space, DAT ages. |

## After cleaning

For disc games, **4) Compress** shrinks them (or run EmuDeck's Compression
Tool).

## Not covered

Arcade (MAME, FBNeo, Neo Geo...), old home computers (ZX Spectrum...), and
things that are not ROM sets (Steam, ports...).
'@

    $work = Join-Path ([System.IO.Path]::GetTempPath()) ("romclean-pack-" + [guid]::NewGuid().ToString('N'))
    $pack = Join-Path $work 'RomCleaner'
    New-Item -ItemType Directory -Path $pack | Out-Null
    try {
        Copy-Item -LiteralPath $self -Destination (Join-Path $pack 'Clean-Roms.bat')
        foreach ($extra in 'RomCleaner-GUI.ps1', 'RomCleaner.bat') {
            $src = Join-Path $Root $extra
            if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination $pack }
        }
        [System.IO.File]::WriteAllText((Join-Path $pack 'README.md'), ($readme -replace "\r?\n", "`r`n"))
        Compress-Archive -LiteralPath $pack -DestinationPath $zip -Force
    }
    finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }

    Write-Host "Made $zip  ($(Format-Size (Get-Item -LiteralPath $zip).Length))" -ForegroundColor Green
    Write-Host 'Inside: RomCleaner\Clean-Roms.bat, README.md, and the window version (RomCleaner.bat) if it is here (nothing from this PC).'
    Write-Host 'igir is not in the zip: the program downloads it the first time it runs.'
    Write-Host 'Unzip it into another device''s EmuDeck Emulation folder and double-click Clean-Roms.bat.'
}

function Show-Header {
    Clear-Host
    Write-Host '==================================================' -ForegroundColor Cyan
    Write-Host '   ROM Cleaner  -  USA games, newest version'       -ForegroundColor Cyan
    Write-Host '==================================================' -ForegroundColor Cyan
    Write-Host "   Folder: $Root"
    Write-Host "   EmuDeck roms: $(Get-RomsDir)"
    Write-Host ''
}

function Test-DatReady {
    param([string]$Name)
    $d = Join-Path (Join-Path $Root '_dats') $Name
    if (-not (Test-Path -LiteralPath $d)) { return $false }
    $files = @(Get-ChildItem -LiteralPath $d -File |
        Where-Object { $_.Extension -in '.dat', '.xml', '.zip' })
    return ($files.Count -gt 0)
}

function Wait-Enter {
    Write-Host ''
    Read-Host 'Press Enter to go back' | Out-Null
}

function Get-FileCount {
    param([string]$Dir)
    if (-not (Test-Path -LiteralPath $Dir)) { return 0 }
    try { return @([System.IO.Directory]::EnumerateFiles($Dir, '*', 'AllDirectories')).Count } catch { return 0 }
}

# The settings screen before Get from torrent, Preview or Clean. Starts from the
# console's saved choices and shows only what applies to this action. Enter
# saves them and returns them; B returns $null.
function Edit-RunSettings {
    param([string]$Console, [ValidateSet('torrent', 'preview', 'clean')][string]$Action)
    $s = Get-ConsoleSettings $Console
    $regionPresets = @('USA,WORLD', 'USA', 'USA,WORLD,EUR', 'USA,WORLD,EUR,JPN')
    if ($regionPresets -notcontains $s.Region) { $regionPresets += $s.Region }
    $modes = @('copy', 'move', 'link')
    $modeHelp = @{
        copy = 'your raw download is left untouched'
        move = 'takes the games out of the raw folder (saves space)'
        link = 'almost no extra space; games stay zipped, renamed zips are skipped'
    }
    $title = @{ torrent = 'Get from torrent'; preview = 'Preview (changes nothing)'; clean = 'Clean' }[$Action]
    $isDisc = $RedumpSources.ContainsKey($Console)

    while ($true) {
        Show-Header
        Write-Host "Console: $Console     Action: $title"
        Write-Host ''
        Write-Host 'Which games  (saved for this console; Get from torrent, Preview and Clean share it)'
        Write-Host "  1) Regions, in order of priority:  $($s.Region)"
        Write-Host "  2) Keep unlicensed games:          $(if ($s.KeepUnlicensed) { 'yes' } else { 'no' })"
        Write-Host "  3) Keep aftermarket games:         $(if ($s.KeepAftermarket) { 'yes' } else { 'no' })"
        Write-Host "  4) Keep only the most popular:     $(if ($s.Top -gt 0) { "top $($s.Top) (LaunchBox ratings)" } else { 'OFF (every game)' })"
        if ($Action -eq 'clean') {
            Write-Host ''
            Write-Host 'How to clean'
            Write-Host "  5) Mode:                           $($s.Mode) - $($modeHelp[$s.Mode])"
            if ($s.Mode -ne 'link') {
                $hint = 'good for GBA and small cartridge systems'
                if ($isDisc) { $hint = 'disc consoles: emulators and EmuDeck''s Compression Tool need it ON' }
                Write-Host "  6) Unzip games into plain files:   $(if ($s.Extract) { 'ON' } else { 'OFF' })   ($hint)"
            }
        }
        Write-Host ''
        Write-Host "  R) Save a report (games + sizes):  $(if ($s.Report) { 'yes (into _reports)' } else { 'no' })"
        Write-Host ''
        Write-Host '  Enter) Start      B) Back'
        Write-Host ''
        $c = (Read-Host 'Choice').Trim()

        if ($c -eq '') { Save-ConsoleSettings $Console $s; return $s }
        if ($c -match '^[Bb]$') { return $null }
        if ($c -eq '1') { $s.Region = $regionPresets[([array]::IndexOf($regionPresets, $s.Region) + 1) % $regionPresets.Count] }
        elseif ($c -eq '2') { $s.KeepUnlicensed = -not $s.KeepUnlicensed }
        elseif ($c -eq '3') { $s.KeepAftermarket = -not $s.KeepAftermarket }
        elseif ($c -eq '4') {
            $t = (Read-Host 'Keep how many of the most popular games? (e.g. 100, or 0 for every game)').Trim()
            $nTop = 0
            if ([int]::TryParse($t, [ref]$nTop) -and $nTop -ge 0) { $s.Top = $nTop }
        }
        elseif ($c -match '^[Rr]$') { $s.Report = -not $s.Report }
        elseif ($Action -eq 'clean' -and $c -eq '5') { $s.Mode = $modes[([array]::IndexOf($modes, $s.Mode) + 1) % $modes.Count] }
        elseif ($Action -eq 'clean' -and $c -eq '6' -and $s.Mode -ne 'link') { $s.Extract = -not $s.Extract }
    }
}

# One console: its actions in the order you use them, coming back here after each.
function Start-ConsoleMenu {
    param([string]$Console)
    while ($true) {
        Show-Header
        $s = Get-ConsoleSettings $Console
        $torrent = Find-ConsoleTorrent $Console -Quiet
        Write-Host "Console:     $Console"
        Write-Host "Games:       $(Format-Range $s)"
        if ($torrent) { Write-Host "Torrent:     $(Split-Path $torrent -Leaf)" }
        else { Write-Host "Torrent:     none in $(Join-Path (Get-RomsDir) $Console)" }
        Write-Host "Raw folder:  $(Get-FileCount (Join-Path $Root $Console)) files     Clean set: $(Get-FileCount (Join-Path (Join-Path $Root '_clean') $Console)) files"
        Write-BiosStatus $Console
        $kind = Get-CompressKind $Console
        Write-Host ''
        Write-Host '  1) Get from torrent  Ticks these games in qBittorrent, downloads them, waits until they arrive,'
        Write-Host '                       then removes the torrent from qBittorrent''s list (the files stay).'
        Write-Host '  2) Preview           Checks these games against your files. Changes NOTHING.'
        Write-Host '  3) Clean             Makes the clean set (copy, move or link).'
        if ($kind) { Write-Host "  4) Compress          Shrinks the disc games to .$kind (like EmuDeck's Compression Tool). Asks first." }
        else { Write-Host '  4) Compress          (not for this console: only disc games get compressed)' -ForegroundColor DarkGray }
        Write-Host '  5) Send to EmuDeck   Moves the clean set into EmuDeck''s roms folder (skips games already there).'
        Write-Host '  6) Clear leftovers   After sending: deletes the raw download and duplicates for good. Asks first.'
        Write-Host '  7) Check EmuDeck     Report on EmuDeck''s folder: download folders, the same game twice, names'
        Write-Host '                       not in the DAT. Changes nothing (.cia files and hacks are left alone).'
        Write-Host '  B) Back'
        Write-Host ''
        $a = (Read-Host 'Pick a number').Trim()
        if ($a -match '^[Bb]$') { return }

        if ($a -in '1', '2', '3') {
            $action = @{ '1' = 'torrent'; '2' = 'preview'; '3' = 'clean' }[$a]
            $s = Edit-RunSettings -Console $Console -Action $action
            if (-not $s) { continue }
            Show-Header
            $range = Get-RangeArgs $Console $s
            try {
                if ($action -eq 'torrent') {
                    $job = Invoke-TorrentPick @range
                    if ($job) { $null = Wait-ForTorrent $job }
                }
                else {
                    $range['Root'] = $Root
                    if ($Igir) { $range['Igir'] = $Igir }
                    if ($action -eq 'preview') { Invoke-Clean @range -Preview }
                    else {
                        Invoke-Clean @range -Mode $s.Mode -Extract:([bool]$s.Extract -and $s.Mode -ne 'link')
                        Write-Host ''
                        if ($kind -and $s.Extract -and $s.Mode -ne 'link') {
                            $squeeze = (Read-Host "Compress them to .$kind first (smaller, same games)? (y/N)").Trim()
                            if ($squeeze -match '^[Yy]') { Write-Host ''; Invoke-Compress -Console $Console -Yes; Write-Host '' }
                        }
                        $sendNow = (Read-Host 'Send these to EmuDeck''s roms folder now? (y/N)').Trim()
                        if ($sendNow -match '^[Yy]') { Write-Host ''; Invoke-SendToEmuDeck -Console $Console -Yes }
                    }
                }
            }
            catch { Write-Host ''; Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red }
            Wait-Enter
        }
        elseif ($a -in '4', '5', '6', '7') {
            Show-Header
            try {
                if ($a -eq '4') { Invoke-Compress -Console $Console }
                elseif ($a -eq '5') { Invoke-SendToEmuDeck -Console $Console }
                elseif ($a -eq '7') { Invoke-CheckRoms -Console $Console }
                else { Invoke-ClearLeftovers -Console $Console }
            }
            catch { Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red }
            Wait-Enter
        }
    }
}

function Start-Menu {
    $saved = Get-Settings
    $stale = $saved -and $saved.RomsDir -and -not (Test-Path -LiteralPath $saved.RomsDir)
    if (-not $saved -or $stale) {
        Show-Header
        if ($stale) {
            Write-Host "The saved EmuDeck roms folder is not there any more ($($saved.RomsDir))." -ForegroundColor Yellow
            Write-Host 'Maybe this folder moved, or the drive letter changed. Running setup again.' -ForegroundColor Cyan
        }
        else {
            Write-Host 'First run: let''s connect this folder to EmuDeck.' -ForegroundColor Cyan
        }
        Write-Host ''
        try { Invoke-Setup } catch { Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red }
        Write-Host ''
        Read-Host 'Press Enter to continue' | Out-Null
    }
    # igir does the matching and is not shipped with the program: fetch it on first run.
    if (-not (Test-Path -LiteralPath (Join-Path $Root 'igir.exe')) -and -not (Get-Command igir -ErrorAction SilentlyContinue)) {
        Show-Header
        Write-Host 'igir, the tool that does the matching, is not in this folder yet.' -ForegroundColor Cyan
        Write-Host ''
        try { Invoke-UpdateIgir } catch { Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red }
        Write-Host ''
        Read-Host 'Press Enter to continue' | Out-Null
    }
    while ($true) {
        # ---------------------------------------------- main menu
        Show-Header
        # The list comes from _dats: only consoles that have a DAT file show up here.
        $datsRoot = Join-Path $Root '_dats'
        $datFolders = @()
        if (Test-Path -LiteralPath $datsRoot) {
            $datFolders = @(Get-ChildItem -LiteralPath $datsRoot -Directory |
                Sort-Object Name |
                ForEach-Object { $_.Name })
        }
        $consoles = @($datFolders | Where-Object { Test-DatReady $_ })

        Write-Host 'What do you want to do?'
        Write-Host ''
        Write-Host "  C) Consoles that are ready ($($consoles.Count))"
        Write-Host '  G) Get or update a DAT'
        Write-Host '  D) Consoles that are not ready (troubleshooting)'
        Write-Host '  H) Health check (igir, tools, qBittorrent, free space, DAT ages)'
        Write-Host '  S) Setup (EmuDeck roms folder, console folders)'
        Write-Host '  I) Install EmuDeck / qBittorrent (if you do not have them yet)'
        Write-Host '  U) Update igir'
        Write-Host '  P) Make portable zip (copy this program to another device)'
        Write-Host '  Q) Quit'
        Write-Host ''
        $pick = (Read-Host 'Pick a letter').Trim()
        if ($pick -match '^[Qq]$') { return }

        if ($pick -match '^[SsUuPpHhIi]$') {
            Show-Header
            try {
                if ($pick -match '^[Ss]$') { Invoke-Setup }
                elseif ($pick -match '^[Ii]$') { Invoke-InstallTools }
                elseif ($pick -match '^[Hh]$') { Invoke-Doctor }
                elseif ($pick -match '^[Uu]$') { Invoke-UpdateIgir }
                else { Invoke-MakePortable }
            }
            catch { Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red }
            Write-Host ''
            Read-Host 'Press Enter to go back to the menu' | Out-Null
            continue
        }

        if ($pick -match '^[Gg]$') {
            # Every console we know a DAT for, with or without one already.
            Show-Header
            Write-Host 'Get or update DATs'
            Write-Host ''
            Write-Host '   A) All consoles at once   (one download; each console gets the DAT that matches its ROMs)'
            Write-Host ''
            Write-Host 'Or pick consoles (one number, or several split by spaces, e.g. 21 35 32):'
            $known = @(@($DatSources.Keys) + @($RedumpSources.Keys) | Sort-Object -Unique)
            for ($i = 0; $i -lt $known.Count; $i++) {
                $have = ''
                if (Test-DatReady $known[$i]) { $have = '   [has a DAT]' }
                if ($RedumpSources.ContainsKey($known[$i])) { $what = "$($RedumpSources[$known[$i]].Name) (Redump - downloads by itself)" }
                else { $what = Get-ExpectedDatName $DatSources[$known[$i]] }
                Write-Host ('  {0,2}) {1,-16} {2}{3}' -f ($i + 1), $known[$i], $what, $have)
            }
            Write-Host ''
            Write-Host '  B) Back'
            Write-Host ''
            $g = (Read-Host 'Pick A, a number, or several numbers split by spaces').Trim()
            $gn = 0
            $several = @($g -split '\s+' | Where-Object { $_ -ne '' })
            if ($several.Count -gt 1) {
                # Several consoles: one download (the pack), each gets its DAT from it.
                $chosen = @()
                foreach ($x in $several) {
                    $xn = 0
                    if ([int]::TryParse($x, [ref]$xn) -and $xn -ge 1 -and $xn -le $known.Count) { $chosen += $known[$xn - 1] }
                    else { Write-Host "Skipping '$x' - not a number on the list." -ForegroundColor Yellow }
                }
                if ($chosen.Count -gt 0) {
                    Show-Header
                    try { Invoke-GetDats -Consoles $chosen }
                    catch { Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red }
                    Write-Host ''
                    Read-Host 'Press Enter to go back to the menu' | Out-Null
                }
            }
            elseif ($g -match '^[Aa]$') {
                Show-Header
                try { Invoke-GetDats -All }
                catch { Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red }
                Write-Host ''
                Read-Host 'Press Enter to go back to the menu' | Out-Null
            }
            elseif ([int]::TryParse($g, [ref]$gn) -and $gn -ge 1 -and $gn -le $known.Count) {
                Show-Header
                try {
                    if ($RedumpSources.ContainsKey($known[$gn - 1])) { Write-Host ('{0}: {1}' -f $known[$gn - 1], (Invoke-GetRedumpDat $known[$gn - 1])) }
                    else { Invoke-GetDat -Console $known[$gn - 1] }
                }
                catch { Write-Host "Problem: $($_.Exception.Message)" -ForegroundColor Red }
                Write-Host ''
                Read-Host 'Press Enter to go back to the menu' | Out-Null
            }
            continue
        }

        if ($pick -match '^[Dd]$') {
            # Everything we can see that is NOT in the list above, and why.
            Show-Header
            Write-Host 'Consoles that are not ready:'
            Write-Host ''
            $rawFolders = @(Get-ChildItem -LiteralPath $Root -Directory |
                Where-Object { $_.Name -notlike '_*' } |
                ForEach-Object { $_.Name })
            $names = @($datFolders + $rawFolders | Sort-Object -Unique)
            $shown = 0
            foreach ($name in $names) {
                if ($consoles -contains $name) { continue }
                $why = 'has a raw folder, but no _dats folder'
                if ($datFolders -contains $name) { $why = 'has a _dats folder, but no .dat/.xml file in it' }
                Write-Host ('  {0,-28} {1}' -f $name, $why)
                $shown++
            }
            if ($shown -eq 0) { Write-Host '  (none - everything is ready)' }
            Write-Host ''
            Write-Host 'To make one ready: use G) Get or update a DAT on the main menu, or put its'
            Write-Host 'Parent-Clone DAT in _dats\<name>\ yourself (same name as the raw folder).'
            Write-Host ''
            Read-Host 'Press Enter to go back' | Out-Null
            continue
        }

        if ($pick -match '^[Cc]$') { Start-ConsolePicker $consoles }
    }
}

# The ready consoles (C on the main menu). Comes back here after a console's menu.
function Start-ConsolePicker {
    param([string[]]$Consoles)
    while ($true) {
        Show-Header
        Write-Host 'Which console?             (files in: raw download / clean set / EmuDeck)'
        Write-Host ''
        if ($Consoles.Count -eq 0) {
            Write-Host '  (none yet - press G on the main menu to get DATs for your consoles)'
        }
        $roms = Get-RomsDir
        for ($i = 0; $i -lt $Consoles.Count; $i++) {
            $c = $Consoles[$i]
            $raw = $(if (Test-Path -LiteralPath (Join-Path $Root $c)) { Get-FileCount (Join-Path $Root $c) } else { 'no folder' })
            $clean = Get-FileCount (Join-Path (Join-Path $Root '_clean') $c)
            # Games only: not the .torrent or the frontend's .txt notes.
            $emu = 0
            $emuDir = Join-Path $roms $c
            if (Test-Path -LiteralPath $emuDir) {
                try { $emu = @([System.IO.Directory]::EnumerateFiles($emuDir, '*', 'AllDirectories') | Where-Object { $_ -notmatch '\.(torrent|txt)$' }).Count } catch { }
            }
            $bios = Get-BiosSummary $c
            $color = $(if ($bios -eq 'MISSING') { 'Yellow' } else { 'Gray' })
            Write-Host ('  {0,2}) {1,-14} raw {2,-9} clean {3,-6} EmuDeck {4,-6} BIOS {5}' -f ($i + 1), $c, $raw, $clean, $emu, $bios) -ForegroundColor $color
        }
        Write-Host ''
        if ($Consoles.Count -gt 1) { Write-Host '  A) One action on several consoles (Preview, Clean, Compress, Send, Check)' }
        Write-Host '  B) Back'
        Write-Host ''
        $pick = (Read-Host 'Pick a number').Trim()
        if ($pick -match '^[Bb]$' -or $pick -eq '') { return }
        if ($pick -match '^[Aa]$' -and $Consoles.Count -gt 1) { Start-SeveralConsoles $Consoles; continue }
        $n = 0
        if (-not [int]::TryParse($pick, [ref]$n)) { continue }
        if ($n -lt 1 -or $n -gt $Consoles.Count) { continue }
        Start-ConsoleMenu $Consoles[$n - 1]
    }
}

# =====================================================================
# Self-test: the rules that decide which games are kept
# =====================================================================
# Checks the name rules, revision ranking and the "which games would be kept"
# estimate against small made-up DATs, so a change to any of them that would
# silently drop or keep the wrong games shows up here first.
# Run it with: Clean-Roms.bat -SelfTest   (changes nothing, needs no ROMs or igir)
function Invoke-SelfTest {
    $script:stPass = 0; $script:stFail = 0
    function Test-Case {
        param([string]$What, $Got, $Want)
        $g = ($Got -join ' | '); $w = ($Want -join ' | ')
        if ($g -ceq $w) { $script:stPass++ }
        else { $script:stFail++; Write-Host "  FAIL  $What" -ForegroundColor Red; Write-Host "        wanted: $w"; Write-Host "        got:    $g" }
    }
    function Test-Throws {
        param([string]$What, [scriptblock]$Code)
        $threw = $false
        try { & $Code } catch { $threw = $true }
        Test-Case $What $threw $true
    }

    Write-Host 'Self-test of the rules (no ROMs, igir or internet needed)'
    Write-Host ''

    # ---- revision ranking: newest wins, no tag is oldest
    $rank = { param($tags) ,@(Get-RevisionRank $tags) }
    Test-Case 'Rev 1 beats no revision'     ((Compare-Rank (& $rank @('Rev 1')) (& $rank @())) -gt 0) $true
    Test-Case 'Rev 2 beats Rev 1'           ((Compare-Rank (& $rank @('Rev 2')) (& $rank @('Rev 1'))) -gt 0) $true
    Test-Case 'Rev B beats Rev A'           ((Compare-Rank (& $rank @('Rev B')) (& $rank @('Rev A'))) -gt 0) $true
    Test-Case 'Rev A beats no revision'     ((Compare-Rank (& $rank @('Rev A')) (& $rank @())) -gt 0) $true
    Test-Case 'v1.10 beats v1.9 (numbers, not text)' ((Compare-Rank (& $rank @('v1.10')) (& $rank @('v1.9'))) -gt 0) $true
    Test-Case 'v1.1 beats v1'               ((Compare-Rank (& $rank @('v1.1')) (& $rank @('v1'))) -gt 0) $true
    Test-Case 'equal ranks tie'             (Compare-Rank (& $rank @('Rev 1')) (& $rank @('Rev 1'))) 0
    Test-Case 'unrelated tags do not rank'  ((Compare-Rank (& $rank @('USA', 'En,Fr')) (& $rank @()))) 0

    # ---- same-game key for DATs without parent/clone info (Redump)
    Test-Case 'key: region and revision dropped'   (Get-TitleKey 'Crash Bandicoot (USA) (Rev 1)') 'Crash Bandicoot'
    Test-Case 'key: USA and Europe are one game'   ((Get-TitleKey 'Tekken 3 (USA)') -ceq (Get-TitleKey 'Tekken 3 (Europe)')) $true
    Test-Case 'key: language list dropped'         (Get-TitleKey 'Resident Evil 2 (Europe) (En,Fr,De)') 'Resident Evil 2'
    Test-Case 'key: multi-region tag dropped'      (Get-TitleKey 'Foo (USA, Europe)') 'Foo'
    Test-Case 'key: discs stay separate'           ((Get-TitleKey 'FF7 (USA) (Disc 1)') -ceq (Get-TitleKey 'FF7 (USA) (Disc 2)')) $false
    Test-Case 'key: game modes stay separate'      ((Get-TitleKey 'GT2 (USA) (Arcade Mode)') -ceq (Get-TitleKey 'GT2 (USA) (Simulation Mode)')) $false
    Test-Case 'key: Rev and Alt dropped'           (Get-TitleKey 'Foo (USA) (Alt 2)') 'Foo'

    # ---- the junk rules
    $r  = Get-NameRules
    $rU = Get-NameRules -KeepUnlicensed -KeepAftermarket
    foreach ($junk in 'Foo (USA) (Beta)', 'Foo (USA) (Beta 2)', 'Foo (USA) (Proto)', 'Foo (USA) (Proto 1)', 'Foo (USA) (Demo)',
                      'Foo (USA) (Kiosk)', 'Foo (USA) (Sample)', 'Foo (USA) (Debug)', 'Foo (USA) (Unl)', 'Foo (USA) (Pirate)',
                      'Foo (USA) (Aftermarket)', 'Foo (USA) (Switch Online)', 'Foo (USA) (Limited Run Games)',
                      'Foo (USA) (Early Days Collection)', 'Foo (USA) (Test Program)', '[BIOS] Console (USA)') {
        Test-Case "junk: $junk" ($junk -match $r.JunkRegex) $true
    }
    foreach ($fine in 'Beta Fish (USA)', 'Demolition Man (USA)', 'Kiosk Kid (USA)', 'Super Mario Advance 4 (USA) (Rev 1)',
                      'Foo (USA) (En,Fr)', 'Foo (USA, Europe)', 'Samples of Doom (USA)', 'Test Drive (USA)', 'Debug Duck (USA)') {
        Test-Case "kept: $fine" ($fine -match $r.JunkRegex) $false
    }
    # junk words inside longer tags (found in the real DATs: DS Wi-Fi distribution cards, SNES tech demos...)
    foreach ($junk in 'Pichu Distribution (USA) (Wi-Fi Kiosk) (Save Data)', 'Pig Tails (USA) (Auto Demo)', 'DSP1 Tech Demo (World) (Tech Demo)',
                      'Noughts & Crosses (USA) (Possible Proto) (Nintendo Gateway System)', 'Mario Pinball Land (USA) (Kiosk, GameCube)',
                      'Foo (USA) (Pirate)', 'Foo (World) (Limited Run Games)', 'Foo (USA) (Rev 1) (Switch Online)') {
        Test-Case "junk (inside a tag): $junk" ($junk -match $r.JunkRegex) $true
    }
    Test-Case 'igir gets the same rule as a /regex/i' ($r.ExcludeRegex -ceq "/$($r.JunkRegex)/i") $true
    Test-Case 'junk: Unl kept when asked'       ('Foo (USA) (Unl)' -match $rU.JunkRegex) $false
    Test-Case 'junk: Aftermarket kept when asked' ('Foo (USA) (Aftermarket)' -match $rU.JunkRegex) $false
    Test-Case 'junk: Beta still junk with keeps' ('Foo (USA) (Beta)' -match $rU.JunkRegex) $true
    Test-Case 'region names'  ((Get-NameRules -Region 'USA','EUR','JPN','WORLD').NameParts) @('USA', 'Europe', 'Japan', 'World')
    Test-Case 'region regex matches a listed region'  ('Foo (Europe)' -match (Get-NameRules -Region 'USA','EUR').RegionRegex) $true
    Test-Case 'region regex skips an unlisted region' ('Foo (Japan)' -match (Get-NameRules -Region 'USA','EUR').RegionRegex) $false

    # ---- which games are kept, from small made-up DATs
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('romclean-selftest-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        # No-Intro style: has parent/clone info.
        $nointro = @'
<?xml version="1.0"?>
<datafile>
<game name="Alpha (USA)"><rom name="a.gba" size="100"/></game>
<game name="Alpha (USA) (Rev 1)" cloneof="Alpha (USA)"><rom name="a1.gba" size="110"/></game>
<game name="Alpha (Europe)" cloneof="Alpha (USA)"><rom name="ae.gba" size="100"/></game>
<game name="Beta Fish (USA)"><rom name="b.gba" size="50"/></game>
<game name="Gamma (USA) (Beta)"><rom name="g.gba" size="10"/></game>
<game name="Delta (Japan)"><rom name="d.gba" size="20"/></game>
<game name="Epsilon (World)"><rom name="e.gba" size="30"/></game>
<game name="Zeta (World)"><rom name="zw.gba" size="40"/></game>
<game name="Zeta (USA)" cloneof="Zeta (World)"><rom name="zu.gba" size="41"/></game>
<game name="Eta (USA) (Unl)"><rom name="h.gba" size="60"/></game>
<game name="Theta &amp; Co (USA)"><rom name="t.gba" size="70"/></game>
<game name="Iota (USA) (Switch Online)"><rom name="i.gba" size="5"/></game>
<game name="Kappa (USA)"><rom name="k1.gba" size="1"/><rom name="k2.gba" size="2"/></game>
</datafile>
'@
        $dat1 = Join-Path $tmp 'nointro.dat'
        [System.IO.File]::WriteAllText($dat1, $nointro)
        $rules = Get-NameRules
        $e = Get-DatEstimate -Dat $dat1 -RegionNames @('USA', 'World') -JunkRegex $rules.JunkRegex -Found @{}
        Test-Case 'No-Intro: games in the DAT'  $e.GamesInDat 13
        Test-Case 'No-Intro: kept games'        @($e.Chosen | ForEach-Object { $_.Name }) @('Alpha (USA) (Rev 1)', 'Beta Fish (USA)', 'Epsilon (World)', 'Kappa (USA)', 'Theta & Co (USA)', 'Zeta (USA)')
        Test-Case 'No-Intro: kept size'         $e.RawBytes (110 + 50 + 30 + 3 + 70 + 41)
        $eu = Get-NameRules -KeepUnlicensed
        $e2 = Get-DatEstimate -Dat $dat1 -RegionNames @('USA', 'World') -JunkRegex $eu.JunkRegex -Found @{}
        Test-Case 'No-Intro: unlicensed kept when asked' ($e2.Chosen | ForEach-Object { $_.Name }) -Want (@($e.Chosen | ForEach-Object { $_.Name }) + 'Eta (USA) (Unl)' | Sort-Object)
        $e3 = Get-DatEstimate -Dat $dat1 -RegionNames @('Europe', 'USA') -JunkRegex $rules.JunkRegex -Found @{}
        Test-Case 'No-Intro: region order decides (Europe first)' (@($e3.Chosen | Where-Object { $_.Name -like 'Alpha*' } | ForEach-Object { $_.Name })) 'Alpha (Europe)'
        $have = @{ 'Epsilon (World)' = (Join-Path $tmp 'nothere.zip') }
        $e4 = Get-DatEstimate -Dat $dat1 -RegionNames @('USA', 'World') -JunkRegex $rules.JunkRegex -Found $have
        Test-Case 'No-Intro: owned games counted'  @($e4.HaveCount, $e4.NeedCount) @(1, 5)

        # Redump style: no parent/clone info, categories.
        $redump = @'
<?xml version="1.0"?>
<datafile>
<game name="Game Y (USA)"><category>Games</category><rom name="y.bin" size="700"/></game>
<game name="Game Y (USA) (Rev 1)"><category>Games</category><rom name="y1.bin" size="710"/></game>
<game name="Game Y (Europe)"><category>Games</category><rom name="ye.bin" size="700"/></game>
<game name="Game Z (USA) (Disc 1)"><category>Games</category><rom name="z1.bin" size="600"/></game>
<game name="Game Z (USA) (Disc 2)"><category>Games</category><rom name="z2.bin" size="610"/></game>
<game name="Racer (USA) (Arcade Mode)"><category>Games</category><rom name="r1.bin" size="300"/></game>
<game name="Racer (USA) (Simulation Mode)"><category>Games</category><rom name="r2.bin" size="310"/></game>
<game name="Sampler Disc (USA)"><category>Demos</category><rom name="s.bin" size="200"/></game>
<game name="Magazine 12 (USA)"><category>Coverdiscs</category><rom name="m.bin" size="210"/></game>
<game name="Utility Pack (USA)"><category>Applications</category><rom name="u.bin" size="220"/></game>
<game name="Old Build (USA)"><category>Preproduction</category><rom name="o.bin" size="230"/></game>
<game name="Moby (USA)"><category>Games</category><rom name="mo.bin" size="400"/></game>
</datafile>
'@
        $dat2 = Join-Path $tmp 'redump.dat'
        [System.IO.File]::WriteAllText($dat2, $redump)
        $e5 = Get-DatEstimate -Dat $dat2 -RegionNames @('USA', 'World') -JunkRegex $rules.JunkRegex -Found @{}
        Test-Case 'Redump: kept games' @($e5.Chosen | ForEach-Object { $_.Name }) @('Game Y (USA) (Rev 1)', 'Game Z (USA) (Disc 1)', 'Game Z (USA) (Disc 2)', 'Moby (USA)', 'Racer (USA) (Arcade Mode)', 'Racer (USA) (Simulation Mode)')
        $skipped = Get-SkippedByCategory -Dat $dat2
        Test-Case 'Redump: category-skipped names' @($skipped.Keys | Sort-Object) @('Magazine 12 (USA)', 'Old Build (USA)', 'Sampler Disc (USA)', 'Utility Pack (USA)')
        Test-Case 'No-Intro: no categories to skip' (Get-SkippedByCategory -Dat $dat1).Count 0
    }
    finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }

    # ---- messages that point at a key or a button
    $keepFront = $FrontEnd
    $FrontEnd = 'terminal'
    Test-Case 'hint (terminal): DAT'   (Get-Hint getdat) 'press G on the main menu'
    Test-Case 'hint (terminal): capital' (Get-Hint igir -Capital) 'Press U on the main menu'
    Test-Case 'hint (terminal): stop'  (Get-Hint stop) 'press Esc'
    $FrontEnd = 'window'
    Test-Case 'hint (window): DAT'     (Get-Hint getdat) 'use the Get / update DAT button'
    Test-Case 'hint (window): capital' (Get-Hint igir -Capital) 'Use the Update igir button'
    Test-Case 'hint (window): stop'    (Get-Hint stop) 'click Stop'
    foreach ($n in 'getdat', 'igir', 'setup', 'install', 'compress', 'stop') {
        Test-Case "hint (window) has no key or menu wording: $n" ((Get-Hint $n) -cmatch '\bmenu\b|\bpress\b|\b[A-Z] on\b') $false
    }
    $FrontEnd = $keepFront
    # ---- small helpers
    Test-Case 'simple name'  (Get-SimpleName 'Mega Man (USA)') 'megamanusa'
    Test-Case 'simple name: Megaman = Mega Man' ((Get-SimpleName 'Megaman' -Title) -ceq (Get-SimpleName 'Mega Man (USA)' -Title)) $true
    Test-Case 'loose title: scene name'  (Get-LooseTitle '3588 - Rhythm Heaven (US)(XenoPhobia)') 'rhythmheaven'
    Test-Case 'loose title: DAT name'    (Get-LooseTitle 'Rhythm Heaven (USA)') 'rhythmheaven'
    Test-Case 'size: bytes shown as KB'  (Format-Size 1500) '2 KB'
    Test-Case 'size: MB'                 (Format-Size (5.5 * 1MB)) '5.5 MB'
    Test-Case 'size: GB'                 (Format-Size (2 * 1GB)) '2.00 GB'
    foreach ($bad in '', ' ', '.', '..', '..\x', 'a\b', 'a/b', '_clean', '.hidden', 'C:') {
        Test-Throws "console name rejected: '$bad'" { Assert-ConsoleName $bad }.GetNewClosure()
    }
    foreach ($ok in 'gba', 'psx', 'sega32x', 'sg-1000', 'mame-advmame') {
        $threw = $false; try { Assert-ConsoleName $ok } catch { $threw = $true }
        Test-Case "console name accepted: $ok" $threw $false
    }

    Write-Host ''
    if ($script:stFail -eq 0) { Write-Host "All $($script:stPass) checks passed." -ForegroundColor Green }
    else { Write-Host "$($script:stFail) of $($script:stPass + $script:stFail) checks FAILED." -ForegroundColor Red }
    return ($script:stFail -eq 0)
}

# =====================================================================
# Go
# =====================================================================
if ($Library) {
    # functions are loaded; nothing else to do
}
elseif ($SelfTest) {
    $null = Invoke-SelfTest
}
elseif ($MakePortable) {
    Invoke-MakePortable
}
elseif ($Setup) {
    Invoke-Setup
}
elseif ($UpdateIgir) {
    Invoke-UpdateIgir
}
elseif ($Install) {
    Invoke-InstallTools
}
elseif ($GetDat -eq 'all') {
    Invoke-GetDats -All
}
elseif ($GetDat -match '[,\s]') {
    Invoke-GetDats -Consoles @($GetDat -split '[,\s]+' | Where-Object { $_ -ne '' })
}
elseif ($GetDat -and $RedumpSources.ContainsKey($GetDat)) {
    Write-Host ('{0}: {1}' -f $GetDat, (Invoke-GetRedumpDat $GetDat))
}
elseif ($GetDat) {
    Invoke-GetDat -Console $GetDat
}
elseif ($Console -and $ClearLeftovers) {
    Invoke-ClearLeftovers -Console $Console
}
elseif ($Console -and $FromTorrent) {
    $job = Invoke-TorrentPick -Console $Console -Region $Region -KeepUnlicensed:$KeepUnlicensed -KeepAftermarket:$KeepAftermarket `
        -Top $Top -Report:$Report -Yes:$Yes -Dat $Dat -Torrent $Torrent
    if ($job) { $null = Wait-ForTorrent $job }
}
elseif ($Doctor) {
    Invoke-Doctor
}
elseif ($Console -and $CheckRoms) {
    Invoke-CheckRoms -Console $Console -Yes:$Yes
}
elseif ($Console -and $Compress) {
    Invoke-Compress -Console $Console -Yes:$Yes
}
elseif ($Console -and $Send) {
    Invoke-SendToEmuDeck -Console $Console -Yes:$Yes
}
elseif ($Console) {
    # Disc consoles default to move (disc games are huge); -Mode copy still works.
    if (-not $PSBoundParameters.ContainsKey('Mode') -and -not $Preview -and $RedumpSources.ContainsKey($Console)) {
        $Mode = 'move'
        Write-Host 'Disc console: using move mode by default (pass -Mode copy to keep the raw files).'
    }
    # ...and unzip by default: emulators and EmuDeck's Compression Tool need unzipped discs.
    if (-not $PSBoundParameters.ContainsKey('Extract') -and $RedumpSources.ContainsKey($Console)) {
        $Extract = [switch]$true
        if (-not $Preview) { Write-Host 'Disc console: unzipping by default (pass -Extract:$false to keep zips).' }
    }
    Invoke-Clean -Console $Console -Root $Root -Mode $Mode -Region $Region `
        -Extract:$Extract -KeepUnlicensed:$KeepUnlicensed -KeepAftermarket:$KeepAftermarket `
        -Preview:$Preview -Report:$Report -Yes:$Yes -Dat $Dat -Igir $Igir -Top $Top
}
else {
    Start-Menu
}
