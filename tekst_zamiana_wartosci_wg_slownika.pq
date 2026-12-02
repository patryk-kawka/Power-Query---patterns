// ZASTOSOWANIE: Masowo zamienia wiele wartości w kolumnie według słownika mapowań (zamiast łańcucha wielu kroków Table.ReplaceValue). Zawiera 3 warianty: mały słownik (listy), słownik klucz=wartość (Record) i duży słownik (Join).
// WEJŚCIE: tabela z kolumną tekstową [NazwaKolumny] (dopuszcza wartości null).
// FOLDING: NIE dla Szablonu 1 i 2; CZĘŚCIOWO/TAK dla Szablonu 3 (gdy TabelaMapowan to zapytanie z tej samej bazy SQL/BigQuery).
// ZŁOŻONOŚĆ: Szablon 1: O(k) na wiersz; Szablon 2: O(1) na wiersz (hash lookup Record.FieldOrDefault); Szablon 3: O(n) / O(n log n) join.
// ============================================================

// --- SZABLON 1 (AKTYWNY): Dwie równoległe listy — szybki i uniwersalny (do ~20 mapowań, dowolne klucze ze spacjami) ---
let
    Źródło = #"Poprzedni krok",
    StareWartosci = List.Buffer({"wartość_1", "wartość_2", "wartość_3"}),
    NoweWartosci  = List.Buffer({"nowa_1",    "nowa_2",    "nowa_3"}),

    Wynik =
        Table.TransformColumns(
            Źródło,
            {{
                "NazwaKolumny",
                each
                    let
                        idx = List.PositionOf(StareWartosci, _)
                    in
                        if idx = -1 then _ else NoweWartosci{idx},
                type text
            }}
        )
in
    Wynik

/*
// --- SZABLON 2: Rekord (klucz = wartość) — najszybszy lokalnie O(1) dzięki Record.FieldOrDefault ---
// Uwaga: klucze ze spacjami lub znakami specjalnymi wymagają zapisu #"klucz ze spacją" = "nowa"
let
    Źródło = #"Poprzedni krok",
    Slownik = [
        wartość_1 = "nowa_1",
        wartość_2 = "nowa_2",
        wartość_3 = "nowa_3"
    ],

    Wynik =
        Table.TransformColumns(
            Źródło,
            {{
                "NazwaKolumny",
                each if _ = null then null else Record.FieldOrDefault(Slownik, _, _),
                type text
            }}
        )
in
    Wynik


// --- SZABLON 3: Join z tabelą mapowań — dla dużych słowników lub zewnętrznego "single source of truth" (Excel/SQL) ---
let
    Źródło = #"Poprzedni krok",

    TabelaMapowan =
        Table.FromRows(
            {
                {"wartość_1", "nowa_1"},
                {"wartość_2", "nowa_2"},
                {"wartość_3", "nowa_3"}
            },
            {"Stara", "Nowa"}
        ),

    Merge =
        Table.NestedJoin(
            Źródło,        {"NazwaKolumny"},
            TabelaMapowan, {"Stara"},
            "_map",
            JoinKind.LeftOuter
        ),

    Rozwin = Table.ExpandTableColumn(Merge, "_map", {"Nowa"}),

    // Zachowuje oryginalną wartość, gdy brak dopasowania w słowniku (używamy Table.AddColumn, bo w Table.TransformColumns nie ma dostępu do innych kolumn!)
    DodajWynik =
        Table.AddColumn(
            Rozwin,
            "_NowaWartosc",
            each [Nowa] ?? [NazwaKolumny],
            type text
        ),

    UsunPomocnicze = Table.RemoveColumns(DodajWynik, {"NazwaKolumny", "Nowa"}),
    Wynik = Table.RenameColumns(UsunPomocnicze, {{"_NowaWartosc", "NazwaKolumny"}})
in
    Wynik
*/
