package com.asddev.paga_aqui.map

import android.app.Application
import org.mapsforge.core.util.Parameters
import org.mapsforge.map.android.graphics.AndroidGraphicFactory

/**
 * Process-wide Mapsforge bootstrap. Must run before the first [org.mapsforge.map.android.view.MapView]
 * is constructed.
 */
object MapsforgeRuntime {
    @Volatile
    private var initialized = false

    fun ensureInitialized(application: Application) {
        if (initialized) return
        synchronized(this) {
            if (initialized) return
            AndroidGraphicFactory.createInstance(application)
            // Match the Flutter camera floor (z6.2) and pinch-zoom feel.
            Parameters.FRACTIONAL_ZOOM = true
            // Two worker threads: mid-range Android sweet spot (tune on A23).
            Parameters.NUMBER_OF_THREADS = 2
            initialized = true
        }
    }

    fun clearCaches() {
        AndroidGraphicFactory.clearResourceMemoryCache()
    }
}
