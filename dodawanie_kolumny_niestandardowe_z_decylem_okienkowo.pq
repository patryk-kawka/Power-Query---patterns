let
    Source = #"Poprzedni krok",

    Grouped = Table.Group(
        Source,
        {"Makroregion"},
        {
            {
                "Dane",
                (t) =>
                    let
                        Sorted = Table.Sort(
                            t,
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
                                if [Sprzedaż] = null then null
                                else Number.IntegerDivide(
                                    [Index] * 10,
                                    RowCount
                                ) + 1,
                            Int64.Type
                        ),

                        RemoveIndex = Table.RemoveColumns(
                            AddDecile,
                            {"Index"}
                        )
                    in
                        RemoveIndex
            }
        }
    ),

    Result = Table.Combine(Grouped[Dane])
in
    Result
