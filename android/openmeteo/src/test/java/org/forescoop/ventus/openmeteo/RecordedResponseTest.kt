package org.forescoop.ventus.openmeteo

import com.google.gson.JsonObject
import com.google.gson.JsonParser
import kotlinx.coroutines.runBlocking
import okhttp3.HttpUrl
import okhttp3.HttpUrl.Companion.toHttpUrl
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.net.SocketTimeoutException

class RecordedResponseTest {
    private fun fixture(name: String): JsonObject =
        JsonParser.parseString(File("../../Fixtures/$name").readText()).asJsonObject

    private val models = listOf("9001", "9002", "9004")

    private fun translate(marine: String?): JsonObject =
        OpenMeteoTranslator.spotForecastJson(fixture("forecast-bariloche.json"), marine?.let(::fixture), models, "0")!!

    @Test
    fun everyRequestedModelIsTranslated() {
        val json = translate(null)
        assertEquals(models.toSet(), json.getAsJsonObject("forecast").keySet())
        val gfs = json.getAsJsonObject("forecast").getAsJsonObject("9001")
        assertEquals(48, gfs.getAsJsonObject("WINDSPD").size())
        assertEquals(48, gfs.getAsJsonObject("APCP1").size())
    }

    @Test
    fun missingValuesStayMissing() {
        val ecmwf = translate(null).getAsJsonObject("forecast").getAsJsonObject("9002")
        assertTrue(ecmwf.getAsJsonObject("FLHGT")?.size() ?: 0 == 0)
    }

    @Test
    fun inlandPlacesGetNoWaves() {
        val gfs = translate("marine-inland.json").getAsJsonObject("forecast").getAsJsonObject("9001")
        assertTrue(gfs.getAsJsonObject("HTSGW")?.size() ?: 0 == 0)
    }

    @Test
    fun coastalPlacesGetWaves() {
        val gfs = translate("marine-coast.json").getAsJsonObject("forecast").getAsJsonObject("9001")
        assertEquals(48, gfs.getAsJsonObject("HTSGW").size())
    }

    @Test
    fun recordedResponseParsesIntoASpotForecast() {
        val forecast = OpenMeteoRepository.spotForecast(translate(null))
        assertEquals(3, forecast.forecasts?.size)
    }

    private class FlakyClient(private val failures: MutableList<Exception>) : OpenMeteoClient(retryDelaysMillis = listOf(0, 0)) {
        var calls = 0
        override suspend fun fetch(url: HttpUrl): JsonObject {
            calls++
            failures.removeFirstOrNull()?.let { throw it }
            return JsonObject()
        }
    }

    private val url = "https://api.open-meteo.com/v1/forecast".toHttpUrl()

    @Test
    fun retriesRateLimitAndTimeouts() = runBlocking {
        val client = FlakyClient(mutableListOf(OpenMeteoException(429, "HTTP 429"), SocketTimeoutException()))
        client.get(url)
        assertEquals(3, client.calls)
    }

    @Test
    fun givesUpAfterTwoRetries() = runBlocking {
        val client = FlakyClient(MutableList(3) { OpenMeteoException(503, "HTTP 503") })
        val error = runCatching { client.get(url) }.exceptionOrNull()
        assertEquals(503, (error as OpenMeteoException).statusCode)
        assertEquals(3, client.calls)
    }

    @Test
    fun doesNotRetryBadRequests() = runBlocking {
        val client = FlakyClient(mutableListOf(OpenMeteoException(400, "HTTP 400")))
        assertNull(runCatching { client.get(url) }.getOrNull())
        assertEquals(1, client.calls)
        assertFalse(OpenMeteoClient.isRetryable(null))
    }
}
