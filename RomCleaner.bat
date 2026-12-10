@echo off
rem  Opens the ROM Cleaner window. (Clean-Roms.bat is the terminal version of the same program.)
start "" powershell -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0RomCleaner-GUI.ps1"
