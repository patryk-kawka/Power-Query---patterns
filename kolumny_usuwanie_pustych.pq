// ZASTOSOWANIE: Automatycznie usuwa wszystkie całkowicie puste kolumny (zawierające wyłącznie wartości null).
// WEJŚCIE: dowolna tabela.
// FOLDING: NIE — sprawdzenie zawartości kolumn wymaga odczytu danych lokalnie.
// ZŁOŻONOŚĆ: O(k) dla niepustych kolumn (List.MatchesAny przerywa skan na pierwszym niepustym wierszu!), O(n) wyłącznie dla kolumn w 100% pustych.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Bufor zapobiega wielokrotnemu pobieraniu źródła (np. pliku/SQL) dla każdej kolumny z osobna.
    // Dla tabel z milionami wierszy rozważ sprawdzenie próbki: Probka = Table.Buffer(Table.FirstN(Źródło, 10000))
    Bufor = Table.Buffer(Źródło),

    NiepusteKolumny =
        List.Select(
            Table.ColumnNames(Bufor),
            each List.MatchesAny(Table.Column(Bufor, _), each _ <> null)
        ),

    Wynik = Table.SelectColumns(Bufor, NiepusteKolumny)
in
    Wynik

/*
// --- WARIANT: usuwa również kolumny zawierające wyłącznie puste ciągi znaków "" lub spacje ---
let
    Źródło = #"Poprzedni krok",
    Bufor = Table.Buffer(Źródło),

    NiepusteKolumny =
        List.Select(
            Table.ColumnNames(Bufor),
            each
                List.MatchesAny(
                    Table.Column(Bufor, _),
                    each _ <> null and (not Value.Is(_, type text) or Text.Trim(_) <> "")
                )
        ),

    Wynik = Table.SelectColumns(Bufor, NiepusteKolumny)
in
    Wynik
*/
