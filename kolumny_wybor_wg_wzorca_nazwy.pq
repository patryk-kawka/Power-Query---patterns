// ZASTOSOWANIE: Dynamicznie wybiera kolumny, których nazwy spełniają określony wzorzec (prefiks, fragment lub sufiks), bez wrażliwości na wielkość liter.
// WEJŚCIE: dowolna tabela.
// FOLDING: TAK zwykle — Table.SelectColumns folduje się do SELECT po wyznaczeniu listy nazw kolumn.
// ZŁOŻONOŚĆ: O(k), gdzie k = liczba wszystkich kolumn tabeli.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Kolumny zaczynające się od "Sprzedaż" (bez uwzględniania wielkości liter)
    PasujaceKolumny =
        List.Select(
            Table.ColumnNames(Źródło),
            each Text.StartsWith(_, "Sprzedaż", Comparer.OrdinalIgnoreCase)
        ),

    Wynik = Table.SelectColumns(Źródło, PasujaceKolumny)
in
    Wynik

/*
// --- WARIANTY: zawiera fragment / kończy się na ---
let
    Źródło = #"Poprzedni krok",
    Nazwy = Table.ColumnNames(Źródło),

    // Zawierające tekst "Plan"
    Zawiera = Table.SelectColumns(Źródło, List.Select(Nazwy, each Text.Contains(_, "Plan", Comparer.OrdinalIgnoreCase))),

    // Kończące się na "_PLN"
    KonczySie = Table.SelectColumns(Źródło, List.Select(Nazwy, each Text.EndsWith(_, "_PLN", Comparer.OrdinalIgnoreCase)))
in
    Zawiera
*/
