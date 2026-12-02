// ZASTOSOWANIE: Wybiera kolumny tabeli na podstawie ich pozycji (indeksu od 0) — pojedyncze kolumny, zakresy lub pierwsze/ostatnie N kolumn, niezależnie od zmian w nazwach nagłówków.
// WEJŚCIE: dowolna tabela (uwaga: tabela musi mieć co najmniej tyle kolumn, ile wymaga najwyższy użyty indeks).
// FOLDING: TAK zwykle — Table.SelectColumns folduje się do SELECT z listą kolumn, mimo lokalnego wyznaczenia listy nazw.
// ZŁOŻONOŚĆ: O(k), gdzie k = liczba wybieranych kolumn.
// ============================================================

let
    Źródło = #"Poprzedni krok",
    NazwyKolumn = Table.ColumnNames(Źródło),

    // Łączenie kilku zakresów i pojedynczych kolumn (Power Query indeksuje kolumny od 0)
    WybraneKolumny =
        List.Combine({
            List.Range(NazwyKolumn, 1, 13),   // 13 kolumn od indeksu 1 (indeksy 1..13)
            {NazwyKolumn{15}},                // pojedyncza kolumna opakowana w listę
            {NazwyKolumn{20}},
            List.Range(NazwyKolumn, 23, 3)    // 3 kolumny od indeksu 23 (indeksy 23..25)
        }),

    Wynik = Table.SelectColumns(Źródło, WybraneKolumny)
in
    Wynik

/*
// --- SZYBKIE WARIANTY WYBORU PO POZYCJI ---
let
    Źródło = #"Poprzedni krok",
    NazwyKolumn = Table.ColumnNames(Źródło),

    // a) Pierwsze 5 kolumn
    Pierwsze5 = Table.SelectColumns(Źródło, List.FirstN(NazwyKolumn, 5)),

    // b) Zakres: od indeksu 5 weź 8 kolejnych kolumn (indeksy 5..12)
    Zakres = Table.SelectColumns(Źródło, List.Range(NazwyKolumn, 5, 8)),

    // c) Wszystkie poza 3 pierwszymi
    BezPierwszych3 = Table.SelectColumns(Źródło, List.Skip(NazwyKolumn, 3)),

    // d) Wszystkie poza 2 ostatnimi
    BezOstatnich2 = Table.SelectColumns(Źródło, List.RemoveLastN(NazwyKolumn, 2))
in
    Pierwsze5
*/
