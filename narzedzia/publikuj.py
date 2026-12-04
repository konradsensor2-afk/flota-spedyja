#!/usr/bin/env python3
"""Spedycja Flota 2.0 – wydawanie nowej wersji (program trzymany zaszyfrowany, dystrybucja przez Supabase).

Klucz AES jest w bazie Supabase (tabela sf_sekrety, nazwa 'klucz_aes'); podaj go w zmiennej SF_AES.

  SF_AES=<hex> python3 narzedzia/publikuj.py odszyfruj      -> program_zrodlo/index.html (lokalnie, NIE commitować)
  SF_AES=<hex> python3 narzedzia/publikuj.py wydaj "zmiana 1" "zmiana 2"
       -> program_szyfr/index.html.enc, program_szyfr/wydanie.json, instalator ZIP, demo ZIP
  Potem: git commit + push, a następnie w Supabase (SQL) polecenie wypisane przez skrypt (sf_importuj).
"""
import base64, datetime, hashlib, json, os, re, subprocess, sys, zipfile

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JAWNY = os.path.join(R, "program_zrodlo", "index.html")
SZYFR = os.path.join(R, "program_szyfr", "index.html.enc")
INST = os.path.join(R, "instalator")


def klucz():
    k = os.environ.get("SF_AES", "").strip()
    if not re.fullmatch(r"[0-9a-fA-F]{64}", k):
        sys.exit("Ustaw SF_AES (64 znaki hex) – klucz z Supabase: select wartosc from sf_sekrety where nazwa='klucz_aes'")
    return k


def openssl(args, dane):
    return subprocess.run(["openssl", "enc"] + args, input=dane, capture_output=True, check=True).stdout


def szyfruj(dane, k):
    iv = os.urandom(16)
    return base64.b64encode(iv + openssl(["-aes-256-cbc", "-K", k, "-iv", iv.hex()], dane))


def odszyfruj(b64, k):
    b = base64.b64decode(b64)
    return openssl(["-d", "-aes-256-cbc", "-K", k, "-iv", b[:16].hex()], b[16:])


def zip_folder(zip_path, root, files):
    os.makedirs(os.path.dirname(zip_path), exist_ok=True)
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for arc, path in files:
            z.write(path, root + "/" + arc)


def wydaj(opis):
    k = klucz()
    dane = open(JAWNY, "rb").read()
    m = re.search(rb'const SF_WERSJA="([\d.]+)",SF_DATA="([\d-]+)"', dane)
    if not m:
        sys.exit("Brak SF_WERSJA w program_zrodlo/index.html")
    if b'const SF_LICENCJA="";' not in dane:
        sys.exit('Brak pustego const SF_LICENCJA=""; – instalator nie wpisze licencji')
    wersja, data = m.group(1).decode(), m.group(2).decode()
    os.makedirs(os.path.dirname(SZYFR), exist_ok=True)
    enc = szyfruj(dane, k)
    assert odszyfruj(enc, k) == dane
    open(SZYFR, "wb").write(enc)
    info = {"wersja": wersja, "data": data, "opis": opis or ["Poprawki i usprawnienia"],
            "sha256": hashlib.sha256(dane).hexdigest().upper(), "przygotowano": datetime.datetime.now().strftime("%Y-%m-%d %H:%M")}
    json.dump(info, open(os.path.join(R, "program_szyfr", "wydanie.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    # instalator (bez programu – program pobiera się z serwera po podaniu klucza licencji)
    pliki = [(n, os.path.join(INST, n)) for n in ("Zainstaluj.bat", "Odinstaluj.bat", "CZYTAJ_MNIE.txt")]
    pliki += [("pliki/" + n, os.path.join(INST, n)) for n in ("Aktualizuj.ps1", "Start.vbs", "skroty.ps1", "ikona.ico")]
    apk = os.path.join(R, "SF_Kierowca.apk")
    if os.path.exists(apk):
        pliki.append(("aplikacja_android/SF_Kierowca.apk", apk))
    zip_folder(os.path.join(R, "pelna-wersja", "Spedycja_Flota_2.0_Instalator.zip"), "Spedycja_Flota_2.0", pliki)
    demo = os.path.join(R, "demo_zrodlo")
    if os.path.isdir(demo):
        zip_folder(os.path.join(R, "demo", "Spedycja_Flota_2.0_DEMO.zip"), "Spedycja_Flota_2.0_DEMO",
                   [(n, os.path.join(demo, n)) for n in sorted(os.listdir(demo))])
    sql = ("select sf_importuj('https://raw.githubusercontent.com/konradsensor2-afk/flota-spedyja/<COMMIT>/program_szyfr/index.html.enc', "
           f"'{wersja}', '{data}', '{json.dumps(info['opis'], ensure_ascii=False).replace(chr(39), chr(39)*2)}'::jsonb, '{info['sha256']}');")
    print(f"Gotowe: wersja {wersja}. Po git push wykonaj w Supabase (podstaw hash commita):\n{sql}")


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "odszyfruj":
        os.makedirs(os.path.dirname(JAWNY), exist_ok=True)
        open(JAWNY, "wb").write(odszyfruj(open(SZYFR, "rb").read(), klucz()))
        print("Odszyfrowano do", JAWNY)
    elif len(sys.argv) > 1 and sys.argv[1] == "wydaj":
        wydaj(sys.argv[2:])
    else:
        print(__doc__)
