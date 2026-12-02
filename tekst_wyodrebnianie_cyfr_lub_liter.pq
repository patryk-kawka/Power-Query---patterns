// ZASTOSOWANIE: Wyodrębnia z tekstu wyłącznie wskazane znaki (np. same cyfry lub litery przez Text.Select) albo usuwa niechciane znaki (np. znaki interpunkcyjne lub formatowanie telefonów przez Text.Remove).
// WEJŚCIE: tabela z kolumną tekstową [id_zamówienia] (dopuszcza wartości null).
// FOLDING: NIE — Text.Select i Text.Remove wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(1) na wiersz (liniowa względem długości tekstu).
// UWAGI: Text.Select jest wrażliwe na wielkość liter, a zakres {"a".."z"} NIE obejmuje polskich znaków (ą, ć, ę, ł, ń, ó, ś, ź, ż) — trzeba je dopisać jawnie.
// ============================================================

// --- WARIANT 1 (AKTYWNY): Wyodrębnienie samych cyfr w miejscu (Table.TransformColumns) ---
let
    Źródło = #"Poprzedni krok",

    TylkoCyfry =
        Table.TransformColumns(
            Źródło,
            {{
                "id_zamówienia",
                each if _ = null then null else Text.Select(_, {"0".."9"}),
                type text
            }}
        )
in
    TylkoCyfry

/*
// --- WARIANT 2: Wyodrębnienie cyfr jako NOWA kolumna ---
let
    Źródło = #"Poprzedni krok",

    DodajCyfry =
        Table.AddColumn(
            Źródło,
            "tylko_cyfry",
            each if [id_zamówienia] = null then null else Text.Select([id_zamówienia], {"0".."9"}),
            type text
        )
in
    DodajCyfry


// --- WARIANT 3: Wyodrębnienie samych liter (ŁĄCZNIE z polskimi znakami i spacją) ---
let
    Źródło = #"Poprzedni krok",
    PolskieLitery = List.Buffer({"a".."z"} & {"A".."Z"} & Text.ToList("ąćęłńóśźżĄĆĘŁŃÓŚŹŻ ")),

    TylkoLitery =
        Table.TransformColumns(
            Źródło,
            {{"Nazwa", each if _ = null then null else Text.Select(_, PolskieLitery), type text}}
        )
in
    TylkoLitery


// --- WARIANT 4: Text.Remove — usuwanie niepożądanych znaków (telefony / interpunkcja) ---
let
    Źródło = #"Poprzedni krok",

    // a) Czyszczenie numerów telefonów (spacje, myślniki, nawiasy, plus)
    CzystyTelefon =
        Table.TransformColumns(
            Źródło,
            {{"Telefon", each if _ = null then null else Text.Remove(_, {" ", "-", "(", ")", "+"}), type text}}
        ),

    // b) Usuwanie znaków interpunkcyjnych (cztery cudzysłowy """" oznaczają znak ")
    BezInterpunkcji =
        Table.TransformColumns(
            CzystyTelefon,
            {{"Opinia", each if _ = null then null else Text.Remove(_, {".", ",", "!", "?", ";", ":", "-", """"}), type text}}
        )
in
    BezInterpunkcji
*/
