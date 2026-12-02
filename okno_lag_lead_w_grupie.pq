// ZASTOSOWANIE: Dodaje kolumny z poprzednią (LAG) i następną (LEAD) wartością wewnątrz grupy posortowanej po dacie (odpowiednik SQL LAG/LEAD OVER (PARTITION BY ... ORDER BY ...)).
// WEJŚCIE: tabela z kolumnami [Oddział], [Data], [Sprzedaż] (dane nie muszą być wcześniej posortowane).
// FOLDING: NIE — Table.Group z operacjami na buforowanych listach przerywa Query Folding.
// ZŁOŻONOŚĆ: O(n log n) na grupę (sortowanie) + O(n) na wyliczenie LAG/LEAD dzięki List.Buffer.
// ============================================================

let
    Źródło = #"Poprzedni krok",
    Przesuniecie = 1,  // 1 = poprzedni/następny wiersz; zmień na N dla LAG(N)/LEAD(N)

    Grupowanie =
        Table.Group(
            Źródło,
            {"Oddział"},
            {
                {
                    "Dane",
                    (t as table) as table =>
                        let
                            // Table.Buffer utrwala kolejność sortowania przed dodaniem indeksu
                            Posortowane = Table.Buffer(Table.Sort(t, {{"Data", Order.Ascending}})),
                            ZIndeksem = Table.AddIndexColumn(Posortowane, "ID", 0, 1, Int64.Type),

                            // List.Buffer zapewnia dostęp po indeksie w O(1) bez ponownej ewaluacji tabeli
                            Sprzedaz = List.Buffer(ZIndeksem[Sprzedaż]),
                            OstatniIndeks = List.Count(Sprzedaz) - 1,

                            DodajLag =
                                Table.AddColumn(
                                    ZIndeksem,
                                    "LAG",
                                    each if [ID] < Przesuniecie then null else Sprzedaz{[ID] - Przesuniecie},
                                    type number
                                ),

                            DodajLead =
                                Table.AddColumn(
                                    DodajLag,
                                    "LEAD",
                                    each if [ID] + Przesuniecie > OstatniIndeks then null else Sprzedaz{[ID] + Przesuniecie},
                                    type number
                                ),

                            UsunIndeks = Table.RemoveColumns(DodajLead, {"ID"})
                        in
                            UsunIndeks,
                    type table
                }
            }
        ),

    // Table.Combine zachowuje wszystkie kolumny i typy bez ręcznego wypisywania nazw
    Wynik = Table.Combine(Grupowanie[Dane])
in
    Wynik
