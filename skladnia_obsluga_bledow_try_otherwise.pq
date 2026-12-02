// ZASTOSOWANIE: Bezpiecznie obsługuje błędy na poziomie wiersza (try...otherwise), wyciąga treść komunikatu błędu do kolumny diagnostycznej lub filtruje wyłącznie wiersze zawierające błędy w dowolnej kolumnie.
// WEJŚCIE: tabela z kolumną mogącą generować błędy konwersji lub dzielenia (np. [KwotaTekst]).
// FOLDING: NIE — wyrażenia try...otherwise wykonują się lokalnie w silniku M.
// ZŁOŻONOŚĆ: O(1) na wiersz (w Wariancie 2: O(k) na wiersz dla k kolumn).
// ============================================================

// --- WARIANT 1 (AKTYWNY): Bezpieczna konwersja + opcjonalna diagnostyka treści błędu ---
let
    Źródło = #"Poprzedni krok",

    // Prosta zamiana błędu na wartość domyślną (np. null lub 0)
    BezpiecznaKwota =
        Table.AddColumn(
            Źródło,
            "Kwota",
            each try Number.FromText([KwotaTekst]) otherwise null,
            type number
        ),

    // Pełna diagnostyka: przechwytuje komunikat błędu, gdy konwersja się nie powiodła
    ZKomunikatemBledu =
        Table.AddColumn(
            BezpiecznaKwota,
            "KomunikatBledu",
            each
                let
                    Proba = try Number.FromText([KwotaTekst])
                in
                    if Proba[HasError] then Proba[Error][Message] else null,
            type text
        )
in
    ZKomunikatemBledu

/*
// --- WARIANT 2: Audyt tabeli — wybiera WYŁĄCZNIE wiersze z błędem w JAKIEJKOLWIEK kolumnie (np. po Table.TransformColumnTypes) ---
let
    Źródło = #"Poprzedni krok",

    TylkoBledneWiersze =
        Table.SelectRows(
            Źródło,
            each
                List.AnyTrue(
                    List.Transform(
                        Record.FieldValues(_),
                        each (try _)[HasError]
                    )
                )
        )
in
    TylkoBledneWiersze
*/
