package org.forescoop.ventus.openmeteo

import java.util.Locale

data class OpenMeteoModel(val id: String, val identifier: String, val name: String, val provider: String) {
    val summary: String? get() = summary(id)

    companion object {
        val catalog = listOf(
            OpenMeteoModel("9001", "gfs_seamless", "GFS", "NOAA NCEP"),
            OpenMeteoModel("9002", "ecmwf_ifs025", "ECMWF IFS", "ECMWF"),
            OpenMeteoModel("9003", "ecmwf_aifs025_single", "ECMWF AIFS", "ECMWF"),
            OpenMeteoModel("9004", "icon_seamless", "ICON", "DWD"),
            OpenMeteoModel("9005", "gem_seamless", "GEM", "Environment and Climate Change Canada"),
            OpenMeteoModel("9006", "meteofrance_seamless", "Météo-France", "Météo-France"),
            OpenMeteoModel("9007", "ukmo_seamless", "UK Met Office", "UK Met Office"),
            OpenMeteoModel("9008", "jma_seamless", "JMA", "Japan Meteorological Agency"),
        )

        val defaultModels = catalog.map { it.id }

        val summaries: Map<String, Map<String, String>> = mapOf(
            "en" to mapOf(
                "9001" to "NOAA's global model (USA), blended with the 3 km HRRR over the USA. Up to 16 days.",
                "9002" to "European Centre's global model, widely rated the most accurate. 25 km grid, up to 15 days.",
                "9003" to "ECMWF's AI model, trained on decades of weather data. 25 km grid, up to 15 days.",
                "9004" to "German Weather Service (DWD). 2 km over Germany, 7 km over Europe, 13 km worldwide.",
                "9005" to "Environment Canada. 2.5 km over Canada, 15 km worldwide.",
                "9006" to "Météo-France AROME and ARPEGE. Very detailed over France, coarser worldwide.",
                "9007" to "UK Met Office Unified Model. 2 km over the UK, 10 km worldwide.",
                "9008" to "Japan Meteorological Agency. 5 km over Japan, 55 km worldwide.",
            ),
            "es" to mapOf(
                "9001" to "Modelo global de NOAA (EE. UU.), combinado con el HRRR de 3 km sobre EE. UU. Hasta 16 días.",
                "9002" to "Modelo global del Centro Europeo, considerado el más preciso. Malla de 25 km, hasta 15 días.",
                "9003" to "Modelo de IA del ECMWF, entrenado con décadas de datos meteorológicos. Malla de 25 km, hasta 15 días.",
                "9004" to "Servicio Meteorológico Alemán (DWD). 2 km sobre Alemania, 7 km sobre Europa, 13 km en el resto del mundo.",
                "9005" to "Environment Canada. 2,5 km sobre Canadá, 15 km en el resto del mundo.",
                "9006" to "AROME y ARPEGE de Météo-France. Muy detallado sobre Francia, menos en el resto del mundo.",
                "9007" to "Modelo Unificado del Met Office británico. 2 km sobre el Reino Unido, 10 km en el resto del mundo.",
                "9008" to "Agencia Meteorológica de Japón. 5 km sobre Japón, 55 km en el resto del mundo.",
            ),
            "de" to mapOf(
                "9001" to "Globales Modell der NOAA (USA), über den USA mit dem 3-km-HRRR kombiniert. Bis zu 16 Tage.",
                "9002" to "Globales Modell des Europäischen Zentrums, gilt als das genaueste. 25-km-Gitter, bis zu 15 Tage.",
                "9003" to "KI-Modell des EZMW, trainiert mit Wetterdaten aus Jahrzehnten. 25-km-Gitter, bis zu 15 Tage.",
                "9004" to "Deutscher Wetterdienst (DWD). 2 km über Deutschland, 7 km über Europa, 13 km weltweit.",
                "9005" to "Environment Canada. 2,5 km über Kanada, 15 km weltweit.",
                "9006" to "AROME und ARPEGE von Météo-France. Sehr detailliert über Frankreich, gröber weltweit.",
                "9007" to "Unified Model des britischen Met Office. 2 km über Großbritannien, 10 km weltweit.",
                "9008" to "Japanischer Wetterdienst (JMA). 5 km über Japan, 55 km weltweit.",
            ),
            "fr" to mapOf(
                "9001" to "Modèle global de la NOAA (États-Unis), combiné au HRRR à 3 km sur les États-Unis. Jusqu'à 16 jours.",
                "9002" to "Modèle global du Centre européen, réputé le plus précis. Maille de 25 km, jusqu'à 15 jours.",
                "9003" to "Modèle d'IA du CEPMMT, entraîné sur des décennies de données météo. Maille de 25 km, jusqu'à 15 jours.",
                "9004" to "Service météorologique allemand (DWD). 2 km sur l'Allemagne, 7 km sur l'Europe, 13 km dans le monde.",
                "9005" to "Environnement Canada. 2,5 km sur le Canada, 15 km dans le monde.",
                "9006" to "AROME et ARPEGE de Météo-France. Très détaillé sur la France, plus grossier ailleurs.",
                "9007" to "Modèle unifié du Met Office britannique. 2 km sur le Royaume-Uni, 10 km dans le monde.",
                "9008" to "Agence météorologique du Japon. 5 km sur le Japon, 55 km dans le monde.",
            ),
            "pt" to mapOf(
                "9001" to "Modelo global da NOAA (EUA), combinado com o HRRR de 3 km sobre os EUA. Até 16 dias.",
                "9002" to "Modelo global do Centro Europeu, considerado o mais preciso. Grade de 25 km, até 15 dias.",
                "9003" to "Modelo de IA do ECMWF, treinado com décadas de dados meteorológicos. Grade de 25 km, até 15 dias.",
                "9004" to "Serviço Meteorológico Alemão (DWD). 2 km sobre a Alemanha, 7 km sobre a Europa, 13 km no resto do mundo.",
                "9005" to "Environment Canada. 2,5 km sobre o Canadá, 15 km no resto do mundo.",
                "9006" to "AROME e ARPEGE da Météo-France. Muito detalhado sobre a França, menos no resto do mundo.",
                "9007" to "Modelo Unificado do Met Office britânico. 2 km sobre o Reino Unido, 10 km no resto do mundo.",
                "9008" to "Agência Meteorológica do Japão. 5 km sobre o Japão, 55 km no resto do mundo.",
            ),
        )

        fun summary(id: String, language: String = Locale.getDefault().language): String? =
            summaries[language]?.get(id) ?: summaries["en"]?.get(id)

        fun model(id: String): OpenMeteoModel? = catalog.firstOrNull { it.id == id }

        fun byIdentifier(identifier: String): OpenMeteoModel? = catalog.firstOrNull { it.identifier == identifier }
    }
}
