// ZASTOSOWANIE: Funkcja wielokrotnego użytku (Custom Function) walidująca polski numer PESEL (długość, suma kontrolna i poprawność daty kalendarzowej) oraz wyciągająca z niego datę urodzenia i płeć ("K"/"M").
// WEJŚCIE: numer PESEL jako tekst (zalecane, aby Excel nie ucinał zer wiodących dla roczników 2000+; dopuszcza null).
// FOLDING: NIE — funkcje niestandardowe języka M zawsze wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(1) na wywołanie.
// ============================================================

let
    // Stałe wyniesione poza funkcję — tworzone raz zamiast przy każdym wywołaniu
    Wagi = List.Buffer({1, 3, 7, 9, 1, 3, 7, 9, 1, 3}),
    PustyWynik = [CzyPoprawny = false, DataUrodzenia = null, Plec = null],

    fn_WalidujPesel = (pesel as any) as record =>
        let
            Cyfry = if pesel = null then "" else Text.Select(Text.From(pesel), {"0".."9"})
        in
            if Text.Length(Cyfry) <> 11 then
                PustyWynik
            else
                let
                    ListaCyfr = List.Transform(Text.ToList(Cyfry), Number.FromText),

                    SumaKontrolna =
                        List.Sum(
                            List.Transform(
                                {0..9},
                                (i) => ListaCyfr{i} * Wagi{i}
                            )
                        ),

                    OczekiwanaKontrolna = Number.Mod(10 - Number.Mod(SumaKontrolna, 10), 10),
                    SumaOK = OczekiwanaKontrolna = ListaCyfr{10},

                    // Dekodowanie stulecia z zakodowanego miesiąca (cyfry 3–4)
                    RR = Number.FromText(Text.Range(Cyfry, 0, 2)),
                    MMKod = Number.FromText(Text.Range(Cyfry, 2, 2)),
                    DD = Number.FromText(Text.Range(Cyfry, 4, 2)),

                    StulecieIMiesiac =
                        if MMKod >= 81 and MMKod <= 92 then {1800, MMKod - 80}
                        else if MMKod >= 1 and MMKod <= 12 then {1900, MMKod}
                        else if MMKod >= 21 and MMKod <= 32 then {2000, MMKod - 20}
                        else if MMKod >= 41 and MMKod <= 52 then {2100, MMKod - 40}
                        else if MMKod >= 61 and MMKod <= 72 then {2200, MMKod - 60}
                        else null,

                    // try #date(...) automatycznie odrzuca nieistniejące daty (np. 30 lutego)
                    DataUrodzenia =
                        if StulecieIMiesiac = null then
                            null
                        else
                            try #date(StulecieIMiesiac{0} + RR, StulecieIMiesiac{1}, DD) otherwise null,

                    CzyPoprawny = SumaOK and DataUrodzenia <> null,

                    // 10. cyfra (indeks 9): parzysta = Kobieta, nieparzysta = Mężczyzna
                    Plec =
                        if not CzyPoprawny then
                            null
                        else if Number.Mod(ListaCyfr{9}, 2) = 0 then
                            "K"
                        else
                            "M"
                in
                    [
                        CzyPoprawny   = CzyPoprawny,
                        DataUrodzenia = if CzyPoprawny then DataUrodzenia else null,
                        Plec          = Plec
                    ]
in
    fn_WalidujPesel

/*
// --- PRZYKŁAD UŻYCIA (po zapisaniu zapytania jako fn_WalidujPesel) ---
let
    Źródło = #"Poprzedni krok",

    // Wariant A: dodanie wszystkich 3 pól naraz przez rozwinięcie rekordu
    DodajWalidacje = Table.AddColumn(Źródło, "_PeselInfo", each fn_WalidujPesel([PESEL]), type record),
    Rozwin = Table.ExpandRecordColumn(DodajWalidacje, "_PeselInfo", {"CzyPoprawny", "DataUrodzenia", "Plec"}),
    UstawTypy = Table.TransformColumnTypes(Rozwin, {{"CzyPoprawny", type logical}, {"DataUrodzenia", type date}, {"Plec", type text}})

    // Wariant B: szybkie pobranie tylko samej flagi poprawności
    // TylkoFlaga = Table.AddColumn(Źródło, "PeselOK", each fn_WalidujPesel([PESEL])[CzyPoprawny], type logical)
in
    UstawTypy
*/
