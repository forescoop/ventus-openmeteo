import Foundation
import Ventus

public struct OpenMeteoModel: Sendable, Equatable {
    public let id: String
    public let identifier: String
    public let name: String
    public let provider: String

    public var summary: String? { Self.summary(id: id) }

    public static func summary(id: String, language: String = ModelSummaryLanguage.current) -> String? {
        summaries[language]?[id] ?? summaries["en"]?[id]
    }

    public static let summaries: [String: [String: String]] = [
        "en": [
            "9001": "NOAA's global model (USA), blended with the 3 km HRRR over the USA. Up to 16 days.",
            "9002": "European Centre's global model, widely rated the most accurate. 25 km grid, up to 15 days.",
            "9003": "ECMWF's AI model, trained on decades of weather data. 25 km grid, up to 15 days.",
            "9004": "German Weather Service (DWD). 2 km over Germany, 7 km over Europe, 13 km worldwide.",
            "9005": "Environment Canada. 2.5 km over Canada, 15 km worldwide.",
            "9006": "Météo-France AROME and ARPEGE. Very detailed over France, coarser worldwide.",
            "9007": "UK Met Office Unified Model. 2 km over the UK, 10 km worldwide.",
            "9008": "Japan Meteorological Agency. 5 km over Japan, 55 km worldwide.",
        ],
        "es": [
            "9001": "Modelo global de NOAA (EE. UU.), combinado con el HRRR de 3 km sobre EE. UU. Hasta 16 días.",
            "9002": "Modelo global del Centro Europeo, considerado el más preciso. Malla de 25 km, hasta 15 días.",
            "9003": "Modelo de IA del ECMWF, entrenado con décadas de datos meteorológicos. Malla de 25 km, hasta 15 días.",
            "9004": "Servicio Meteorológico Alemán (DWD). 2 km sobre Alemania, 7 km sobre Europa, 13 km en el resto del mundo.",
            "9005": "Environment Canada. 2,5 km sobre Canadá, 15 km en el resto del mundo.",
            "9006": "AROME y ARPEGE de Météo-France. Muy detallado sobre Francia, menos en el resto del mundo.",
            "9007": "Modelo Unificado del Met Office británico. 2 km sobre el Reino Unido, 10 km en el resto del mundo.",
            "9008": "Agencia Meteorológica de Japón. 5 km sobre Japón, 55 km en el resto del mundo.",
        ],
        "de": [
            "9001": "Globales Modell der NOAA (USA), über den USA mit dem 3-km-HRRR kombiniert. Bis zu 16 Tage.",
            "9002": "Globales Modell des Europäischen Zentrums, gilt als das genaueste. 25-km-Gitter, bis zu 15 Tage.",
            "9003": "KI-Modell des EZMW, trainiert mit Wetterdaten aus Jahrzehnten. 25-km-Gitter, bis zu 15 Tage.",
            "9004": "Deutscher Wetterdienst (DWD). 2 km über Deutschland, 7 km über Europa, 13 km weltweit.",
            "9005": "Environment Canada. 2,5 km über Kanada, 15 km weltweit.",
            "9006": "AROME und ARPEGE von Météo-France. Sehr detailliert über Frankreich, gröber weltweit.",
            "9007": "Unified Model des britischen Met Office. 2 km über Großbritannien, 10 km weltweit.",
            "9008": "Japanischer Wetterdienst (JMA). 5 km über Japan, 55 km weltweit.",
        ],
        "fr": [
            "9001": "Modèle global de la NOAA (États-Unis), combiné au HRRR à 3 km sur les États-Unis. Jusqu'à 16 jours.",
            "9002": "Modèle global du Centre européen, réputé le plus précis. Maille de 25 km, jusqu'à 15 jours.",
            "9003": "Modèle d'IA du CEPMMT, entraîné sur des décennies de données météo. Maille de 25 km, jusqu'à 15 jours.",
            "9004": "Service météorologique allemand (DWD). 2 km sur l'Allemagne, 7 km sur l'Europe, 13 km dans le monde.",
            "9005": "Environnement Canada. 2,5 km sur le Canada, 15 km dans le monde.",
            "9006": "AROME et ARPEGE de Météo-France. Très détaillé sur la France, plus grossier ailleurs.",
            "9007": "Modèle unifié du Met Office britannique. 2 km sur le Royaume-Uni, 10 km dans le monde.",
            "9008": "Agence météorologique du Japon. 5 km sur le Japon, 55 km dans le monde.",
        ],
        "pt": [
            "9001": "Modelo global da NOAA (EUA), combinado com o HRRR de 3 km sobre os EUA. Até 16 dias.",
            "9002": "Modelo global do Centro Europeu, considerado o mais preciso. Grade de 25 km, até 15 dias.",
            "9003": "Modelo de IA do ECMWF, treinado com décadas de dados meteorológicos. Grade de 25 km, até 15 dias.",
            "9004": "Serviço Meteorológico Alemão (DWD). 2 km sobre a Alemanha, 7 km sobre a Europa, 13 km no resto do mundo.",
            "9005": "Environment Canada. 2,5 km sobre o Canadá, 15 km no resto do mundo.",
            "9006": "AROME e ARPEGE da Météo-France. Muito detalhado sobre a França, menos no resto do mundo.",
            "9007": "Modelo Unificado do Met Office britânico. 2 km sobre o Reino Unido, 10 km no resto do mundo.",
            "9008": "Agência Meteorológica do Japão. 5 km sobre o Japão, 55 km no resto do mundo.",
        ],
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
