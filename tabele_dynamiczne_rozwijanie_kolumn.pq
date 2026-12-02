// ZASTOSOWANIE: Dynamicznie rozwija kolumnę zagnieżdżonych tabel (lub rekordów) bez sztywnego wpisywania nazw kolumn — nowe kolumny pojawiające się w plikach ze SharePointa/Excela/API zostaną uwzględnione automatycznie.
// WEJŚCIE: tabela z kolumną typu table o nazwie [Dane] (w Wariancie 2: kolumna typu record).
// FOLDING: NIE — dynamiczna inspekcja nazw kolumn z zawartości tabeli wymaga ich odczytu lokalnie.
// ZŁOŻONOŚĆ: O(m * k), gdzie m = liczba zagnieżdżonych tabel/rekordów, k = liczba kolumn.
// ============================================================

// --- WARIANT 1 (AKTYWNY): Dynamiczne rozwijanie kolumny z tabelami (Table.ExpandTableColumn) ---
let
    Źródło = #"Poprzedni krok",
    KolumnaDoRozwiniecia = "Dane",

    // Zbiera pełną unię nazw kolumn ze wszystkich niepustych podtabel w kolumnie [Dane]
    NazwyKolumnDoRozwiniecia =
        List.Union(
            List.Transform(
                Table.Column(Źródło, KolumnaDoRozwiniecia),
                each if Value.Is(_, type table) then Table.ColumnNames(_) else {}
            )
        ),

    // Dodanie prefiksu chroni przed kolizją nazw z kolumnami już istniejącymi w Źródło (usuń 4. argument, jeśli wolisz oryginalne nazwy)
    PrefiksowaneNazwy =
        List.Transform(NazwyKolumnDoRozwiniecia, each KolumnaDoRozwiniecia & "." & _),

    Rozwiniete =
        Table.ExpandTableColumn(
            Źródło,
            KolumnaDoRozwiniecia,
            NazwyKolumnDoRozwiniecia,
            PrefiksowaneNazwy
        )
in
    Rozwiniete

/*
// --- WARIANT 2: Dynamiczne rozwijanie kolumny z rekordami (np. po parsowaniu JSON z REST API) ---
let
    Źródło = #"Poprzedni krok",
    KolumnaDoRozwiniecia = "RekordJSON",

    NazwyPol =
        List.Union(
            List.Transform(
                Table.Column(Źródło, KolumnaDoRozwiniecia),
                each if Value.Is(_, type record) then Record.FieldNames(_) else {}
            )
        ),

    Rozwiniete =
        Table.ExpandRecordColumn(
            Źródło,
            KolumnaDoRozwiniecia,
            NazwyPol
        )
in
    Rozwiniete
*/
