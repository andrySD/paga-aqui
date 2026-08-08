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

/**
 * Native place markers: compact title label above a pin, bottom-center tip.
 *
 * Markers are added directly to [MapView]'s [org.mapsforge.map.layer.Layers]
 * (not GroupLayer). GroupLayer passes null [layerXY] on tap, which crashes
 * [Marker.contains].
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

    private val markersById = linkedMapOf<String, Marker>()
    private val markerTitles = mutableMapOf<String, String>()
    private var markerStyle = MarkerStyle()

    var onMarkerTapped: ((String) -> Unit)? = null

    fun setStyle(style: MarkerStyle) {
        this.markerStyle = style
        val snapshot = markersById.map { (id, marker) ->
            PlaceMarker(
                id = id,
                title = markerTitles[id].orEmpty(),
                lat = marker.latLong.latitude,
                lng = marker.latLong.longitude,
            )
        }
        // Clear so setPlaces rebuilds bitmaps with the new style (same coords/titles
        // would otherwise hit the unchanged-place early-continue).
        clear()
        setPlaces(snapshot)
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
        markerTitles.remove(placeId)
        if (redraw) {
            mapView.layerManager.redrawLayers()
        }
    }

    fun upsertPlace(place: PlaceMarker, redraw: Boolean = true) {
        val layers = mapView.layerManager.layers
        val existing = markersById[place.id]
        if (existing != null &&
            markerTitles[place.id] == place.title &&
            existing.latLong.latitude == place.lat &&
            existing.latLong.longitude == place.lng
        ) {
            return
        }

        existing?.let {
            layers.remove(it)
            it.onDestroy()
        }

        val bitmap = createMarkerBitmap(place.title)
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
                    onMarkerTapped?.invoke(place.id)
                    return true
                }
                return false
            }
        }
        // Layers.add assigns DisplayModel and enables correct tap layerXY.
        layers.add(marker)
        markersById[place.id] = marker
        markerTitles[place.id] = place.title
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
        markerTitles.clear()
    }

    private fun createMarkerBitmap(title: String): MfBitmap {
        val density = mapView.model.displayModel.scaleFactor
        val pinSize = (36f * density).toInt().coerceAtLeast(24)
        val labelMaxWidth = (160f * density).toInt()
        val paddingH = (10f * density).toInt()
        val paddingV = (4f * density).toInt()
        val corner = 8f * density
        val gap = (2f * density).toInt()
        val pinStrokeWidth = 2f * density
        val shadowOffset = 1.5f * density
        val edgePad = (pinStrokeWidth + 1f * density).toInt()

        val textPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = markerStyle.labelForeground
            textSize = 12f * density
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

        val androidBitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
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

        val pinCx = width / 2f
        val pinTop = (labelHeight + gap).toFloat()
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
        // Expand visually by stroking then filling the same silhouette.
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

        forceNearOpaque(androidBitmap)

        return AndroidBitmap(androidBitmap)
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
}
