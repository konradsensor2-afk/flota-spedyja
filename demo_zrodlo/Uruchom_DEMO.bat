@echo off
chcp 65001 >nul
set "PLIK=%~dp0Spedycja_Flota_DEMO.html"
set "U=file:///%PLIK:\=/%"
set "U=%U: =%%20%"
set "CH="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "CH=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not defined CH if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "CH=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not defined CH if exist "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe" set "CH=%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe"
if defined CH (start "" "%CH%" --app="%U%") else (start "" "%PLIK%")
