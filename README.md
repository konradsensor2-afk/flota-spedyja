# Spedycja Flota 2.0 – pełna wersja

## ⬇️ Instalator (Windows) – wymaga klucza licencji

👉 **[Spedycja_Flota_2.0_Instalator.zip](https://github.com/konradsensor2-afk/flota-spedyja/raw/main/pelna-wersja/Spedycja_Flota_2.0_Instalator.zip)**

Instalator nie zawiera programu (wersja 2.2.0). Po wpisaniu klucza licencji (od sprzedawcy: Szewc Konrad, tel. 731 263 588) program pobiera się z serwera i sam się aktualizuje.

1. Rozpakuj ZIP.
2. Kliknij dwa razy **Zainstaluj.bat** i wpisz klucz licencji.
3. Uruchom **Spedycja Flota 2.0** ze skrótu na pulpicie (Google Chrome, osobne okno).

## 📲 Aplikacja kierowcy (Android)

👉 **[SF_Kierowca.apk](https://github.com/konradsensor2-afk/flota-spedyja/raw/main/SF_Kierowca.apk)** – otwórz link na telefonie, zainstaluj, wklej kod firmy (SFK2) z programu.

## 🎬 Wersja DEMO (dla klientów)

👉 **[Spedycja_Flota_2.0_DEMO.zip](https://github.com/konradsensor2-afk/flota-spedyja/raw/main/demo/Spedycja_Flota_2.0_DEMO.zip)**

Program z przykładowymi danymi i Giełdą Demo w czasie rzeczywistym + aplikacja kierowcy DEMO (trasa GPS w symulacji). Rozpakuj i uruchom `Uruchom_DEMO.bat`.

---
# SF Kierowca – aplikacja kierowcy do Spedycji Flota

Aplikacja na Androida dla kierowców: statusy pracy (jazda, pauza, załadunek, rozładunek), czat ze spedycją, zdjęcia CMR i szkód, aktualna pozycja GPS i zapis trasy. Działa na bazie Supabase.

## Pobierz aplikację

👉 **[Pobierz najnowszą wersję (APK)](../../releases/latest)**

1. Otwórz link w telefonie i kliknij plik `SF_Kierowca_….apk`.
2. Zezwól na instalację z nieznanych źródeł.
3. Uruchom aplikację, wklej kod firmy (`SFK2-…`) od spedytora i kliknij „Utwórz konto”.
4. Poczekaj, aż spedytor przyjmie konto w programie Spedycja Flota.

## Co jest w repozytorium

| Folder | Zawartość |
| --- | --- |
| `aplikacja/www` | kod aplikacji kierowcy (HTML) – to, co jest w środku APK |
| `aplikacja/capacitor.config.json` | ustawienia pakietu Android (Capacitor) |
| `panel` | panel spedytora jako osobna strona |
| `supabase` | skrypt bazy – uruchom raz w Supabase → SQL Editor |

## Dla właściciela

- Plik APK wystawiasz w **Releases**, nie w kodzie repozytorium.
- Klucz do podpisywania (`.p12`) **nigdy** nie trafia na GitHub – jest zablokowany w `.gitignore`.
- Nowa wersja = nowy release (`v2.1`, `v2.2`…). Link `releases/latest` zawsze prowadzi do najnowszej.
