import CoreLocation
import XCTest
@testable import Ventus
@testable import VentusOpenMeteo

final class ForecastPlaceLoaderTests: XCTestCase {
    func testResolvesSavedLocationsTheDefaultSpotAndCoordinates() throws {
        let saved = SavedMapLocation(name: "Dina Huapi", coordinate: CLLocationCoordinate2D(latitude: -41.07, longitude: -71.16), spotID: "777", placeDescription: "Río Negro")
        let fromSaved = try XCTUnwrap(ForecastPlaceLoader.location(forSpotID: "777", savedLocations: [saved]))
        XCTAssertEqual(fromSaved.name, "Dina Huapi")
        XCTAssertEqual(fromSaved.region, "Río Negro")
        XCTAssertEqual(fromSaved.latitude, -41.07)
        XCTAssertEqual(fromSaved.spotID, "777")

        let primary = try XCTUnwrap(ForecastPlaceLoader.location(forSpotID: SavedMapLocationStore.primarySpotID))
        XCTAssertEqual(primary.name, "Bariloche")
        XCTAssertEqual(primary.longitude, -71.3480)

        let coordinate = try XCTUnwrap(ForecastPlaceLoader.location(forSpotID: "-38.0055, -57.5426"))
        XCTAssertEqual(coordinate.id, "-38.0055,-57.5426")
        XCTAssertEqual(coordinate.spotID, "-38.0055, -57.5426")

        let tokyo = try XCTUnwrap(ForecastPlaceLoader.location(forSpotID: "tokyo"))
        XCTAssertEqual(tokyo.name, "Tokyo")
        XCTAssertEqual(tokyo.spotID, "tokyo")
        XCTAssertEqual(tokyo.latitude, 35.6895)
        XCTAssertNil(ForecastPlaceLoader.location(forSpotID: "298527"))
        XCTAssertNil(ForecastPlaceLoader.location(forSpotID: "0"))
        XCTAssertNil(ForecastPlaceLoader.location(forSpotID: "95,10"))
        XCTAssertNil(ForecastPlaceLoader.location(forSpotID: "a,b"))

        let selected = ForecastPlaceLoader.location(for: SelectedForecastCoordinate(latitude: 1, longitude: 2, locationName: "Pin"))
        XCTAssertEqual(selected.name, "Pin")
        XCTAssertEqual(ForecastPlaceLoader.location(for: SelectedForecastCoordinate(latitude: 1, longitude: 2)).name, "")
    }

    func testForecastBlendsModelsAndHandlesFailures() async {
        let place = ForecastLocation(latitude: 1, longitude: 2, name: "X")
        let two = #"{"latitude":1,"longitude":2,"utc_offset_seconds":0,"hourly":{"time":[1765180800,1765184400],"wind_speed_10m_gfs_seamless":[4,6],"wind_speed_10m_icon_seamless":[8,10]}}"#
        let blended = await ForecastPlaceLoader.forecast(at: place, modelIDs: ["9001", "9004"], provider: service(two))
        XCTAssertEqual(blended?.forecast?.windSpeed(hh: "1"), 8)

        let one = #"{"latitude":1,"longitude":2,"utc_offset_seconds":0,"hourly":{"time":[1765180800],"wind_speed_10m":[5]}}"#
        let single = await ForecastPlaceLoader.forecast(at: place, modelIDs: ["9004"], provider: service(one))
        XCTAssertEqual(single?.model, "9004")

        let failed = await ForecastPlaceLoader.forecast(at: place, modelIDs: ["9001"], provider: service(nil))
        XCTAssertNil(failed)
    }

    func testWatchForecastKeepsEachModelBesideTheBlend() async {
        let place = ForecastLocation(latitude: 1, longitude: 2, name: "X")
        let two = #"{"latitude":1,"longitude":2,"utc_offset_seconds":0,"hourly":{"time":[1765180800,1765184400],"wind_speed_10m_gfs_seamless":[4,6],"wind_speed_10m_icon_seamless":[8,10]}}"#
        let forecast = await ForecastPlaceLoader.forecastWithModels(at: place, modelIDs: ["9001", "9004"], provider: service(two))
        XCTAssertEqual(forecast?.model, SpotForecast.blendedModelID)
        XCTAssertEqual(forecast?.forecasts.compactMap(\.model), [SpotForecast.blendedModelID, "9001", "9004"])
        XCTAssertEqual(forecast?.forecast?.windSpeed(hh: "1"), 8)
        forecast?.currentModel = "9004"
        XCTAssertEqual(forecast?.forecast?.windSpeed(hh: "1"), 10)
    }

