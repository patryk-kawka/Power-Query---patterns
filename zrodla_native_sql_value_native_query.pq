// ZASTOSOWANIE: Wysyła własne, sparametryzowane zapytanie SQL bezpośrednio do silnika bazodanowego (SQL Server / BigQuery) z zachowaniem Query Folding dla kolejnych kroków M.
// WEJŚCIE: aktywne połączenie do SQL Server lub BigQuery oraz uprawnienia do zapytań natywnych.
// FOLDING: TAK — całe zapytanie wykonuje się po stronie serwera; opcja [EnableFolding = true] pozwala dodatkowo foldować kroki dodane PO tym zapytaniu.
// ZŁOŻONOŚĆ: Zależna wyłącznie od planu wykonania i indeksów po stronie bazy danych.
// UWAGI: Przy [EnableFolding = true] Power Query owija Twój SQL w podzapytanie `SELECT ... FROM (<SQL>)`:
//        - w SQL Server zapytanie NIE może kończyć się średnikiem `;`, zawierać CTE (`WITH ...`) ani `ORDER BY` (bez `TOP`),
//        - w BigQuery łączenie parametrów `@param` z `EnableFolding = true` bywa ograniczone przez konektor (sprawdź "View Native Query").
// ============================================================

// --- WARIANT 1 (AKTYWNY): SQL Server z bezpiecznymi parametrami (bez konkatenacji stringów = ochrona przed SQL injection) ---
let
    Źródło = Sql.Database("nazwa_serwera", "nazwa_bazy"),

    Wynik =
        Value.NativeQuery(
            Źródło,
            "
            SELECT
                o.OddzialID,
                o.Nazwa,
                SUM(f.Sprzedaz) AS SumaSprzedazy,
                COUNT(*) AS LiczbaTransakcji
            FROM dbo.Fakty f
            JOIN dbo.Oddzialy o ON o.OddzialID = f.OddzialID
            WHERE f.Data >= @DataOd
              AND f.Data <  @DataDo
            GROUP BY o.OddzialID, o.Nazwa
            ",
            [
                DataOd = #date(2026, 1, 1),
                DataDo = #date(2026, 2, 1)
            ],
            [EnableFolding = true]
        )
in
    Wynik

/*
// --- WARIANT 2: Google BigQuery (Standard SQL — pełna ścieżka tabeli w backtickach `projekt.dataset.tabela`) ---
let
    Źródło = GoogleBigQuery.Database([BillingProject = "nazwa-projektu-gcp"]),

    Wynik =
        Value.NativeQuery(
            Źródło,
            "
            SELECT
                oddzial_id,
                nazwa,
                SUM(sprzedaz) AS suma_sprzedazy,
                COUNT(*) AS liczba_transakcji
            FROM `nazwa-projektu-gcp.zbior_danych.fakty` AS f
            JOIN `nazwa-projektu-gcp.zbior_danych.oddzialy` AS o
                ON o.oddzial_id = f.oddzial_id
            WHERE f.data >= @data_od
              AND f.data <  @data_do
            GROUP BY oddzial_id, nazwa
            ",
            [
                data_od = #date(2026, 1, 1),
                data_do = #date(2026, 2, 1)
            ],
            [EnableFolding = true]
        )
in
    Wynik


// --- WARIANT 3: Dynamiczne parametry Power Query (parametry DataPoczatkowa, DataKoncowa typu Date) ---
let
    Źródło = Sql.Database("nazwa_serwera", "nazwa_bazy"),

    Wynik =
        Value.NativeQuery(
            Źródło,
            "SELECT * FROM dbo.Fakty WHERE Data >= @DataOd AND Data < @DataDo",
            [
                DataOd = DataPoczatkowa,
                DataDo = DataKoncowa
            ],
            [EnableFolding = true]
        )
in
    Wynik
*/
