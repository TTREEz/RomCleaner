# ROM Cleaner

Turns a raw ROM download into a clean set for [EmuDeck](https://www.emudeck.com/):
**USA (and World) games only**, the newest version of each game, no betas, demos,
prototypes, kiosk discs or other junk. Windows 10/11 only.

It works from a console's DAT (the official list of every known game) and uses
[igir](https://igir.io) to do the matching, so it can tell a good dump from a
renamed or trimmed one. It never guesses from file names alone.

![ROM Cleaner window](docs/screenshot.png)

## Two ways to run it

| | What you get |
| --- | --- |
| **`RomCleaner.bat`** (or `RomCleaner.exe`) | A window with buttons: a console list with file counts, the settings for each console, the steps in order, and an Activity log. Questions ("Are you sure?") come up as dialogs. |
| **`Clean-Roms.bat`** | The same program as a numbered menu in a terminal. One file, nothing to install. |

Both run the same code and share the same saved settings. The window version
just calls the terminal version's functions, so the rules exist in one place.

## Setup

1. Download this folder and put it **inside your EmuDeck `Emulation` folder**,
   next to `roms`:

   ```text
   Emulation\roms
   Emulation\RomCleaner   <- this folder
   ```

2. Double-click `RomCleaner.bat` (or `Clean-Roms.bat`). The first time it finds
   the `roms` folder, asks you to confirm, and makes one folder here per console.
   The window version also offers to download **igir** if it is missing (the
   terminal version does it with `U`). It comes from igir's official GitHub
   releases and is checked against GitHub's SHA-256.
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

## Building `RomCleaner.exe`

`RomCleaner.exe` is a small host (about 300 KB) that carries the two scripts
inside itself and runs them with the PowerShell that ships with Windows. It is
built with the C# compiler that ships with Windows, so there is nothing to
install:

```powershell
powershell -ExecutionPolicy Bypass -File build\Build-Exe.ps1
```

The build refuses to run if either script has a syntax error or the rules
self-test fails.

## Releases and signing

Releases are built by GitHub Actions from this repository (.github/workflows/release.yml) and list a SHA-256 for every file. Code signing is described in [CODE_SIGNING_POLICY.md](CODE_SIGNING_POLICY.md).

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
