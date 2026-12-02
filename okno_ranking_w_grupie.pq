// ZASTOSOWANIE: Nadaje ranking (1, 2, 3...) wewnątrz każdej grupy na podstawie wybranej kolumny sortującej (odpowiednik SQL RANK / DENSE_RANK / ROW_NUMBER).
// WEJŚCIE: tabela z kolumną grupującą [KOLUMNA_DO_GRUPOWANIA] oraz kolumną sortowania [KOLUMNA_DO_SORTOWANIA].
// FOLDING: NIE — Table.Group z operacją na podtabelach przerywa Query Folding.
// ZŁOŻONOŚĆ: O(n log n) na grupę.
// UWAGI: RankKind.Competition (1, 2, 2, 4), RankKind.Dense (1, 2, 2, 3), RankKind.Ordinal (1, 2, 3, 4 — jak ROW_NUMBER).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    Grupowanie =
        Table.Group(
            Źródło,
            {"KOLUMNA_DO_GRUPOWANIA"},
            {
                {
                    "Dane",
                    each
                        Table.AddRankColumn(
                            _,
                            "Ranking",
                            {{"KOLUMNA_DO_SORTOWANIA", Order.Descending}},  // Order.Ascending dla 1 = najniższa wartość
                            [RankKind = RankKind.Competition]
                        ),
                    type table
                }
            }
        ),

    Wynik = Table.Combine(Grupowanie[Dane])
in
    Wynik

/*
// --- WARIANT DLA STARSZYCH WERSJI EXCELA (bez funkcji Table.AddRankColumn; daje ROW_NUMBER: 1, 2, 3, 4) ---
let
    Źródło = #"Poprzedni krok",

    Grupowanie =
        Table.Group(
            Źródło,
            {"KOLUMNA_DO_GRUPOWANIA"},
            {
                {
                    "Dane",
                    each
                        Table.AddIndexColumn(
                            Table.Buffer(Table.Sort(_, {{"KOLUMNA_DO_SORTOWANIA", Order.Descending}})),
                            "Ranking",
                            1,
                            1,
                            Int64.Type
                        ),
                    type table
                }
            }
        ),

    Wynik = Table.Combine(Grupowanie[Dane])
in
    Wynik
*/
