// ZASTOSOWANIE: Pokazuje użycie operatora wartości domyślnej `??` (null-coalescing) w M — odpowiednika SQL COALESCE()/ISNULL() do bezpiecznego zastępowania wartości null.
// WEJŚCIE: tabela z kolumnami mogącymi zawierać wartości null ([CenaPromocyjna], [CenaPodstawowa], [Rabat], [Wartosc]).
// FOLDING: TAK zwykle — proste wyrażenia z `??` na kolumnach źródłowych foldują się do COALESCE()/ISNULL() w SQL Server i BigQuery.
// ZŁOŻONOŚĆ: O(1) na wiersz.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // 1) Kaskada wartości: użyj ceny promocyjnej, a jeśli null — podstawowej (można łączyć w łańcuch: A ?? B ?? C ?? 0)
    DodajCeneKoncowa =
        Table.AddColumn(
            Źródło,
            "CenaKoncowa",
            each [CenaPromocyjna] ?? [CenaPodstawowa] ?? 0,
            type number
        ),

    // 2) Bezpieczna arytmetyka: zastąp null zerem, aby brak rabatu nie zamieniał całego wyniku na null
    DodajNetto =
        Table.AddColumn(
            DodajCeneKoncowa,
            "CenaPoRabacie",
            each [CenaKoncowa] - ([Rabat] ?? 0),
            type number
        ),

    // 3) Bezpieczne filtrowanie z null: samo `[Wartosc] > 50` dla null zwraca null (a nie false);
    //    `([Wartosc] ?? 0) > 50` daje jawny wynik logical i chroni przed błędami w złożonych warunkach
    Filtrowane =
        Table.SelectRows(
            DodajNetto,
            each ([Wartosc] ?? 0) > 50
        )
in
    Filtrowane
