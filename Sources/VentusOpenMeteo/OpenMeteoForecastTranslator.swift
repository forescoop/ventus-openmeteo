import Foundation
import Ventus

public enum OpenMeteoForecastTranslator {
    static let hourlyVariables = [
        "temperature_2m", "relative_humidity_2m", "precipitation", "weather_code",
        "pressure_msl", "cloud_cover", "cloud_cover_low", "cloud_cover_mid", "cloud_cover_high",
        "wind_speed_10m", "wind_direction_10m", "wind_gusts_10m", "freezing_level_height",
    ]

    static let marineVariables = ["wave_height", "wave_period", "wave_direction", "wind_wave_height", "wind_wave_period", "wind_wave_direction", "swell_wave_height", "swell_wave_period", "swell_wave_direction", "sea_surface_temperature"]

    private static let doubleFields: [(String, TypeOfWeather)] = [
        ("wind_speed_10m", .WINDSPD), ("wind_gusts_10m", .GUST), ("wind_direction_10m", .WINDDIR),
        ("temperature_2m", .TMP), ("temperature_2m", .TMPE), ("precipitation", .APCP1),
        ("pressure_msl", .SLP), ("freezing_level_height", .FLHGT),
    ]

    private static let integerFields: [(String, TypeOfWeather)] = [
        ("cloud_cover", .TCDC), ("cloud_cover_low", .LCDC), ("cloud_cover_mid", .MCDC),
        ("cloud_cover_high", .HCDC), ("relative_humidity_2m", .RH),
    ]

    private static let marineFields: [(String, TypeOfWeather)] = [
        ("wave_height", .HTSGW), ("wave_period", .PERPW), ("wave_direction", .DIRPW),
        ("wind_wave_height", .WVHGT), ("wind_wave_period", .WVPER), ("wind_wave_direction", .WVDIR),
        ("swell_wave_height", .SWELLHGT), ("swell_wave_period", .SWELLPER), ("swell_wave_direction", .SWELLDIR),
        ("sea_surface_temperature", .WTMP),
    ]

