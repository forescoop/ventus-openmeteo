import XCTest
@testable import Ventus
@testable import VentusOpenMeteo

final class RecordedResponseTests: XCTestCase {
    private func fixture(_ name: String) throws -> [String: Any] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../Fixtures/\(name)")
        return try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
    }

    private let models = ["9001", "9002", "9004"]

    private func translate(marine: String? = nil) throws -> [String: Any] {
        let map = OpenMeteoForecastTranslator.spotForecastMap(forecast: try fixture("forecast-bariloche.json"), marine: try marine.map(fixture), modelIDs: models)
        return try XCTUnwrap(map?["forecast"] as? [String: Any])
    }

    private func series(_ forecast: [String: Any], _ model: String, _ key: String) -> [String: Any] {
        ((forecast[model] as? [String: Any])?[key] as? [String: Any]) ?? [:]
    }

    func testEveryRequestedModelIsTranslated() throws {
        let forecast = try translate()
        XCTAssertEqual(Set(forecast.keys), Set(models))
        XCTAssertEqual(series(forecast, "9001", "WINDSPD").count, 48)
        XCTAssertEqual(series(forecast, "9001", "APCP1").count, 48)
    }

    func testMissingValuesStayMissing() throws {
        XCTAssertTrue(series(try translate(), "9002", "FLHGT").isEmpty)
    }

    func testInlandPlacesGetNoWaves() throws {
        XCTAssertTrue(series(try translate(marine: "marine-inland.json"), "9001", "HTSGW").isEmpty)
        XCTAssertNil((try translate(marine: "marine-inland.json")["forecast"] as? [String: Any]).flatMap { ($0["9001"] as? [String: Any])?["HTSGW"] })
    }

    func testCoastalPlacesGetWaves() throws {
        XCTAssertEqual(series(try translate(marine: "marine-coast.json"), "9001", "HTSGW").count, 48)
    }

    func testRetriesRateLimitAndTimeouts() async throws {
        var calls = 0
        let errors: [Error] = [OpenMeteoError.http(429), URLError(.timedOut)]
        let value = try await OpenMeteoForecastService.retrying(delays: [.zero, .zero]) { () async throws -> Int in
            calls += 1
            if calls <= errors.count { throw errors[calls - 1] }
            return 7
        }
        XCTAssertEqual(value, 7)
        XCTAssertEqual(calls, 3)
    }

    func testDoesNotRetryBadRequests() async {
        var calls = 0
        do {
            _ = try await OpenMeteoForecastService.retrying(delays: [.zero, .zero]) { () async throws -> Int in
                calls += 1
                throw OpenMeteoError.http(400)
            }
            XCTFail("expected an error")
        } catch {
            XCTAssertEqual(calls, 1)
        }
    }
}
