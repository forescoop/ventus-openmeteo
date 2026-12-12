package org.forescoop.ventus.openmeteo

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ModelSummaryTest {
    @Test
    fun everyModelHasASummaryInEveryLanguage() {
        listOf("en", "es", "de", "fr", "pt").forEach { language ->
            OpenMeteoModel.catalog.forEach { assertNotNull("$language ${it.id}", OpenMeteoModel.summaries[language]?.get(it.id)) }
        }
    }

    @Test
    fun fallsBackToEnglish() {
        assertEquals(OpenMeteoModel.summary("9004", "en"), OpenMeteoModel.summary("9004", "ja"))
        assertTrue(OpenMeteoModel.summary("9004", "es")!!.startsWith("Servicio"))
    }
}
