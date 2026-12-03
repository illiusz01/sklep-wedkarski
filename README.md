# Sklep wędkarski – baza danych

Projekt bazy danych obsługującej internetowy sklep wędkarski (MariaDB / MySQL).

<p align="center">
  <img src="docs/schemat.png" alt="Schemat relacyjny bazy danych" width="720">
</p>

## Zespół

- Illia Zuiev
- Piotr Pawlak
- Mikołaj Pacyna

## Struktura repozytorium

```
sklep-wedkarski/
├── database/
│   └── sklep_wedkarski.sql        # zrzut struktury bazy (phpMyAdmin)
├── docs/
│   ├── schemat.png                # schemat relacyjny
│   └── raporty/
│       └── Raport_Bazy_19_11.pdf  # raport z etapu 19.11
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

Szczegóły w [raporcie](docs/raporty/Raport_Bazy_19_11.pdf).

## Uruchomienie

1. Utwórz pustą bazę w MariaDB/MySQL (np. przez phpMyAdmin w XAMPP).
2. Zaimportuj plik [`database/sklep_wedkarski.sql`](database/sklep_wedkarski.sql):

   ```bash
   mysql -u root -p nazwa_bazy < database/sklep_wedkarski.sql
   ```

   albo w phpMyAdmin: **Import** → wybierz plik → **Wykonaj**.
