//
//  ShareTextTests.swift
//  DenklemTests
//
//  Created by ozkan on 27.11.2026.
//
//  Share button of result screens:
//  the shared file has an ASCII, date-based name and the text carries the on-screen values.
//

import XCTest
@testable import Denklem

final class ShareTextTests: XCTestCase {

    func testShareTextFile_asciiDateBasedName() throws {
        let url = ShareTextFile.url(for: "Denklem ğüşıöç", name: "Denklem_SerialDisputes")
        let name = url.lastPathComponent

        XCTAssertNotNil(name.range(of: #"^Denklem_SerialDisputes_\d{4}_\d{2}_\d{2}\.txt$"#, options: .regularExpression), name)
        XCTAssertTrue(name.allSatisfy(\.isASCII), name)
        XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), "Denklem ğüşıöç")
    }

    func testSerialDisputesShareText() {
        let result = SerialDisputesCalculator.calculate(disputeType: .commercial, fileCount: 10, tariffYear: .year2026)
        let text = result.shareText

        XCTAssertTrue(text.contains(result.formattedTotalFee), text)
        XCTAssertTrue(text.contains(result.formattedFeePerFile), text)
        XCTAssertTrue(text.contains("\(LocalizationKeys.SerialDisputes.fileCountLabel.localized): 10"), text)
        XCTAssertTrue(text.contains("2026"), text)
        XCTAssertTrue(text.hasSuffix(LocalizationKeys.General.calculatedWithDenklem.localized), text)
    }

    func testReinstatementShareText_agreedAndNotAgreed() {
        let agreed = ReinstatementCalculator.calculate(input: ReinstatementInput(
            agreementStatus: .agreed, tariffYear: .year2026, partyCount: 2,
            nonReinstatementCompensation: 100_000, idlePeriodWage: 60_000, otherRights: nil))
        XCTAssertTrue(agreed.shareText.contains(agreed.formattedTotalFee), agreed.shareText)
        XCTAssertTrue(agreed.shareText.contains(LocalizationKeys.Reinstatement.totalAmount.localized), agreed.shareText)

        let notAgreed = ReinstatementCalculator.calculate(input: ReinstatementInput(
            agreementStatus: .notAgreed, tariffYear: .year2026, partyCount: 2,
            nonReinstatementCompensation: nil, idlePeriodWage: nil, otherRights: nil))
        XCTAssertTrue(notAgreed.shareText.contains(notAgreed.formattedTotalFee), notAgreed.shareText)
        XCTAssertTrue(notAgreed.shareText.contains(LocalizationKeys.Reinstatement.noAgreementWarning.localized),
                      notAgreed.shareText)
    }

    /// With an agreement the fee comes from the Second Part (Law 7036 Art. 3/13), without one from the First Part (Art. 3/14)
    func testReinstatementNamesTheRightPartOfTheTariff() throws {
        let expected = [
            "tr": ("Tarife İkinci Kısım", "Tarife Birinci Kısım", "İş Mahkemeleri Kanunu m.3/14"),
            "en": ("Tariff Second Part", "Tariff First Part", "Labor Courts Law Art. 3/14"),
            "sv": ("Tariffens andra del", "Tariffens första del", "3/14")
        ]
        for (language, texts) in expected {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            func text(_ key: String) -> String { bundle.localizedString(forKey: key, value: nil, table: nil) }
            XCTAssertEqual(text(LocalizationKeys.Reinstatement.tariffSection), texts.0)
            XCTAssertEqual(text(LocalizationKeys.Reinstatement.tariffSectionNoAgreement), texts.1)
            XCTAssertTrue(text(LocalizationKeys.Reinstatement.legalNoAgreementArticle).contains(texts.2), language)
            // Paragraph 13 has no subparagraph 2
            XCTAssertTrue(text(LocalizationKeys.Reinstatement.legalAgreementArticle).hasSuffix("3/13"), language)
        }

        let agreed = ReinstatementCalculator.calculateAgreed(
            tariffYear: .year2026, partyCount: 2, nonReinstatementCompensation: 100_000, idlePeriodWage: 60_000)
        XCTAssertTrue(agreed.fullLegalReference.contains(LocalizationKeys.Reinstatement.tariffSection.localized))

        let notAgreed = ReinstatementCalculator.calculateNotAgreed(tariffYear: .year2026, partyCount: 2)
        XCTAssertTrue(notAgreed.fullLegalReference.contains(LocalizationKeys.Reinstatement.tariffSectionNoAgreement.localized))
        XCTAssertTrue(notAgreed.shareText.contains(notAgreed.fullLegalReference))
    }

