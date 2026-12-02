// ZASTOSOWANIE: Przyspiesza odświeżanie plików z SharePointa przez użycie konektora SharePoint.Contents (nawigacja po folderach) zamiast domyślnego SharePoint.Files (który skanuje wszystkie pliki w całej witrynie).
// WEJŚCIE: główny adres URL witryny SharePoint (bez ścieżki podfolderu).
// FOLDING: N/D — optymalizacja dotyczy sposobu pobierania metadanych folderu z API SharePointa.
// ZŁOŻONOŚĆ: N/D — unika pobierania listy tysięcy niepotrzebnych plików z innych bibliotek i podfolderów.
// ============================================================

let
    // Zamiast wolnego SharePoint.Files(...) użyj SharePoint.Contents(...) na głównym URL witryny:
    Źródło =
        SharePoint.Contents(
            "https://firma.sharepoint.com/sites/nazwa_witryny",
            [ApiVersion = 15]
        ),

    // Nawigacja do docelowego folderu (dostosuj nazwy folderów do swojej struktury SharePoint)
    Dokumenty = Źródło{[Name = "Shared Documents"]}[Content],
    Podfolder = Dokumenty{[Name = "Raporty"]}[Content],

    // Odczyt skoroszytów Excela z kolumny [Content]:
    // 2. argument (true) = useHeaders (promuj nagłówki), 3. argument (true) = delayTypes (szybszy odczyt, nie wykrywa typów w locie)
    RozpakowaneSkoroszyty =
        Table.AddColumn(
            Podfolder,
            "Skoroszyt",
            each Excel.Workbook([Content], true, true)
        )
in
    RozpakowaneSkoroszyty
