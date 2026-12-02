// ZASTOSOWANIE: Zwraca dokładnie Top N wierszy o najwyższej wartości wewnątrz każdej grupy i spłaszcza wynik z powrotem do jednej tabeli.
// WEJŚCIE: tabela z kolumnami [Oddział] oraz [Sprzedaż].
// FOLDING: NIE — operacje na podtabelach wewnątrz Table.Group wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(n log n) na grupę (sortowanie); przy Table.MaxN zbliżona do O(n) dla małego N.
// ============================================================

let
    Źródło = #"Poprzedni krok",
    TopN = 3,

    Grupowanie =
        Table.Group(
            Źródło,
            {"Oddział"},
            {
                {
                    "TopWiersze",
                    each
                        Table.FirstN(
                            Table.Sort(_, {{"Sprzedaż", Order.Descending}}),
                            TopN
                        ),
                    type table
                }
            }
        ),

    // Spłaszczenie podtabel w jedną płaską tabelę (zachowuje oryginalne typy kolumn)
    Wynik = Table.Combine(Grupowanie[TopWiersze])
in
    Wynik

/*
// --- WARIANT Z Table.MaxN (szybszy dla dużych grup; uwaga: przy remisach może zwrócić zachowanie zależne od kryterium) ---
let
    Źródło = #"Poprzedni krok",
    TopN = 3,

    Grupowanie =
        Table.Group(
            Źródło,
            {"Oddział"},
            {
                {"TopWiersze", each Table.MaxN(_, "Sprzedaż", TopN), type table}
            }
        ),

    Wynik = Table.Combine(Grupowanie[TopWiersze])
in
    Wynik
*/
