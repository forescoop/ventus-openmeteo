package org.forescoop.ventus.openmeteo

data class OpenMeteoModel(val id: String, val identifier: String, val name: String, val provider: String) {
    val summary: String? get() = summaries[id]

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

        val summaries = mapOf(
            "9001" to "NOAA's global model (USA), blended with the 3 km HRRR over the USA. Up to 16 days.",
            "9002" to "European Centre's global model, widely rated the most accurate. 25 km grid, up to 15 days.",
            "9003" to "ECMWF's AI model, trained on decades of weather data. 25 km grid, up to 15 days.",
            "9004" to "German Weather Service (DWD). 2 km over Germany, 7 km over Europe, 13 km worldwide.",
            "9005" to "Environment Canada. 2.5 km over Canada, 15 km worldwide.",
            "9006" to "Météo-France AROME and ARPEGE. Very detailed over France, coarser worldwide.",
            "9007" to "UK Met Office Unified Model. 2 km over the UK, 10 km worldwide.",
            "9008" to "Japan Meteorological Agency. 5 km over Japan, 55 km worldwide.",
        )

        fun model(id: String): OpenMeteoModel? = catalog.firstOrNull { it.id == id }

        fun byIdentifier(identifier: String): OpenMeteoModel? = catalog.firstOrNull { it.identifier == identifier }
    }
}
