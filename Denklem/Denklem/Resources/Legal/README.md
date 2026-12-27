# Legal Documents (Bundled PDFs)

PDFs placed here are bundled into the app and displayed in-app via `PDFKit`.
Xcode synchronized folders pick them up automatically — no manual project edit needed.

## Required files

| Filename | Used by | Description |
| --- | --- | --- |
| `consumer_dispute_opinion.pdf` | `LegalPDF.consumerDisputeOpinion` | T.C. Adalet Bakanlığı Arabuluculuk Daire Başkanlığı görüş yazısı. Tüketici uyuşmazlığında, tüketicinin serbest iradesiyle arabuluculuk ücretini ödeyebileceği yönünde görüş bildiren resmi yazı. |
| `tenancy_fee_article.pdf` | `LegalPDF.tenancyFeeArticle` | Abdülhamit Yılmaz, "2024 Yılı Arabuluculuk Asgari Ücret Tarifesinin Beraberinde Getirdiği Yeniliklerin Değerlendirilmesi", İnönü Üniversitesi Hukuk Fakültesi Dergisi 15(1), 2024, s. 101-115, [doi.org/10.21492/inuhfd.1432170](https://doi.org/10.21492/inuhfd.1432170). Unchanged copy, license [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/): name the author, no commercial use. |

## Adding a new PDF

1. Drop the file into this folder (exact filename matters — referenced from code).
2. Build the app. If the PDF doesn't appear in the bundle, check Xcode's File Inspector → "Target Membership" and tick the Denklem target.
3. Add it to `LegalPDF` in `Views/Components/Common/LegalPDFSheet.swift`; `LegalPDFSheet` shows it.
4. Check the license of the document first, and write it into the table above.

## Notes

- Keep filenames lowercase with underscores. They are matched case-sensitively at runtime on iOS.
- For very large PDFs (>5 MB), consider compressing — they ship in every app install.
