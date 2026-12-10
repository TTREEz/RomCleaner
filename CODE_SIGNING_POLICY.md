# Code signing policy

`RomCleaner.exe` is signed so that Windows can show who published it and so you
can tell it has not been changed since it was built.

<!--
  Add this line ONLY after SignPath Foundation has approved the project in
  writing and the first signed release is verified:

  Free code signing provided by [SignPath.io](https://signpath.io), certificate by [SignPath Foundation](https://signpath.org).
-->

## What is signed

- `RomCleaner.exe` only. It is built by the GitHub Actions workflow
  [`release.yml`](.github/workflows/release.yml) from the public source in this
  repository, then sent to SignPath for signing.
- `Clean-Roms.bat`, `RomCleaner.bat` and `RomCleaner-GUI.ps1` are plain-text
  scripts. You can read them, and they are not signed.

Nothing is signed from a developer's PC: only builds made by the workflow from a
tagged commit are submitted.

## What the program does on the network

ROM Cleaner does not send any information about you or your files to anyone. It
only connects to other systems when you ask it to:

- GitHub (releases of igir, EmuDeck and qBittorrent, when you choose to
  download or update them; each download is checked against the SHA-256 GitHub
  lists for it);
- the DAT sources (No-Intro's DAT-o-MATIC, Redump) when you choose to get a DAT;
- qBittorrent on your own PC (localhost) when you use Get from torrent.

## Roles

| Role | Who |
| --- | --- |
| Committer, reviewer and approver | [TTREEz](https://github.com/TTREEz) |

The account used for the repository and for SignPath is protected with
multi-factor authentication.

## Checking a download

Each release lists the SHA-256 of every file in `SHA256SUMS.txt`:

```powershell
Get-FileHash .\RomCleaner.exe -Algorithm SHA256
```

Right-click the file, choose **Properties > Digital Signatures** to see the
signature.

## Reporting a problem

Open an issue in this repository. If you think a release was tampered with,
say so in the title.
