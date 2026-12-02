// ZASTOSOWANIE: Funkcja wielokrotnego użytku (Custom Function) standaryzująca polskie numery telefonów (komórkowe i stacjonarne) do spójnego formatu "+48XXXXXXXXX" (lub 9 cyfr) — idealna do budowania kluczy łączenia klientów.
// WEJŚCIE: numer telefonu jako tekst lub liczba (dopuszcza null) oraz opcjonalny parametr zPrefiksem (domyślnie true -> "+48...", false -> 9 cyfr).
// FOLDING: NIE — funkcje niestandardowe języka M zawsze wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(1) na wywołanie.
// UWAGI: Zwraca null dla numerów niepoprawnych (innych niż 9-cyfrowe polskie, np. zagranicznych lub zbyt krótkich).
// ============================================================

let
    fn_NormalizujTelefonPL = (telefon as any, optional zPrefiksem as nullable logical) as nullable text =>
        if telefon = null then
            null
        else
            let
                DodajPrefiks = zPrefiksem ?? true,
                Cyfry = Text.Select(Text.From(telefon), {"0".."9"}),
                Dlugosc = Text.Length(Cyfry),

                // Zdejmowanie typowych prefiksów krajowych i dawnego zera międzymiastowego
                Czyste9 =
                    if Dlugosc = 13 and Text.StartsWith(Cyfry, "0048") then
                        Text.End(Cyfry, 9)
                    else if Dlugosc = 11 and Text.StartsWith(Cyfry, "48") then
                        Text.End(Cyfry, 9)
                    else if Dlugosc = 10 and Text.StartsWith(Cyfry, "0") then
                        Text.End(Cyfry, 9)
                    else
                        Cyfry
            in
                if Text.Length(Czyste9) = 9 and not Text.StartsWith(Czyste9, "0") then
                    if DodajPrefiks then "+48" & Czyste9 else Czyste9
                else
                    null
in
    fn_NormalizujTelefonPL

/*
// --- PRZYKŁAD UŻYCIA (po zapisaniu zapytania jako fn_NormalizujTelefonPL) ---
let
    Źródło = #"Poprzedni krok",

    // Format "+48600100200"
    ZPrefiksem =
        Table.TransformColumns(
            Źródło,
            {{"Telefon", each fn_NormalizujTelefonPL(_, true), type text}}
        ),

    // Albo same 9 cyfr "600100200"
    BezPrefiksu =
        Table.AddColumn(
            ZPrefiksem,
            "Telefon9Cyfr",
            each fn_NormalizujTelefonPL([Telefon], false),
            type text
        )
in
    BezPrefiksu
*/
