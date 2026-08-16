package com.asddev.paga_aqui.map

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Pure-JVM checks for the selected-marker hop curve and session resets.
 * Full overlay animation needs a device MapView.
 */
class MarkerBounceMotionTest {
    @Test
    fun restFramesHaveNoLiftOrShadow() {
        for (t in floatArrayOf(0f, 1f, -0.2f, 1.4f)) {
            val lift = MarkerBounceMotion.liftFraction(t)
            assertEquals("t=$t", 0f, lift, 0.0f)
            assertEquals("t=$t", 0f, MarkerBounceMotion.shadowOpacity(lift), 0.0f)
            assertEquals("t=$t", 1f, MarkerBounceMotion.shadowScale(lift), 0.0f)
        }
    }

    @Test
    fun peakUsesMaxLiftAndStrongestShadow() {
        val peak = MarkerBounceMotion.liftFraction(MarkerBounceMotion.PEAK_T)
        assertEquals(1f, peak, 0.001f)
        assertEquals(1f, MarkerBounceMotion.shadowOpacity(peak), 0.0f)
        assertEquals(
            MarkerBounceMotion.SHADOW_MIN_SCALE,
            MarkerBounceMotion.shadowScale(peak),
            0.0f,
        )
        assertTrue(
            MarkerBounceMotion.liftPx(peak, density = 2f) >
                MarkerBounceMotion.liftPx(0.1f, density = 2f),
        )
    }

    @Test
    fun midHopShadowSitsBetweenRestAndPeak() {
        val mid = MarkerBounceMotion.liftFraction(0.2f)
        assertTrue(mid > 0f)
        assertTrue(mid < 1f)
        val opacity = MarkerBounceMotion.shadowOpacity(mid)
        val scale = MarkerBounceMotion.shadowScale(mid)
        assertTrue(opacity > 0f && opacity < 1f)
        assertTrue(scale > MarkerBounceMotion.SHADOW_MIN_SCALE && scale < 1f)
    }

    @Test
    fun secondSettleBumpRisesAfterFirstDrop() {
        val trough = MarkerBounceMotion.liftFraction(MarkerBounceMotion.TROUGH_T)
        val second = MarkerBounceMotion.liftFraction(MarkerBounceMotion.SECOND_PEAK_T)
        assertEquals(MarkerBounceMotion.TROUGH_FRACTION, trough, 0.001f)
        assertEquals(MarkerBounceMotion.SECOND_PEAK_FRACTION, second, 0.001f)
        assertTrue(second > trough)
        assertTrue(second < 1f)
    }

    @Test
    fun verticalOffsetKeepsHotspotThenAddsLift() {
        assertEquals(-40, MarkerBounceMotion.verticalOffset(bitmapHeight = 80, liftPx = 0))
        assertEquals(-50, MarkerBounceMotion.verticalOffset(bitmapHeight = 80, liftPx = 10))
    }

    @Test
    fun switchingPlaceResetsProgressAndReportsPreviousId() {
        val session = MarkerBounceSession()
        session.start("a")
        session.tick(MarkerBounceMotion.PEAK_T)
        assertEquals("a", session.bouncingPlaceId)
        assertEquals(1f, session.liftFraction(), 0.001f)

        val previous = session.start("b")
        assertEquals("a", previous)
        assertEquals("b", session.bouncingPlaceId)
        assertEquals(0f, session.progress, 0.0f)
        assertEquals(0f, session.liftFraction(), 0.0f)
        assertEquals(0f, session.shadowOpacity(), 0.0f)
        assertEquals(1f, session.shadowScale(), 0.0f)
    }

    @Test
    fun sameIdKeepsProgressSoTheLoopDoesNotHitch() {
        val session = MarkerBounceSession()
        session.start("a")
        session.tick(MarkerBounceMotion.PEAK_T)
        assertNull(session.start("a"))
        assertEquals("a", session.bouncingPlaceId)
        assertEquals(MarkerBounceMotion.PEAK_T, session.progress, 0.0f)
        assertEquals(1f, session.liftFraction(), 0.001f)
    }

    @Test
    fun stopClearsSessionSoUnknownIdsStayIdle() {
        val session = MarkerBounceSession()
        session.start("a")
        session.stop()
        assertNull(session.bouncingPlaceId)
        assertEquals(0f, session.progress, 0.0f)
        assertTrue(!session.isBouncing("a"))
        assertTrue(!session.isBouncing("missing"))
    }
}
