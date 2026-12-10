-- =====================================================================
-- Etap 03.12 – proste zapytania SELECT
-- Baza: sklep_wedkarski (MariaDB / MySQL)
-- Zapytania pokazują strukturę bazy, relacje między tabelami i dane.
--
-- Uruchomienie (wyniki w formie tabel):
--   mysql -u root -t sklep_wedkarski < queries/select.sql
-- =====================================================================

USE sklep_wedkarski;


-- ---------------------------------------------------------------------
-- 1. STRUKTURA BAZY
-- ---------------------------------------------------------------------

-- 1.1 Lista tabel w bazie (12 tabel)
SHOW TABLES;

-- 1.2 Kolumny i typy danych przykładowej tabeli
DESCRIBE zamowienia;

-- 1.3 Wszystkie klucze obce: która kolumna wskazuje na którą tabelę
SELECT TABLE_NAME             AS tabela,
       COLUMN_NAME            AS kolumna,
       REFERENCED_TABLE_NAME  AS tabela_nadrzedna,
       REFERENCED_COLUMN_NAME AS kolumna_nadrzedna
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;


-- ---------------------------------------------------------------------
-- 2. PROSTE ZAPYTANIA NA JEDNEJ TABELI
-- ---------------------------------------------------------------------

-- 2.1 Wszystkie marki
SELECT id_marki, nazwa, kraj_pochodzenia, strona_www
FROM marki
ORDER BY nazwa;

-- 2.2 Dziesięć najdroższych aktywnych produktów z ceną brutto
SELECT kod_sku,
       nazwa,
       cena_netto,
       stawka_vat,
       ROUND(cena_netto * (1 + stawka_vat / 100.0), 2) AS cena_brutto
FROM produkty
WHERE czy_aktywny = 1
ORDER BY cena_netto DESC
LIMIT 10;


-- ---------------------------------------------------------------------
-- 3. RELACJE MIĘDZY TABELAMI
-- ---------------------------------------------------------------------

-- 3.1 Relacja rekurencyjna 1:N (kategorie -> kategorie):
--     każda podkategoria wraz z kategorią nadrzędną
SELECT nad.nazwa AS kategoria_glowna,
       pod.nazwa AS podkategoria
FROM kategorie pod
JOIN kategorie nad ON nad.id_kategorii = pod.id_nadkategorii
ORDER BY nad.id_kategorii, pod.id_kategorii;

-- 3.2 Relacje 1:N (kategorie -> produkty, marki -> produkty):
--     produkty z nazwą podkategorii i marki
SELECT p.kod_sku,
       p.nazwa,
       k.nazwa AS kategoria,
       m.nazwa AS marka
FROM produkty p
JOIN kategorie k ON k.id_kategorii = p.id_kategorii
JOIN marki m     ON m.id_marki = p.id_marki
ORDER BY p.id_produktu
LIMIT 10;

-- 3.3 Relacja 1:1 (produkty <-> magazyn):
--     produkty, których stan (dostępne - zarezerwowane) spadł poniżej progu minimalnego
SELECT p.kod_sku,
       p.nazwa,
       mg.ilosc_dostepna,
       mg.ilosc_zarezerwowana,
       mg.prog_minimalny,
       mg.lokalizacja_regal
FROM produkty p
JOIN magazyn mg ON mg.id_produktu = p.id_produktu
WHERE mg.ilosc_dostepna - mg.ilosc_zarezerwowana < mg.prog_minimalny
ORDER BY mg.ilosc_dostepna;

-- 3.4 Relacja 1:N (uzytkownicy -> adresy):
--     klienci, którzy mają zapisany więcej niż jeden adres
SELECT u.id_uzytkownika,
       u.imie,
       u.nazwisko,
       COUNT(a.id_adresu) AS liczba_adresow
FROM uzytkownicy u
JOIN adresy a ON a.id_uzytkownika = u.id_uzytkownika
GROUP BY u.id_uzytkownika, u.imie, u.nazwisko
HAVING COUNT(a.id_adresu) > 1
ORDER BY u.id_uzytkownika
LIMIT 10;

-- 3.5 Relacje 1:N wokół zamówienia (uzytkownicy, adresy, metody_dostawy, pracownicy -> zamowienia):
--     dziesięć najnowszych zamówień (LEFT JOIN, bo nowe zamówienie nie ma jeszcze pracownika)
SELECT z.id_zamowienia,
       z.data_zamowienia,
       z.status,
       CONCAT(u.imie, ' ', u.nazwisko)  AS klient,
       CONCAT(a.miasto, ', ', a.ulica)  AS adres_dostawy,
       md.nazwa                         AS metoda_dostawy,
       z.koszt_dostawy_naliczony,
       CONCAT(pr.imie, ' ', pr.nazwisko) AS pracownik
