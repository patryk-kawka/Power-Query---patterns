// ZASTOSOWANIE: Odczytuje w locie skompresowany plik CSV (.csv.gz) bez ręcznego rozpakowywania na dysku (działa z dyskiem lokalnym, SharePointem i Web.Contents).
// WEJŚCIE: ścieżka do pliku .csv.gz (lub kolumna binarna [Content] z konektora folderu/SharePoint/Web).
// FOLDING: NIE — dekompresja Gzip i parsowanie CSV wykonują się lokalnie.
// ZŁOŻONOŚĆ: O(n) (strumieniowa dekompresja i odczyt pliku).
// ============================================================

let
    // Dla plików z internetu/SharePoint podmień File.Contents(...) na Web.Contents(...) lub kolumnę [Content]
    PlikBinarny = File.Contents("C:\Dane\dane.csv.gz"),

    // Dla standardowej kompresji Deflate (np. część archiwów .zip/.zlib) zmień na Compression.Deflate
    Rozpakowany = Binary.Decompress(PlikBinarny, Compression.Gzip),

    Csv =
        Csv.Document(
            Rozpakowany,
            [
                Delimiter = ";",
                Encoding = 65001,            // UTF-8
                QuoteStyle = QuoteStyle.Csv  // obsługuje znaki nowej linii wewnątrz pól w cudzysłowach
            ]
        ),

    Naglowki = Table.PromoteHeaders(Csv, [PromoteAllScalars = true])
in
    Naglowki
