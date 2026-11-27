let
    Source = #"Poprzedni krok",

    Sorted = Table.Sort(
        Source,
        {{"Sprzedaż", Order.Ascending}}
    ),

    Indexed = Table.AddIndexColumn(
        Sorted,
        "Index",
        0,
        1,
        Int64.Type
    ),

    RowCount = Table.RowCount(Indexed),

    AddDecile = Table.AddColumn(
        Indexed,
        "Decyl",
        each
            Number.IntegerDivide([Index] * 10, RowCount) + 1,
        Int64.Type
    ),

    Result = Table.RemoveColumns(
        AddDecile,
        {"Index"}
    )
in
    Result
