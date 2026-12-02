// ZASTOSOWANIE: Pobiera wszystkie strony danych z REST API ze stronicowaniem (paginacją) za pomocą List.Generate, w sposób w pełni zgodny z automatycznym odświeżaniem w Power BI Service.
// WEJŚCIE: adres bazowy API, ścieżka względna oraz opcjonalny parametr ApiToken.
// FOLDING: N/D — zapytania HTTP do REST API wykonują się po stronie klienta/bramy.
// ZŁOŻONOŚĆ: O(p) wywołań HTTP, gdzie p = liczba stron (z bezpiecznym limitem MaxStron chroniącym przed nieskończoną pętlą).
// UWAGI: ZAWSZE podawaj stały bazowy URL jako 1. argument Web.Contents, a zmienne fragmenty w [RelativePath = ..., Query = ...] — konkatenacja URL w stringu powoduje błąd "Dynamic Data Source" w Power BI Service!
// ============================================================

// --- WARIANT 1 (AKTYWNY): Paginacja numerem strony (?page=1, 2, 3...) do pierwszej pustej strony ---
let
    MaxStron = 100,

    PobierzStrone = (numerStrony as number) as list =>
        let
            Odpowiedz =
                Web.Contents(
                    "https://api.przyklad.pl",
                    [
                        RelativePath = "v1/zamowienia",
                        Query = [
                            page  = Text.From(numerStrony),
                            limit = "100"
                        ],
                        Headers = [
                            Authorization = "Bearer " & ApiToken,
                            Accept        = "application/json"
                        ]
                    ]
                ),
            Json = Json.Document(Odpowiedz),
            // Dostosuj pole poniżej do struktury odpowiedzi API (np. Json[items], Json[data] lub samo Json, jeśli zwraca od razu listę)
            Elementy = Json[data]? ?? {}
        in
            Elementy,

    WszystkieStrony =
        List.Generate(
            () => [strona = 1, dane = PobierzStrone(1)],
            each [strona] <= MaxStron and not List.IsEmpty([dane]),
            each [strona = [strona] + 1, dane = PobierzStrone([strona] + 1)],
            each [dane]
        ),

    ListaRekordow = List.Combine(WszystkieStrony),
    Wynik = Table.FromRecords(ListaRekordow)
in
    Wynik

/*
// --- WARIANT 2: Paginacja tokenem / kursorem (nextCursor zwracany przez API) ---
let
    MaxStron = 100,

    PobierzStrone = (kursor as nullable text) as record =>
        let
            ParametryQuery =
                if kursor = null then
                    [limit = "100"]
                else
                    [limit = "100", cursor = kursor],
            Odpowiedz =
                Web.Contents(
                    "https://api.przyklad.pl",
                    [
                        RelativePath = "v1/zamowienia",
                        Query = ParametryQuery,
                        Headers = [Authorization = "Bearer " & ApiToken]
                    ]
                ),
            Json = Json.Document(Odpowiedz)
        in
            [
                dane   = Json[data]? ?? {},
                nastepny = Json[nextCursor]?
            ],

    WszystkieStrony =
        List.Generate(
            () => [nr = 1, wynik = PobierzStrone(null), koniec = false],
            each not [koniec] and [nr] <= MaxStron,
            each
                if [wynik][nastepny] = null then
                    [nr = [nr] + 1, wynik = [dane = {}, nastepny = null], koniec = true]
                else
                    [nr = [nr] + 1, wynik = PobierzStrone([wynik][nastepny]), koniec = false],
            each [wynik][dane]
        ),

    Wynik = Table.FromRecords(List.Combine(WszystkieStrony))
in
    Wynik
*/
