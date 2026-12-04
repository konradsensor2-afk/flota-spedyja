@echo off
chcp 65001 >nul
title Spedycja Flota 2.0 - odinstalowanie
choice /C TN /M "Usunac program Spedycja Flota 2.0 (dane w przegladarce zostana)"
if errorlevel 2 exit /b 0
del /Q "%USERPROFILE%\Desktop\Spedycja Flota 2.0.lnk" 2>nul
powershell -NoProfile -Command "Remove-Item -ErrorAction SilentlyContinue (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Spedycja Flota 2.0.lnk'); Remove-Item -ErrorAction SilentlyContinue (Join-Path ([Environment]::GetFolderPath('Programs')) 'Spedycja Flota 2.0.lnk')"
rmdir /S /Q "%LOCALAPPDATA%\Spedycja Flota" 2>nul
echo Odinstalowano. Dane programu zostaly w przegladarce.
pause
