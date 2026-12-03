from decimal import Decimal

MARKI = [
    ("Shimano", "Japonia", "https://fish.shimano.com"),
    ("Daiwa", "Japonia", "https://www.daiwa.com"),
    ("Mikado", "Polska", "https://mikado.pl"),
    ("Jaxon", "Polska", "https://jaxon.pl"),
    ("Savage Gear", "Dania", "https://savage-gear.com"),
    ("Dragon", "Polska", "https://firmadragon.pl"),
    ("Rapala", "Finlandia", "https://www.rapala.com"),
    ("Fox", "Wielka Brytania", "https://www.foxint.com"),
    ("Preston Innovations", "Wielka Brytania", "https://www.prestoninnovations.com"),
    ("Konger", "Polska", "https://konger.pl"),
]

# Klucz: kategoria główna, wartość: lista podkategorii
KATEGORIE_DRZEWO = {
    "Wędziska": ["Spinningowe", "Karpiowe", "Gruntowe", "Spławikowe"],
    "Kołowrotki": ["Z przednim hamulcem", "Z wolnym biegiem", "Multiplikatory"],
    "Przynęty sztuczne": ["Woblery", "Gumy", "Wahadłówki i obrotówki"],
    "Żyłki i plecionki": ["Żyłki główne", "Plecionki", "Fluorocarbony"],
    "Akcesoria": ["Spławiki", "Haki i kotwice", "Podbieraki i siatki"],
    "Odzież": ["Wodery i spodniobuty", "Kurtki wędkarskie", "Okulary polaryzacyjne"],
}

# Podkategoria -> (szablony nazw, min_cena_netto, max_cena_netto, min_waga_kg, max_waga_kg)
SZABLONY_PRODUKTOW = {
    "Spinningowe": (
        ["Wędka spinningowa Catana 2.40m 10-30g", "Wędzisko Ninja X Spin 2.70m 15-45g", "Wędka Ultralight Perch 2.10m 2-12g"],
        120, 650, 0.110, 0.240,
    ),
    "Karpiowe": (
        ["Wędka karpiowa Tribal TX-2 3.60m 3.00lbs", "Wędzisko Black Widow Carp 3.90m 3.50lbs"],
        220, 890, 0.320, 0.480,
    ),
    "Gruntowe": (
        ["Wędka feederowa Method X 3.30m 90g", "Wędzisko Picker Pro 3.00m 40g"],
        140, 520, 0.190, 0.310,
    ),
    "Spławikowe": (
        ["Bat węglowy Pole Master 6.00m", "Wędka odległościowa Match Pro 3.90m"],
        110, 480, 0.180, 0.350,
    ),
    "Z przednim hamulcem": (
        ["Kołowrotek Sahara 2500 FI", "Kołowrotek Fuego LT 3000-C", "Kołowrotek Exage 4000 FD"],
        180, 750, 0.210, 0.320,
    ),
    "Z wolnym biegiem": (
        ["Kołowrotek Baitrunner ST 6000 RB", "Kołowrotek Carp Runner 5000"],
        210, 690, 0.420, 0.580,
    ),
    "Multiplikatory": (
        ["Multiplikator Curado DC 151 HG", "Multiplikator Tatula SV TW 103"],
        490, 1250, 0.190, 0.240,
    ),
    "Woblery": (
        ["Wobler Shad Rap 7cm Perch", "Wobler Jointed 11cm Pike", "Wobler Twitching Crank 8cm"],
        22, 65, 0.012, 0.035,
    ),
    "Gumy": (
        ["Przynęta gumowa Cannibal Shad 10cm (4 szt.)", "Ripper Kopyto 8cm Motor Oil (5 szt.)"],
        14, 38, 0.025, 0.060,
    ),
    "Wahadłówki i obrotówki": (
        ["Błystka obrotowa Aglia nr 3 Srebrna", "Wahadłówka Algierka 22g Miedź"],
        11, 29, 0.010, 0.030,
    ),
    "Żyłki główne": (
        ["Żyłka Technium 0.25mm 300m", "Żyłka Feeder Mono 0.22mm 150m"],
        28, 79, 0.080, 0.140,
    ),
    "Plecionki": (
        ["Plecionka Kairiki 8-splotowa 0.14mm 150m", "Plecionka J-Braid X8 0.16mm 150m"],
        59, 139, 0.070, 0.110,
    ),
    "Fluorocarbony": (
        ["Fluorocarbon przyponowy 0.35mm 25m", "Fluorocarbon Invisible 0.20mm 50m"],
        24, 65, 0.040, 0.070,
    ),
    "Spławiki": (
        ["Spławik przelotowy Waggler 4+2g", "Spławik rzeczny Balsa 3g"],
        8, 22, 0.005, 0.015,
    ),
    "Haki i kotwice": (
        ["Haczyki karpiowe Teflon nr 4 (10 szt.)", "Kotwice spinningowe nr 6 (8 szt.)"],
        12, 28, 0.010, 0.025,
    ),
    "Podbieraki i siatki": (
        ["Podbierak spinningowy gumowany 60x50cm", "Siatka zawodnicza prostokątna 3.5m"],
        75, 290, 0.450, 1.800,
    ),
    "Wodery i spodniobuty": (
        ["Spodniobuty neoprenowe 4mm r. 43", "Wodery lekkie PCV r. 44"],
        160, 540, 1.400, 2.800,
    ),
    "Kurtki wędkarskie": (
        ["Kurtka przeciwdeszczowa Wading Jacket L", "Kurtka termiczna Thermo Guard XL"],
        240, 780, 0.650, 1.100,
    ),
    "Okulary polaryzacyjne": (
        ["Okulary polaryzacyjne Amber Lens", "Okulary przeciwsłoneczne Blue Mirror"],
        69, 210, 0.030, 0.060,
    ),
}

METODY_DOSTAWY = [
    ("InPost Paczkomat 24/7", Decimal("14.99"), Decimal("350.00"), 2),
    ("Kurier DPD", Decimal("18.99"), Decimal("350.00"), 1),
    ("Kurier dłużycowy (wędki)", Decimal("29.99"), Decimal("500.00"), 2),
    ("Odbiór osobisty w sklepie", Decimal("0.00"), Decimal("0.00"), 0),
]

METODY_PLATNOSCI = [
    ("BLIK", Decimal("0.00")),
    ("Karta płatnicza", Decimal("0.00")),
    ("Szybki przelew online", Decimal("0.00")),
    ("Raty 0%", Decimal("0.00")),
    ("Płatność przy odbiorze", Decimal("1.50")),
]