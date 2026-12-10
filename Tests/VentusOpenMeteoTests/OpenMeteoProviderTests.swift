import XCTest
@testable import Ventus
@testable import VentusOpenMeteo

final class OpenMeteoProviderTests: XCTestCase {
    func testOpenMeteoDescribesItsModels() {
        let provider = OpenMeteoForecastService()
        XCTAssertEqual(provider.providerName, "Open-Meteo")
        XCTAssertEqual(provider.providerShortName, "OM")
        XCTAssertEqual(provider.defaultModelIDs, OpenMeteoModel.defaultModels)
        XCTAssertEqual(provider.model(id: OpenMeteoModel.defaultModels[0])?.name, OpenMeteoModel.model(id: OpenMeteoModel.defaultModels[0])?.name)
        XCTAssertNil(provider.model(id: "unknown"))
        XCTAssertEqual(provider.sourceShortNames(for: []), ["OM"])
    }

    func testRegisteredAloneItIsTheCurrentProvider() {
        ForecastProviderRegistry.removeAllProviders()
        ForecastProviderRegistry.register(OpenMeteoForecastService.option)
        defer { ForecastProviderRegistry.removeAllProviders() }
        XCTAssertEqual(ForecastProviderRegistry.options.map(\.id), ["open-meteo"])
        XCTAssertTrue(ForecastProviderRegistry.current is OpenMeteoForecastService)
        XCTAssertEqual(ForecastProviderRegistry.current.modelGroups.map(\.name), ["Open-Meteo"])
    }
}
