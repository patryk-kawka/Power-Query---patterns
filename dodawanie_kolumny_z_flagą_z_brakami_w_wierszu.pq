let
    Source = #"Poprzedni krok",

    Columns = Table.ColumnNames(Source),

    ColumnCount = List.Count(Columns),

    AddMissing = Table.AddColumn(
        Source,
        "Liczba_brakow",
        each
            List.Count(
                List.Select(
                    Record.FieldValues(
                        Record.SelectFields(_, Columns)
                    ),
                    each
                        _ = null or
                        (Value.Is(_, type text) and Text.Trim(_) = "")
                )
            ),
        Int64.Type
    ),

    AddCompleteness = Table.AddColumn(
        AddMissing,
        "Kompletnosc_pct",
        each
            if ColumnCount = 0 then null
            else 1 - [Liczba_brakow] / ColumnCount,
        Percentage.Type
    ),

    AddFlag = Table.AddColumn(
        AddCompleteness,
        "Flaga_kompletnosci",
        each if [Liczba_brakow] = 0 then 1 else 0,
        Int64.Type
    )
in
    AddFlag