    public static func forecastURL(latitude: Double, longitude: Double, modelIDs: [String], days: Int = 10) -> URL? {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(format: "%.4f", latitude)),
            URLQueryItem(name: "longitude", value: String(format: "%.4f", longitude)),
            URLQueryItem(name: "hourly", value: hourlyVariables.joined(separator: ",")),
            URLQueryItem(name: "daily", value: "sunrise,sunset"),
            URLQueryItem(name: "models", value: identifiers(for: modelIDs).joined(separator: ",")),
            URLQueryItem(name: "wind_speed_unit", value: "kn"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "timeformat", value: "unixtime"),
            URLQueryItem(name: "forecast_days", value: String(min(max(days, 1), 16))),
        ]
        return components?.url
    }

    public static func marineURL(latitude: Double, longitude: Double, days: Int = 8) -> URL? {
        var components = URLComponents(string: "https://marine-api.open-meteo.com/v1/marine")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(format: "%.4f", latitude)),
            URLQueryItem(name: "longitude", value: String(format: "%.4f", longitude)),
            URLQueryItem(name: "hourly", value: marineVariables.joined(separator: ",")),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "timeformat", value: "unixtime"),
            URLQueryItem(name: "forecast_days", value: String(min(max(days, 1), 8))),
        ]
        return components?.url
    }

    static func identifiers(for modelIDs: [String]) -> [String] {
        let known = modelIDs.compactMap { OpenMeteoModel.model(id: $0)?.identifier }
        return known.isEmpty ? OpenMeteoModel.defaultModels.compactMap { OpenMeteoModel.model(id: $0)?.identifier } : known
    }

    public static func spotForecastMap(
        forecast: [String: Any],
        marine: [String: Any]? = nil,
        modelIDs: [String],
        spotID: String = "0",
        name: String? = nil,
        country: String? = nil,
        coordinate: (latitude: Double, longitude: Double)? = nil
    ) -> [String: Any]? {
        guard let hourly = forecast["hourly"] as? [String: Any],
              let times = (hourly["time"] as? [Any])?.compactMap(number),
              let first = times.first else { return nil }
        let start = Int(first)
        let offsetSeconds = forecast["utc_offset_seconds"] as? Int ?? 0
        let marineSeries = marineSeries(marine, near: coordinate)
        let single = identifiers(for: modelIDs).count == 1
        var models = [String: Any]()
        for identifier in identifiers(for: modelIDs) {
            guard let model = OpenMeteoModel.model(identifier: identifier) else { continue }
            func series(_ variable: String) -> [Any]? {
                (hourly["\(variable)_\(identifier)"] ?? (single ? hourly[variable] : nil)) as? [Any]
            }
            var info: [String: Any] = ["initstamp": start, "model_name": model.name]
            for (variable, type) in doubleFields {
                if let values = series(variable) { info[type.rawValue] = hourValues(values, times: times, start: start) }
            }
            if let directions = series("wind_direction_10m") {
                info[TypeOfWeather.WINDIRNAME.rawValue] = directionNames(directions, times: times, start: start)
            }
            for (variable, type) in integerFields {
                if let values = series(variable) { info[type.rawValue] = hourValues(values, times: times, start: start, rounded: true) }
            }
            for (key, value) in marineSeries { info[key] = value(start) }
            if !marineSeries.isEmpty { info["marine_source"] = marineSourceName }
            guard let wind = info[TypeOfWeather.WINDSPD.rawValue] as? [String: Any], !wind.isEmpty else { continue }
            models[model.id] = info
        }
        guard !models.isEmpty else { return nil }
        var map: [String: Any] = [
            "id_spot": spotID,
            "spotname": name ?? "",
            "country": country ?? "",
            "lat": coordinate?.latitude ?? number(forecast["latitude"] as Any) ?? 0,
            "lon": coordinate?.longitude ?? number(forecast["longitude"] as Any) ?? 0,
            "alt": Int(number(forecast["elevation"] as Any) ?? 0),
            "gmt_hour_offset": offsetSeconds / 3600,
            "models": models.keys.compactMap { Int($0) }.sorted(),
            "forecast": models,
        ]
        let timeZone = (forecast["timezone"] as? String).flatMap(TimeZone.init(identifier:))
            ?? TimeZone(secondsFromGMT: offsetSeconds)
        if let timezone = forecast["timezone"] as? String { map["tz"] = timezone }
        if !hasMidnightSun(forecast) {
            if let sunrise = firstDaily("sunrise", in: forecast, timeZone: timeZone) { map["sunrise"] = sunrise }
            if let sunset = firstDaily("sunset", in: forecast, timeZone: timeZone) { map["sunset"] = sunset }
        }
        return map
    }

    static let marineSourceName = "Open-Meteo Marine"
    static let marineMaxDistanceKm = 25.0

    static func isNearby(_ marine: [String: Any], _ coordinate: (latitude: Double, longitude: Double)?) -> Bool {
        guard let coordinate,
              let latitude = number(marine["latitude"] as Any),
              let longitude = number(marine["longitude"] as Any) else { return true }
        return distanceKm(coordinate.latitude, coordinate.longitude, latitude, longitude) <= marineMaxDistanceKm
    }

    static func distanceKm(_ lat1: Double, _ lon1: Double, _ lat2: Double, _ lon2: Double) -> Double {
        let radians = Double.pi / 180
        let dLat = (lat2 - lat1) * radians
        let dLon = (lon2 - lon1) * radians
        let a = sin(dLat / 2) * sin(dLat / 2) + cos(lat1 * radians) * cos(lat2 * radians) * sin(dLon / 2) * sin(dLon / 2)
        return 6371 * 2 * atan2(sqrt(a), sqrt(1 - a))
    }

    private static func marineSeries(_ marine: [String: Any]?, near coordinate: (latitude: Double, longitude: Double)?) -> [String: (Int) -> [String: Any]] {
        guard let marine, isNearby(marine, coordinate),
              let hourly = marine["hourly"] as? [String: Any],
              let times = (hourly["time"] as? [Any])?.compactMap(number) else { return [:] }
        var result = [String: (Int) -> [String: Any]]()
        for (variable, type) in marineFields {
            guard let values = hourly[variable] as? [Any], values.contains(where: { number($0) != nil }) else { continue }
            result[type.rawValue] = { start in hourValues(values, times: times, start: start) }
        }
        return result
    }

    static func hourValues(_ values: [Any], times: [Double], start: Int, rounded: Bool = false) -> [String: Any] {
        var result = [String: Any]()
        for (time, value) in zip(times, values) {
            guard let number = number(value) else { continue }
            let hour = (Int(time) - start) / 3600
            guard hour >= 0 else { continue }
            result[String(hour)] = rounded ? NSNumber(value: Int(number.rounded())) : NSNumber(value: number)
        }
        return result
    }

    static func firstDailyStamp(_ variable: String, in forecast: [String: Any]) -> Double? {
        guard let daily = forecast["daily"] as? [String: Any] else { return nil }
        let keys = daily.keys.filter { $0 == variable || $0.hasPrefix("\(variable)_") }.sorted()
        return keys.lazy.compactMap { (daily[$0] as? [Any])?.first.flatMap(number) }.first
    }

    static func hasMidnightSun(_ forecast: [String: Any]) -> Bool {
        guard let sunrise = firstDailyStamp("sunrise", in: forecast),
              let sunset = firstDailyStamp("sunset", in: forecast) else { return false }
        return sunset - sunrise >= 86_400
    }

    static func firstDaily(_ variable: String, in forecast: [String: Any], timeZone: TimeZone?) -> String? {
        guard let stamp = firstDailyStamp(variable, in: forecast) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone ?? TimeZone(secondsFromGMT: 0) ?? .current
        let parts = calendar.dateComponents([.hour, .minute], from: Date(timeIntervalSince1970: stamp))
        guard let hour = parts.hour, let minute = parts.minute else { return nil }
        return String(format: "%02d:%02d", hour, minute)
    }

    static func directionName(_ degrees: Double) -> String {
        let compass = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let normalized = (degrees.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        return compass[Int((normalized / 22.5).rounded()) % compass.count]
    }

    static func directionNames(_ values: [Any], times: [Double], start: Int) -> [String: Any] {
        var result = [String: Any]()
        for (time, value) in zip(times, values) {
            guard let degrees = number(value) else { continue }
            let hour = (Int(time) - start) / 3600
            guard hour >= 0 else { continue }
            result[String(hour)] = directionName(degrees)
        }
        return result
    }

    static func number(_ value: Any) -> Double? {
        switch value {
        case let value as Double: value.isFinite ? value : nil
        case let value as Int: Double(value)
        case let value as NSNumber: value.doubleValue
        default: nil
        }
    }
}
