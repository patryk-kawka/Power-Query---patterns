// ZASTOSOWANIE: Wylicza sumę narastającą (Running Total / YTD) wewnątrz każdej grupy posortowanej po dacie w prawdziwej złożoności liniowej O(n).
// WEJŚCIE: tabela z kolumnami [Oddział], [Data], [Sprzedaż].
// FOLDING: NIE — Table.Group z List.Generate przerywa Query Folding.
// ZŁOŻONOŚĆ: O(n log n) na grupę (sortowanie) + O(n) na sumę narastającą (List.Generate + List.Buffer — bez problemu O(n²) występującego w List.Accumulate ze state & {...}).
// ============================================================

let
    Źródło = #"Poprzedni krok",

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

                            Sprzedaz = List.Buffer(ZIndeksem[Sprzedaż]),
                            Liczba = List.Count(Sprzedaz),

                            // Jeden liniowy przebieg O(n); wartości null traktowane jako 0 (nie psują dalszej sumy)
                            SumaNarastajacaLista =
                                List.Buffer(
                                    if Liczba = 0 then
                                        {}
                                    else
                                        List.Generate(
                                            () => [i = 0, suma = Sprzedaz{0} ?? 0],
                                            each [i] < Liczba,
                                            each [i = [i] + 1, suma = [suma] + (Sprzedaz{[i] + 1}? ?? 0)],
                                            each [suma]
                                        )
                                ),

                            DodajSume =
                                Table.AddColumn(
                                    ZIndeksem,
                                    "SumaNarastajaca",
                                    each SumaNarastajacaLista{[ID]},
                                    type number
                                ),

                            UsunIndeks = Table.RemoveColumns(DodajSume, {"ID"})
                        in
                            UsunIndeks,
                    type table
                }
            }
        ),

    Wynik = Table.Combine(Grupowanie[Dane])
in
    Wynik
