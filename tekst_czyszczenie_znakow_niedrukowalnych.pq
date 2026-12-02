// ZASTOSOWANIE: Kompleksowo czyści kolumnę tekstową ze znaków sterujących ASCII 0–31 (Enter #(lf), powrót karetki #(cr), tabulator #(tab)), twardych spacji z WWW/Excela (ASCII 160) i spacji brzegowych.
// WEJŚCIE: tabela z kolumną tekstową [Opis] (dopuszcza wartości null).
// FOLDING: NIE — zagnieżdżone funkcje Text.Clean / Text.Replace / Text.Trim wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(1) na wiersz (liniowa względem długości tekstu).
// UWAGI: Sama funkcja Text.Clean NIE usuwa twardej spacji (160) ani zwykłych spacji. Jeśli znaki nowej linii rozdzielają słowa (np. "Jan#(lf)Kowalski"), najpierw zamień #(lf) na spację, inaczej Text.Clean je sklei ("JanKowalski").
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Wzorcowe czyszczenie: 1) zamiana twardej spacji (160) na zwykłą, 2) usunięcie znaków sterujących 0–31, 3) obcięcie spacji brzegowych
    KompletneCzyszczenie =
        Table.TransformColumns(
            Źródło,
            {{
                "Opis",
                each
                    if _ = null then
                        null
                    else
                        Text.Trim(
                            Text.Clean(
                                Text.Replace(_, Character.FromNumber(160), " ")
                            )
                        ),
                type text
            }}
        )
in
    KompletneCzyszczenie

/*
// --- DANE TESTOWE (zamiast #"Poprzedni krok") ---
let
    Źródło = Table.FromRecords({
        [Opis = "  Jan" & Character.FromNumber(10) & "Kowalski" & Character.FromNumber(160) & "  "]
    })
in
    Źródło
*/
