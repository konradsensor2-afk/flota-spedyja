@echo off
chcp 65001 >nul
title Spedycja Flota 2.0 - instalacja
echo.
echo  ==================================================
echo    SPEDYCJA FLOTA 2.0 - INSTALACJA
echo  ==================================================
echo.
set "CEL=%LOCALAPPDATA%\Spedycja Flota"
if not exist "%CEL%" mkdir "%CEL%"
set "PRZEG="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "PRZEG=1"
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "PRZEG=1"
if exist "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe" set "PRZEG=1"
if not defined PRZEG (
  echo  [UWAGA] Nie znaleziono Google Chrome. Program dziala w Chrome - zainstaluj go teraz.
  start "" "https://www.google.com/chrome/"
  echo  Po instalacji Chrome uruchom instalator jeszcze raz.
  pause
  exit /b 1
)
copy /Y "%~dp0pliki\ikona.ico" "%CEL%\ikona.ico" >nul
copy /Y "%~dp0pliki\Aktualizuj.ps1" "%CEL%\Aktualizuj.ps1" >nul
copy /Y "%~dp0pliki\Start.vbs" "%CEL%\Start.vbs" >nul
if not exist "%CEL%\Aktualizuj.ps1" (
  echo  [BLAD] Nie udalo sie wypakowac plikow. Wypakuj ZIP na pulpit i uruchom ponownie.
  pause
  exit /b 1
)
if exist "%CEL%\licencja.txt" (
  echo  Znaleziono zapisany klucz licencji.
  goto pobierz
)
:klucz
set "KLUCZ="
echo  Wpisz klucz licencji otrzymany od sprzedawcy (np. SF-ABCD-EFGH-JKLM-NPQR):
set /p "KLUCZ= Klucz: "
if "%KLUCZ%"=="" goto klucz
> "%CEL%\licencja.txt" echo %KLUCZ%
:pobierz
echo.
echo  Pobieram program z serwera...
powershell -NoProfile -ExecutionPolicy Bypass -File "%CEL%\Aktualizuj.ps1" -Instalacja
if errorlevel 3 (
  echo  [BLAD] Pobrany plik jest uszkodzony. Sprobuj ponownie.
  pause
  exit /b 1
)
if errorlevel 2 (
  echo  [BLAD] Klucz licencji jest nieprawidlowy albo nieaktywny.
  del "%CEL%\licencja.txt" 2>nul
  echo  Skontaktuj sie ze sprzedawca: Szewc Konrad, tel. 731 263 588
  goto klucz
)
if errorlevel 1 (
  echo  [BLAD] Brak polaczenia z serwerem. Sprawdz internet i uruchom instalacje ponownie.
  pause
  exit /b 1
)
if not exist "%CEL%\index.html" (
  echo  [BLAD] Nie udalo sie pobrac programu.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0pliki\skroty.ps1"
echo.
echo  Zainstalowano w: %CEL%
echo  Skrot "Spedycja Flota 2.0" jest na pulpicie i w menu Start.
echo  Program otwiera sie w Google Chrome, w osobnym oknie.
echo  Aktualizacje instaluja sie same przy kazdym uruchomieniu ze skrotu.
echo.
echo  Twoje dane zostaja na tym komputerze - aktualizacja ich nie kasuje.
echo  Rob kopie zapasowa: Serwis programu - Kopia zapasowa.
echo.
echo  Aplikacja kierowcy na telefon (Android):
echo  https://github.com/konradsensor2-afk/flota-spedyja/raw/main/SF_Kierowca.apk
echo.
choice /C TN /M "Uruchomic program teraz"
if errorlevel 2 exit /b 0
start "" wscript.exe "%CEL%\Start.vbs"
exit /b 0
