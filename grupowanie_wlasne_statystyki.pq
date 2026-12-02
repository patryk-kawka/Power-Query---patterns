// ZASTOSOWANIE: Wylicza zaawansowane miary statystyczne w grupach (odchylenie standardowe, rozstęp, mediana, współczynnik zmienności CV), niedostępne bezpośrednio z GUI grupowania — bez podwójnego przeliczania tych samych agregacji.
// WEJŚCIE: tabela z kolumnami [Oddział] oraz liczbową [Sprzedaż].
// FOLDING: NIE — funkcje List.StandardDeviation / List.Median w 'each' przerywają Query Folding.
// ZŁOŻONOŚĆ: O(n) na grupę (O(n log n) dla mediany); miary pochodne (Rozstęp, CV) liczone są raz w O(1) po grupowaniu.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    StatystykiPodstawowe =
        Table.Group(
            Źródło,
            {"Oddział"},
            {
                {"Liczba",  each Table.RowCount(_), Int64.Type},
                {"Min",     each List.Min([Sprzedaż]), type number},
                {"Max",     each List.Max([Sprzedaż]), type number},
                {"Średnia", each List.Average([Sprzedaż]), type number},
                {"Mediana", each List.Median([Sprzedaż]), type number},
                {"STD",     each List.StandardDeviation([Sprzedaż]), type number}
            }
        ),

    // Miary pochodne wyliczone z już zagregowanych kolumn (bez ponownego skanowania list w grupie)
    DodajRozstep =
        Table.AddColumn(
            StatystykiPodstawowe,
            "Rozstęp",
            each if [Min] = null or [Max] = null then null else [Max] - [Min],
            type number
        ),

    DodajCV =
        Table.AddColumn(
            DodajRozstep,
            "CV",
            each if [Średnia] = null or [Średnia] = 0 or [STD] = null then null else [STD] / [Średnia],
            Percentage.Type
        )
in
    DodajCV
