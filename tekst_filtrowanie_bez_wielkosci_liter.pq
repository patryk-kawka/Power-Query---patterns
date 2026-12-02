// ZASTOSOWANIE: Filtruje wiersze po wartościach tekstowych bez rozróżniania wielkości liter (lista wartości, porównanie dokładne lub fragment tekstu) z bezpieczną obsługą null.
// WEJŚCIE: tabela z kolumną tekstową [Miasto].
// FOLDING: NIE dla Comparer.OrdinalIgnoreCase (zwykle przerywa folding do SQL/BigQuery). Jeśli źródłem jest duża tabela SQL/BigQuery, użyj wariantu z Text.Lower([Miasto]) (patrz komentarz niżej).
// ZŁOŻONOŚĆ: O(1) na wiersz (O(k) dla listy k szukanych wartości).
// ============================================================

// --- WARIANT 1 (AKTYWNY): Filtrowanie po liście wielu wartości (bezpieczne dla null) ---
let
    Źródło = #"Poprzedni krok",
    DozwoloneMiasta = List.Buffer({"Warszawa", "Kraków", "Gdynia"}),

    Filtrowanie =
        Table.SelectRows(
            Źródło,
            each List.Contains(DozwoloneMiasta, [Miasto], Comparer.OrdinalIgnoreCase)
        )
in
    Filtrowanie

/*
// --- WARIANT 2: Zawiera fragment tekstu, bez wielkości liter (zabezpieczone przed null przez ?? "") ---
let
    Źródło = #"Poprzedni krok",

    Filtrowanie =
        Table.SelectRows(
            Źródło,
            each Text.Contains([Miasto] ?? "", "krak", Comparer.OrdinalIgnoreCase)
        )
in
    Filtrowanie


// --- WARIANT 3: Wersja przyjazna dla Query Folding (SQL / BigQuery -> LOWER(Miasto) IN (...)) ---
let
    Źródło = #"Poprzedni krok",

    Filtrowanie =
        Table.SelectRows(
            Źródło,
            each Text.Lower([Miasto]) = "warszawa" or Text.Lower([Miasto]) = "kraków"
        )
in
    Filtrowanie
*/
