// ZASTOSOWANIE: Grupuje wartości liczbowe w przedziały / koszyki (binning) — o stałej szerokości (np. 0-9, 10-19) lub o niestandardowych granicach.
// WEJŚCIE: kolumna liczbowa [Wiek] (dopuszcza wartości null).
// FOLDING: NIE dla wariantu stałego (konkatenacja tekstu) i dynamicznej listy progów; TAK dla wariantu 2a (klasyczne if-else folduje się do CASE WHEN w SQL/BigQuery).
// ZŁOŻONOŚĆ: O(1) na wiersz (wariant 1); O(k) na wiersz dla k progów (warianty 2a/2b).
// ============================================================

// --- WARIANT 1 (AKTYWNY): Koszyki o STAŁEJ szerokości (np. co 10) ---
let
    Źródło = #"Poprzedni krok",
    Szerokosc = 10,

    DodajKoszyk =
        Table.AddColumn(
            Źródło,
            "Koszyk wieku",
            each
                if [Wiek] = null then
                    null
                else
                    let
                        Start = Number.IntegerDivide([Wiek], Szerokosc) * Szerokosc,
                        Koniec = Start + Szerokosc - 1
                    in
                        Text.From(Start) & "-" & Text.From(Koniec),
            type text
        )
in
    DodajKoszyk

/*
// --- WARIANT 2a: Koszyki o RÓŻNEJ szerokości (kilka przedziałów, if-else — FOLDING: TAK) ---
let
    Źródło = #"Poprzedni krok",

    DodajKoszyk =
        Table.AddColumn(
            Źródło,
            "Koszyk wieku",
            each
                if [Wiek] = null then null
                else if [Wiek] >= 65 then "65+"
                else if [Wiek] >= 45 then "45-64"
                else if [Wiek] >= 30 then "30-44"
                else "<30",
            type text
        )
in
    DodajKoszyk


// --- WARIANT 2b: Koszyki o RÓŻNEJ szerokości sterowane listą progów (bez łańcucha if-else i bez błędu Out-of-Bounds) ---
let
    Źródło = #"Poprzedni krok",

    // Pary {górny_próg_wyłącznie, etykieta}; próg null na końcu łapie wszystkie większe wartości
    Progi =
        List.Buffer({
            {19,   "0-18"},
            {28,   "19-27"},
            {31,   "28-30"},
            {41,   "31-40"},
            {51,   "41-50"},
            {66,   "51-65"},
            {101,  "66-100"},
            {null, "101+"}
        }),

    DodajKoszyk =
        Table.AddColumn(
            Źródło,
            "Koszyk wieku",
            each
                if [Wiek] = null then
                    null
                else if [Wiek] < 0 then
                    "<0"
                else
                    List.First(
                        List.Select(Progi, (p) => p{0} = null or [Wiek] < p{0})
                    ){1},
            type text
        )
in
    DodajKoszyk
*/
