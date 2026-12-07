import hashlib
import random
from datetime import datetime, timedelta
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

from faker import Faker

from sql_helpers import make_insert
from static_data import (
    KATEGORIE_DRZEWO,
    MARKI,
    METODY_DOSTAWY,
    METODY_PLATNOSCI,
    SZABLONY_PRODUKTOW,
)

# Stałe konfiguracyjne (możesz łatwo zmienić skalę danych)
SEED = 42
LICZBA_PRACOWNIKOW = 10
LICZBA_UZYTKOWNIKOW = 120
LICZBA_PRODUKTOW = 90
LICZBA_ZAMOWIEN = 350
OKNO_NOWYCH_ZAMOWIEN_DNI = 30  # tylko zamówienia z tego okna mogą mieć statusy przejściowe
UDZIAL_SWIEZYCH_ZAMOWIEN = 0.12  # odsetek zamówień celowo umieszczonych w tym oknie

random.seed(SEED)
fake = Faker("pl_PL")
Faker.seed(SEED)

DATA_ODNIESIENIA = datetime(2026, 12, 1, 12, 0, 0)


def zaokraglij_kwote(val: Decimal) -> Decimal:
    return val.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)


def hash_hasla(plain: str) -> str:
    return hashlib.sha256(plain.encode("utf-8")).hexdigest()


def generuj_telefon() -> str:
    return f"+48{random.randint(500000000, 889999999)}"


