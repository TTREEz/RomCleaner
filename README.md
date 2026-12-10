# ROM Cleaner

Turns a raw ROM download into a clean set for [EmuDeck](https://www.emudeck.com/):
**USA (and World) games only**, the newest version of each game, no betas, demos,
prototypes, kiosk discs or other junk. Windows 10/11 only.

It works from a console's DAT (the official list of every known game) and uses
[igir](https://igir.io) to do the matching, so it can tell a good dump from a
renamed or trimmed one. It never guesses from file names alone.

![ROM Cleaner window](docs/screenshot.png)

## Download

Get these from the [latest release](../../releases/latest). You only need **one**
of the first three; they all do the same job and share the same saved settings.

| File | What it is |
| --- | --- |
| **`RomCleaner.exe`** | The window version: a console list with file counts, the settings for each console, the steps in order and an Activity log. One file, double-click it. |
| **`Clean-Roms.bat`** | The lightweight terminal version: the same program as a numbered menu. One text file you can read. |
| **`RomCleaner-portable.zip`** | Both as plain scripts (`RomCleaner.bat` opens the window version, `Clean-Roms.bat` the terminal one). Pick this if you would rather not run an `.exe`. |
| `SHA256SUMS.txt` | Checksums to check your download against. |

The `.exe` is not code-signed, so Windows SmartScreen may say "Windows protected
your PC" the first time. Click **More info**, then **Run anyway**, or use the
zip or the `.bat`, which are just scripts. The window version only calls the
terminal version's functions, so the rules exist in one place.

## Setup

1. Put the file(s) in a folder **inside your EmuDeck `Emulation` folder**, next
   to `roms`:

   ```text
   Emulation\roms
   Emulation\RomCleaner   <- this folder
   ```

2. Double-click it. The first time it finds the `roms` folder, asks you to
   confirm, and makes one folder here per console. It then offers to download
   **igir**, the tool that does the matching, from igir's official GitHub
   releases (checked against GitHub's SHA-256); nothing is downloaded without
   you saying yes.
3. Don't have EmuDeck or qBittorrent yet? Use **Install EmuDeck / qBittorrent**
   (or `I` in the terminal menu). It downloads from their official GitHub
   releases, checks the checksum, and asks before every step.
## Everyday use

1. **Get the DAT** for the console (*Get / update DAT*). Disc consoles (PS1,
   PS2, GameCube...) come from Redump automatically. Cartridge consoles open a
   No-Intro page where you click **Prepare** and **Download**; the rest is
   automatic.
2. Pick the console and choose **which games** (regions, unlicensed,
   aftermarket, only the top N most popular) and **how to clean** (copy, move or
   link). These are saved per console.
3. Work down the steps:

| Step | What it does |
| --- | --- |
| 1 Get from torrent | Ticks only the wanted games in qBittorrent, downloads them, waits for them, then removes the torrent from the list (files stay). |
| 2 Preview | Shows how many games and how much space. Changes nothing. |
| 3 Clean | Makes the clean set in `_clean`. |
| 4 Compress | Disc games only: CHD, RVZ or CSO, using EmuDeck's own tools. Multi-disc games get an `.m3u`. |
| 5 Send to EmuDeck | Moves the clean set into `Emulation\roms\<console>`. Nothing there is overwritten. |
| 6 Check EmuDeck | Report on EmuDeck's folder: duplicates, versions, names not in the DAT. Changes nothing. |
| 7 Clear leftovers | Deletes the raw download and duplicates for good. Asks first. |

Everything that changes or deletes files asks first, and a clean warns you if it
may not fit on the drive.

## What it does not include

No ROMs, no DATs, no BIOS files. You need to own the games you clean. DATs come
from [No-Intro](https://datomatic.no-intro.org) and [Redump](http://redump.org);
igir is by [emmercm](https://github.com/emmercm/igir).

Not covered: arcade sets (MAME, FBNeo, Neo Geo...), old home computers, and
things that are not ROM sets (Steam, ports...).

## Intended use

ROM Cleaner is for people who already have a large ROM library and want to choose
which games go on a particular device, for example the 100 most popular games for
each console, USA releases only, newest version of each. It was built with AI
assistance, and the rules are tested against official DAT files.

**We do not endorse or condone piracy.** This project contains no ROMs, BIOS
files, DATs or torrents, and it does not link to any. You are responsible for
owning the games you work with and for following the copyright law where you
live. Laws on backups of games you own differ between countries, so check yours.

How it fits together:

- **DATs** (the official lists of known games) come from preservation projects:
  [No-Intro](https://datomatic.no-intro.org) and [Redump](http://redump.org).
- **Popularity** ranking uses public community ratings from
  [LaunchBox](https://gamesdb.launchbox-app.com).
- **Matching** is done by [igir](https://igir.io).
- **Get from torrent** is an optional step. It drives
  [qBittorrent](https://www.qbittorrent.org) on your own PC with a `.torrent`
  file that you supply, so that only the games you picked are downloaded. ROM
  Cleaner does not provide, search for or recommend torrents. If you don't use
  that step, nothing is downloaded except the tools themselves (igir, EmuDeck,
  qBittorrent) and DATs, each only when you ask.
- **EmuDeck** is where the clean set ends up.

This is a personal tool shared as-is, with no warranty, under the
[MIT license](LICENSE). It isn't affiliated with or endorsed by any of the
projects above.
## Building `RomCleaner.exe`

`RomCleaner.exe` is a small host (about 300 KB) that carries the two scripts
inside itself and runs them with the PowerShell that ships with Windows. It is
built with the C# compiler that ships with Windows, so there is nothing to
install:

```powershell
powershell -ExecutionPolicy Bypass -File build\Build-Exe.ps1
```

To make all the release files at once (exe, `.bat`, zip, checksums) in `dist\`:

```powershell
powershell -ExecutionPolicy Bypass -File build\Make-Release.ps1
```

The build refuses to run if either script has a syntax error or the rules
self-test fails.

## Checking the rules

```powershell
Clean-Roms.bat -SelfTest
```

Runs 98 checks on the name rules, revision ranking and the "which games would
be kept" logic against small made-up DATs. It needs no ROMs, igir or internet.
Run it after editing any rule.

## Known limits

- On disc consoles the Preview totals can differ from what igir keeps by well
  under 1% (igir treats "Collector's Edition" style discs as the same game as
  the base release; the estimate doesn't yet). The clean itself follows igir.
- Modern re-releases (Switch Online, Limited Run, Early Days) are skipped on
  purpose. A game whose only release is one of those (for example Star Fox 2
  as a Classic Mini game) is kept.

## License

[MIT](LICENSE). igir, which this program downloads and runs, is also MIT-licensed.
