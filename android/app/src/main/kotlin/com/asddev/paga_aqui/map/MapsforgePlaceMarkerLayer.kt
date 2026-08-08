package com.asddev.paga_aqui.map

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.text.TextPaint
import android.text.TextUtils
import org.mapsforge.core.graphics.Bitmap as MfBitmap
import org.mapsforge.core.model.LatLong
import org.mapsforge.core.model.Point
import org.mapsforge.map.android.graphics.AndroidBitmap
import org.mapsforge.map.android.view.MapView
import org.mapsforge.map.layer.overlay.Marker
import org.mapsforge.map.model.common.Observer

/**
 * Native place markers: compact title label above a pin, bottom-center tip.
 *
 * Markers are added directly to [MapView]'s [org.mapsforge.map.layer.Layers]
 * (not GroupLayer). GroupLayer passes null [layerXY] on tap, which crashes
 * [Marker.contains].
 *
 * Pin/label size follows discrete zoom bands so markers stay readable at street
 * zoom without dominating the basemap when zoomed out (#36).
 */
class MapsforgePlaceMarkerLayer(
    private val mapView: MapView,
) {
    data class PlaceMarker(
        val id: String,
        val title: String,
        val lat: Double,
        val lng: Double,
    )

    data class MarkerStyle(
        val markerColor: Int = Color.parseColor("#1565C0"),
        val labelBackground: Int = Color.parseColor("#FFFFFFFF"),
        val labelForeground: Int = Color.parseColor("#1C1B1F"),
        val shadowColor: Int = Color.parseColor("#28000000"),
    )

    /**
     * Density-independent marker geometry for a zoom band.
     *
     * [BAND_FAR] hides labels; [BAND_MID] uses a compact label; [BAND_NEAR]
     * matches the historical full-size pin + label.
     */
    data class MarkerZoomStyle(
        val pinSizeDp: Float,
        val showLabel: Boolean,
        val textSizeDp: Float,
        val labelMaxWidthDp: Float,
        val paddingHDp: Float,
        val paddingVDp: Float,
        val cornerDp: Float,
        val gapDp: Float,
    )

    private val markersById = linkedMapOf<String, Marker>()
    private val placesById = linkedMapOf<String, PlaceMarker>()
    private var markerStyle = MarkerStyle()
    private var currentBand: Int = bandForZoom(mapView.model.mapViewPosition.zoom)
    private var disposed = false

    private val zoomObserver = Observer {
        if (disposed) return@Observer
        val nextBand = bandForZoom(mapView.model.mapViewPosition.zoom)
        if (nextBand == currentBand) return@Observer
        currentBand = nextBand
        refreshBitmaps(redraw = true)
    }

    var onMarkerTapped: ((String) -> Unit)? = null

    init {
        mapView.model.mapViewPosition.addObserver(zoomObserver)
    }

    fun setStyle(style: MarkerStyle) {
        this.markerStyle = style
        refreshBitmaps(redraw = true)
    }

    fun setPlaces(places: List<PlaceMarker>) {
        val nextIds = places.map { it.id }.toSet()

        for (id in markersById.keys.filter { it !in nextIds }) {
            removePlace(id, redraw = false)
        }

        for (place in places) {
            upsertPlace(place, redraw = false)
        }
        mapView.layerManager.redrawLayers()
    }

    fun removePlace(placeId: String, redraw: Boolean = true) {
        val layers = mapView.layerManager.layers
        markersById.remove(placeId)?.let { marker ->
            layers.remove(marker)
            marker.onDestroy()
        }
        placesById.remove(placeId)
        if (redraw) {
            mapView.layerManager.redrawLayers()
        }
    }

    fun upsertPlace(place: PlaceMarker, redraw: Boolean = true) {
        val layers = mapView.layerManager.layers
        val existing = markersById[place.id]
        val previous = placesById[place.id]
        if (existing != null &&
            previous != null &&
            previous.title == place.title &&
            previous.lat == place.lat &&
            previous.lng == place.lng
        ) {
            return
        }

        if (existing != null &&
            previous != null &&
            previous.lat == place.lat &&
            previous.lng == place.lng
        ) {
            // Same location, title (or style refresh path) — swap bitmap in place.
            placesById[place.id] = place
            applyBitmap(existing, place.title)
            if (redraw) {
                mapView.layerManager.redrawLayers()
            }
            return
        }

        existing?.let {
            layers.remove(it)
            it.onDestroy()
        }

        val bitmap = createMarkerBitmap(place.title, styleForBand(currentBand))
        val placeId = place.id
        val marker = object : Marker(
            LatLong(place.lat, place.lng),
            bitmap,
            0,
            -bitmap.height / 2,
        ) {
            override fun onTap(tapLatLong: LatLong?, layerXY: Point?, tapXY: Point?): Boolean {
                // TouchGestureHandler supplies layerXY from getPosition();
                // never call contains with a null center.
                if (layerXY == null || tapXY == null) return false
                if (contains(layerXY, tapXY, mapView)) {
                    onMarkerTapped?.invoke(placeId)
                    return true
                }
                return false
            }
        }
        // Layers.add assigns DisplayModel and enables correct tap layerXY.
        layers.add(marker)
        markersById[place.id] = marker
        placesById[place.id] = place
        if (redraw) {
            mapView.layerManager.redrawLayers()
        }
    }

    fun clear() {
        val layers = mapView.layerManager.layers
        for ((_, marker) in markersById) {
            layers.remove(marker)
            marker.onDestroy()
        }
        markersById.clear()
        placesById.clear()
    }

    /** Unregisters the zoom observer; safe to call more than once. */
    fun dispose() {
        if (disposed) return
        disposed = true
        mapView.model.mapViewPosition.removeObserver(zoomObserver)
        clear()
    }

    private fun refreshBitmaps(redraw: Boolean) {
        val style = styleForBand(currentBand)
        for ((id, marker) in markersById) {
            val place = placesById[id] ?: continue
            applyBitmap(marker, place.title, style)
        }
        if (redraw) {
            mapView.layerManager.redrawLayers()
        }
    }

    private fun applyBitmap(
        marker: Marker,
        title: String,
        style: MarkerZoomStyle = styleForBand(currentBand),
    ) {
        val bitmap = createMarkerBitmap(title, style)
        // Marker.setBitmap decrements the previous bitmap's refCount.
        marker.setBitmap(bitmap)
        marker.setVerticalOffset(-bitmap.height / 2)
    }

    private fun createMarkerBitmap(title: String, zoomStyle: MarkerZoomStyle): MfBitmap {
        val density = mapView.model.displayModel.scaleFactor
        val pinSize = (zoomStyle.pinSizeDp * density).toInt().coerceAtLeast(12)
        val pinStrokeWidth = (2f * density * (zoomStyle.pinSizeDp / NEAR_PIN_DP)).coerceAtLeast(1f)
        val edgePad = (pinStrokeWidth + 1f * density).toInt()

        val androidBitmap: Bitmap
        if (zoomStyle.showLabel) {
            val labelMaxWidth = (zoomStyle.labelMaxWidthDp * density).toInt()
            val paddingH = (zoomStyle.paddingHDp * density).toInt()
            val paddingV = (zoomStyle.paddingVDp * density).toInt()
            val corner = zoomStyle.cornerDp * density
            val gap = (zoomStyle.gapDp * density).toInt()
            val shadowOffset = 1.5f * density

            val textPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                color = markerStyle.labelForeground
                textSize = zoomStyle.textSizeDp * density
                typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            }

            val ellipsized = TextUtils.ellipsize(
                title,
                textPaint,
                labelMaxWidth.toFloat(),
                TextUtils.TruncateAt.END,
            ).toString()

            val textWidth = textPaint.measureText(ellipsized)
            val textHeight = textPaint.fontMetrics.let { it.descent - it.ascent }
            val labelWidth = (textWidth + paddingH * 2).toInt().coerceAtLeast(pinSize)
            val labelHeight = (textHeight + paddingV * 2).toInt()
            val contentWidth = maxOf(labelWidth, pinSize)
            val width = contentWidth + edgePad * 2
            // Tip stays flush with bitmap bottom so Marker verticalOffset (-height/2) keeps
            // the hotspot on the geographic point.
            val height = labelHeight + gap + pinSize

            androidBitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(androidBitmap)

            val labelLeft = (width - labelWidth) / 2f
            val labelRect = RectF(
                labelLeft,
                0f,
                labelLeft + labelWidth,
                labelHeight.toFloat(),
            )
            val shadowRect = RectF(labelRect).apply { offset(0f, shadowOffset) }
            val shadowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = markerStyle.shadowColor
                style = Paint.Style.FILL
            }
            canvas.drawRoundRect(shadowRect, corner, corner, shadowPaint)

            val opaqueLabelBg = Color.argb(
                255,
                Color.red(markerStyle.labelBackground),
                Color.green(markerStyle.labelBackground),
                Color.blue(markerStyle.labelBackground),
            )
            val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = opaqueLabelBg
                style = Paint.Style.FILL
            }
            canvas.drawRoundRect(labelRect, corner, corner, bgPaint)

            val borderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.argb(
                    40,
                    Color.red(markerStyle.labelForeground),
                    Color.green(markerStyle.labelForeground),
                    Color.blue(markerStyle.labelForeground),
                )
                style = Paint.Style.STROKE
                strokeWidth = 1f * density
            }
            canvas.drawRoundRect(labelRect, corner, corner, borderPaint)

            val textX = labelLeft + paddingH
            val textY = paddingV - textPaint.fontMetrics.ascent
            canvas.drawText(ellipsized, textX, textY, textPaint)

            drawPin(
                canvas = canvas,
                width = width,
                pinTop = (labelHeight + gap).toFloat(),
                pinSize = pinSize,
                pinStrokeWidth = pinStrokeWidth,
            )
        } else {
            val width = pinSize + edgePad * 2
            androidBitmap = Bitmap.createBitmap(width, pinSize, Bitmap.Config.ARGB_8888)
            drawPin(
                canvas = Canvas(androidBitmap),
                width = width,
                pinTop = 0f,
                pinSize = pinSize,
                pinStrokeWidth = pinStrokeWidth,
            )
        }

        forceNearOpaque(androidBitmap)

        return AndroidBitmap(androidBitmap)
    }

    private fun drawPin(
        canvas: Canvas,
        width: Int,
        pinTop: Float,
        pinSize: Int,
        pinStrokeWidth: Float,
    ) {
        val pinCx = width / 2f
        val tipY = pinTop + pinSize
        val r = pinSize * 0.36f
        val cy = pinTop + r

        // Classic GPS teardrop: circle ∪ triangle as one solid region (no holes).
        val head = Path().apply {
            addCircle(pinCx, cy, r, Path.Direction.CW)
        }
        val point = Path().apply {
            moveTo(pinCx - r * 0.72f, cy + r * 0.35f)
            lineTo(pinCx, tipY)
            lineTo(pinCx + r * 0.72f, cy + r * 0.35f)
            close()
        }
        val pinPath = Path().apply {
            op(head, point, Path.Op.UNION)
            fillType = Path.FillType.WINDING
        }

        val opaquePin = Color.argb(
            255,
            Color.red(markerStyle.markerColor),
            Color.green(markerStyle.markerColor),
            Color.blue(markerStyle.markerColor),
        )

        // White outline behind the solid fill for contrast on any basemap color.
        val pinOutline = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            style = Paint.Style.FILL
        }
        val outlinePath = Path(pinPath)
        val outlineStroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            style = Paint.Style.STROKE
            strokeWidth = pinStrokeWidth * 2f
            strokeJoin = Paint.Join.ROUND
            strokeCap = Paint.Cap.ROUND
        }
        canvas.drawPath(outlinePath, outlineStroke)
        canvas.drawPath(outlinePath, pinOutline)

        val pinPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = opaquePin
            style = Paint.Style.FILL
            isDither = false
        }
        canvas.drawPath(pinPath, pinPaint)

        // Solid white center (typical GPS pin), not a "hole" into the map.
        val holePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            style = Paint.Style.FILL
        }
        canvas.drawCircle(pinCx, cy, r * 0.32f, holePaint)
    }

    /**
     * Anti-aliased edges stay soft; semi-transparent fill pixels (a common source of
     * "see-through" pins on Mapsforge) are snapped to fully opaque.
     */
    private fun forceNearOpaque(bitmap: Bitmap) {
        val w = bitmap.width
        val h = bitmap.height
        val pixels = IntArray(w * h)
        bitmap.getPixels(pixels, 0, w, 0, 0, w, h)
        for (i in pixels.indices) {
            val p = pixels[i]
            val a = p ushr 24 and 0xFF
            if (a in 1..254) {
                pixels[i] = if (a >= 64) (p or 0xFF000000.toInt()) else 0
            }
        }
        bitmap.setPixels(pixels, 0, w, 0, 0, w, h)
    }

    companion object {
        const val BAND_FAR = 0
        const val BAND_MID = 1
        const val BAND_NEAR = 2

        const val MID_ZOOM = 12.0
        const val NEAR_ZOOM = 14.5

        const val FAR_PIN_DP = 20f
        const val MID_PIN_DP = 28f
        const val NEAR_PIN_DP = 36f

        fun bandForZoom(zoom: Double): Int = when {
            zoom < MID_ZOOM -> BAND_FAR
            zoom < NEAR_ZOOM -> BAND_MID
            else -> BAND_NEAR
        }

        fun styleForBand(band: Int): MarkerZoomStyle = when (band) {
            BAND_FAR -> MarkerZoomStyle(
                pinSizeDp = FAR_PIN_DP,
                showLabel = false,
                textSizeDp = 0f,
                labelMaxWidthDp = 0f,
                paddingHDp = 0f,
                paddingVDp = 0f,
                cornerDp = 0f,
                gapDp = 0f,
            )
            BAND_MID -> MarkerZoomStyle(
                pinSizeDp = MID_PIN_DP,
                showLabel = true,
                textSizeDp = 10f,
                labelMaxWidthDp = 110f,
                paddingHDp = 8f,
                paddingVDp = 3f,
                cornerDp = 6f,
                gapDp = 2f,
            )
            else -> MarkerZoomStyle(
                pinSizeDp = NEAR_PIN_DP,
                showLabel = true,
                textSizeDp = 12f,
                labelMaxWidthDp = 160f,
                paddingHDp = 10f,
                paddingVDp = 4f,
                cornerDp = 8f,
                gapDp = 2f,
            )
        }
    }
}
