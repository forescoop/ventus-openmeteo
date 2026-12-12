package org.forescoop.ventus.openmeteo

import org.forescoop.ventus.data.provider.ForecastModelSelection
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Test

class ForecastModelSelectionTest {
    private val provider = OpenMeteoForecastProvider()
    private val all = (9001..9008).map { it.toString() }

    @Test
    fun resetPicksEveryModelShown() {
        assertEquals(all.toSet(), ForecastModelSelection.defaults(all, provider))
        assertEquals(setOf("9001", "9003"), ForecastModelSelection.defaults(listOf("9001", "9003"), provider))
    }

    @Test
    fun selectionDropsUnknownIdsAndFallsBackToDefaults() {
        assertEquals(all.toSet(), ForecastModelSelection.selection("3,45", provider))
        assertEquals(setOf("9003"), ForecastModelSelection.selection("9003,45", provider))
        assertEquals("", ForecastModelSelection.stored(all.toSet(), provider))
    }

    @Test
    fun everyModelHasASummary() {
        provider.models.forEach { assertNotNull(it.name, it.summary) }
    }
}
