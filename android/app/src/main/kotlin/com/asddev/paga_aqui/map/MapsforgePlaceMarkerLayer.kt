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
        val labelBackground: Int = Color.parseColor("#F2FFFFFF"),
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
        setPlaces(snapshot)
    }

    fun setPlaces(places: List<PlaceMarker>) {
        val layers = mapView.layerManager.layers
        val nextIds = places.map { it.id }.toSet()

        for (id in markersById.keys.filter { it !in nextIds }) {
            markersById.remove(id)?.let { marker ->
                layers.remove(marker)
                marker.onDestroy()
            }
            markerTitles.remove(id)
        }

        for (place in places) {
            val existing = markersById[place.id]
            if (existing != null &&
                markerTitles[place.id] == place.title &&
                existing.latLong.latitude == place.lat &&
                existing.latLong.longitude == place.lng
            ) {
                continue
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
        }
        mapView.layerManager.redrawLayers()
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
        val labelMaxWidth = (112f * density).toInt()
        val paddingH = (8f * density).toInt()
        val paddingV = (3f * density).toInt()
        val corner = 8f * density
        val gap = (2f * density).toInt()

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
        val width = maxOf(labelWidth, pinSize)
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
        val shadowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = markerStyle.shadowColor
            setShadowLayer(6f * density, 0f, 1f * density, markerStyle.shadowColor)
        }
        canvas.drawRoundRect(labelRect, corner, corner, shadowPaint)
        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = markerStyle.labelBackground
        }
        canvas.drawRoundRect(labelRect, corner, corner, bgPaint)

        val textX = labelLeft + paddingH
        val textY = paddingV - textPaint.fontMetrics.ascent
        canvas.drawText(ellipsized, textX, textY, textPaint)

        val pinCx = width / 2f
        val pinTop = (labelHeight + gap).toFloat()
        val pinPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = markerStyle.markerColor
        }
        val path = Path()
        val r = pinSize * 0.38f
        val cy = pinTop + r
        path.addCircle(pinCx, cy, r, Path.Direction.CW)
        path.moveTo(pinCx - r * 0.65f, cy + r * 0.5f)
        path.lineTo(pinCx, pinTop + pinSize)
        path.lineTo(pinCx + r * 0.65f, cy + r * 0.5f)
        path.close()
        canvas.drawPath(path, pinPaint)
        val holePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE }
        canvas.drawCircle(pinCx, cy, r * 0.35f, holePaint)

        return AndroidBitmap(androidBitmap)
    }
}
