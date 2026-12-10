# Sklep wędkarski – baza danych

Projekt bazy danych obsługującej internetowy sklep wędkarski (MariaDB / MySQL, kodowanie utf8mb4). Repozytorium zawiera schemat bazy, generator danych testowych oraz zapytania SELECT.

<p align="center">
  <img src="docs/schemat.png" alt="Schemat relacyjny bazy danych" width="720">
</p>

## Zespół

- Illia Zuiev
- Piotr Pawlak
- Mikołaj Pacyna

## Stan projektu

| Etap | Zakres | Status |
|---|---|---|
| 19.11 | Koncepcja, tabele, relacje, typy danych | Zrobiony ([raport](docs/raporty/Raport_Bazy_19_11.pdf)) |
| 26.11 | Skrypty i wygenerowanie danych do tabel | Zrobiony ([raport](docs/raporty/Raport_Bazy_26_11.pdf)) |
| 03.12 | Utworzenie bazy, proste zapytania SELECT | Zrobiony ([raport](docs/raporty/Raport_Bazy_03_12.pdf)) |
| 10.12 | Warunki dla kolumn, uzupełnienie danych, poprawki generatora | Planowany |

## Struktura repozytorium

```
sklep-wedkarski/
├── database/
│   └── sklep_wedkarski.sql        # struktura bazy (zrzut z phpMyAdmin)
├── generator/
│   ├── generator_data.py          # główny skrypt generujący dane
│   ├── 04_seed_data.sql           # wygenerowane dane testowe (wynik generatora)
│   ├── static_data.py             # dane słownikowe (marki, kategorie, metody)
│   ├── sql_helpers.py             # zamiana wartości Pythona na literały SQL
│   └── requirements.txt           # zależności Pythona
├── queries/
│   └── select.sql                 # zapytania SELECT pokazujące strukturę, relacje i dane
├── docs/
│   ├── schemat.png                # schemat relacyjny
│   ├── *.png                      # zrzuty ekranu z importu i podglądu danych (phpMyAdmin)
│   └── raporty/
│       ├── Raport_Bazy_19_11.pdf  # raport z etapu 19.11
│       ├── Raport_Bazy_26_11.pdf  # raport z etapu 26.11
│       └── Raport_Bazy_03_12.pdf  # raport z etapu 03.12
└── README.md
```

## Model danych

12 tabel podzielonych na trzy obszary:

| Obszar | Tabele |
|---|---|
| Katalog i magazyn | `marki`, `kategorie`, `produkty`, `magazyn` |
| Użytkownicy i personel | `uzytkownicy`, `adresy`, `pracownicy` |
| Sprzedaż i rozliczenia | `zamowienia`, `pozycje_zamowienia`, `metody_dostawy`, `platnosci`, `metody_platnosci` |

Najważniejsze relacje:

- **1:1** – `produkty` ↔ `magazyn`
- **1:N** – `kategorie` → `kategorie` (podkategorie), `kategorie` / `marki` → `produkty`,
  `uzytkownicy` → `adresy` / `zamowienia`, `zamowienia` → `platnosci` i inne
- **N:M** – `zamowienia` ↔ `produkty` przez `pozycje_zamowienia`

Szczegóły w raportach: [19.11](docs/raporty/Raport_Bazy_19_11.pdf) (projekt), [26.11](docs/raporty/Raport_Bazy_26_11.pdf) (skrypty i dane) i [03.12](docs/raporty/Raport_Bazy_03_12.pdf) (utworzenie bazy i zapytania SELECT).

## Dane testowe

Generator tworzy łącznie 2278 rekordów:

| Tabela | Rekordy | Tabela | Rekordy |
|---|---|---|---|
| `marki` | 10 | `adresy` | 152 |
| `kategorie` | 25 | `zamowienia` | 350 |
| `metody_dostawy` | 4 | `pozycje_zamowienia` | 1042 |
| `metody_platnosci` | 5 | `platnosci` | 380 |
| `pracownicy` | 10 | `produkty` | 90 |
| `uzytkownicy` | 120 | `magazyn` | 90 |

Generator korzysta z biblioteki Faker (lokalizacja `pl_PL`) i stałego ziarna losowania (`SEED = 42`), więc każde uruchomienie daje te same dane. Wynikiem jest zwykły plik SQL, który nie wymaga połączenia generatora z bazą. Dane uwzględniają zależności czasowe: zamówienie nie powstaje przed rejestracją klienta, dodaniem produktu do sklepu ani zatrudnieniem pracownika.

## Uruchomienie

### 1. Import do bazy

1. Uruchom Apache i MySQL w XAMPP i otwórz `http://localhost/phpmyadmin`.
2. Utwórz pustą bazę `sklep_wedkarski` (porównywanie `utf8mb4_unicode_ci`).
3. Zaznacz bazę i w zakładce **Import** zaimportuj kolejno (kodowanie pliku: utf-8):
   1. [`database/sklep_wedkarski.sql`](database/sklep_wedkarski.sql) – struktura,
   2. [`generator/04_seed_data.sql`](generator/04_seed_data.sql) – dane.

   To samo z wiersza poleceń:

   ```bash
   mysql -u root -p sklep_wedkarski < database/sklep_wedkarski.sql
   mysql -u root -p sklep_wedkarski < generator/04_seed_data.sql
   ```

Skrypt z danymi nie jest idempotentny: importuj go do pustej bazy. Przy ponownym imporcie usuń bazę i utwórz ją od nowa.

### 2. Ponowne wygenerowanie danych (opcjonalnie)

Wymaga Pythona 3 i biblioteki Faker. W katalogu `generator/`:

```powershell
python -m venv .venv
.\.venv\Scripts\activate
pip install -r requirements.txt
python generator_data.py
```

Skrypt zapisuje plik `04_seed_data.sql` w katalogu `generator/` i nadpisuje poprzednią wersję. Przed ponownym importem usuń i utwórz od nowa bazę `sklep_wedkarski`.

### 3. Zapytania SELECT

Plik [`queries/select.sql`](queries/select.sql) zawiera 16 zapytań: strukturę bazy (tabele, kolumny, klucze obce), proste zapytania na jednej tabeli, wszystkie rodzaje relacji (1:1, 1:N, N:M, rekurencyjna) i zestawienia z `GROUP BY`. Zapytania tylko odczytują dane.

1. W phpMyAdmin zaznacz bazę `sklep_wedkarski` i otwórz zakładkę **SQL**.
2. Wklej zawartość pliku `queries/select.sql` i kliknij **Wykonaj**. Wynik każdego zapytania pojawi się jako osobna tabela.

   To samo z wiersza poleceń (z katalogu głównego repozytorium):

   ```bash
   mysql -u root -p -t sklep_wedkarski < queries/select.sql
   ```

## Znane ograniczenia

Drobne niedoskonałości danych, które zostaną poprawione w etapie 10.12: powtarzające się nazwy części produktów, uwagi o Paczkomacie przy innych metodach dostawy, kilka płatności przy odbiorze zaksięgowanych przed dostawą lub z odrzuconą „próbą” płatności, kilka płatności „Raty 0%" poniżej 100 zł, niezgodność marki i modelu w pojedynczych produktach oraz stała stawka VAT (23%). Struktura bazy nie zawiera jeszcze ograniczeń `CHECK` – zostaną dodane w tym samym etapie.
