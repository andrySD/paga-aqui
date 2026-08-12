package com.asddev.paga_aqui.map

import org.mapsforge.core.graphics.Color
import org.mapsforge.core.graphics.Style
import org.mapsforge.core.model.LatLong
import org.mapsforge.map.android.graphics.AndroidGraphicFactory
import org.mapsforge.map.android.view.MapView
import org.mapsforge.map.layer.overlay.Polyline

/**
 * Single route polyline drawn above the basemap and below markers.
 */
class MapsforgeRouteLayer(
    private val mapView: MapView,
) {
    private var polyline: Polyline? = null

    fun setRoute(points: List<LatLong>, color: Int) {
        if (points.size < 2) {
            clear()
            return
        }
        val stroke = AndroidGraphicFactory.INSTANCE.createPaint().apply {
            setColor(opaque(color))
            setStyle(Style.STROKE)
            setStrokeWidth(6f * mapView.model.displayModel.scaleFactor)
        }
        val route = polyline ?: Polyline(stroke, AndroidGraphicFactory.INSTANCE).also { fresh ->
            val insertAt = minOf(1, mapView.layerManager.layers.size())
            mapView.layerManager.layers.add(insertAt, fresh)
            polyline = fresh
        }
        route.setPaintStroke(stroke)
        route.setPoints(points)
        mapView.layerManager.redrawLayers()
    }

    fun clear() {
        polyline?.clear()
        mapView.layerManager.redrawLayers()
    }

    fun dispose() {
        polyline?.let { route ->
            mapView.layerManager.layers.remove(route)
            route.onDestroy()
        }
        polyline = null
    }

    private fun opaque(color: Int): Int = android.graphics.Color.argb(
        255,
        android.graphics.Color.red(color),
        android.graphics.Color.green(color),
        android.graphics.Color.blue(color),
    )
}
