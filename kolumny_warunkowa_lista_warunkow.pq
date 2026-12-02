// ZASTOSOWANIE: Czytelniejsza składniowo alternatywa dla długiego łańcucha if...else if przy przypisywaniu wartości na podstawie wielu warunków (dla przetwarzania lokalnego w M).
// WEJŚCIE: tabela z kolumną do testowania [Kolumna].
// FOLDING: NIE — List.PositionOf wewnątrz 'each' przerywa Query Folding (jeśli źródłem jest duża baza SQL/BigQuery, użyj standardowego if...else if, które folduje się do CASE WHEN).
// ZŁOŻONOŚĆ: O(k) na wiersz, gdzie k = liczba warunków (wygrywa pierwszy spełniony warunek).
// ============================================================

let
    Źródło = #"Poprzedni krok",

    // Lista wyników zdefiniowana raz poza 'each' (ta sama kolejność co lista Warunki poniżej)
    Wyniki = List.Buffer({0.1, 0.2}),

    DodajKolumne =
        Table.AddColumn(
            Źródło,
            "NowaKolumna",
            each
                let
                    Warunki = {
                        [Kolumna] > 0 and [Kolumna] < 500,
                        [Kolumna] >= 500 and [Kolumna] < 1000
                    },
                    Pozycja = List.PositionOf(Warunki, true)
                in
                    // Zabezpieczenie przed brakiem dopasowania (List.PositionOf zwraca -1)
                    if Pozycja = -1 then null else Wyniki{Pozycja},
            type number
        )
in
    DodajKolumne
