// ZASTOSOWANIE: Automatycznie wyszukuje wszystkie kolumny zawierające "%" w nazwie i przekształca ich wartości dziesiętne na tekst z symbolem "%" bez zbędnych zer końcowych (np. 0.11 -> "11%", 0.456 -> "45,6%"), ustawiając finalny typ kolumn na text.
// WEJŚCIE: tabela z kolumnami liczbowymi zawierającymi "%" w nazwie (wartości ułamkowe, np. 0.11, 0.456; dopuszcza null).
// FOLDING: NIE — niestandardowa transformacja tekstowa w Table.TransformColumns wykonuje się lokalnie.
// ZŁOŻONOŚĆ: O(k * n), gdzie k = liczba kolumn z "%" w nazwie, n = liczba wierszy.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // 1) Pobranie listy nazw wszystkich kolumn zawierających "%" w nazwie
    ProcentoweKolumny =
        List.Select(
            Table.ColumnNames(Źródło),
            each Text.Contains(_, "%")
        ),

    // 2) Transformacja wartości dziesiętnych na tekst i jawne ustawienie typu kolumn na type text:
    //    - format "0.##%" mnoży przez 100, dopisuje "%" i pomija zbędne zera (0.11 -> "11%", 0.456 -> "45,6%", 0.4567 -> "45,67%")
    //    - jeśli chcesz ZAWSZE dokładnie 2 miejsca po przecinku (0.11 -> "11,00%"), zamień "0.##%" na "0.00%"
    //    - kultura "pl-PL" wymusza przecinek dziesiętny niezależnie od ustawień serwera Power BI (dla kropki zmień na "en-US")
    Wynik =
        Table.TransformColumns(
            Źródło,
            List.Transform(
                ProcentoweKolumny,
                each {
                    _,
                    (x) =>
                        if x = null then
                            null
                        else
                            Number.ToText(x, "0.##%", "pl-PL"),
                    type text
                }
            )
        )
in
    Wynik
