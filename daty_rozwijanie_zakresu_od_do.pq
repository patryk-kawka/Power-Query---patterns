// ZASTOSOWANIE: Rozwija wiersze z zakresem dat ([DataOd]..[DataDo], np. umowy, rezerwacje) na jeden wiersz na każdy dzień w zakresie.
// WEJŚCIE: kolumny typu date: [DataOd] oraz [DataDo].
// FOLDING: NIE — generowanie listy List.Dates i rozwijanie tabeli wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(d) na wiersz, gdzie d = liczba dni w zakresie (uwaga na eksplozję liczby wierszy przy wieloletnich zakresach).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Generuje listę kolejnych dni; pusta lista dla null lub błędnego zakresu (DataDo < DataOd)
    DodajListeDat =
        Table.AddColumn(
            Źródło,
            "DataPojedyncza",
            each
                if [DataOd] = null or [DataDo] = null or [DataDo] < [DataOd] then
                    {}
                else
                    List.Dates(
                        [DataOd],
                        Duration.Days([DataDo] - [DataOd]) + 1,
                        #duration(1, 0, 0, 0)
                    ),
            type list
        ),

    // Rozwija listę na osobne wiersze (pusta lista daje 1 wiersz z null — można go potem odfiltrować)
    RozwinDaty =
        Table.ExpandListColumn(DodajListeDat, "DataPojedyncza"),

    UstawTyp =
        Table.TransformColumnTypes(RozwinDaty, {{"DataPojedyncza", type date}})
in
    UstawTyp

/*
// --- DANE TESTOWE (zamiast #"Poprzedni krok", do szybkiego przetestowania wzorca) ---
let
    Źródło =
        Table.TransformColumnTypes(
            Table.FromRecords({
                [ID_Umowy = 1, Klient = "Firma A", DataOd = #date(2026, 1, 1), DataDo = #date(2026, 1, 3)],
                [ID_Umowy = 2, Klient = "Firma B", DataOd = #date(2026, 1, 5), DataDo = #date(2026, 1, 6)]
            }),
            {{"ID_Umowy", Int64.Type}, {"Klient", type text}, {"DataOd", type date}, {"DataDo", type date}}
        )
in
    Źródło
*/
