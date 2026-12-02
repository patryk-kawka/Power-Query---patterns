// ZASTOSOWANIE: Funkcja wielokrotnego użytku (Custom Function) do standaryzacji tekstu — usuwa twarde spacje (ASCII 160), znaki niedrukowalne, zbędne spacje brzegowe i zamienia na wielkie litery.
// WEJŚCIE: pojedyncza wartość tekstowa (dopuszcza null).
// FOLDING: NIE — funkcje niestandardowe języka M zawsze wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(1) na wywołanie (liniowa względem długości tekstu).
// ============================================================

let
    fn_CzyscTekst = (tekst as nullable text) as nullable text =>
        if tekst = null then
            null
        else
            Text.Upper(
                Text.Trim(
                    Text.Clean(
                        Text.Replace(tekst, Character.FromNumber(160), " ")
                    )
                )
            )
in
    fn_CzyscTekst

/*
// --- PRZYKŁAD UŻYCIA W INNYM ZAPYTANIU (po zapisaniu tego zapytania jako fn_CzyscTekst) ---
let
    Źródło = #"Poprzedni krok",

    // Czyszczenie wartości w wybranej kolumnie
    WyczyszczoneWartosci =
        Table.TransformColumns(
            Źródło,
            {{"NazwaKlienta", fn_CzyscTekst, type text}}
        ),

    // Czyszczenie wszystkich nagłówków kolumn naraz
    WyczyszczoneNaglowki =
        Table.TransformColumnNames(WyczyszczoneWartosci, fn_CzyscTekst)
in
    WyczyszczoneNaglowki
*/
