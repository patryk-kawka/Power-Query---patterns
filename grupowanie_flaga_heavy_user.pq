// ZASTOSOWANIE: Wyznacza flagę Heavy User (klient aktywny w co najmniej N różnych miesiącach) w sposób zachowujący Query Folding, plus warianty z datą, per oddział i tabela pomostowa (bridge).
// WEJŚCIE: tabela faktów fact_Wizyty z kolumnami [IDKlienta], [#"rok/mc"] (lub [Data]) oraz opcjonalnie [OddzialID]; tabela wymiaru dim_Klienci z [IDKlienta]; parametr ProgHeavyUser (Int64, np. 3).
// FOLDING: TAK — Table.Distinct + Table.Group(RowCount) foldują się do SELECT DISTINCT i GROUP BY COUNT po stronie serwera SQL/BigQuery (w przeciwieństwie do List.Distinct w 'each').
// ZŁOŻONOŚĆ: O(n log n) po stronie serwera bazodanowego.
// ============================================================

// --- WARIANT A (AKTYWNY): masz już kolumnę [#"rok/mc"] w fact_Wizyty ---
let
    Źródło = fact_Wizyty,

    // 1) Odrzuć puste miesiące (inaczej null policzyłby się jako 1 unikalny miesiąc)
    BezPustych =
        Table.SelectRows(
            Table.SelectColumns(Źródło, {"IDKlienta", "rok/mc"}),
            each [#"rok/mc"] <> null
        ),

    // 2) Unikalne pary klient–miesiąc (SELECT DISTINCT na serwerze)
    UnikalneKlientMiesiac = Table.Distinct(BezPustych),

    // 3) Liczba różnych miesięcy na klienta (GROUP BY COUNT na serwerze)
    LiczbaMiesiecy =
        Table.Group(
            UnikalneKlientMiesiac,
            {"IDKlienta"},
            {{"LiczbaMiesiecy", each Table.RowCount(_), Int64.Type}}
        ),

    // 4) Flaga Heavy User
    DodajFlage =
        Table.AddColumn(
            LiczbaMiesiecy,
            "CzyHeavyUser",
            each [LiczbaMiesiecy] >= ProgHeavyUser,
            type logical
        )
in
    DodajFlage

/*
// --- WARIANT B: liczenie na podstawie kolumny [Data] (brak gotowej kolumny [#"rok/mc"]) ---
let
    Źródło = fact_Wizyty,

    BezPustych =
        Table.SelectRows(
            Table.SelectColumns(Źródło, {"IDKlienta", "Data"}),
            each [Data] <> null
        ),

    DodajRokMiesiac =
        Table.AddColumn(
            BezPustych,
            "RokMiesiac",
            each Date.Year([Data]) * 100 + Date.Month([Data]),
            Int64.Type
        ),

    UnikalneKlientMiesiac =
        Table.Distinct(
            Table.SelectColumns(DodajRokMiesiac, {"IDKlienta", "RokMiesiac"})
        ),

    LiczbaMiesiecy =
        Table.Group(
            UnikalneKlientMiesiac,
            {"IDKlienta"},
            {{"LiczbaMiesiecy", each Table.RowCount(_), Int64.Type}}
        ),

    DodajFlage =
        Table.AddColumn(
            LiczbaMiesiecy,
            "CzyHeavyUser",
            each [LiczbaMiesiecy] >= ProgHeavyUser,
            type logical
        )
in
    DodajFlage


// --- DOŁĄCZENIE FLAGI Z WARIANTU A/B DO dim_Klienci ---
let
    HeavyUsers = DodajFlage,  // wynik z Wariantu A lub B

    Merge =
        Table.NestedJoin(
            dim_Klienci, {"IDKlienta"},
            HeavyUsers,  {"IDKlienta"},
            "_hu",
            JoinKind.LeftOuter
        ),

    Rozwin =
        Table.ExpandTableColumn(Merge, "_hu", {"LiczbaMiesiecy", "CzyHeavyUser"}),

    // Klienci bez wizyt dostają po lewym joinie null -> zamiana na 0 / false
    UzupelnijBraki =
        Table.TransformColumns(
            Rozwin,
            {
                {"LiczbaMiesiecy", each _ ?? 0, Int64.Type},
                {"CzyHeavyUser", each _ ?? false, type logical}
            }
        )
in
    UzupelnijBraki


// --- WARIANT C: Heavy User = TEN SAM ODDZIAŁ odwiedzony w N różnych miesiącach ---
let
    Źródło = fact_Wizyty,

    BezPustych =
        Table.SelectRows(
            Table.SelectColumns(Źródło, {"IDKlienta", "OddzialID", "Data"}),
            each [Data] <> null and [OddzialID] <> null
        ),

    DodajRokMiesiac =
        Table.AddColumn(
            BezPustych,
            "RokMiesiac",
            each Date.Year([Data]) * 100 + Date.Month([Data]),
            Int64.Type
        ),

    // 1) Unikalne trójki klient–oddział–miesiąc
    UnikalneKlientOddzialMiesiac =
        Table.Distinct(
            Table.SelectColumns(DodajRokMiesiac, {"IDKlienta", "OddzialID", "RokMiesiac"})
        ),

    // 2) Liczba różnych miesięcy na parę klient–oddział
    LiczbaMiesiecyNaOddzial =
        Table.Group(
            UnikalneKlientOddzialMiesiac,
            {"IDKlienta", "OddzialID"},
            {{"LiczbaMiesiecy", each Table.RowCount(_), Int64.Type}}
        ),

    // 3) Flaga na poziomie pary klient–oddział
    // UWAGA: Jeśli w raportach chcesz filtrować/krzyżować HU z konkretnym oddziałem
    // (macierz Oddział x HU), ZATRZYMAJ SIĘ TU i załaduj tę tabelę jako osobną tabelę
    // pomostową (bridge_KlientOddzialHU) spiętą relacjami z dim_Klienci i dim_Oddzialy.
    DodajFlageOddzial =
        Table.AddColumn(
            LiczbaMiesiecyNaOddzial,
            "CzyHeavyUserOddzial",
            each [LiczbaMiesiecy] >= ProgHeavyUser,
            type logical
        ),

    // 4) Zwinięcie do 1 wiersza na klienta (dla dołączenia do dim_Klienci)
    // Optymalizacja: Table.Max i List.Max w O(k) zamiast dwukrotnego sortowania grupy
    ZwinDoKlienta =
        Table.Group(
            DodajFlageOddzial,
            {"IDKlienta"},
            {
                {"CzyHeavyUser", each List.AnyTrue([CzyHeavyUserOddzial]), type logical},
                {"LiczbaOddzialowHU", each List.Count(List.Select([CzyHeavyUserOddzial], each _)), Int64.Type},
                {"OddzialGlowny", each Table.Max(_, "LiczbaMiesiecy")[OddzialID], type any},
                {"LiczbaMiesiecyOddzialGlowny", each List.Max([LiczbaMiesiecy]), Int64.Type}
            }
        )
in
    ZwinDoKlienta


// --- DOŁĄCZENIE WARIANTU C DO dim_Klienci ---
let
    HeavyUsersOddzial = ZwinDoKlienta,

    Merge =
        Table.NestedJoin(
            dim_Klienci,       {"IDKlienta"},
            HeavyUsersOddzial, {"IDKlienta"},
            "_hu_oddzial",
            JoinKind.LeftOuter
        ),

    Rozwin =
        Table.ExpandTableColumn(
            Merge,
            "_hu_oddzial",
            {"CzyHeavyUser", "LiczbaOddzialowHU", "OddzialGlowny", "LiczbaMiesiecyOddzialGlowny"}
        ),

    UzupelnijBraki =
        Table.TransformColumns(
            Rozwin,
            {
                {"CzyHeavyUser", each _ ?? false, type logical},
                {"LiczbaOddzialowHU", each _ ?? 0, Int64.Type}
                // OddzialGlowny i LiczbaMiesiecyOddzialGlowny zostają null dla klientów bez wizyt
            }
        )
in
    UzupelnijBraki
*/
