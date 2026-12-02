// ZASTOSOWANIE: Wylicza średnią ruchomą z N ostatnich rekordów wewnątrz każdej grupy posortowanej chronologicznie (dla pierwszych wierszy uśrednia dostępne elementy).
// WEJŚCIE: tabela z kolumnami [Oddział], [Data], [Sprzedaż].
// FOLDING: NIE — Table.Group z operacjami na buforowanych listach przerywa Query Folding.
// ZŁOŻONOŚĆ: O(n log n) na grupę (sortowanie) + O(n * N) na okno; przy małym, stałym N efektywnie O(n).
// ============================================================

let
    Źródło = #"Poprzedni krok",
    RozmiarOkna = 3,  // liczba ostatnich rekordów w średniej ruchomej (np. 3, 5, 7)

    Grupowanie =
        Table.Group(
            Źródło,
            {"Oddział"},
            {
                {
                    "Dane",
                    (t as table) as table =>
                        let
                            Posortowane = Table.Buffer(Table.Sort(t, {{"Data", Order.Ascending}})),
                            ZIndeksem = Table.AddIndexColumn(Posortowane, "ID", 0, 1, Int64.Type),

                            // List.Buffer zapobiega ponownemu przeliczaniu tabeli dla każdego wiersza
                            Sprzedaz = List.Buffer(ZIndeksem[Sprzedaż]),

                            SredniaRuchoma =
                                Table.AddColumn(
                                    ZIndeksem,
                                    "SredniaRuchoma",
                                    each
                                        let
                                            Start = if [ID] < RozmiarOkna - 1 then 0 else [ID] - (RozmiarOkna - 1),
                                            Okno = List.Range(Sprzedaz, Start, [ID] - Start + 1)
                                        in
                                            List.Average(Okno),
                                    type number
                                ),

                            UsunIndeks = Table.RemoveColumns(SredniaRuchoma, {"ID"})
                        in
                            UsunIndeks,
                    type table
                }
            }
        ),

    Wynik = Table.Combine(Grupowanie[Dane])
in
    Wynik
