// ZASTOSOWANIE: Łączy wartości z wielu wierszy w obrębie grupy w jeden ciąg tekstowy oddzielony separatorem (odpowiednik STRING_AGG w SQL), w wersji pełnej oraz unikalnej (DISTINCT).
// WEJŚCIE: tabela z kolumnami [ID_autoryzacji], [ID_zdarzenia], [Zdarzenie].
// FOLDING: NIE — Text.Combine i List.Distinct wewnątrz Table.Group wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(n) na grupę (lub O(n log n) przy dodatkowym sortowaniu).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    Grupowanie =
        Table.Group(
            Źródło,
            {"ID_autoryzacji"},
            {
                {
                    "ID_zdarzenia",
                    each
                        Text.Combine(
                            List.Transform(List.RemoveNulls([ID_zdarzenia]), Text.From),
                            ", "
                        ),
                    type text
                },
                {
                    "Zdarzenie_Distinct",
                    each
                        Text.Combine(
                            List.Sort(
                                List.Distinct(
                                    List.Transform(List.RemoveNulls([Zdarzenie]), Text.From)
                                )
                            ),
                            ", "
                        ),
                    type text
                }
            }
        )
in
    Grupowanie
