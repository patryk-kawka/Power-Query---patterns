// ZASTOSOWANIE: Zmienia nazwy wybranych kolumn na podstawie ich pozycji (indeksu od 0) — przydatne, gdy nagłówki w źródle zmieniają nazwy między eksportami.
// WEJŚCIE: dowolna tabela (musi posiadać co najmniej tyle kolumn, ile wskazuje najwyższy indeks).
// FOLDING: TAK zwykle — Table.RenameColumns to lekka operacja na metadanych (aliasy AS w SQL).
// ZŁOŻONOŚĆ: O(k), gdzie k = liczba przemianowywanych kolumn.
// ============================================================

let
    Źródło = #"Poprzedni krok",
    NazwyKolumn = Table.ColumnNames(Źródło),

    // Power Query indeksuje kolumny od 0 (indeks 1 = druga kolumna tabeli)
    ZmienioneNazwy =
        Table.RenameColumns(
            Źródło,
            {
                {NazwyKolumn{1},  "Nowa nazwa kolumny z indeksem 1"},
                {NazwyKolumn{15}, "Nowa nazwa kolumny z indeksem 15"}
            }
        )
in
    ZmienioneNazwy
