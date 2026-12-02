// ZASTOSOWANIE: Funkcja wielokrotnego użytku (Custom Function) wyliczająca standaryzację Z-Score = (x - średnia) / odchylenie_standardowe oraz flagę wartości odstającej (outliera) — działa zarówno dla całej tabeli, jak i okienkowo wewnątrz wskazanych grup.
// WEJŚCIE: tabela, nazwa kolumny liczbowej (text), opcjonalna lista kolumn grupujących (null = cała tabela) oraz opcjonalny próg outliera (domyślnie 3.0).
// FOLDING: NIE — wyznaczanie odchylenia standardowego w M wykonuje się lokalnie.
// ZŁOŻONOŚĆ: O(n) (pojedynczy przebieg na tabelę lub na grupę).
// UWAGI: Używa odchylenia z próby List.StandardDeviation (n - 1, jak STDEV.S w Excelu). Dla grup 1-elementowych, stałych wartości (STD = 0) lub null zwraca ZScore = null zamiast błędu dzielenia przez 0.
// ============================================================

let
    fn_DodajZScore = (
        tabela as table,
        nazwaKolumny as text,
        optional kolumnyGrupujace as nullable list,
        optional progOutliera as nullable number
    ) as table =>
        let
            Prog = progOutliera ?? 3,

            ObliczNaTabeli = (t as table) as table =>
                let
                    Wartosci = List.Buffer(Table.Column(t, nazwaKolumny)),
                    Srednia = List.Average(Wartosci),
                    Odchylenie = List.StandardDeviation(Wartosci),

                    ZZScore =
                        Table.AddColumn(
                            t,
                            "ZScore",
                            each
                                let
                                    x = Record.Field(_, nazwaKolumny)
                                in
                                    if x = null or Srednia = null or Odchylenie = null or Odchylenie = 0 then
                                        null
                                    else
                                        (x - Srednia) / Odchylenie,
                            type number
                        ),

                    ZFlaga =
                        Table.AddColumn(
                            ZZScore,
                            "CzyOutlier",
                            each
                                if [ZScore] = null then
                                    false
                                else
                                    Number.Abs([ZScore]) >= Prog,
                            type logical
                        )
                in
                    ZFlaga
        in
            if kolumnyGrupujace = null or List.IsEmpty(kolumnyGrupujace) or Table.IsEmpty(tabela) then
                ObliczNaTabeli(tabela)
            else
                let
                    Grupowanie =
                        Table.Group(
                            tabela,
                            kolumnyGrupujace,
                            {{"_Dane", each ObliczNaTabeli(_), type table}}
                        )
                in
                    Table.Combine(Grupowanie[_Dane])
in
    fn_DodajZScore

/*
// --- PRZYKŁAD UŻYCIA (po zapisaniu zapytania jako fn_DodajZScore) ---
let
    Źródło = #"Poprzedni krok",

    // 1) Z-Score globalny dla całej tabeli (domyślny próg outliera = 3)
    ZScoreGlobalny = fn_DodajZScore(Źródło, "Sprzedaż"),

    // 2) Z-Score okienkowy wewnątrz każdej grupy (np. per Oddział i Kategoria) z progiem 2.5
    ZScoreWGrupie = fn_DodajZScore(Źródło, "Sprzedaż", {"Oddział", "Kategoria"}, 2.5)
in
    ZScoreWGrupie
*/
