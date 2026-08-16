package com.asddev.paga_aqui.map

/**
 * Slow in-place hop: one main lift, a small second settle, then rest.
 *
 * Time [t] is linear 0..1 over [DURATION_MS]. Lift and shadow are derived
 * from the same fraction so they stay in sync without MapView.
 */
object MarkerBounceMotion {
    const val DURATION_MS = 1800L
    const val MAX_LIFT_DP = 10f

    const val PEAK_T = 0.35f
    const val TROUGH_T = 0.55f
    const val SECOND_PEAK_T = 0.72f
    const val TROUGH_FRACTION = 0.15f
    const val SECOND_PEAK_FRACTION = 0.40f

    /** Ellipse width as a fraction of the current pin size. */
    const val SHADOW_WIDTH_PIN_RATIO = 0.72f

    /** Ellipse height as a fraction of the current pin size. */
    const val SHADOW_HEIGHT_PIN_RATIO = 0.28f

    /** Ground blob shrinks as the pin lifts (1 at rest, this at peak). */
    const val SHADOW_MIN_SCALE = 0.62f

    fun liftFraction(t: Float): Float {
        val x = t.coerceIn(0f, 1f)
        if (x <= 0f || x >= 1f) return 0f
        return when {
            x <= PEAK_T -> easeOutCubic(x / PEAK_T)
            x <= TROUGH_T -> lerp(1f, TROUGH_FRACTION, (x - PEAK_T) / (TROUGH_T - PEAK_T))
            x <= SECOND_PEAK_T -> lerp(
                TROUGH_FRACTION,
                SECOND_PEAK_FRACTION,
                (x - TROUGH_T) / (SECOND_PEAK_T - TROUGH_T),
            )
            else -> lerp(
                SECOND_PEAK_FRACTION,
                0f,
                (x - SECOND_PEAK_T) / (1f - SECOND_PEAK_T),
            )
        }
    }

    fun shadowOpacity(liftFraction: Float): Float = liftFraction.coerceIn(0f, 1f)

    fun shadowScale(liftFraction: Float): Float {
        val fraction = liftFraction.coerceIn(0f, 1f)
        return lerp(1f, SHADOW_MIN_SCALE, fraction)
    }

    fun liftPx(liftFraction: Float, density: Float): Int =
        (MAX_LIFT_DP * density * liftFraction.coerceIn(0f, 1f)).toInt()

    /** Mapsforge hotspot: bitmap bottom at the geo point, plus extra lift. */
    fun verticalOffset(bitmapHeight: Int, liftPx: Int): Int = -bitmapHeight / 2 - liftPx

    private fun lerp(start: Float, end: Float, t: Float): Float {
        val x = t.coerceIn(0f, 1f)
        return start + (end - start) * x
    }

    private fun easeOutCubic(t: Float): Float {
        val x = 1f - t.coerceIn(0f, 1f)
        return 1f - x * x * x
    }
}

/**
 * Tracks which place is looping. Same-id [start] keeps the current cycle so
 * a re-select does not hitch the hop. Switch or [stop] ends it.
 */
class MarkerBounceSession {
    var bouncingPlaceId: String? = null
        private set
    var progress: Float = 0f
        private set

    /**
     * Begins a loop. Returns the previous id when switching places so the
     * caller can reset that marker; null when the same id is already looping.
     */
    fun start(placeId: String): String? {
        if (placeId == bouncingPlaceId) return null
        val previous = bouncingPlaceId
        bouncingPlaceId = placeId
        progress = 0f
        return previous
    }

    fun tick(progress: Float) {
        this.progress = progress.coerceIn(0f, 1f)
    }

    fun stop() {
        bouncingPlaceId = null
        progress = 0f
    }

    fun isBouncing(placeId: String): Boolean = bouncingPlaceId == placeId

    fun liftFraction(): Float = MarkerBounceMotion.liftFraction(progress)

    fun shadowOpacity(): Float = MarkerBounceMotion.shadowOpacity(liftFraction())

    fun shadowScale(): Float = MarkerBounceMotion.shadowScale(liftFraction())
}
