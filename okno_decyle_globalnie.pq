// ZASTOSOWANIE: Przypisuje każdemu wierszowi numer decyla (1–10, odpowiednik SQL NTILE(10)) na całej tabeli na podstawie wartości kolumny liczbowej, bezpiecznie pomijając wartości null.
// WEJŚCIE: tabela z kolumną liczbową [Sprzedaż].
// FOLDING: NIE — Table.Buffer i Table.AddIndexColumn przerywają Query Folding.
// ZŁOŻONOŚĆ: O(n log n) (sortowanie całej tabeli).
// UWAGI: Wartości null otrzymują Decyl = null i nie zaburzają podziału pozostałych rekordów; dla remisów podział jest pozycyjny.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Bufor zapobiega dwukrotnemu odczytowi źródła przy podziale na Niepuste i Puste
    Bufor = Table.Buffer(Źródło),

    // Oddzielamy rekordy z null, aby nie zaniżały indeksów i nie zawyżały RowCount
    Niepuste = Table.SelectRows(Bufor, each [Sprzedaż] <> null),
    Puste = Table.AddColumn(
        Table.SelectRows(Bufor, each [Sprzedaż] = null),
        "Decyl",
        each null,
        Int64.Type
    ),

    // Table.Buffer gwarantuje zachowanie kolejności sortowania przed nadaniem indeksu
    Posortowane = Table.Buffer(Table.Sort(Niepuste, {{"Sprzedaż", Order.Ascending}})),
    ZIndeksem = Table.AddIndexColumn(Posortowane, "Index", 0, 1, Int64.Type),
    LiczbaWierszy = Table.RowCount(ZIndeksem),

    ZDecylem =
        Table.AddColumn(
            ZIndeksem,
            "Decyl",
            each Number.IntegerDivide([Index] * 10, LiczbaWierszy) + 1,
            Int64.Type
        ),

    BezIndeksu = Table.RemoveColumns(ZDecylem, {"Index"}),
    Wynik = Table.Combine({BezIndeksu, Puste})
in
    Wynik