FROM zamowienia z
JOIN uzytkownicy u     ON u.id_uzytkownika = z.id_uzytkownika
JOIN adresy a          ON a.id_adresu = z.id_adresu_dostawy
JOIN metody_dostawy md ON md.id_metody_dostawy = z.id_metody_dostawy
LEFT JOIN pracownicy pr ON pr.id_pracownika = z.id_pracownika
ORDER BY z.data_zamowienia DESC
LIMIT 10;

-- 3.6 Relacja N:M (zamowienia <-> produkty przez pozycje_zamowienia):
--     zawartość zamówienia nr 5
SELECT pz.id_zamowienia,
       p.nazwa,
       pz.ilosc,
       pz.cena_jednostkowa_brutto,
       pz.ilosc * pz.cena_jednostkowa_brutto AS wartosc_pozycji
FROM pozycje_zamowienia pz
JOIN produkty p ON p.id_produktu = pz.id_produktu
WHERE pz.id_zamowienia = 5;

-- 3.7 Relacje 1:N (zamowienia -> platnosci, metody_platnosci -> platnosci):
--     zamówienia z więcej niż jedną płatnością (np. odrzucona próba, potem udana)
SELECT pl.id_zamowienia,
       pl.id_platnosci,
       mp.nazwa AS metoda_platnosci,
       pl.kwota,
       pl.status,
       pl.data_utworzenia
FROM platnosci pl
JOIN metody_platnosci mp ON mp.id_metody_platnosci = pl.id_metody_platnosci
WHERE pl.id_zamowienia IN (
        SELECT id_zamowienia
        FROM platnosci
        GROUP BY id_zamowienia
        HAVING COUNT(*) > 1)
ORDER BY pl.id_zamowienia, pl.data_utworzenia
LIMIT 10;


-- ---------------------------------------------------------------------
-- 4. ZESTAWIENIA (GROUP BY)
-- ---------------------------------------------------------------------

-- 4.1 Liczba zamówień i ich wartość w podziale na status
SELECT z.status,
       COUNT(DISTINCT z.id_zamowienia)                   AS liczba_zamowien,
       SUM(pz.ilosc * pz.cena_jednostkowa_brutto)        AS wartosc_produktow
FROM zamowienia z
JOIN pozycje_zamowienia pz ON pz.id_zamowienia = z.id_zamowienia
GROUP BY z.status
ORDER BY liczba_zamowien DESC;

-- 4.2 Liczba produktów i średnia cena netto w każdej kategorii głównej
SELECT nad.nazwa                   AS kategoria_glowna,
       COUNT(p.id_produktu)        AS liczba_produktow,
       ROUND(AVG(p.cena_netto), 2) AS srednia_cena_netto
FROM produkty p
JOIN kategorie pod ON pod.id_kategorii = p.id_kategorii
JOIN kategorie nad ON nad.id_kategorii = pod.id_nadkategorii
GROUP BY nad.id_kategorii, nad.nazwa
ORDER BY liczba_produktow DESC;

-- 4.3 Sprzedaż według marki (bez zamówień anulowanych i zwróconych)
SELECT m.nazwa                                     AS marka,
       SUM(pz.ilosc)                               AS sprzedane_sztuki,
       SUM(pz.ilosc * pz.cena_jednostkowa_brutto)  AS przychod_brutto
FROM pozycje_zamowienia pz
JOIN zamowienia z ON z.id_zamowienia = pz.id_zamowienia
JOIN produkty p   ON p.id_produktu = pz.id_produktu
JOIN marki m      ON m.id_marki = p.id_marki
WHERE z.status NOT IN ('Anulowane', 'Zwrot')
GROUP BY m.id_marki, m.nazwa
ORDER BY przychod_brutto DESC;

-- 4.4 Popularność metod dostawy i liczba zamówień z darmową dostawą
SELECT md.nazwa                                          AS metoda_dostawy,
       COUNT(*)                                          AS liczba_zamowien,
       SUM(CASE WHEN z.koszt_dostawy_naliczony = 0 THEN 1 ELSE 0 END) AS darmowa_dostawa
FROM zamowienia z
JOIN metody_dostawy md ON md.id_metody_dostawy = z.id_metody_dostawy
GROUP BY md.id_metody_dostawy, md.nazwa
ORDER BY liczba_zamowien DESC;
