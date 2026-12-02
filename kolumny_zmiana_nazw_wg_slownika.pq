// ZASTOSOWANIE: Masowo zmienia nazwy kolumn według zewnętrznego słownika mapowań (bezpiecznie ignorując brakujące kolumny) lub standaryzuje wszystkie nagłówki jedną regułą (snake_case).
// WEJŚCIE: dowolna tabela oraz słownik mapowań {StaraNazwa, NowaNazwa} (lub tabela z kolumnami [Stara], [Nowa]).
// FOLDING: TAK zwykle — Table.RenameColumns / Table.TransformColumnNames to lekkie operacje na metadanych.
// ZŁOŻONOŚĆ: O(k), gdzie k = liczba kolumn tabeli.
// ============================================================

// --- WARIANT 1 (AKTYWNY): Zmiana nazw kolumn według słownika z MissingField.Ignore ---
let
    Źródło = #"Poprzedni krok",

    // Słownik można też podpiąć z osobnego zapytania (np. Excel/CSV): List.Zip({Slownik[Stara], Slownik[Nowa]})
    MapowanieNazw = {
        {"Nr klienta",   "IDKlienta"},
        {"Data dok.",    "DataDokumentu"},
        {"Wartość (zł)", "WartoscPLN"}
    },

    // MissingField.Ignore chroni przed błędem, jeśli którejś kolumny ze słownika chwilowo brakuje w źródle
    ZmienioneNazwy =
        Table.RenameColumns(
            Źródło,
            MapowanieNazw,
            MissingField.Ignore
        )
in
    ZmienioneNazwy

/*
// --- WARIANT 2: Automatyczna standaryzacja WSZYSTKICH nagłówków (trim, małe litery, spacje i myślniki -> "_") ---
let
    Źródło = #"Poprzedni krok",

    StandaryzujNazwe = (nazwa as text) as text =>
        let
            Oczyszczona = Text.Lower(Text.Trim(Text.Clean(nazwa))),
            BezZnakow = Text.Replace(Text.Replace(Text.Replace(Oczyszczona, " ", "_"), "-", "_"), "/", "_")
        in
            BezZnakow,

    Wynik = Table.TransformColumnNames(Źródło, StandaryzujNazwe)
in
    Wynik
*/
