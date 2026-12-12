import XCTest
@testable import VentusOpenMeteo

final class ModelSummaryTests: XCTestCase {
    func testEveryModelHasASummaryInEveryLanguage() {
        for language in ["en", "es", "de", "fr", "pt"] {
            for model in OpenMeteoModel.catalog {
                XCTAssertNotNil(OpenMeteoModel.summaries[language]?[model.id], "\(language) \(model.id)")
            }
        }
    }

    func testFallsBackToEnglish() {
        XCTAssertEqual(OpenMeteoModel.summary(id: "9004", language: "ja"), OpenMeteoModel.summary(id: "9004", language: "en"))
        XCTAssertTrue(OpenMeteoModel.summary(id: "9004", language: "es")?.hasPrefix("Servicio") == true)
    }
}
