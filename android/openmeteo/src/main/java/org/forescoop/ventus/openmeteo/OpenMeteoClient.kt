package org.forescoop.ventus.openmeteo

import kotlinx.coroutines.delay

import java.io.InterruptedIOException

import com.google.gson.JsonObject
import com.google.gson.JsonParser
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.coroutines.suspendCancellableCoroutine
import okhttp3.Call
import okhttp3.Callback
import okhttp3.HttpUrl
import okhttp3.Response
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import okhttp3.OkHttpClient
import okhttp3.Request
import java.io.IOException
import java.util.concurrent.TimeUnit

class OpenMeteoException(val statusCode: Int?, message: String) : IOException(message)

open class OpenMeteoClient(
    private val http: OkHttpClient = OkHttpClient.Builder()
        .connectTimeout(20, TimeUnit.SECONDS)
        .readTimeout(20, TimeUnit.SECONDS)
        .build(),
    private val retryDelaysMillis: List<Long> = listOf(1_000, 3_000)
) {
    open suspend fun get(url: HttpUrl): JsonObject {
        var attempt = 0
        while (true) {
            try {
                return fetch(url)
            } catch (e: OpenMeteoException) {
                if (!isRetryable(e.statusCode) || attempt >= retryDelaysMillis.size) throw e
            } catch (e: InterruptedIOException) {
                if (attempt >= retryDelaysMillis.size) throw e
            }
            delay(retryDelaysMillis[attempt++])
        }
    }

    protected open suspend fun fetch(url: HttpUrl): JsonObject = withContext(Dispatchers.IO) {
        val call = http.newCall(Request.Builder().url(url).build())
        suspendCancellableCoroutine { continuation ->
            continuation.invokeOnCancellation { call.cancel() }
            call.enqueue(object : Callback {
                override fun onFailure(call: Call, e: IOException) {
                    continuation.resumeWithException(e)
                }

                override fun onResponse(call: Call, response: Response) {
                    val result = runCatching {
                        response.use {
                            val body = it.body?.string().orEmpty()
                            if (!it.isSuccessful) throw OpenMeteoException(it.code, "HTTP ${it.code}")
                            parse(body)
                        }
                    }
                    result.fold({ continuation.resume(it) }, { continuation.resumeWithException(it) })
                }
            })
        }
    }

    companion object {
        fun isRetryable(statusCode: Int?): Boolean = statusCode == 429 || statusCode in 500..599

        fun parse(body: String): JsonObject {
            val element = runCatching { JsonParser.parseString(body) }.getOrNull()
            if (element == null || !element.isJsonObject) throw OpenMeteoException(null, "Invalid response")
            val json = element.asJsonObject
            val error = json.get("error")
            if (error != null && error.isJsonPrimitive && error.asJsonPrimitive.isBoolean && error.asBoolean) {
                throw OpenMeteoException(null, json.get("reason")?.takeIf { it.isJsonPrimitive }?.asString.orEmpty())
            }
            return json
        }
    }
}
