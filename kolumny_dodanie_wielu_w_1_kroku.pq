// ZASTOSOWANIE: Dodaje kilka nowych kolumn obliczeniowych w jednym logicznym kroku przez utworzenie kolumny rekordu i jej rozwinięcie (czytelniejszy log kroków i wspólne zmienne pośrednie).
// WEJŚCIE: tabela z kolumnami liczbowymi [kolumna_x], [kolumna_y], [kolumna_z].
// FOLDING: NIE — utworzenie kolumny typu record i Table.ExpandRecordColumn przerywa Query Folding (dla źródeł SQL/BigQuery, gdzie folding jest kluczowy, lepiej dodać osobne kroki Table.AddColumn).
// ZŁOŻONOŚĆ: O(1) na wiersz.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // W GUI: Kolumna niestandardowa -> wpisz rekord [kolumna1 = ..., kolumna2 = ...] -> rozwiń ikoną w nagłówku
    DodajRekord =
        Table.AddColumn(
            Źródło,
            "_NoweKolumny",
            each
                [
                    kolumna1 = [kolumna_x] * [kolumna_y],
                    kolumna2 = [kolumna_y] - [kolumna_x],
                    kolumna3 = [kolumna_x] * [kolumna_z]
                ],
            type record
        ),

    RozwinKolumny =
        Table.ExpandRecordColumn(
            DodajRekord,
            "_NoweKolumny",
            {"kolumna1", "kolumna2", "kolumna3"}
        ),

    // Table.ExpandRecordColumn nadaje typ 'any' — jawnie ustawiamy typy wynikowe
    UstawTypy =
        Table.TransformColumnTypes(
            RozwinKolumny,
            {
                {"kolumna1", type number},
                {"kolumna2", type number},
                {"kolumna3", type number}
            }
        )
in
    UstawTypy
