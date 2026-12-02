// ZASTOSOWANIE: Grupuje tabelę oddziałów do poziomu regionu — w jednym kroku agreguje łączną sprzedaż (kwotę i sztuki) oraz wyznacza TOP 1, TOP 2 i TOP 3 oddziały (nazwa, sprzedaż kwota, sprzedaż sztuki) jako kolumny obok siebie, zachowując 1 wiersz na region.
// WEJŚCIE: tabela, gdzie 1 wiersz = 1 oddział, z kolumnami: [Region], [Oddział], [SprzedazKwota], [SprzedazSztuki].
// FOLDING: NIE — sortowanie podtabel i budowa rekordu TOP wewnątrz Table.Group wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(n log n) w obrębie regionu (sortowanie oddziałów); bezpieczne dla regionów z mniej niż 3 oddziałami (brakujące miejsca dostają null).
// ============================================================

// --- WARIANT 1 (AKTYWNY): 1 wiersz = 1 Region (agregacja regionu + rozwinięcie rekordu TOP 1–3 jako nowe kolumny) ---
let
    Źródło = #"Poprzedni krok",

    Grupowanie =
        Table.Group(
            Źródło,
            {"Region"},
            {
                {"SprzedazKwota_Region",  each List.Sum([SprzedazKwota]), type number},
                {"SprzedazSztuki_Region", each List.Sum([SprzedazSztuki]), Int64.Type},
                {
                    "_TOP",
                    (t as table) as record =>
                        let
                            // Wybieramy maksymalnie 3 najlepsze oddziały wg [SprzedazKwota] (możesz zmienić kryterium sortowania)
                            Top3 = Table.ToRecords(Table.FirstN(Table.Sort(t, {{"SprzedazKwota", Order.Descending}}), 3)),
                            r1 = Top3{0}?,
                            r2 = Top3{1}?,
                            r3 = Top3{2}?
                        in
                            [
                                TOP1_Oddzial_Nazwa          = if r1 = null then null else r1[Oddział],
                                TOP2_Oddzial_Nazwa          = if r2 = null then null else r2[Oddział],
                                TOP3_Oddzial_Nazwa          = if r3 = null then null else r3[Oddział],

                                TOP1_Oddzial_SprzedazKwota  = if r1 = null then null else r1[SprzedazKwota],
                                TOP2_Oddzial_SprzedazKwota  = if r2 = null then null else r2[SprzedazKwota],
                                TOP3_Oddzial_SprzedazKwota  = if r3 = null then null else r3[SprzedazKwota],

                                TOP1_Oddzial_SprzedazSztuki = if r1 = null then null else r1[SprzedazSztuki],
                                TOP2_Oddzial_SprzedazSztuki = if r2 = null then null else r2[SprzedazSztuki],
                                TOP3_Oddzial_SprzedazSztuki = if r3 = null then null else r3[SprzedazSztuki]
                            ],
                    type record
                }
            }
        ),

    // Rozwinięcie rekordu dodaje 9 kolumn bez zmiany liczby wierszy (1 wiersz = 1 region)
    Rozwiniete =
        Table.ExpandRecordColumn(
            Grupowanie,
            "_TOP",
            {
                "TOP1_Oddzial_Nazwa",          "TOP2_Oddzial_Nazwa",          "TOP3_Oddzial_Nazwa",
                "TOP1_Oddzial_SprzedazKwota",  "TOP2_Oddzial_SprzedazKwota",  "TOP3_Oddzial_SprzedazKwota",
                "TOP1_Oddzial_SprzedazSztuki", "TOP2_Oddzial_SprzedazSztuki", "TOP3_Oddzial_SprzedazSztuki"
            }
        ),

    UstawTypy =
        Table.TransformColumnTypes(
            Rozwiniete,
            {
                {"TOP1_Oddzial_Nazwa",          type text},
                {"TOP2_Oddzial_Nazwa",          type text},
                {"TOP3_Oddzial_Nazwa",          type text},
                {"TOP1_Oddzial_SprzedazKwota",  type number},
                {"TOP2_Oddzial_SprzedazKwota",  type number},
                {"TOP3_Oddzial_SprzedazKwota",  type number},
                {"TOP1_Oddzial_SprzedazSztuki", Int64.Type},
                {"TOP2_Oddzial_SprzedazSztuki", Int64.Type},
                {"TOP3_Oddzial_SprzedazSztuki", Int64.Type}
            }
        )
in
    UstawTypy

/*
// --- WARIANT 2: Zachowuje oryginalną granulację (1 wiersz = 1 Oddział) i dokleja sumy regionu oraz TOP 1–3 do każdego oddziału ---
let
    Źródło = #"Poprzedni krok",

    Grupowanie =
        Table.Group(
            Źródło,
            {"Region"},
            {
                {"SprzedazKwota_Region",  each List.Sum([SprzedazKwota]), type number},
                {"SprzedazSztuki_Region", each List.Sum([SprzedazSztuki]), Int64.Type},
                {
                    "_TOP",
                    (t as table) as record =>
                        let
                            Top3 = Table.ToRecords(Table.FirstN(Table.Sort(t, {{"SprzedazKwota", Order.Descending}}), 3)),
                            r1 = Top3{0}?,
                            r2 = Top3{1}?,
                            r3 = Top3{2}?
                        in
                            [
                                TOP1_Oddzial_Nazwa          = if r1 = null then null else r1[Oddział],
                                TOP2_Oddzial_Nazwa          = if r2 = null then null else r2[Oddział],
                                TOP3_Oddzial_Nazwa          = if r3 = null then null else r3[Oddział],
                                TOP1_Oddzial_SprzedazKwota  = if r1 = null then null else r1[SprzedazKwota],
                                TOP2_Oddzial_SprzedazKwota  = if r2 = null then null else r2[SprzedazKwota],
                                TOP3_Oddzial_SprzedazKwota  = if r3 = null then null else r3[SprzedazKwota],
                                TOP1_Oddzial_SprzedazSztuki = if r1 = null then null else r1[SprzedazSztuki],
                                TOP2_Oddzial_SprzedazSztuki = if r2 = null then null else r2[SprzedazSztuki],
                                TOP3_Oddzial_SprzedazSztuki = if r3 = null then null else r3[SprzedazSztuki]
                            ],
                    type record
                },
                {"_Oddzialy", each _, type table}
            }
        ),

    RozwinTOP =
        Table.ExpandRecordColumn(
            Grupowanie,
            "_TOP",
            {
                "TOP1_Oddzial_Nazwa",          "TOP2_Oddzial_Nazwa",          "TOP3_Oddzial_Nazwa",
                "TOP1_Oddzial_SprzedazKwota",  "TOP2_Oddzial_SprzedazKwota",  "TOP3_Oddzial_SprzedazKwota",
                "TOP1_Oddzial_SprzedazSztuki", "TOP2_Oddzial_SprzedazSztuki", "TOP3_Oddzial_SprzedazSztuki"
            }
        ),

    // Rozwinięcie zachowanych wierszy oddziałów przywraca oryginalną liczbę rekordów z tabeli wejściowej
    RozwinOddzialy =
        Table.ExpandTableColumn(
            RozwinTOP,
            "_Oddzialy",
            {"Oddział", "SprzedazKwota", "SprzedazSztuki"}
        )
in
    RozwinOddzialy
*/
