package com.asddev.paga_aqui.map

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.text.TextPaint
import android.text.TextUtils
import androidx.core.content.ContextCompat
import androidx.core.graphics.drawable.DrawableCompat
import com.asddev.paga_aqui.R
import org.mapsforge.core.graphics.Bitmap as MfBitmap
import org.mapsforge.core.model.LatLong
import org.mapsforge.core.model.Point
import org.mapsforge.map.android.graphics.AndroidBitmap
import org.mapsforge.map.android.view.MapView
import org.mapsforge.map.layer.overlay.Marker
import org.mapsforge.map.model.common.Observer

/**
 * Native place markers: compact title label above a Material [location_on] pin.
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
        val needsAttention: Boolean = false,
    )

    data class MarkerStyle(
        val markerColor: Int = Color.parseColor("#1E88E5"),
        val attentionMarkerColor: Int = Color.parseColor("#E53935"),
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
            previous.lng == place.lng &&
            previous.needsAttention == place.needsAttention
        ) {
            return
        }

        if (existing != null &&
            previous != null &&
            previous.lat == place.lat &&
            previous.lng == place.lng
        ) {
            // Same location, title/report-status changed — swap bitmap in place.
            placesById[place.id] = place
            applyBitmap(existing, place.title, needsAttention = place.needsAttention)
            if (redraw) {
                mapView.layerManager.redrawLayers()
            }
            return
        }

        existing?.let {
            layers.remove(it)
            it.onDestroy()
        }

        val bitmap = createMarkerBitmap(
            place.title,
            styleForBand(currentBand),
            place.needsAttention,
        )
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
            applyBitmap(marker, place.title, place.needsAttention, style)
        }
        if (redraw) {
            mapView.layerManager.redrawLayers()
        }
    }

    private fun applyBitmap(
        marker: Marker,
        title: String,
        needsAttention: Boolean,
        style: MarkerZoomStyle = styleForBand(currentBand),
    ) {
        val bitmap = createMarkerBitmap(title, style, needsAttention)
        // Marker.setBitmap decrements the previous bitmap's refCount.
        marker.setBitmap(bitmap)
        marker.setVerticalOffset(-bitmap.height / 2)
    }

    private fun createMarkerBitmap(
        title: String,
        zoomStyle: MarkerZoomStyle,
        needsAttention: Boolean,
    ): MfBitmap {
        val density = mapView.model.displayModel.scaleFactor
        val pinSize = (zoomStyle.pinSizeDp * density).toInt().coerceAtLeast(12)

        val androidBitmap: Bitmap
        if (zoomStyle.showLabel) {
            val labelMaxWidth = (zoomStyle.labelMaxWidthDp * density).toInt()
            val paddingH = (zoomStyle.paddingHDp * density).toInt()
            val paddingV = (zoomStyle.paddingVDp * density).toInt()
            val corner = zoomStyle.cornerDp * density
            val gap = (zoomStyle.gapDp * density).toInt()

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
            val width = contentWidth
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

            val textX = labelLeft + paddingH
            val textY = paddingV - textPaint.fontMetrics.ascent
            canvas.drawText(ellipsized, textX, textY, textPaint)

            drawMaterialPin(
                canvas = canvas,
                width = width,
                pinTop = (labelHeight + gap).toFloat(),
                pinSize = pinSize,
                needsAttention = needsAttention,
            )
        } else {
            androidBitmap = Bitmap.createBitmap(pinSize, pinSize, Bitmap.Config.ARGB_8888)
            drawMaterialPin(
                canvas = Canvas(androidBitmap),
                width = pinSize,
                pinTop = 0f,
                pinSize = pinSize,
                needsAttention = needsAttention,
            )
        }

        return AndroidBitmap(androidBitmap)
    }

    /**
     * Draws Material Design [R.drawable.ic_location_on] tinted to [MarkerStyle.markerColor].
     *
     * The Material glyph has a transparent center hole — fill that disc with the
     * theme label background so the basemap does not show through, without a
     * white halo around the outside of the pin.
     */
    private fun drawMaterialPin(
        canvas: Canvas,
        width: Int,
        pinTop: Float,
        pinSize: Int,
        needsAttention: Boolean = false,
    ) {
        val raw = ContextCompat.getDrawable(mapView.context, R.drawable.ic_location_on) ?: return
        val drawable = DrawableCompat.wrap(raw.mutate())
        val left = ((width - pinSize) / 2f).toInt()
        val top = pinTop.toInt()
        val right = left + pinSize
        // Inset 1px from bitmap bottom so the Material tip AA is not clipped.
        val bottom = top + pinSize - 1

        // location_on viewport 24x24: inner hole centered at (12, 9), radius 2.5.
        val cx = left + pinSize * (12f / 24f)
        val cy = top + pinSize * (9f / 24f)
        val holeRadius = pinSize * (2.5f / 24f) * 1.15f // slight overfill so map never peeks
        val holePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(
                255,
                Color.red(markerStyle.labelBackground),
                Color.green(markerStyle.labelBackground),
                Color.blue(markerStyle.labelBackground),
            )
            style = Paint.Style.FILL
        }
        canvas.drawCircle(cx, cy, holeRadius, holePaint)

        DrawableCompat.setTint(drawable, opaqueMarkerColor(needsAttention))
        drawable.setBounds(left, top, right, bottom)
        drawable.draw(canvas)
    }

    private fun opaqueMarkerColor(needsAttention: Boolean): Int {
        val color = if (needsAttention) {
            markerStyle.attentionMarkerColor
        } else {
            markerStyle.markerColor
        }
        return Color.argb(255, Color.red(color), Color.green(color), Color.blue(color))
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
