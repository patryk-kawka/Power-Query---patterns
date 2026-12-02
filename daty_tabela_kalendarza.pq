// ZASTOSOWANIE: Generuje dynamiczną tabelę wymiaru dat (dim_Kalendarz) z polskimi nazwami miesięcy i dni, tygodniem ISO 8601, flagą weekendu oraz przesunięciami względem dzisiaj (offsety).
// WEJŚCIE: brak (ustaw zakres DataOd i DataDo lub podepnij je pod parametry/daty z tabeli faktów).
// FOLDING: N/D — tabela generowana lokalnie w pamięci (kilka tysięcy wierszy; wykonuje się w ułamku sekundy).
// ZŁOŻONOŚĆ: O(d), gdzie d = liczba dni w zakresie.
// ============================================================

let
    DataOd = #date(2023, 1, 1),
    DataDo = #date(2027, 12, 31),
    Dzis = Date.From(DateTime.LocalNow()),

    ListaDat =
        List.Dates(
            DataOd,
            Duration.Days(DataDo - DataOd) + 1,
            #duration(1, 0, 0, 0)
        ),

    TabelaDat =
        Table.TransformColumnTypes(
            Table.FromList(ListaDat, Splitter.SplitByNothing(), {"Data"}, null, ExtraValues.Error),
            {{"Data", type date}}
        ),

    DodajAtrybuty =
        Table.AddColumn(
            TabelaDat,
            "_Atrybuty",
            each
                let
                    d = [Data],
                    // Czwartek bieżącego tygodnia jednoznacznie wyznacza rok i numer tygodnia wg normy ISO 8601
                    CzwartekISO = Date.AddDays(d, 3 - Date.DayOfWeek(d, Day.Monday)),
                    RokISO = Date.Year(CzwartekISO),
                    TydzienISO = Number.IntegerDivide(Duration.Days(CzwartekISO - #date(RokISO, 1, 1)), 7) + 1,
                    DzienTygNr = Date.DayOfWeek(d, Day.Monday) + 1,  // 1 = poniedziałek, 7 = niedziela
                    NazwaMiesiaca = Text.Proper(Date.MonthName(d, "pl-PL"))
                in
                    [
                        Rok                = Date.Year(d),
                        KwartalNr          = Date.QuarterOfYear(d),
                        Kwartal            = "Q" & Text.From(Date.QuarterOfYear(d)),
                        MiesiacNr          = Date.Month(d),
                        MiesiacNazwa       = NazwaMiesiaca,
                        MiesiacSkrot       = Text.Start(NazwaMiesiaca, 3),
                        RokMiesiacInt      = Date.Year(d) * 100 + Date.Month(d),
                        RokMiesiac         = Date.ToText(d, "yyyy/MM"),
                        RokISO             = RokISO,
                        TydzienISO         = TydzienISO,
                        DzienMiesiaca      = Date.Day(d),
                        DzienTygodniaNr    = DzienTygNr,
                        DzienTygodniaNazwa = Text.Proper(Date.DayOfWeekName(d, "pl-PL")),
                        CzyWeekend         = DzienTygNr >= 6,
                        DzienOffset        = Duration.Days(d - Dzis),
                        MiesiacOffset      = (Date.Year(d) - Date.Year(Dzis)) * 12 + (Date.Month(d) - Date.Month(Dzis))
                    ],
            type record
        ),

    Rozwin =
        Table.ExpandRecordColumn(
            DodajAtrybuty,
            "_Atrybuty",
            {
                "Rok", "KwartalNr", "Kwartal", "MiesiacNr", "MiesiacNazwa", "MiesiacSkrot",
                "RokMiesiacInt", "RokMiesiac", "RokISO", "TydzienISO", "DzienMiesiaca",
                "DzienTygodniaNr", "DzienTygodniaNazwa", "CzyWeekend", "DzienOffset", "MiesiacOffset"
            }
        ),

    UstawTypy =
        Table.TransformColumnTypes(
            Rozwin,
            {
                {"Rok", Int64.Type},
                {"KwartalNr", Int64.Type},
                {"Kwartal", type text},
                {"MiesiacNr", Int64.Type},
                {"MiesiacNazwa", type text},
                {"MiesiacSkrot", type text},
                {"RokMiesiacInt", Int64.Type},
                {"RokMiesiac", type text},
                {"RokISO", Int64.Type},
                {"TydzienISO", Int64.Type},
                {"DzienMiesiaca", Int64.Type},
                {"DzienTygodniaNr", Int64.Type},
                {"DzienTygodniaNazwa", type text},
                {"CzyWeekend", type logical},
                {"DzienOffset", Int64.Type},
                {"MiesiacOffset", Int64.Type}
            }
        )
in
    UstawTypy