def main():
    sql_blocks = [
        "-- Wygenerowano automatycznie przez generator_data.py",
        "USE sklep_wedkarski;",
        "SET NAMES utf8mb4;\n",
    ]

    # 1. MARKI
    marki_rows = []
    for idx, (nazwa, kraj, www) in enumerate(MARKI, start=1):
        marki_rows.append((idx, nazwa, kraj, www))
    sql_blocks.append(
        make_insert("marki", ["id_marki", "nazwa", "kraj_pochodzenia", "strona_www"], marki_rows)
    )

    # 2. KATEGORIE (najpierw główne, potem podkategorie)
    kategorie_rows = []
    podkategorie_map = {}  # id_podkategorii -> nazwa_podkategorii
    kat_id = 1

    for kat_glowna, podkategorie in KATEGORIE_DRZEWO.items():
        id_rodzica = kat_id
        kategorie_rows.append((id_rodzica, None, kat_glowna, f"Kategoria główna: {kat_glowna}"))
        kat_id += 1

        for podkat in podkategorie:
            kategorie_rows.append((kat_id, id_rodzica, podkat, f"{kat_glowna} - {podkat}"))
            podkategorie_map[kat_id] = podkat
            kat_id += 1

    sql_blocks.append(
        make_insert("kategorie", ["id_kategorii", "id_nadkategorii", "nazwa", "opis"], kategorie_rows)
    )

    # 3. METODY DOSTAWY
    dostawa_rows = []
    dostawa_info = {}
    for idx, (nazwa, koszt, prog, dni) in enumerate(METODY_DOSTAWY, start=1):
        dostawa_rows.append((idx, nazwa, koszt, prog, dni, True))
        dostawa_info[idx] = {"koszt": koszt, "prog": prog}
    sql_blocks.append(
        make_insert(
            "metody_dostawy",
            ["id_metody_dostawy", "nazwa", "koszt_bazowy", "prog_darmowej_dostawy", "przewidywany_czas_dni", "czy_aktywna"],
            dostawa_rows,
        )
    )

    # 4. METODY PŁATNOŚCI
    platnosci_metody_rows = []
    for idx, (nazwa, prowizja) in enumerate(METODY_PLATNOSCI, start=1):
        platnosci_metody_rows.append((idx, nazwa, prowizja, True))
    sql_blocks.append(
        make_insert(
            "metody_platnosci",
            ["id_metody_platnosci", "nazwa", "prowizja_procent", "czy_aktywna"],
            platnosci_metody_rows,
        )
    )

    # 5. PRACOWNICY
    pracownicy_rows = []
    pracownik_info = {}  # id_pracownika -> {"zatrudnienie": date, "czy_zatrudniony": bool}
    stanowiska_pula = (
        ["Administrator"]
        + ["Kierownik"] * 2
        + ["Sprzedawca"] * 4
        + ["Magazynier"] * (LICZBA_PRACOWNIKOW - 7)
    )
    random.shuffle(stanowiska_pula)

    for idx in range(1, LICZBA_PRACOWNIKOW + 1):
        imie = fake.first_name()
        nazwisko = fake.last_name()
        email = f"{imie.lower()}.{nazwisko.lower()}.{idx}@sklepwedkarski.pl"
        # Usuwamy polskie znaki z maila dla czystości
        email = email.translate(str.maketrans("ąćęłńóśźż", "acelnoszz"))
        stanowisko = stanowiska_pula[idx - 1]
        # Pierwsi 3 pracownicy zatrudnieni na długo przed pierwszym możliwym zamówieniem
        # (gwarancja, że zawsze jest kto obsłużył najstarsze zamówienia).
        if idx <= 3:
            data_zatr = (DATA_ODNIESIENIA - timedelta(days=random.randint(800, 1500))).date()
        else:
            data_zatr = (DATA_ODNIESIENIA - timedelta(days=random.randint(30, 1500))).date()
        wynagrodzenie = Decimal(random.randint(4800, 11500))
        czy_zatr = idx != LICZBA_PRACOWNIKOW  # 1 były pracownik dla realizmu
        pracownicy_rows.append(
            (idx, imie, nazwisko, email, stanowisko, data_zatr, wynagrodzenie, czy_zatr)
        )
        pracownik_info[idx] = {"zatrudnienie": data_zatr, "czy_zatrudniony": czy_zatr}

    sql_blocks.append(
        make_insert(
            "pracownicy",
            ["id_pracownika", "imie", "nazwisko", "email_sluzbowy", "stanowisko", "data_zatrudnienia", "wynagrodzenie_brutto", "czy_zatrudniony"],
            pracownicy_rows,
        )
    )

    # 6. PRODUKTY + 7. MAGAZYN (1:1)
    produkty_rows = []
    magazyn_rows = []
    produkty_info = {}  # id_produktu -> cena_brutto
    produkty_dodanie = {}  # id_produktu -> datetime dodania do sklepu
    podkat_ids = list(podkategorie_map.keys())
    strefy = ["A", "B", "C", "D"]

    for prod_id in range(1, LICZBA_PRODUKTOW + 1):
        id_kat = random.choice(podkat_ids)
        nazwa_podkat = podkategorie_map[id_kat]
        id_marki = random.randint(1, len(MARKI))
        nazwa_marki = MARKI[id_marki - 1][0]

        szablony, min_c, max_c, min_w, max_w = SZABLONY_PRODUKTOW[nazwa_podkat]
        bazowa_nazwa = random.choice(szablony)
        pelna_nazwa = f"{nazwa_marki} {bazowa_nazwa}"
        sku = f"SKU-{prod_id:04d}"
        opis = f"Wysokiej klasy sprzęt wędkarski marki {nazwa_marki} z kategorii {nazwa_podkat}."

        cena_netto = zaokraglij_kwote(Decimal(random.uniform(min_c, max_c)))
        stawka_vat = Decimal("23.00")
        cena_brutto = zaokraglij_kwote(cena_netto * (Decimal("1.00") + stawka_vat / Decimal("100")))
        waga_kg = Decimal(str(round(random.uniform(min_w, max_w), 3)))
        czy_aktywny = random.random() > 0.05  # 95% aktywnych
        # Produkty dodane najwcześniej ~900 dni przed datą odniesienia, tak aby były w ofercie
        # już w momencie najstarszych zamówień (rejestracje: max 730 dni wstecz).
        data_dodania = DATA_ODNIESIENIA - timedelta(days=random.randint(60, 900))

        produkty_rows.append(
            (prod_id, sku, pelna_nazwa, opis, cena_netto, stawka_vat, waga_kg, czy_aktywny, data_dodania, id_kat, id_marki)
        )
        produkty_info[prod_id] = cena_brutto
        produkty_dodanie[prod_id] = data_dodania

        # Magazyn 1:1 (kilka produktów z niskim lub zerowym stanem do raportów)
        if prod_id <= 3:
            ilosc_dost = 0
        elif prod_id <= 10:
            ilosc_dost = random.randint(1, 4)
        else:
            ilosc_dost = random.randint(10, 120)

        ilosc_rez = random.randint(0, 3) if ilosc_dost > 3 else 0
        prog_min = 5
        regal = f"{random.choice(strefy)}-{random.randint(1, 12):02d}-P{random.randint(1, 5)}"
        # Ostatnia dostawa nie może być wcześniejsza niż dodanie produktu do sklepu
        ost_dostawa = max(
            DATA_ODNIESIENIA - timedelta(days=random.randint(1, 90)),
            data_dodania + timedelta(days=1),
        )

        magazyn_rows.append((prod_id, ilosc_dost, ilosc_rez, prog_min, regal, ost_dostawa))

    sql_blocks.append(
        make_insert(
            "produkty",
            ["id_produktu", "kod_sku", "nazwa", "opis", "cena_netto", "stawka_vat", "waga_kg", "czy_aktywny", "data_dodania", "id_kategorii", "id_marki"],
            produkty_rows,
        )
    )
    sql_blocks.append(
        make_insert(
            "magazyn",
            ["id_produktu", "ilosc_dostepna", "ilosc_zarezerwowana", "prog_minimalny", "lokalizacja_regal", "data_ostatniej_dostawy"],
            magazyn_rows,
        )
    )

    # 8. UŻYTKOWNICY + 9. ADRESY
    uzytkownicy_rows = []
    adresy_rows = []
    user_adresy = {}     # id_uzytkownika -> [id_adresu, ...]
    user_rejestracja = {}  # id_uzytkownika -> datetime
    adres_id = 1

    for user_id in range(1, LICZBA_UZYTKOWNIKOW + 1):
        imie = fake.first_name()
        nazwisko = fake.last_name()
        email = f"{fake.unique.user_name()}{user_id}@{fake.free_email_domain()}"
        haslo = hash_hasla(f"HasloTestowe{user_id}!")
        telefon = generuj_telefon() if random.random() > 0.1 else None
        data_rej = DATA_ODNIESIENIA - timedelta(days=random.randint(15, 730))
        czy_akt = random.random() > 0.03

        uzytkownicy_rows.append((user_id, imie, nazwisko, email, haslo, telefon, data_rej, czy_akt))
        user_rejestracja[user_id] = data_rej
        user_adresy[user_id] = []

        ile_adresow = 2 if random.random() < 0.35 else 1
        for a_idx in range(ile_adresow):
            ulica = fake.street_name()
            nr_bud = str(random.randint(1, 140))
            nr_lok = str(random.randint(1, 60)) if random.random() < 0.45 else None
            kod = f"{random.randint(10, 99)}-{random.randint(100, 999)}"
            miasto = fake.city()
            czy_dom = a_idx == 0

            adresy_rows.append((adres_id, user_id, ulica, nr_bud, nr_lok, kod, miasto, "Polska", czy_dom))
            user_adresy[user_id].append(adres_id)
            adres_id += 1

    sql_blocks.append(
        make_insert(
            "uzytkownicy",
            ["id_uzytkownika", "imie", "nazwisko", "email", "haslo_hash", "telefon", "data_rejestracji", "czy_aktywny"],
            uzytkownicy_rows,
        )
    )
    sql_blocks.append(
        make_insert(
            "adresy",
            ["id_adresu", "id_uzytkownika", "ulica", "nr_budynku", "nr_lokalu", "kod_pocztowy", "miasto", "kraj", "czy_domyslny"],
            adresy_rows,
        )
    )

    # 10. ZAMÓWIENIA + 11. POZYCJE_ZAMÓWIENIA + 12. PŁATNOŚCI (spójne transakcje)
    zamowienia_rows = []
    pozycje_rows = []
    platnosci_rows = []
    platnosc_id = 1
    wszystkie_prod_ids = list(produkty_info.keys())

    # Statusy zależą od wieku zamówienia: stare zamówienia (> OKNO_NOWYCH_ZAMOWIEN_DNI) są
    # zamknięte (stan końcowy), statusy przejściowe mają tylko świeże zamówienia.
    statusy_stare = (["Dostarczone", "Anulowane", "Zwrot"], [0.85, 0.09, 0.06])
    statusy_swieze = (
        ["Dostarczone", "Wyslane", "W realizacji", "Oplacone", "Nowe", "Anulowane", "Zwrot"],
        [0.30, 0.22, 0.18, 0.12, 0.10, 0.05, 0.03],
    )
    granica_swiezych = DATA_ODNIESIENIA - timedelta(days=OKNO_NOWYCH_ZAMOWIEN_DNI)
    # Były pracownik obsługuje tylko zamówienia starsze niż ~pół roku
    granica_byly_pracownik = DATA_ODNIESIENIA - timedelta(days=180)

    for zam_id in range(1, LICZBA_ZAMOWIEN + 1):
        user_id = random.randint(1, LICZBA_UZYTKOWNIKOW)
        adres_dostawy_id = random.choice(user_adresy[user_id])
        metoda_dost_id = random.randint(1, len(METODY_DOSTAWY))

        # Data zamówienia musi być po rejestracji użytkownika
        rej_dt = user_rejestracja[user_id]
        if random.random() < UDZIAL_SWIEZYCH_ZAMOWIEN:
            # Świeże zamówienie z ostatnich OKNO_NOWYCH_ZAMOWIEN_DNI dni (po rejestracji klienta)
            dolna = max(rej_dt + timedelta(seconds=600), granica_swiezych)
            zakres = max(1, int((DATA_ODNIESIENIA - dolna).total_seconds()))
            data_zam = dolna + timedelta(seconds=random.randint(0, zakres))
        else:
            max_sekund = max(3600, int((DATA_ODNIESIENIA - rej_dt).total_seconds()))
            data_zam = rej_dt + timedelta(seconds=random.randint(600, max_sekund))

        nazwy_statusow, wagi_statusow = (
            statusy_swieze if data_zam > granica_swiezych else statusy_stare
        )
        status = random.choices(nazwy_statusow, weights=wagi_statusow, k=1)[0]

        # Pracownik musi być już zatrudniony w dniu zamówienia (były pracownik tylko dla starych)
        dostepni = [
            p_id
            for p_id, info in pracownik_info.items()
            if info["zatrudnienie"] <= data_zam.date()
            and (info["czy_zatrudniony"] or data_zam < granica_byly_pracownik)
        ]
        pracownik_id = None if status == "Nowe" else random.choice(dostepni)
        uwagi = random.choice([None, None, None, "Proszę o kontakt przed doręczeniem.", "Paczkomat KRA01M"])

        # Losowanie 1-5 unikalnych produktów, które w dniu zamówienia były już w ofercie
        dostepne_prods = [p for p in wszystkie_prod_ids if produkty_dodanie[p] <= data_zam]
        assert dostepne_prods, f"Brak produktów dostępnych w dniu {data_zam} (zamówienie {zam_id})"
        ile_poz = min(random.randint(1, 5), len(dostepne_prods))
        wybrane_prods = random.sample(dostepne_prods, k=ile_poz)
        suma_produktow = Decimal("0.00")

        for p_id in wybrane_prods:
            ilosc = random.randint(1, 3)
            cena_jedn = produkty_info[p_id]
            suma_produktow += cena_jedn * ilosc
            pozycje_rows.append((zam_id, p_id, ilosc, cena_jedn))

        # Obliczenie kosztu dostawy (darmowa od progu)
        info_dost = dostawa_info[metoda_dost_id]
        if info_dost["prog"] is not None and suma_produktow >= info_dost["prog"]:
            koszt_dostawy = Decimal("0.00")
        else:
            koszt_dostawy = info_dost["koszt"]

        zamowienia_rows.append(
            (zam_id, user_id, adres_dostawy_id, metoda_dost_id, pracownik_id, data_zam, status, koszt_dostawy, uwagi)
        )

        # Generowanie spójnej płatności
        kwota_do_zaplaty = zaokraglij_kwote(suma_produktow + koszt_dostawy)
        metoda_plat_id = random.randint(1, len(METODY_PLATNOSCI))
        data_utw_plat = data_zam + timedelta(minutes=random.randint(1, 15))

        if status == "Nowe":
            platnosci_rows.append(
                (platnosc_id, zam_id, metoda_plat_id, kwota_do_zaplaty, "Oczekujaca", data_utw_plat, None, None)
            )
            platnosc_id += 1
        elif status == "Anulowane":
            platnosci_rows.append(
                (platnosc_id, zam_id, metoda_plat_id, kwota_do_zaplaty, "Odrzucona", data_utw_plat, None, f"TXN-REJ-{platnosc_id:06d}")
            )
            platnosc_id += 1
        elif status == "Zwrot":
            data_ksieg = data_utw_plat + timedelta(minutes=random.randint(1, 30))
            platnosci_rows.append(
                (platnosc_id, zam_id, metoda_plat_id, kwota_do_zaplaty, "Zwrocona", data_utw_plat, data_ksieg, f"TXN-2026-{platnosc_id:06d}")
            )
            platnosc_id += 1
        else:
            # W 10% przypadków najpierw była nieudana próba płatności (pokazuje relację 1:N)
            if random.random() < 0.10:
                platnosci_rows.append(
                    (platnosc_id, zam_id, metoda_plat_id, kwota_do_zaplaty, "Odrzucona", data_utw_plat, None, f"TXN-REJ-{platnosc_id:06d}")
                )
                platnosc_id += 1
                data_utw_plat = data_utw_plat + timedelta(minutes=5)

            data_ksieg = data_utw_plat + timedelta(minutes=random.randint(1, 20))
            platnosci_rows.append(
                (platnosc_id, zam_id, metoda_plat_id, kwota_do_zaplaty, "Zaksiegowana", data_utw_plat, data_ksieg, f"TXN-2026-{platnosc_id:06d}")
            )
            platnosc_id += 1

    sql_blocks.append(
        make_insert(
            "zamowienia",
            ["id_zamowienia", "id_uzytkownika", "id_adresu_dostawy", "id_metody_dostawy", "id_pracownika", "data_zamowienia", "status", "koszt_dostawy_naliczony", "uwagi_klienta"],
            zamowienia_rows,
        )
    )
    sql_blocks.append(
        make_insert(
            "pozycje_zamowienia",
            ["id_zamowienia", "id_produktu", "ilosc", "cena_jednostkowa_brutto"],
            pozycje_rows,
        )
    )
    sql_blocks.append(
        make_insert(
            "platnosci",
            ["id_platnosci", "id_zamowienia", "id_metody_platnosci", "kwota", "status", "data_utworzenia", "data_zaksiegowania", "nr_transakcji_zewnetrznej"],
            platnosci_rows,
        )
    )

    output_file = Path(__file__).parent / "04_seed_data.sql"
    output_file.write_text("\n".join(sql_blocks), encoding="utf-8")
    print(f"Gotowe! Zapisano plik: {output_file.resolve()}")


if __name__ == "__main__":
    main()