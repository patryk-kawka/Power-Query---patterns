// ZASTOSOWANIE: Duplikuje dowolną liczbę wskazanych kolumn w jednym kroku za pomocą List.Accumulate (zamiast wielu ręcznych kroków Table.DuplicateColumn).
// WEJŚCIE: tabela zawierająca wszystkie kolumny wymienione na liście KolumnyDoDuplikacji.
// FOLDING: NIE — List.Accumulate budujący tabelę jako stan wykonuje się lokalnie.
// ZŁOŻONOŚĆ: O(k) kroków metadanych (k = liczba duplikowanych kolumn).
// ============================================================

let
    Źródło = #"Poprzedni krok",
    KolumnyDoDuplikacji = {"Kolumna1", "Kolumna2", "Kolumna3"},

    // state = tabela po poprzednich iteracjach; current = kolejna nazwa kolumny z listy
    Zduplikowane =
        List.Accumulate(
            KolumnyDoDuplikacji,
            Źródło,
            (state as table, current as text) =>
                Table.DuplicateColumn(state, current, current & " - Kopia")
        )
in
    Zduplikowane