    /// Who pays the two hours is said only when there is no agreement
    func testNoAgreementFeeNote() throws {
        for language in ["tr", "en", "sv"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let text = try XCTUnwrap(Bundle(path: path), language)
                .localizedString(forKey: LocalizationKeys.Result.noAgreementFeeNote, value: nil, table: nil)
            XCTAssertNotEqual(text, LocalizationKeys.Result.noAgreementFeeNote, language)
        }

        let note = LocalizationKeys.Result.noAgreementFeeNote.localized
        let notAgreed = ReinstatementCalculator.calculateNotAgreed(tariffYear: .year2026, partyCount: 2)
        XCTAssertEqual(notAgreed.noAgreementFeeNote, note)
        XCTAssertTrue(notAgreed.shareText.contains(note), notAgreed.shareText)

        for type in DisputeType.allCases {
            func mediation(_ status: AgreementStatus) -> CalculationResult {
                TariffCalculator.calculateFee(input: CalculationInput(
                    disputeType: type, calculationType: .nonMonetary, agreementStatus: status, partyCount: 2, tariffYear: .year2026))
            }
            XCTAssertEqual(mediation(.notAgreed).noAgreementFeeNote, note, "\(type)")
            XCTAssertNil(mediation(.agreed).noAgreementFeeNote, "\(type)")
        }

        let agreed = ReinstatementCalculator.calculateAgreed(
            tariffYear: .year2026, partyCount: 2, nonReinstatementCompensation: 100_000, idlePeriodWage: 60_000)
        XCTAssertNil(agreed.noAgreementFeeNote)
        XCTAssertFalse(agreed.shareText.contains(note), agreed.shareText)
    }

    /// The reminders as the user wrote them (2.7.1), on screen and in the shared text, complete in every language
    @MainActor
    func testReminderTexts() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("Requires iOS 26") }
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        LocaleManager.shared.setLanguage(.turkish)

        let twoHours = "Dava şartı arabuluculuk sürecinde anlaşmama halinde iki saatlik ücret Bakanlık tarafından ödenir. "
        let deadline = "Son tutanak tarihinden itibaren iki haftalık dava açma süresini unutmayınız."
        for (year, further) in [(TariffYear.year2025, "İki saati aşan süre için taraflardan ayrıca ücret istenebilir."),
                                (.year2026, "İki saati aşan süre için taraflardan ayrıca ücret istenebilir."),
                                (.year2027, "İki saati aşan her saat için taraflardan ayrıca \(LocalizationHelper.formatCurrency(2_000)) istenebilir.")] {
            let result = ReinstatementCalculator.calculateNotAgreed(tariffYear: year, partyCount: 2)
            XCTAssertEqual(result.noAgreementFeeNote, twoHours + further)
            XCTAssertTrue(result.shareText.contains(twoHours + further), result.shareText)
            XCTAssertTrue(result.shareText.contains(deadline), result.shareText)
        }
        XCTAssertEqual(LocalizationKeys.RentSpecial.attorneyCourtFeeNote.localized,
                       "Dava vekalet ücretidir. Arabuluculukta anlaşma olursa dörtte bir fazlası uygulanır (madde 16/2-a).")
        XCTAssertEqual(LocalizationKeys.RentSpecial.attorneyCourtFeeNoteMinimum.localized,
                       "Dava vekalet ücretidir. Arabuluculukta anlaşma olursa ücret madde 16/2-a'ya göre hesaplanır.")

        // No language falls back to the key or to another language
        for key in [LocalizationKeys.Result.noAgreementFeeNote, LocalizationKeys.Result.noAgreementFeeNoteFormat,
                    LocalizationKeys.RentSpecial.attorneyCourtFeeNote, LocalizationKeys.RentSpecial.attorneyCourtFeeNoteMinimum,
                    LocalizationKeys.Reinstatement.noAgreementWarning] {
            let texts = SupportedLanguage.allCases.map { language in
                LocaleManager.shared.setLanguage(language)
                return key.localized
            }
            XCTAssertEqual(Set(texts).count, SupportedLanguage.allCases.count, key)
            XCTAssertFalse(texts.contains(key), key)
        }
    }

    /// Settings: short language names, and the first and the last year instead of all of them
    func testShortTextsOfSettings() {
        XCTAssertEqual(SupportedLanguage.allCases.map(\.shortName), ["TR", "EN", "SV"])
        XCTAssertEqual(SupportedLanguage.allCases.map(\.nativeName), ["Türkçe", "English", "Svenska"])
        XCTAssertEqual(AboutData.supportedYearsRange, "2025 → 2027")
    }
}
