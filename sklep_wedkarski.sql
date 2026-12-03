-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 03, 2026 at 01:26 PM
-- Wersja serwera: 10.11.16-MariaDB
-- Wersja PHP: 8.3.36

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Baza danych: `sklep weedkarski`
--

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `adresy`
--

CREATE TABLE `adresy` (
  `id_adresu` int(10) UNSIGNED NOT NULL,
  `id_uzytkownika` int(10) UNSIGNED NOT NULL,
  `ulica` varchar(120) NOT NULL,
  `nr_budynku` varchar(15) NOT NULL,
  `nr_lokalu` varchar(15) DEFAULT NULL,
  `kod_pocztowy` char(6) NOT NULL,
  `miasto` varchar(80) NOT NULL,
  `kraj` varchar(60) NOT NULL DEFAULT 'Polska',
  `czy_domyslny` tinyint(1) NOT NULL DEFAULT 0
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `kategorie`
--

CREATE TABLE `kategorie` (
  `id_kategorii` int(10) UNSIGNED NOT NULL,
  `id_nadkategorii` int(10) UNSIGNED DEFAULT NULL,
  `nazwa` varchar(100) NOT NULL,
  `opis` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `magazyn`
--

CREATE TABLE `magazyn` (
  `id_produktu` int(10) UNSIGNED NOT NULL,
  `ilosc_dostepna` int(11) NOT NULL DEFAULT 0,
  `ilosc_zarezerwowana` int(11) NOT NULL DEFAULT 0,
  `prog_minimalny` int(11) NOT NULL DEFAULT 5,
  `lokalizacja_regal` varchar(30) DEFAULT NULL,
  `data_ostatniej_dostawy` datetime DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `marki`
--

CREATE TABLE `marki` (
  `id_marki` int(10) UNSIGNED NOT NULL,
  `nazwa` varchar(100) NOT NULL,
  `kraj_pochodzenia` varchar(60) DEFAULT NULL,
  `strona_www` varchar(255) DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `metody_dostawy`
--

CREATE TABLE `metody_dostawy` (
  `id_metody_dostawy` int(10) UNSIGNED NOT NULL,
  `nazwa` varchar(100) NOT NULL,
  `koszt_bazowy` decimal(8,2) NOT NULL,
  `prog_darmowej_dostawy` decimal(10,2) DEFAULT NULL,
  `przewidywany_czas_dni` smallint(5) UNSIGNED NOT NULL,
  `czy_aktywna` tinyint(1) NOT NULL DEFAULT 1
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `metody_platnosci`
--

CREATE TABLE `metody_platnosci` (
  `id_metody_platnosci` int(10) UNSIGNED NOT NULL,
  `nazwa` varchar(80) NOT NULL,
  `prowizja_procent` decimal(4,2) NOT NULL DEFAULT 0.00,
  `czy_aktywna` tinyint(1) NOT NULL DEFAULT 1
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `platnosci`
--

CREATE TABLE `platnosci` (
  `id_platnosci` int(10) UNSIGNED NOT NULL,
  `id_zamowienia` int(10) UNSIGNED NOT NULL,
  `id_metody_platnosci` int(10) UNSIGNED NOT NULL,
  `kwota` decimal(10,2) NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'Oczekujaca',
  `data_utworzenia` datetime NOT NULL DEFAULT current_timestamp(),
  `data_zaksiegowania` datetime DEFAULT NULL,
  `nr_transakcji_zewnetrznej` varchar(100) DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `pozycje_zamowienia`
--

CREATE TABLE `pozycje_zamowienia` (
  `id_zamowienia` int(10) UNSIGNED NOT NULL,
  `id_produktu` int(10) UNSIGNED NOT NULL,
  `ilosc` int(10) UNSIGNED NOT NULL,
  `cena_jednostkowa_brutto` decimal(10,2) NOT NULL
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `pracownicy`
--

CREATE TABLE `pracownicy` (
  `id_pracownika` int(10) UNSIGNED NOT NULL,
  `imie` varchar(60) NOT NULL,
  `nazwisko` varchar(80) NOT NULL,
  `email_sluzbowy` varchar(120) NOT NULL,
  `stanowisko` varchar(50) NOT NULL,
  `data_zatrudnienia` date NOT NULL,
  `wynagrodzenie_brutto` decimal(10,2) DEFAULT NULL,
  `czy_zatrudniony` tinyint(1) NOT NULL DEFAULT 1
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `produkty`
--

CREATE TABLE `produkty` (
  `id_produktu` int(10) UNSIGNED NOT NULL,
  `kod_sku` varchar(50) NOT NULL,
  `nazwa` varchar(200) NOT NULL,
  `opis` text DEFAULT NULL,
  `cena_netto` decimal(10,2) NOT NULL,
  `stawka_vat` decimal(4,2) NOT NULL DEFAULT 23.00,
  `waga_kg` decimal(6,3) DEFAULT NULL,
  `czy_aktywny` tinyint(1) NOT NULL DEFAULT 1,
  `data_dodania` datetime NOT NULL DEFAULT current_timestamp(),
  `id_kategorii` int(10) UNSIGNED NOT NULL,
  `id_marki` int(10) UNSIGNED NOT NULL
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `uzytkownicy`
--

CREATE TABLE `uzytkownicy` (
  `id_uzytkownika` int(10) UNSIGNED NOT NULL,
  `imie` varchar(60) NOT NULL,
  `nazwisko` varchar(80) NOT NULL,
  `email` varchar(120) NOT NULL,
  `haslo_hash` varchar(255) NOT NULL,
  `telefon` varchar(15) DEFAULT NULL,
  `data_rejestracji` datetime NOT NULL DEFAULT current_timestamp(),
  `czy_aktywny` tinyint(1) NOT NULL DEFAULT 1
) ;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `zamowienia`
--

CREATE TABLE `zamowienia` (
  `id_zamowienia` int(10) UNSIGNED NOT NULL,
  `id_uzytkownika` int(10) UNSIGNED NOT NULL,
  `id_adresu_dostawy` int(10) UNSIGNED NOT NULL,
  `id_metody_dostawy` int(10) UNSIGNED NOT NULL,
  `id_pracownika` int(10) UNSIGNED DEFAULT NULL,
  `data_zamowienia` datetime NOT NULL DEFAULT current_timestamp(),
  `status` varchar(30) NOT NULL DEFAULT 'Nowe',
  `koszt_dostawy_naliczony` decimal(8,2) NOT NULL,
  `uwagi_klienta` text DEFAULT NULL
) ;

--
-- Indeksy dla zrzutów tabel
--

--
-- Indeksy dla tabeli `adresy`
--
ALTER TABLE `adresy`
  ADD PRIMARY KEY (`id_adresu`),
  ADD KEY `fk_adresy_uzytkownik` (`id_uzytkownika`);

--
-- Indeksy dla tabeli `kategorie`
--
ALTER TABLE `kategorie`
  ADD PRIMARY KEY (`id_kategorii`),
  ADD UNIQUE KEY `uq_kategorie_nadkat_nazwa` (`id_nadkategorii`,`nazwa`);

--
-- Indeksy dla tabeli `magazyn`
--
ALTER TABLE `magazyn`
  ADD PRIMARY KEY (`id_produktu`);

--
-- Indeksy dla tabeli `marki`
--
ALTER TABLE `marki`
  ADD PRIMARY KEY (`id_marki`),
  ADD UNIQUE KEY `nazwa` (`nazwa`);

--
-- Indeksy dla tabeli `metody_dostawy`
--
ALTER TABLE `metody_dostawy`
  ADD PRIMARY KEY (`id_metody_dostawy`),
  ADD UNIQUE KEY `nazwa` (`nazwa`);

--
-- Indeksy dla tabeli `metody_platnosci`
--
ALTER TABLE `metody_platnosci`
  ADD PRIMARY KEY (`id_metody_platnosci`),
  ADD UNIQUE KEY `nazwa` (`nazwa`);

--
-- Indeksy dla tabeli `platnosci`
--
ALTER TABLE `platnosci`
  ADD PRIMARY KEY (`id_platnosci`),
  ADD UNIQUE KEY `nr_transakcji_zewnetrznej` (`nr_transakcji_zewnetrznej`),
  ADD KEY `fk_platnosci_zamowienie` (`id_zamowienia`),
  ADD KEY `fk_platnosci_metoda` (`id_metody_platnosci`);

--
-- Indeksy dla tabeli `pozycje_zamowienia`
--
ALTER TABLE `pozycje_zamowienia`
  ADD PRIMARY KEY (`id_zamowienia`,`id_produktu`),
  ADD KEY `fk_pozycje_produkt` (`id_produktu`);

--
-- Indeksy dla tabeli `pracownicy`
--
ALTER TABLE `pracownicy`
  ADD PRIMARY KEY (`id_pracownika`),
  ADD UNIQUE KEY `email_sluzbowy` (`email_sluzbowy`);

--
-- Indeksy dla tabeli `produkty`
--
ALTER TABLE `produkty`
  ADD PRIMARY KEY (`id_produktu`),
  ADD UNIQUE KEY `kod_sku` (`kod_sku`),
  ADD KEY `fk_produkty_kategoria` (`id_kategorii`),
  ADD KEY `fk_produkty_marka` (`id_marki`);

--
-- Indeksy dla tabeli `uzytkownicy`
--
ALTER TABLE `uzytkownicy`
  ADD PRIMARY KEY (`id_uzytkownika`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indeksy dla tabeli `zamowienia`
--
ALTER TABLE `zamowienia`
  ADD PRIMARY KEY (`id_zamowienia`),
  ADD KEY `fk_zamowienia_uzytkownik` (`id_uzytkownika`),
  ADD KEY `fk_zamowienia_adres` (`id_adresu_dostawy`),
  ADD KEY `fk_zamowienia_dostawa` (`id_metody_dostawy`),
  ADD KEY `fk_zamowienia_pracownik` (`id_pracownika`);

--
-- AUTO_INCREMENT dla zrzuconych tabel
--

--
-- AUTO_INCREMENT dla tabeli `adresy`
--
ALTER TABLE `adresy`
  MODIFY `id_adresu` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `kategorie`
--
ALTER TABLE `kategorie`
  MODIFY `id_kategorii` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `marki`
--
ALTER TABLE `marki`
  MODIFY `id_marki` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `metody_dostawy`
--
ALTER TABLE `metody_dostawy`
  MODIFY `id_metody_dostawy` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `metody_platnosci`
--
ALTER TABLE `metody_platnosci`
  MODIFY `id_metody_platnosci` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `platnosci`
--
ALTER TABLE `platnosci`
  MODIFY `id_platnosci` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `pracownicy`
--
ALTER TABLE `pracownicy`
  MODIFY `id_pracownika` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `produkty`
--
ALTER TABLE `produkty`
  MODIFY `id_produktu` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `uzytkownicy`
--
ALTER TABLE `uzytkownicy`
  MODIFY `id_uzytkownika` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT dla tabeli `zamowienia`
--
ALTER TABLE `zamowienia`
  MODIFY `id_zamowienia` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Ograniczenia dla zrzutów tabel
--

--
-- Ograniczenia dla tabeli `adresy`
--
ALTER TABLE `adresy`
  ADD CONSTRAINT `fk_adresy_uzytkownik` FOREIGN KEY (`id_uzytkownika`) REFERENCES `uzytkownicy` (`id_uzytkownika`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ograniczenia dla tabeli `kategorie`
--
ALTER TABLE `kategorie`
  ADD CONSTRAINT `fk_kategorie_nadkategoria` FOREIGN KEY (`id_nadkategorii`) REFERENCES `kategorie` (`id_kategorii`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Ograniczenia dla tabeli `magazyn`
--
ALTER TABLE `magazyn`
  ADD CONSTRAINT `fk_magazyn_produkt` FOREIGN KEY (`id_produktu`) REFERENCES `produkty` (`id_produktu`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ograniczenia dla tabeli `platnosci`
--
ALTER TABLE `platnosci`
  ADD CONSTRAINT `fk_platnosci_metoda` FOREIGN KEY (`id_metody_platnosci`) REFERENCES `metody_platnosci` (`id_metody_platnosci`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_platnosci_zamowienie` FOREIGN KEY (`id_zamowienia`) REFERENCES `zamowienia` (`id_zamowienia`) ON UPDATE CASCADE;

--
-- Ograniczenia dla tabeli `pozycje_zamowienia`
--
ALTER TABLE `pozycje_zamowienia`
  ADD CONSTRAINT `fk_pozycje_produkt` FOREIGN KEY (`id_produktu`) REFERENCES `produkty` (`id_produktu`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pozycje_zamowienie` FOREIGN KEY (`id_zamowienia`) REFERENCES `zamowienia` (`id_zamowienia`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ograniczenia dla tabeli `produkty`
--
ALTER TABLE `produkty`
  ADD CONSTRAINT `fk_produkty_kategoria` FOREIGN KEY (`id_kategorii`) REFERENCES `kategorie` (`id_kategorii`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_produkty_marka` FOREIGN KEY (`id_marki`) REFERENCES `marki` (`id_marki`) ON UPDATE CASCADE;

--
-- Ograniczenia dla tabeli `zamowienia`
--
ALTER TABLE `zamowienia`
  ADD CONSTRAINT `fk_zamowienia_adres` FOREIGN KEY (`id_adresu_dostawy`) REFERENCES `adresy` (`id_adresu`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_zamowienia_dostawa` FOREIGN KEY (`id_metody_dostawy`) REFERENCES `metody_dostawy` (`id_metody_dostawy`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_zamowienia_pracownik` FOREIGN KEY (`id_pracownika`) REFERENCES `pracownicy` (`id_pracownika`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_zamowienia_uzytkownik` FOREIGN KEY (`id_uzytkownika`) REFERENCES `uzytkownicy` (`id_uzytkownika`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
