// ZASTOSOWANIE: Czyści, normalizuje wielkość liter, usuwa duplikaty i sortuje wartości rozdzielone separatorem wewnątrz pojedynczej komórki (np. "B2B, b2b, , Retail " -> "B2b, Retail").
// WEJŚCIE: tabela z kolumną tekstową [Kategorie sprzedaży] (dopuszcza wartości null).
// FOLDING: NIE — Text.Split / List.Distinct na poziomie komórki wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(m log m) na wiersz, gdzie m = liczba elementów w komórce.
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Wszystkie 6 operacji wykonane w JEDNYM przebiegu Table.TransformColumns (zamiast 6 osobnych kroków)
    Wyczyszczone =
        Table.TransformColumns(
            Źródło,
            {{
                "Kategorie sprzedaży",
                each
                    if _ = null then
                        null
                    else
                        let
                            Podzielone = Text.Split(_, ","),
                            Przyciete = List.Transform(Podzielone, Text.Trim),
                            Niepuste = List.Select(Przyciete, each _ <> ""),
                            Znormalizowane = List.Transform(Niepuste, Text.Proper),  // zamień na Text.Upper, jeśli wolisz np. "B2B" zamiast "B2b"
                            Unikalne = List.Distinct(Znormalizowane),
                            Posortowane = List.Sort(Unikalne, Order.Ascending)
                        in
                            Text.Combine(Posortowane, ", "),
                type text
            }}
        )
in
    Wyczyszczone
