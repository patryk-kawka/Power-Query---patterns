// ZASTOSOWANIE: Zamienia tekstowy klucz miesiąca w formacie "RRRR/MM" (np. "2026/03") na pełną datę pierwszego dnia miesiąca.
// WEJŚCIE: kolumna tekstowa [#"rok/mc"] w formacie "RRRR/MM" (dopuszcza wartości null).
// FOLDING: NIE — parsowanie tekstu i konstrukcja #date() wewnątrz 'each' wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(1) na wiersz.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    DodajDate =
        Table.AddColumn(
            Źródło,
            "Data",
            each
                if [#"rok/mc"] = null then
                    null
                else
                    let
                        Czesci = Text.Split(Text.Trim([#"rok/mc"]), "/")
                    in
                        #date(
                            Number.FromText(Czesci{0}),
                            Number.FromText(Czesci{1}),
                            1  // dzień miesiąca; zmień, jeśli potrzebujesz innego niż 1
                        ),
            type date
        )
in
    DodajDate
