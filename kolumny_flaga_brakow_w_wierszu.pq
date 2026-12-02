// ZASTOSOWANIE: Ocenia kompletność każdego wiersza (zlicza komórki null oraz puste/białe znaki), dodaje procent kompletności i flagę 1/0.
// WEJŚCIE: dowolna tabela (domyślnie sprawdzane są wszystkie kolumny).
// FOLDING: NIE — analiza pól rekordu w 'each' wykonuje się lokalnie.
// ZŁOŻONOŚĆ: O(k) na wiersz, gdzie k = liczba sprawdzanych kolumn.
// ============================================================

let
    Źródło = #"Poprzedni krok",
    LiczbaKolumn = Table.ColumnCount(Źródło),

    // Aby sprawdzić tylko WYBRANE kolumny zamiast wszystkich, zamień Record.FieldValues(_) na:
    // Record.FieldValues(Record.SelectFields(_, KolumnyDoSprawdzenia)) z listą KolumnyDoSprawdzenia = List.Buffer({"Kol1", "Kol2"})
    DodajBraki =
        Table.AddColumn(
            Źródło,
            "Liczba_brakow",
            each
                List.Count(
                    List.Select(
                        Record.FieldValues(_),
                        each
                            _ = null
                            or (Value.Is(_, type text) and Text.Trim(_) = "")
                    )
                ),
            Int64.Type
        ),

    DodajKompletnosc =
        Table.AddColumn(
            DodajBraki,
            "Kompletnosc_pct",
            each
                if LiczbaKolumn = 0 then
                    null
                else
                    1 - [Liczba_brakow] / LiczbaKolumn,
            Percentage.Type
        ),

    DodajFlage =
        Table.AddColumn(
            DodajKompletnosc,
            "Flaga_kompletnosci",
            each if [Liczba_brakow] = 0 then 1 else 0,
            Int64.Type
        )
in
    DodajFlage
