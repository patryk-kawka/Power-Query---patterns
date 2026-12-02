// ZASTOSOWANIE: Oblicza liczbę dni roboczych (włącznie z dniem początkowym i końcowym) między [DataOd] a [DataDo], wykluczając weekendy oraz opcjonalną listę świąt (odpowiednik NETWORKDAYS.INTL w Excelu).
// WEJŚCIE: tabela z kolumnami typu date: [DataOd] oraz [DataDo] (dopuszcza wartości null).
// FOLDING: NIE — List.Dates i filtrowanie listy w 'each' wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(d) na wiersz, gdzie d = liczba dni w zakresie (optymalne dla zakresów rzędu dni/miesięcy; przy wieloletnich zakresach bez świąt rozważ wzór arytmetyczny).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Opcjonalna lista dni świątecznych (pusta lista {} jeśli uwzględniasz tylko weekendy; najlepiej podpiąć kolumnę z osobnej tabeli świąt)
    Swieta =
        List.Buffer({
            #date(2026, 1, 1),
            #date(2026, 1, 6),
            #date(2026, 4, 6),
            #date(2026, 5, 1),
            #date(2026, 5, 3),
            #date(2026, 6, 4),
            #date(2026, 8, 15),
            #date(2026, 11, 1),
            #date(2026, 11, 11),
            #date(2026, 12, 25),
            #date(2026, 12, 26)
        }),

    DodajDniRobocze =
        Table.AddColumn(
            Źródło,
            "DniRobocze",
            each
                if [DataOd] = null or [DataDo] = null or [DataDo] < [DataOd] then
                    null
                else
                    let
                        WszystkieDni =
                            List.Dates(
                                [DataOd],
                                Duration.Days([DataDo] - [DataOd]) + 1,
                                #duration(1, 0, 0, 0)
                            ),
                        TylkoRobocze =
                            List.Select(
                                WszystkieDni,
                                (d) =>
                                    Date.DayOfWeek(d, Day.Monday) < 5
                                    and not List.Contains(Swieta, d)
                            )
                    in
                        List.Count(TylkoRobocze),
            Int64.Type
        )
in
    DodajDniRobocze