    func testCityTableMatchesTheWebsite() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../Website/public/cities.js")
        try XCTSkipUnless(FileManager.default.fileExists(atPath: url.path), "The website is in the app repository")
        let script = try String(contentsOf: url, encoding: .utf8)
        let websiteIDs = script.matches(of: /id: "([a-z-]+)"/).map { String($0.1) }
        XCTAssertEqual(websiteIDs, VentusCities.all.map(\.spotID))
        for city in VentusCities.all {
            XCTAssertTrue(script.contains("id: \"\(city.spotID)\", name: \"\(city.name)\", latitude: \(city.latitude), longitude: \(city.longitude)"), city.name)
            XCTAssertTrue((-90...90).contains(city.latitude) && (-180...180).contains(city.longitude), city.name)
        }
    }

    private func service(_ body: String?) -> OpenMeteoForecastService {
        OpenMeteoForecastService { url in
            guard let body, url.host == "api.open-meteo.com" else { throw OpenMeteoError.http(500) }
            return Data(body.utf8)
        }
    }

    func testCoordinateLocationsKeepTheirIdentityAndName() throws {
        let location = try XCTUnwrap(ForecastPlaceLoader.location(forSpotID: "-41.1300,-71.3000", name: "Cerro Otto"))
        XCTAssertEqual(location.spotID, "-41.1300,-71.3000")
        XCTAssertEqual(location.name, "Cerro Otto")
        XCTAssertEqual(ForecastPlaceLoader.location(forSpotID: "-41.1300,-71.3000")?.name, "")
        XCTAssertNil(ForecastPlaceLoader.location(forSpotID: "95,10"))
    }

    func testAlertsAreCheckedAgainstTheirOwnModels() async throws {
        let place = ForecastLocation(latitude: -41.13, longitude: -71.3, name: "Bariloche", spotID: "bariloche")
        let gfs = ForecastAlert(spotID: "bariloche", spotDisplayName: "Bariloche", modelIDs: ["9001"])
        let icon = ForecastAlert(spotID: "bariloche", spotDisplayName: "Bariloche", modelIDs: ["9004"])
        let legacy = ForecastAlert(spotID: "bariloche", spotDisplayName: "Bariloche", modelIDs: ["3"])
        let provider = PerModelProvider(wind: ["9001": 30, "9002": 20, "9003": 16, "9004": 10, "9005": 4, "9006": 16, "9007": 16, "9008": 16])

        let groups = await ForecastPlaceLoader.alertForecasts(for: [gfs, icon, legacy], at: place, provider: provider)

        let requested = await provider.requested
        XCTAssertEqual(requested, [OpenMeteoModel.catalog.map(\.id)])
        func wind(for alert: ForecastAlert) -> Double? {
            groups.first { $0.alertIDs.contains(alert.id) }?.forecast.forecast?.windSpeed(hh: "0")
        }
        XCTAssertEqual(groups.count, 3)
        XCTAssertEqual(wind(for: gfs), 30)
        XCTAssertEqual(wind(for: icon), 10)
        XCTAssertEqual(try XCTUnwrap(wind(for: legacy)), 16, accuracy: 0.01)
        XCTAssertEqual(groups.first { $0.alertIDs.contains(gfs.id) }?.forecast.identifier, "bariloche")
    }
}

private actor PerModelProvider: ForecastProviding {
    let wind: [String: Double]
    private(set) var requested = [[String]]()

    init(wind: [String: Double]) { self.wind = wind }

    nonisolated var providerName: String { "Fake" }
    nonisolated var availableModels: [ForecastModelInfo] { OpenMeteoForecastService().availableModels }
    nonisolated var defaultModelIDs: [String] { OpenMeteoModel.defaultModels }

    func forecast(at location: ForecastLocation, modelIDs: [String]) async throws -> SpotForecast? {
        try await modelForecasts(at: location, modelIDs: modelIDs).first
    }

    func modelForecasts(at location: ForecastLocation, modelIDs: [String]) async throws -> [SpotForecast] {
        requested.append(modelIDs)
        return try modelIDs.map { id in
            let map: [String: Any] = [
                "id_spot": location.spotID ?? "0", "spotname": location.name, "country": "",
                "lat": location.latitude, "lon": location.longitude, "tz": "UTC", "models": [Int(id)!],
                "forecast": [id: ["initstamp": 1_765_180_800, "model_name": id, "WINDSPD": ["0": wind[id] ?? 0, "1": wind[id] ?? 0], "TMP": ["0": 10.0, "1": 11.0]]],
            ]
            return try XCTUnwrap(SpotForecast(map: map))
        }
    }

    func searchPlaces(_ query: String) async throws -> [ForecastLocation] { [] }

    func testUnknownSavedPlacesFallBackToTheDefaultCity() {
        let saved = SavedMapLocation(name: "Home", coordinate: CLLocationCoordinate2D(latitude: -38.0, longitude: -57.5), spotID: "533502")
        XCTAssertEqual(ForecastPlaceLoader.knownSpotID("64141"), SavedMapLocationStore.primarySpotID)
        XCTAssertEqual(ForecastPlaceLoader.knownSpotID("533502", savedLocations: [saved]), "533502")
        XCTAssertEqual(ForecastPlaceLoader.knownSpotID("tarifa"), "tarifa")
        XCTAssertEqual(ForecastPlaceLoader.knownSpotID("-38.0055, -57.5426"), "-38.0055, -57.5426")
    }

    func testForecastNamesNeverShowAnID() throws {
        let named = try Spot(map: ["id_spot": "bariloche", "spotname": "Bariloche"])
        XCTAssertEqual(named?.displayName, "Bariloche")
        let unnamed = try Spot(map: ["id_spot": "tarifa"])
        XCTAssertEqual(unnamed?.displayName, "Tarifa")
    }
}
