package com.asddev.paga_aqui.map

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import org.mapsforge.core.graphics.Bitmap as MfBitmap
import org.mapsforge.core.graphics.Style
import org.mapsforge.core.model.LatLong
import org.mapsforge.map.android.graphics.AndroidBitmap
import org.mapsforge.map.android.graphics.AndroidGraphicFactory
import org.mapsforge.map.android.view.MapView
import org.mapsforge.map.layer.overlay.Circle
import org.mapsforge.map.layer.overlay.Marker

/**
 * Native "blue dot" for the user's current position: a filled disc with a white
 * ring, plus an optional translucent accuracy halo.
 *
 * The dot and halo never override [org.mapsforge.map.layer.Layer.onTap], so taps
 * fall through to the basemap [org.mapsforge.map.layer.renderer.TileRendererLayer]
 * and the create-place-on-tap flow keeps working when the user taps their dot.
 */
class MapsforgeUserLocationLayer(
    private val mapView: MapView,
) {
    data class UserLocation(
        val lat: Double,
        val lng: Double,
        val color: Int,
        val ring: Int,
        val accuracy: Double?,
    )

    private var marker: Marker? = null
    private var accuracyCircle: Circle? = null
    private var current: UserLocation? = null
    private var disposed = false

    fun setLocation(location: UserLocation) {
        if (disposed) return
        current = location
        render()
    }

    fun clear() {
        val layers = mapView.layerManager.layers
        marker?.let {
            layers.remove(it)
            it.onDestroy()
        }
        accuracyCircle?.let {
            layers.remove(it)
            it.onDestroy()
        }
        marker = null
        accuracyCircle = null
        current = null
        mapView.layerManager.redrawLayers()
    }

    /** Unregisters overlays; the caller keeps the last location for re-apply. */
    fun dispose() {
        if (disposed) return
        disposed = true
        val layers = mapView.layerManager.layers
        marker?.let {
            layers.remove(it)
            it.onDestroy()
        }
        accuracyCircle?.let {
            layers.remove(it)
            it.onDestroy()
        }
        marker = null
        accuracyCircle = null
    }

    private fun render() {
        val location = current ?: return
        val layers = mapView.layerManager.layers
        val position = LatLong(location.lat, location.lng)

        // Accuracy halo (rebuilt each update so radius/color stay in sync).
        accuracyCircle?.let {
            layers.remove(it)
            it.onDestroy()
        }
        accuracyCircle = null
        val accuracy = location.accuracy
        if (accuracy != null && accuracy > 0) {
            val fill = AndroidGraphicFactory.INSTANCE.createPaint().apply {
                color = withAlpha(location.color, 36)
                setStyle(Style.FILL)
            }
            val stroke = AndroidGraphicFactory.INSTANCE.createPaint().apply {
                color = withAlpha(location.color, 90)
                strokeWidth = 2f
                setStyle(Style.STROKE)
            }
            // Cap the halo so a poor-accuracy fix (common on emulators) does not
            // draw a huge circle that swamps the map and hides the dot.
            val radius = accuracy.coerceAtMost(MAX_ACCURACY_METERS).toFloat()
            val circle = Circle(position, radius, fill, stroke)
            layers.add(circle)
            accuracyCircle = circle
        }

        val bitmap = createDotBitmap(location.color, location.ring)
        val existing = marker
        if (existing != null) {
            existing.latLong = position
            // setBitmap decrements the previous bitmap's refCount.
            existing.setBitmap(bitmap)
        } else {
            val dot = Marker(position, bitmap, 0, 0)
            layers.add(dot)
            marker = dot
        }
        mapView.layerManager.redrawLayers()
    }

    private fun createDotBitmap(colorInt: Int, ringInt: Int): MfBitmap {
        val density = mapView.model.displayModel.scaleFactor
        val size = (DOT_DP * density).toInt().coerceAtLeast(12)
        val ringWidth = (RING_DP * density).coerceAtLeast(1f)
        val androidBitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(androidBitmap)
        val center = size / 2f
        val radius = size / 2f

        val ringPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = opaque(ringInt)
            style = Paint.Style.FILL
        }
        canvas.drawCircle(center, center, radius, ringPaint)

        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = opaque(colorInt)
            style = Paint.Style.FILL
        }
        canvas.drawCircle(center, center, (radius - ringWidth).coerceAtLeast(1f), fillPaint)

        return AndroidBitmap(androidBitmap)
    }

    private fun opaque(color: Int): Int =
        Color.argb(255, Color.red(color), Color.green(color), Color.blue(color))

    private fun withAlpha(color: Int, alpha: Int): Int =
        Color.argb(alpha, Color.red(color), Color.green(color), Color.blue(color))

    companion object {
        const val DOT_DP = 18f
        const val RING_DP = 2.5f

        /** Max drawn accuracy-halo radius (meters) so it never swamps the map. */
        const val MAX_ACCURACY_METERS = 60.0
    }
}
