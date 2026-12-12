import Foundation
import Ventus

public struct OpenMeteoModel: Sendable, Equatable {
    public let id: String
    public let identifier: String
    public let name: String
    public let provider: String

    public var summary: String? { Self.summaries[id] }

    public static let summaries: [String: String] = [
        "9001": "NOAA's global model (USA), blended with the 3 km HRRR over the USA. Up to 16 days.",
        "9002": "European Centre's global model, widely rated the most accurate. 25 km grid, up to 15 days.",
        "9003": "ECMWF's AI model, trained on decades of weather data. 25 km grid, up to 15 days.",
        "9004": "German Weather Service (DWD). 2 km over Germany, 7 km over Europe, 13 km worldwide.",
        "9005": "Environment Canada. 2.5 km over Canada, 15 km worldwide.",
        "9006": "Météo-France AROME and ARPEGE. Very detailed over France, coarser worldwide.",
        "9007": "UK Met Office Unified Model. 2 km over the UK, 10 km worldwide.",
        "9008": "Japan Meteorological Agency. 5 km over Japan, 55 km worldwide.",
    ]

    public static let catalog: [OpenMeteoModel] = [
        OpenMeteoModel(id: "9001", identifier: "gfs_seamless", name: "GFS", provider: "NOAA NCEP"),
        OpenMeteoModel(id: "9002", identifier: "ecmwf_ifs025", name: "ECMWF IFS", provider: "ECMWF"),
        OpenMeteoModel(id: "9003", identifier: "ecmwf_aifs025_single", name: "ECMWF AIFS", provider: "ECMWF"),
        OpenMeteoModel(id: "9004", identifier: "icon_seamless", name: "ICON", provider: "DWD"),
        OpenMeteoModel(id: "9005", identifier: "gem_seamless", name: "GEM", provider: "Environment and Climate Change Canada"),
        OpenMeteoModel(id: "9006", identifier: "meteofrance_seamless", name: "Météo-France", provider: "Météo-France"),
        OpenMeteoModel(id: "9007", identifier: "ukmo_seamless", name: "UK Met Office", provider: "UK Met Office"),
        OpenMeteoModel(id: "9008", identifier: "jma_seamless", name: "JMA", provider: "Japan Meteorological Agency"),
    ]

    public static let defaultModels = catalog.map(\.id)

    public static func model(id: String) -> OpenMeteoModel? {
        catalog.first { $0.id == id }
    }

    public static func model(identifier: String) -> OpenMeteoModel? {
        catalog.first { $0.identifier == identifier }
    }
}
