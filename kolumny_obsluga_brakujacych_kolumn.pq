// ZASTOSOWANIE: Zabezpiecza zapytanie przed błędem odświeżania, gdy ze źródła zniknie któraś z oczekiwanych kolumn (np. niestabilny eksport CSV/Excel).
// WEJŚCIE: dowolna tabela, z której wybierane są kolumny {"Produkt", "Cena"}.
// FOLDING: TAK zwykle (gdy wszystkie kolumny istnieją; dla brakujących kolumn z UseNull zależy od konektora).
// ZŁOŻONOŚĆ: O(1) (operacja na schemacie kolumn).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    WybraneKolumny =
        Table.SelectColumns(
            Źródło,
            {"Produkt", "Cena"},
            MissingField.UseNull
            // Opcje 3. argumentu (działają też w Table.RemoveColumns, Table.RenameColumns, Table.TransformColumnTypes):
            // - MissingField.UseNull — brakującą kolumnę tworzy i wypełnia wartościami null (najbezpieczniejsze dla raportów)
            // - MissingField.Ignore  — pomija brakującą kolumnę (uwaga: późniejsze odwołania po nazwie wyrzucą błąd)
            // - MissingField.Error   — wartość domyślna; zatrzymuje odświeżanie błędem (dobre, gdy brak kolumny ma być alarmem)
        )
in
    WybraneKolumny
