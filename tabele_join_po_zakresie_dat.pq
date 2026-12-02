// ZASTOSOWANIE: Łączy dwie tabele po zakresie dat (non-equi / interval join), np. dopasowuje cenę z cennika lub przypisanie historyczne obowiązujące między [DataOd] a [DataDo] w dniu transakcji.
// WEJŚCIE: tabela faktów z [IDProduktu], [DataTransakcji] oraz tabela okresów (CennikTabela) z [IDProduktu], [DataOd], [DataDo] (null = obowiązuje bezterminowo) i [Cena].
// FOLDING: NIE — filtrowanie podtabeli po dacie wewnątrz 'each' wykonuje się lokalnie (w SQL lepiej zrobić to wprost przez Value.NativeQuery i JOIN ... BETWEEN).
// ZŁOŻONOŚĆ: O(n * v), gdzie v = średnia liczba wersji cennika na produkt (najpierw szybki hash-join po [IDProduktu], zamiast kosztownego iloczynu kartezjańskiego!).
// ============================================================

// --- WARIANT 1 (AKTYWNY): Join po kluczu [IDProduktu] + dopasowanie zakresu dat (optymalny) ---
let
    Źródło = #"Poprzedni krok",
    Cennik = CennikTabela,

    // 1) Szybkie zawężenie kandydatów po kluczu równościowym (zamiast skanowania całego cennika dla każdego wiersza)
    MergePoKluczu =
        Table.NestedJoin(
            Źródło, {"IDProduktu"},
            Cennik, {"IDProduktu"},
            "_Kandydaci",
            JoinKind.LeftOuter
        ),

    // 2) Odfiltrowanie z małej podtabeli wyłącznie wiersza obowiązującego w [DataTransakcji]
    DopasujZakres =
        Table.AddColumn(
            MergePoKluczu,
            "_DopasowanyCennik",
            each
                if [DataTransakcji] = null then
                    #table({}, {})
                else
                    Table.SelectRows(
                        [_Kandydaci],
                        (c) =>
                            [DataTransakcji] >= c[DataOd]
                            and (c[DataDo] = null or [DataTransakcji] <= c[DataDo])
                    ),
            type table
        ),

    UsunKandydatow = Table.RemoveColumns(DopasujZakres, {"_Kandydaci"}),
    RozwinCene = Table.ExpandTableColumn(UsunKandydatow, "_DopasowanyCennik", {"Cena"})
in
    RozwinCene

/*
// --- WARIANT 2: Czysty join po zakresie dat BEZ klucza równościowego (np. przypisanie nazwy kampanii / okresu fiskalnego z małej tabeli okresów) ---
let
    Źródło = #"Poprzedni krok",

    // Buforowanie małej tabeli okresów jest kluczowe, aby uniknąć wielokrotnego odczytu źródła
    OkresyBufor = Table.Buffer(TabelaOkresow),

    DopasujOkres =
        Table.AddColumn(
            Źródło,
            "_Okres",
            each
                if [DataTransakcji] = null then
                    #table({}, {})
                else
                    Table.SelectRows(
                        OkresyBufor,
                        (o) =>
                            [DataTransakcji] >= o[DataOd]
                            and (o[DataDo] = null or [DataTransakcji] <= o[DataDo])
                    ),
            type table
        ),

    RozwinOkres = Table.ExpandTableColumn(DopasujOkres, "_Okres", {"NazwaOkresu"})
in
    RozwinOkres
*/
