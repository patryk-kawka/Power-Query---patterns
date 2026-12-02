// ZASTOSOWANIE: Sumuje w każdym wierszu wartości ze wszystkich kolumn, których nazwa zawiera określony wzorzec (bez ręcznego wypisywania nazw kolumn).
// WEJŚCIE: tabela z kolumnami liczbowymi o spójnej konwencji nazw (np. zawierającymi "partner").
// FOLDING: NIE — Record.SelectFields / List.Sum wewnątrz 'each' wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(k) na wiersz, gdzie k = liczba kolumn pasujących do wzorca.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Lista kolumn wyznaczona RAZ przed Table.AddColumn (zamiast szukać jej w każdym wierszu)
    KolumnyPartner =
        List.Buffer(
            List.Select(
                Table.ColumnNames(Źródło),
                each Text.Contains(_, "partner", Comparer.OrdinalIgnoreCase)
            )
        ),

    DodajSume =
        Table.AddColumn(
            Źródło,
            "partner_suma",
            each
                List.Sum(
                    Record.FieldValues(
                        Record.SelectFields(_, KolumnyPartner)
                    )
                ) ?? 0,  // usuń "?? 0", jeśli wiersz z samymi nullami ma dawać null zamiast 0
            type number
        )
in
    DodajSume
