// ZASTOSOWANIE: Grupuje WYŁĄCZNIE sąsiadujące ze sobą wiersze o tej samej wartości (GroupKind.Local — klasyczny problem "gaps & islands": ciągłe okresy statusu, sesje, przestoje), a w wariancie 2 wykonuje bezpieczny FillDown ograniczony do grupy.
// WEJŚCIE: tabela z kolumnami [IDKlienta], [Data], [Status], [Wartosc].
// FOLDING: NIE — GroupKind.Local oraz operacje per grupa w Table.Group wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(n log n) (sortowanie) + O(n) (pojedynczy liniowy przebieg grupowania lokalnego).
// UWAGI: Przed użyciem GroupKind.Local ZAWSZE posortuj i zbuforuj tabelę (Table.Buffer), inaczej kolejność wierszy nie jest gwarantowana!
// ============================================================

// --- WARIANT 1 (AKTYWNY): Wykrywanie ciągłych okresów / sesji (GroupKind.Local) ---
let
    Źródło = #"Poprzedni krok",

    // Kluczowe: posortuj wg klienta i czasu, a następnie utrwal kolejność przez Table.Buffer
    Posortowane =
        Table.Buffer(
            Table.Sort(
                Źródło,
                {{"IDKlienta", Order.Ascending}, {"Data", Order.Ascending}}
            )
        ),

    // GroupKind.Local zamyka grupę, gdy zmienia się status, i otwiera nową, jeśli ten sam status wróci później
    Sesje =
        Table.Group(
            Posortowane,
            {"IDKlienta", "Status"},
            {
                {"DataOd",        each List.Min([Data]), type date},
                {"DataDo",        each List.Max([Data]), type date},
                {"LiczbaWierszy", each Table.RowCount(_), Int64.Type},
                {"SumaWartosci",  each List.Sum([Wartosc]), type number}
            },
            GroupKind.Local
        )
in
    Sesje

/*
// --- WARIANT 2: Table.FillDown ograniczony do grupy (wartość z końca jednego klienta NIE przecieka na początek kolejnego!) ---
let
    Źródło = #"Poprzedni krok",

    Grupowanie =
        Table.Group(
            Źródło,
            {"IDKlienta"},
            {
                {
                    "Dane",
                    (t as table) as table =>
                        let
                            Posortowane = Table.Buffer(Table.Sort(t, {{"Data", Order.Ascending}})),
                            Wypelnione = Table.FillDown(Posortowane, {"Status"})
                        in
                            Wypelnione,
                    type table
                }
            }
        ),

    Wynik = Table.Combine(Grupowanie[Dane])
in
    Wynik
*/
