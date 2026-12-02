// ZASTOSOWANIE: Wyznacza Top 3 najczęściej występujących wartości (dominantę i kolejne miejsca) w ramach wybranych kolumn jednego wiersza, wraz z liczbą wystąpień i listą nazw kolumn.
// WEJŚCIE: tabela z analizowanymi kolumnami wymienionymi w liście KolumnyDoAnalizy (np. dni tygodnia z godzinami otwarcia).
// FOLDING: NIE — inspekcja rekordów i zliczanie list w 'each' wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(k²) na wiersz, gdzie k = liczba analizowanych kolumn (optymalne dla małego, stałego k, np. 5–15 kolumn).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Lista analizowanych kolumn zdefiniowana raz przed Table.AddColumn (zamiast tworzyć ją w każdym wierszu)
    KolumnyDoAnalizy =
        List.Buffer({
            "PONIEDZIALEK",
            "WTOREK",
            "SRODA",
            "CZWARTEK",
            "PIATEK"
        }),

    DodajStatystyki =
        Table.AddColumn(
            Źródło,
            "_Dominanta",
            each
                let
                    BiezacyWiersz = _,
                    Wartosci = Record.FieldValues(Record.SelectFields(BiezacyWiersz, KolumnyDoAnalizy)),
                    Niepuste = List.Select(Wartosci, each _ <> null and _ <> ""),
                    Unikalne = List.Distinct(Niepuste),

                    // Dla każdej unikalnej wartości: {wartość, liczba wystąpień, pierwsza pozycja (do rozstrzygania remisów)}
                    Zliczenia =
                        List.Transform(
                            Unikalne,
                            (Wartosc) =>
                                {
                                    Wartosc,
                                    List.Count(List.Select(Niepuste, each _ = Wartosc)),
                                    List.PositionOf(Wartosci, Wartosc, Occurrence.First)
                                }
                        ),

                    // Sortowanie: 1) liczba wystąpień malejąco, 2) pierwsza kolumna wystąpienia rosnąco
                    Posortowane =
                        List.Sort(
                            Zliczenia,
                            (x, y) =>
                                if x{1} <> y{1} then
                                    Value.Compare(y{1}, x{1})
                                else
                                    Value.Compare(x{2}, y{2})
                        ),

                    Top3 = List.FirstN(Posortowane, 3),
                    IleTop = List.Count(Top3),

                    Wartosc1 = if IleTop >= 1 then Top3{0}{0} else null,
                    Liczba1  = if IleTop >= 1 then Top3{0}{1} else 0,
                    Wartosc2 = if IleTop >= 2 then Top3{1}{0} else null,
                    Liczba2  = if IleTop >= 2 then Top3{1}{1} else 0,
                    Wartosc3 = if IleTop >= 3 then Top3{2}{0} else null,
                    Liczba3  = if IleTop >= 3 then Top3{2}{1} else 0,

                    PodajKolumny =
                        (Wartosc) =>
                            if Wartosc = null then
                                ""
                            else
                                Text.Combine(
                                    List.Select(
                                        KolumnyDoAnalizy,
                                        (NazwaKol) => Record.Field(BiezacyWiersz, NazwaKol) = Wartosc
                                    ),
                                    ", "
                                )
                in
                    [
                        NajczesciejWystepujaca        = Wartosc1,
                        DrugaNajczesciejWystepujaca   = Wartosc2,
                        TrzeciaNajczesciejWystepujaca = Wartosc3,
                        LiczbaWystapien1              = Liczba1,
                        LiczbaWystapien2              = Liczba2,
                        LiczbaWystapien3              = Liczba3,
                        Kolumny1                      = PodajKolumny(Wartosc1),
                        Kolumny2                      = PodajKolumny(Wartosc2),
                        Kolumny3                      = PodajKolumny(Wartosc3)
                    ],
            type record
        ),

    Rozwin =
        Table.ExpandRecordColumn(
            DodajStatystyki,
            "_Dominanta",
            {
                "NajczesciejWystepujaca",
                "DrugaNajczesciejWystepujaca",
                "TrzeciaNajczesciejWystepujaca",
                "LiczbaWystapien1",
                "LiczbaWystapien2",
                "LiczbaWystapien3",
                "Kolumny1",
                "Kolumny2",
                "Kolumny3"
            }
        )
in
    Rozwin
