// ZASTOSOWANIE: Oznacza zduplikowane wiersze w tabeli bez ich usuwania — dodaje liczbę wystąpień danego rekordu oraz flagę duplikatu (1/0).
// WEJŚCIE: dowolna tabela (domyślnie sprawdzane są wszystkie kolumny; można zawęzić KluczKolumny do wybranych kolumn klucza).
// FOLDING: NIE — Table.Group z osadzonymi podtabelami wykonuje się lokalnie, ale wymaga tylko jednego przebiegu tabeli (bez kosztownego self-joina i bezpiecznie obsługuje wartości null).
// ZŁOŻONOŚĆ: O(n) (grupowanie haszujące w jednym przebiegu).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Sprawdzenie duplikatów po całej tabeli; dla klucza biznesowego podmień np. na {"IDKlienta", "Data"}
    KluczKolumny = Table.ColumnNames(Źródło),

    Grupowanie =
        Table.Group(
            Źródło,
            KluczKolumny,
            {
                {
                    "_Dane",
                    (t as table) as table =>
                        let
                            Liczba = Table.RowCount(t),
                            ZLicznikiem = Table.AddColumn(t, "Liczba_wystapien", each Liczba, Int64.Type),
                            ZFlaga = Table.AddColumn(ZLicznikiem, "Flaga_duplikatu", each if Liczba > 1 then 1 else 0, Int64.Type)
                        in
                            ZFlaga,
                    type table
                }
            }
        ),

    // Table.Combine zachowuje wszystkie oryginalne kolumny i ich typy
    Wynik = Table.Combine(Grupowanie[_Dane])
in
    Wynik
