package com.asddev.paga_aqui.map

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.SystemClock
import android.view.Surface
import org.mapsforge.core.graphics.Bitmap as MfBitmap
import org.mapsforge.core.graphics.Style
import org.mapsforge.core.model.LatLong
import org.mapsforge.map.android.graphics.AndroidBitmap
import org.mapsforge.map.android.graphics.AndroidGraphicFactory
import org.mapsforge.map.android.view.MapView
import org.mapsforge.map.layer.overlay.Circle
import org.mapsforge.map.layer.overlay.Marker
import kotlin.math.roundToInt

/**
 * Native user-location marker: disc (no heading) or directional arrow.
 *
 * Device heading is read from [SensorManager] (rotation vector / magnetic
 * orientation) on the Android side so the arrow stays snappy without Flutter
 * MethodChannel round-trips. Optional [UserLocation.heading] seeds the arrow
 * until the first sensor sample (e.g. GPS course).
 *
 * Taps fall through (no [Layer.onTap] override) so create-place still works.
 */
class MapsforgeUserLocationLayer(
    private val mapView: MapView,
) : SensorEventListener {
    data class UserLocation(
        val lat: Double,
        val lng: Double,
        val color: Int,
        val ring: Int,
        val accuracy: Double?,
        val heading: Double? = null,
    )

    private val sensorManager =
        mapView.context.applicationContext.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    @Suppress("DEPRECATION")
    private val rotationSensor: Sensor? =
        sensorManager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            ?: sensorManager.getDefaultSensor(Sensor.TYPE_ORIENTATION)

    private val rotationMatrix = FloatArray(9)
    private val orientation = FloatArray(3)

    private var marker: Marker? = null
    private var accuracyCircle: Circle? = null
    private var current: UserLocation? = null
    private var disposed = false
    private var sensorListening = false
    private var lastDrawnHeadingBucket: Int? = null
    private var lastSensorRenderAtMs = 0L

    fun setLocation(location: UserLocation) {
        if (disposed) return
        // Prefer live sensor heading over Flutter GPS course once sensors run.
        val merged = when {
            sensorListening && current?.heading != null ->
                location.copy(heading = current?.heading)
            location.heading == null && current?.heading != null ->
                location.copy(heading = current?.heading)
            else -> location
        }
        current = merged
        render(full = true)
        startHeadingSensor()
    }

    /**
     * Fast path: rotate the arrow without rebuilding the accuracy halo.
     * Used for sensor updates and optional Flutter GPS-course seed.
     */
    fun setHeading(heading: Double?) {
        if (disposed) return
        val location = current ?: return
        val sanitized = if (heading != null && heading.isFinite()) {
            normalizeDegrees(heading)
        } else {
            null
        }
        current = location.copy(heading = sanitized)
        render(full = false)
    }

    fun clear() {
        stopHeadingSensor()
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
        lastDrawnHeadingBucket = null
        mapView.layerManager.redrawLayers()
    }

    fun dispose() {
        if (disposed) return
        disposed = true
        stopHeadingSensor()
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

    private fun startHeadingSensor() {
        if (disposed || sensorListening) return
        val sensor = rotationSensor ?: return
        sensorListening = sensorManager.registerListener(
            this,
            sensor,
            SensorManager.SENSOR_DELAY_GAME,
        )
    }

    private fun stopHeadingSensor() {
        if (!sensorListening) return
        sensorManager.unregisterListener(this)
        sensorListening = false
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (disposed || event == null || current == null) return
        val now = SystemClock.elapsedRealtime()
        if (now - lastSensorRenderAtMs < SENSOR_MIN_INTERVAL_MS) return

        val heading = headingFromEvent(event) ?: return
        val previous = current?.heading
        if (previous != null && headingDelta(previous, heading) < HEADING_MIN_DELTA_DEGREES) {
            return
        }
        lastSensorRenderAtMs = now
        setHeading(heading)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    @Suppress("DEPRECATION")
    private fun headingFromEvent(event: SensorEvent): Double? {
        return when (event.sensor.type) {
            Sensor.TYPE_ROTATION_VECTOR -> {
                SensorManager.getRotationMatrixFromVector(rotationMatrix, event.values)
                SensorManager.getOrientation(rotationMatrix, orientation)
                val azimuthRad = orientation[0].toDouble()
                if (!azimuthRad.isFinite()) return null
                adjustForDisplayRotation(Math.toDegrees(azimuthRad))
            }
            Sensor.TYPE_ORIENTATION -> {
                val azimuth = event.values[0].toDouble()
                if (!azimuth.isFinite()) return null
                adjustForDisplayRotation(azimuth)
            }
            else -> null
        }
    }

    /** Map sensor azimuth (device coordinates) onto screen-up / map-north. */
    private fun adjustForDisplayRotation(azimuthDegrees: Double): Double {
        val display = mapView.display
            ?: return normalizeDegrees(azimuthDegrees)
        val adjustment = when (display.rotation) {
            Surface.ROTATION_90 -> 90.0
            Surface.ROTATION_180 -> 180.0
            Surface.ROTATION_270 -> 270.0
            else -> 0.0
        }
        return normalizeDegrees(azimuthDegrees - adjustment)
    }

    private fun render(full: Boolean) {
        val location = current ?: return
        val layers = mapView.layerManager.layers
        val position = LatLong(location.lat, location.lng)

        if (full) {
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
                val radius = accuracy.coerceAtMost(MAX_ACCURACY_METERS).toFloat()
                val circle = Circle(position, radius, fill, stroke)
                layers.add(circle)
                accuracyCircle = circle
            }
        } else {
            accuracyCircle?.setLatLong(position)
        }

        val heading = location.heading
        if (heading != null && heading.isFinite()) {
            val bucket = quantizeHeading(heading)
            if (!full && lastDrawnHeadingBucket == bucket && marker != null) {
                marker?.latLong = position
                mapView.layerManager.redrawLayers()
                return
            }
            lastDrawnHeadingBucket = bucket
            applyMarker(position, createArrowBitmap(location.color, location.ring, bucket.toFloat()))
        } else {
            lastDrawnHeadingBucket = null
            applyMarker(position, createDotBitmap(location.color, location.ring))
        }
        mapView.layerManager.redrawLayers()
    }

    private fun applyMarker(position: LatLong, bitmap: MfBitmap) {
        val layers = mapView.layerManager.layers
        val existing = marker
        if (existing != null) {
            existing.latLong = position
            existing.setBitmap(bitmap)
        } else {
            val dot = Marker(position, bitmap, 0, 0)
            layers.add(dot)
            marker = dot
        }
    }

    private fun quantizeHeading(heading: Double): Int {
        val normalized = normalizeDegrees(heading)
        return (normalized / HEADING_BUCKET_DEGREES).roundToInt() * HEADING_BUCKET_DEGREES % 360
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

    private fun createArrowBitmap(
        colorInt: Int,
        ringInt: Int,
        screenHeadingDegrees: Float,
    ): MfBitmap {
        val density = mapView.model.displayModel.scaleFactor
        val size = (ARROW_DP * density).toInt().coerceAtLeast(24)
        val androidBitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(androidBitmap)
        val center = size / 2f

        canvas.save()
        canvas.rotate(screenHeadingDegrees, center, center)

        val path = arrowPath(size.toFloat())

        val shadowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(50, 0, 0, 0)
            style = Paint.Style.FILL
        }
        canvas.save()
        canvas.translate(0f, density)
        canvas.drawPath(path, shadowPaint)
        canvas.restore()

        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = opaque(colorInt)
            style = Paint.Style.FILL
        }
        canvas.drawPath(path, fillPaint)

        val ringPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = opaque(ringInt)
            style = Paint.Style.STROKE
            strokeWidth = (ARROW_RING_DP * density).coerceAtLeast(1.5f)
            strokeJoin = Paint.Join.ROUND
            strokeCap = Paint.Cap.ROUND
        }
        canvas.drawPath(path, ringPaint)

        val hubPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = opaque(ringInt)
            style = Paint.Style.FILL
        }
        canvas.drawCircle(center, center + size * 0.06f, (HUB_DP * density).coerceAtLeast(2f), hubPaint)

        canvas.restore()
        return AndroidBitmap(androidBitmap)
    }

    private fun arrowPath(size: Float): Path {
        val cx = size / 2f
        val tipY = size * 0.10f
        val wingY = size * 0.72f
        val baseY = size * 0.82f
        val halfWing = size * 0.34f
        val halfNeck = size * 0.10f
        return Path().apply {
            moveTo(cx, tipY)
            lineTo(cx + halfWing, wingY)
            lineTo(cx + halfNeck, wingY - size * 0.06f)
            lineTo(cx + halfNeck, baseY)
            lineTo(cx - halfNeck, baseY)
            lineTo(cx - halfNeck, wingY - size * 0.06f)
            lineTo(cx - halfWing, wingY)
            close()
        }
    }

    private fun opaque(color: Int): Int =
        Color.argb(255, Color.red(color), Color.green(color), Color.blue(color))

    private fun withAlpha(color: Int, alpha: Int): Int =
        Color.argb(alpha, Color.red(color), Color.green(color), Color.blue(color))

    companion object {
        const val DOT_DP = 18f
        const val RING_DP = 2.5f
        const val ARROW_DP = 30f
        const val ARROW_RING_DP = 1.75f
        const val HUB_DP = 2.5f
        /** 1° buckets keep the arrow smooth without redrawing every micro-degree. */
        const val HEADING_BUCKET_DEGREES = 1
        const val HEADING_MIN_DELTA_DEGREES = 0.75
        const val SENSOR_MIN_INTERVAL_MS = 16L
        const val MAX_ACCURACY_METERS = 60.0

        fun normalizeDegrees(degrees: Double): Double {
            var value = degrees % 360.0
            if (value < 0) value += 360.0
            return value
        }

        fun headingDelta(a: Double, b: Double): Double {
            val raw = kotlin.math.abs(a - b) % 360.0
            return if (raw > 180.0) 360.0 - raw else raw
        }
    }
}
