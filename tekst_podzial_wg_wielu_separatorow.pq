// ZASTOSOWANIE: Dzieli kolumnę tekstową lub wyciąga fragment przed/po pierwszym napotkanym ograniczniku, gdy dane mogą zawierać kilka różnych separatorów (np. " - ", " / ", " | ").
// WEJŚCIE: tabela z kolumną tekstową [Dane] (dopuszcza wartości null).
// FOLDING: NIE — podział po liście wielu ograniczników wykonuje się lokalnie.
// ZŁOŻONOŚĆ: O(d) na wiersz, gdzie d = liczba możliwych separatorów.
// ============================================================

// --- WARIANT 1 (AKTYWNY): Podział kolumny na kilka nowych kolumn według dowolnego z listy separatorów ---
let
    Źródło = #"Poprzedni krok",
    Ograniczniki = {" - ", " / ", " | "},

    Podzielone =
        Table.SplitColumn(
            Źródło,
            "Dane",
            Splitter.SplitTextByAnyDelimiter(Ograniczniki, QuoteStyle.Csv),
            {"Czesc1", "Czesc2"}
        )
in
    Podzielone

/*
// --- WARIANT 2: Tekst PRZED pierwszym występującym ogranicznikiem (zwięzły i optymalny dzięki Splitter.SplitTextByAnyDelimiter) ---
let
    Źródło = #"Poprzedni krok",
    Podziel = Splitter.SplitTextByAnyDelimiter({" - ", " / ", " | "}, QuoteStyle.None),

    DodajPrzed =
        Table.AddColumn(
            Źródło,
            "PrzedOgranicznikiem",
            each if [Dane] = null then null else Podziel([Dane]){0},
            type text
        )
in
    DodajPrzed


// --- WARIANT 3: Tekst PO pierwszym występującym ograniczniku (zachowuje ewentualne kolejne separatory w reszcie tekstu) ---
let
    Źródło = #"Poprzedni krok",
    Ograniczniki = List.Buffer({" - ", " / ", " | "}),

    DodajPo =
        Table.AddColumn(
            Źródło,
            "PoOgraniczniku",
            each
                if [Dane] = null then
                    null
                else
                    let
                        Wartosc = [Dane],
                        Pozycje = List.Transform(Ograniczniki, (sep) => Text.PositionOf(Wartosc, sep, Occurrence.First)),
                        Poprawne = List.Select(Pozycje, each _ >= 0),
                        MinPoz = if List.IsEmpty(Poprawne) then -1 else List.Min(Poprawne),
                        Dopasowany =
                            if MinPoz = -1 then
                                null
                            else
                                Ograniczniki{List.PositionOf(Pozycje, MinPoz)}
                    in
                        if MinPoz = -1 then
                            null
                        else
                            Text.Range(Wartosc, MinPoz + Text.Length(Dopasowany)),
            type text
        )
in
    DodajPo
*/
