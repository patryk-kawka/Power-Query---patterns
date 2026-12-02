// ZASTOSOWANIE: Przypisuje numer decyla (1–10, odpowiednik SQL NTILE(10) OVER (PARTITION BY ...)) osobno wewnątrz każdej grupy, bezpiecznie pomijając wartości null.
// WEJŚCIE: tabela z kolumną grupującą [Makroregion] oraz liczbową [Sprzedaż].
// FOLDING: NIE — Table.Group z operacjami okienkowymi w 'each' wykonuje się lokalnie.
// ZŁOŻONOŚĆ: O(n log n) na grupę (sortowanie w obrębie grupy).
// UWAGI: Wiersze z [Sprzedaż] = null otrzymują Decyl = null i NIE są wliczane do LiczbaWierszy ani indeksu (brak przesunięcia decyli w górę).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    Grupowanie =
        Table.Group(
            Źródło,
            {"Makroregion"},
            {
                {
                    "Dane",
                    (t as table) as table =>
                        let
                            Niepuste = Table.SelectRows(t, each [Sprzedaż] <> null),
                            Puste = Table.AddColumn(
                                Table.SelectRows(t, each [Sprzedaż] = null),
                                "Decyl",
                                each null,
                                Int64.Type
                            ),

                            Posortowane = Table.Buffer(Table.Sort(Niepuste, {{"Sprzedaż", Order.Ascending}})),
                            ZIndeksem = Table.AddIndexColumn(Posortowane, "Index", 0, 1, Int64.Type),
                            LiczbaWierszy = Table.RowCount(ZIndeksem),

                            ZDecylem =
                                Table.AddColumn(
                                    ZIndeksem,
                                    "Decyl",
                                    each Number.IntegerDivide([Index] * 10, LiczbaWierszy) + 1,
                                    Int64.Type
                                ),

                            BezIndeksu = Table.RemoveColumns(ZDecylem, {"Index"})
                        in
                            Table.Combine({BezIndeksu, Puste}),
                    type table
                }
            }
        ),

    Wynik = Table.Combine(Grupowanie[Dane])
in
    Wynik
