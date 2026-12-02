// ZASTOSOWANIE: Scala dwuwierszowe nagłówki ze skoroszytów Excela (np. scalony rok/kategoria w 1. wierszu + miesiąc/miara w 2. wierszu) w jedną czystą linię nagłówków bez transponowania całej tabeli.
// WEJŚCIE: surowa tabela z Excela (PRZED Table.PromoteHeaders), w której pierwsze 2 wiersze stanowią nagłówek.
// FOLDING: NIE — manipulacja nagłówkami na surowych arkuszach Excela wykonuje się lokalnie.
// ZŁOŻONOŚĆ: O(k), gdzie k = liczba kolumn (transponowane są WYŁĄCZNIE pierwsze 2 wiersze, a nie cała tabela — działa błyskawicznie nawet dla dużych plików!).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // 1) Transponujemy TYLKO 2 wiersze nagłówków (zamiast całej tabeli!)
    DwaWierszeNaglowkow = Table.Transpose(Table.FirstN(Źródło, 2)),

    // 2) Uzupełniamy w dół scalone komórki z 1. wiersza nagłówka (Column1)
    UzupelnioneGrupy = Table.FillDown(DwaWierszeNaglowkow, {"Column1"}),

    // 3) Sklejamy oba poziomy (pomijając puste wartości, żeby nie powstało np. " - Klient")
    NoweNaglowki =
        Table.AddColumn(
            UzupelnioneGrupy,
            "Naglowek",
            each
                Text.Combine(
                    List.Select(
                        {
                            if [Column1] = null then null else Text.Trim(Text.From([Column1])),
                            if [Column2] = null then null else Text.Trim(Text.From([Column2]))
                        },
                        each _ <> null and _ <> ""
                    ),
                    " - "
                ),
            type text
        )[Naglowek],

    // 4) Odrzucamy 2 wiersze nagłówków z danych i nadajemy nowe nazwy kolumn
    Dane = Table.Skip(Źródło, 2),
    Wynik = Table.RenameColumns(Dane, List.Zip({Table.ColumnNames(Dane), NoweNaglowki}))
in
    Wynik
