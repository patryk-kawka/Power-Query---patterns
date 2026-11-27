let
    Source = #"Poprzedni krok",

    KeyColumns = Table.ColumnNames(Source),

    Grouped = Table.Group(
        Source,
        KeyColumns,
        {
            {
                "Liczba_wystapien",
                each Table.RowCount(_),
                Int64.Type
            }
        }
    ),

    Merged = Table.NestedJoin(
        Source,
        KeyColumns,
        Grouped,
        KeyColumns,
        "DuplicateData",
        JoinKind.LeftOuter
    ),

    Expanded = Table.ExpandTableColumn(
        Merged,
        "DuplicateData",
        {"Liczba_wystapien"}
    ),

    Result = Table.AddColumn(
        Expanded,
        "Flaga_duplikatu",
        each if [Liczba_wystapien] > 1 then 1 else 0,
        Int64.Type
    )
in
    Result
