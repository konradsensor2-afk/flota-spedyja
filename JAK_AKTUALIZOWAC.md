# Spedycja Flota 2.0 – licencje, aktualizacje, zabezpieczenie

## Jak to działa
- Pełny program **nie leży jawnie na GitHubie**. W repozytorium jest tylko zaszyfrowany plik
  `program_szyfr/index.html.enc` (AES-256). Klucz do niego jest wyłącznie w bazie Supabase.
- Program dla klientów leży w Supabase (projekt „konradsensor2-afk's Project”, tabela `sf_wydania`).
  Pobrać go można tylko z **ważnym kluczem licencji** (tabela `sf_licencje`).
- Klient dostaje instalator (`pelna-wersja/Spedycja_Flota_2.0_Instalator.zip`) + swój klucz.
  Instalator pobiera program, a przy każdym uruchomieniu sprawdza aktualizacje.
- Wyłączenie licencji = program u klienta się blokuje (dane klienta zostają, po włączeniu wraca).

## Najprościej – poproś Claude
- „Dodaj licencję Spedycja Flota dla firmy X, tel. …” → Claude tworzy klucz `SF-XXXX-XXXX-XXXX-XXXX`.
- „Wyłącz / włącz licencję firmy X”.
- „Dodaj do Spedycji Floty … i wyślij aktualizację klientom”.

## Ręcznie (SQL w Supabase)
- Nowa licencja: `select sf_nowa_licencja('Nazwa firmy', '600 000 000');`
- Lista: `select klucz, firma, aktywna, ostatnio, wersja from sf_licencje;`
- Wyłącz: `update sf_licencje set aktywna = false where firma = 'Nazwa firmy';`

## Nowa wersja (technicznie)
1. `SF_AES=<klucz z sf_sekrety> python3 narzedzia/publikuj.py odszyfruj`
2. Zmiany w `program_zrodlo/index.html` (folder nie trafia na GitHub), podnieś `SF_WERSJA`.
3. `SF_AES=… python3 narzedzia/publikuj.py wydaj "Co nowego"` → commit, push.
4. W Supabase wykonaj wypisane `select sf_importuj(...)` z hashem commita.
