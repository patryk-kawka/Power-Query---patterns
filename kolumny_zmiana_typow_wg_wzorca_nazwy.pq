// ZASTOSOWANIE: Masowo nadaje typy danych kolumnom na podstawie wzorca w ich nazwie (np. "%" -> procent, "Liczba" -> całkowita) bez ręcznego wypisywania nazw.
// WEJŚCIE: tabela o spójnej konwencji nazewniczej kolumn.
// FOLDING: TAK zwykle — Table.TransformColumnTypes folduje się do CAST/CONVERT w SQL/BigQuery.
// ZŁOŻONOŚĆ: O(k) na schemacie (k = liczba kolumn).
// ============================================================

// --- WARIANT 1 (AKTYWNY): Selektywny — zmienia typy TYLKO pasujących kolumn (nie psuje typów dat/ID) ---
let
    Źródło = #"Poprzedni krok",

    MapowanieTypow =
        List.RemoveNulls(
            List.Transform(
                Table.ColumnNames(Źródło),
                each
                    if Text.Contains(_, "%") then
                        {_, Percentage.Type}
                    else if Text.Contains(_, "Liczba", Comparer.OrdinalIgnoreCase) then
                        {_, Int64.Type}
                    else
                        null
            )
        ),

    ZmienioneTypy = Table.TransformColumnTypes(Źródło, MapowanieTypow)
in
    ZmienioneTypy

/*
// --- WARIANT 2: Pełny (np. dla surowego pliku CSV) — wszystkie pozostałe kolumny dostają domyślnie type text ---
let
    Źródło = #"Poprzedni krok",

    ZmienioneTypy =
        Table.TransformColumnTypes(
            Źródło,
            List.Transform(
                Table.ColumnNames(Źródło),
                each {
                    _,
                    if Text.Contains(_, "%") then
                        Percentage.Type
                    else if Text.Contains(_, "Liczba", Comparer.OrdinalIgnoreCase) then
                        Int64.Type
                    else
                        type text
                }
            )
        )
in
    ZmienioneTypy
*/
