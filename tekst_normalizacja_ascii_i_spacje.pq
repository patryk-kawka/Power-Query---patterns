// ZASTOSOWANIE: Normalizuje tekst do czystego ASCII — zamienia twarde spacje, redukuje wielokrotne spacje wewnętrzne do pojedynczej spacji i usuwa polskie znaki diakrytyczne (ąęćłńóśźż -> aeclnoszz). Idealne przed łączeniem kluczy tekstowych lub fuzzy joinem.
// WEJŚCIE: tabela z kolumną tekstową [Nazwa] (dopuszcza wartości null).
// FOLDING: NIE — podział, oczyszczanie i mapowanie znaków wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(m) na wiersz, gdzie m = długość tekstu (jeden przebieg po znakach z wyszukiwaniem O(1) w rekordzie).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Słownik mapowania polskich znaków zdefiniowany raz poza 'each'
    MapaPL = [
        #"ą" = "a", #"ć" = "c", #"ę" = "e", #"ł" = "l", #"ń" = "n",
        #"ó" = "o", #"ś" = "s", #"ź" = "z", #"ż" = "z",
        #"Ą" = "A", #"Ć" = "C", #"Ę" = "E", #"Ł" = "L", #"Ń" = "N",
        #"Ó" = "O", #"Ś" = "S", #"Ź" = "Z", #"Ż" = "Z"
    ],

    NormalizujTekst = (tekst as nullable text) as nullable text =>
        if tekst = null then
            null
        else
            let
                // 1) Zamiana twardej spacji (160) na zwykłą i usunięcie znaków sterujących 0–31
                Oczyszczony = Text.Clean(Text.Replace(tekst, Character.FromNumber(160), " ")),

                // 2) Redukcja wielokrotnych spacji wewnętrznych i brzegowych do pojedynczej spacji
                PojedynczeSpacje = Text.Combine(List.Select(Text.Split(Oczyszczony, " "), each _ <> ""), " "),

                // 3) Jednoprzebiegowa zamiana polskich znaków na ASCII (O(1) na znak)
                BezPolskichZnakow =
                    Text.Combine(
                        List.Transform(
                            Text.ToList(PojedynczeSpacje),
                            each Record.FieldOrDefault(MapaPL, _, _)
                        )
                    )
            in
                BezPolskichZnakow,

    Wynik =
        Table.TransformColumns(
            Źródło,
            {{"Nazwa", NormalizujTekst, type text}}
        )
in
    Wynik
