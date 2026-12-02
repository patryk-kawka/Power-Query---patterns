// ZASTOSOWANIE: Funkcja wielokrotnego użytku (Custom Function) parsująca "brudne" kwoty/liczby z polskich i mieszanych eksportów — obsługuje waluty ("zł", "PLN"), twarde spacje (160), mieszane separatory ("1.234,56" i "1,234.56") oraz nawiasy księgowe ("(120,50)" -> -120.5).
// WEJŚCIE: pojedyncza wartość tekstowa lub liczbowa (dopuszcza null).
// FOLDING: NIE — funkcje niestandardowe języka M zawsze wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(1) na wywołanie (liniowa względem długości tekstu).
// ============================================================

let
    fn_ParsujLiczbePL = (wartosc as any) as nullable number =>
        if wartosc = null then
            null
        else if Value.Is(wartosc, type number) then
            wartosc
        else
            let
                Oczyszczony = Text.Trim(Text.Clean(Text.Replace(Text.From(wartosc), Character.FromNumber(160), " "))),
                CzyNawiasy = Text.StartsWith(Oczyszczony, "(") and Text.EndsWith(Oczyszczony, ")"),
                CzyUjemna = CzyNawiasy or Text.Contains(Oczyszczony, "-"),

                // Zostawiamy wyłącznie cyfry i separatory (usuwa spacje, waluty, znaki specjalne)
                TylkoZnakiLiczbowe = Text.Select(Oczyszczony, {"0".."9", ",", "."}),

                Znormalizowana =
                    if TylkoZnakiLiczbowe = "" then
                        null
                    else
                        let
                            OstatniPrzecinek = Text.PositionOf(TylkoZnakiLiczbowe, ",", Occurrence.Last),
                            OstatniaKropka   = Text.PositionOf(TylkoZnakiLiczbowe, ".", Occurrence.Last)
                        in
                            if OstatniPrzecinek >= 0 and OstatniaKropka >= 0 then
                                // Oba separatory obecne — ostatni jest separatorem dziesiętnym
                                if OstatniPrzecinek > OstatniaKropka then
                                    Text.Replace(Text.Remove(TylkoZnakiLiczbowe, {"."}), ",", ".")
                                else
                                    Text.Remove(TylkoZnakiLiczbowe, {","})
                            else if OstatniPrzecinek >= 0 then
                                // Tylko przecinki: >1 oznacza separator tysięcy ("1,234,567"), 1 oznacza dziesiętny ("1234,56")
                                if List.Count(Text.PositionOf(TylkoZnakiLiczbowe, ",", Occurrence.All)) > 1 then
                                    Text.Remove(TylkoZnakiLiczbowe, {","})
                                else
                                    Text.Replace(TylkoZnakiLiczbowe, ",", ".")
                            else if OstatniaKropka >= 0 then
                                // Tylko kropki: >1 oznacza separator tysięcy ("1.234.567"), 1 oznacza dziesiętny ("1234.56")
                                if List.Count(Text.PositionOf(TylkoZnakiLiczbowe, ".", Occurrence.All)) > 1 then
                                    Text.Remove(TylkoZnakiLiczbowe, {"."})
                                else
                                    TylkoZnakiLiczbowe
                            else
                                TylkoZnakiLiczbowe,

                Liczba =
                    if Znormalizowana = null then
                        null
                    else
                        try Number.FromText(Znormalizowana, "en-US") otherwise null
            in
                if Liczba = null then null else if CzyUjemna then -Liczba else Liczba
in
    fn_ParsujLiczbePL

/*
// --- PRZYKŁAD UŻYCIA (po zapisaniu zapytania jako fn_ParsujLiczbePL) ---
let
    Źródło = #"Poprzedni krok",

    KwotyLiczbowe =
        Table.TransformColumns(
            Źródło,
            {
                {"KwotaBrutto", fn_ParsujLiczbePL, type number},
                {"Rabat",       fn_ParsujLiczbePL, type number}
            }
        )
in
    KwotyLiczbowe
*/
