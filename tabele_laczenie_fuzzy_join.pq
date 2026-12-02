// ZASTOSOWANIE: Łączy dwie tabele na podstawie przybliżonego podobieństwa tekstu (fuzzy matching), np. gdy nazwy firm z różnych systemów różnią się pisownią ("ABC Sp. z o.o." vs "ABC sp zoo").
// WEJŚCIE: dwie tabele (SprzedażTabela, KlienciTabela) z tekstową kolumną [NazwaKlienta] oraz kluczem [IDKlienta].
// FOLDING: NIE, NIGDY — dopasowanie rozmyte jest algorytmem czysto lokalnym.
// ZŁOŻONOŚĆ: Bardzo wysoka (porównania przybliżone wielu par wierszy) — sensowne do dziesiątek tysięcy wierszy; przy większych zbiorach najpierw zawęź/przefiltruj lub pogrupuj (np. po mieście).
// ============================================================

let
    Źródło = SprzedażTabela,
    Klienci = KlienciTabela,

    FuzzyMerge =
        Table.FuzzyNestedJoin(
            Źródło,  {"NazwaKlienta"},
            Klienci, {"NazwaKlienta"},
            "DopasowanieKlienta",
            JoinKind.LeftOuter,
            [
                IgnoreCase = true,
                IgnoreSpace = true,
                Threshold = 0.8,      // 0–1; im niższa wartość, tym luźniejsze dopasowanie
                NumberOfMatches = 1   // kluczowe: wybiera 1 najlepsze dopasowanie, aby nie dublować wierszy sprzedaży przy rozwinięciu
            ]
        ),

    Rozwiniecie =
        Table.ExpandTableColumn(
            FuzzyMerge,
            "DopasowanieKlienta",
            {"IDKlienta"}
        )
in
    Rozwiniecie
