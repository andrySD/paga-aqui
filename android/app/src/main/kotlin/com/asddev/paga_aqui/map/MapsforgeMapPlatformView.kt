package com.asddev.paga_aqui.map

import android.content.Context
import android.graphics.Color
import android.os.Handler
import android.os.Looper
import android.view.View
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.mapsforge.core.model.BoundingBox
import org.mapsforge.core.model.LatLong
import org.mapsforge.core.model.Point
import org.mapsforge.map.android.graphics.AndroidGraphicFactory
import org.mapsforge.map.android.util.AndroidUtil
import org.mapsforge.map.android.view.MapView
import org.mapsforge.map.datastore.MapDataStore
import org.mapsforge.map.layer.cache.TileCache
import org.mapsforge.map.layer.renderer.TileRendererLayer
import org.mapsforge.map.reader.MapFile
import org.mapsforge.map.rendertheme.internal.MapsforgeThemes

/**
 * Embeds Mapsforge [MapView] as a Flutter PlatformView.
 *
 * Channel: `com.asddev.paga_aqui/mapsforge_map_<viewId>`
 *
 * Flutter → Android: `setPlaces`, `zoomBy`, `reload`, `setMarkerStyle`
 * Android → Flutter: `mapReady`, `mapError`, `mapTap`, `markerTap`
 */
class MapsforgeMapPlatformView(
    private val context: Context,
    private val viewId: Int,
    creationParams: Map<*, *>?,
    messenger: BinaryMessenger,
) : PlatformView, MethodChannel.MethodCallHandler {

    private val mainHandler = Handler(Looper.getMainLooper())
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val channel = MethodChannel(
        messenger,
        "com.asddev.paga_aqui/mapsforge_map_$viewId",
    )

    private val mapView: MapView = MapView(context)
    private var mapFile: MapDataStore? = null
    private var tileCache: TileCache? = null
    private var tileRendererLayer: TileRendererLayer? = null
    private var markerLayer: MapsforgePlaceMarkerLayer? = null
    private var loadJob: Job? = null
    private var disposed = false

    private val south: Double
    private val west: Double
    private val north: Double
    private val east: Double
    private val centerLat: Double
    private val centerLng: Double
    private val initialZoom: Double
    private val minZoom: Byte
    private val maxZoom: Byte

    init {
        MapsforgeRuntime.ensureInitialized(context.applicationContext as android.app.Application)
        channel.setMethodCallHandler(this)

        south = (creationParams?.get("south") as? Number)?.toDouble() ?: 19.7
        west = (creationParams?.get("west") as? Number)?.toDouble() ?: -85.0
        north = (creationParams?.get("north") as? Number)?.toDouble() ?: 23.4
        east = (creationParams?.get("east") as? Number)?.toDouble() ?: -74.0
        centerLat = (creationParams?.get("centerLat") as? Number)?.toDouble() ?: 21.5
        centerLng = (creationParams?.get("centerLng") as? Number)?.toDouble() ?: -79.5
        initialZoom = (creationParams?.get("initialZoom") as? Number)?.toDouble() ?: 6.2
        minZoom = ((creationParams?.get("minZoom") as? Number)?.toInt() ?: 5).toByte()
        maxZoom = ((creationParams?.get("maxZoom") as? Number)?.toInt() ?: 21).toByte()

        configureMapView()
        loadBasemap()
    }

    override fun getView(): View = mapView

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setPlaces" -> {
                @Suppress("UNCHECKED_CAST")
                val places = call.arguments as? List<Map<String, Any?>> ?: emptyList()
                markerLayer?.setPlaces(
                    places.mapNotNull { raw ->
                        parsePlaceMarker(raw)
                    },
                )
                result.success(null)
            }

            "removePlace" -> {
                val placeId = call.arguments as? String
                if (placeId != null) {
                    markerLayer?.removePlace(placeId)
                }
                result.success(null)
            }

            "upsertPlace" -> {
                @Suppress("UNCHECKED_CAST")
                val raw = call.arguments as? Map<String, Any?>
                val place = raw?.let { parsePlaceMarker(it) }
                if (place != null) {
                    markerLayer?.upsertPlace(place)
                }
                result.success(null)
            }

            "zoomBy" -> {
                val delta = (call.argument<Number>("delta"))?.toDouble() ?: 0.0
                val position = mapView.model.mapViewPosition
                val next = (position.zoom + delta).coerceIn(minZoom.toDouble(), maxZoom.toDouble())
                position.setZoom(next, true)
                result.success(null)
            }

            "reload" -> {
                loadBasemap()
                result.success(null)
            }

            "setMarkerStyle" -> {
                val args = call.arguments as? Map<*, *>
                markerLayer?.setStyle(
                    MapsforgePlaceMarkerLayer.MarkerStyle(
                        markerColor = parseColor(args?.get("markerColor"), Color.parseColor("#1565C0")),
                        labelBackground = parseColor(args?.get("labelBackground"), Color.parseColor("#FFFFFFFF")),
                        labelForeground = parseColor(args?.get("labelForeground"), Color.parseColor("#1C1B1F")),
                        shadowColor = parseColor(args?.get("shadowColor"), Color.parseColor("#28000000")),
                    ),
                )
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }

    override fun dispose() {
        if (disposed) return
        disposed = true
        loadJob?.cancel()
        scope.cancel()
        channel.setMethodCallHandler(null)
        tearDownLayers()
        mapView.destroyAll()
        MapsforgeRuntime.clearCaches()
    }

    private fun configureMapView() {
        mapView.isClickable = true
        mapView.mapScaleBar.isVisible = false
        mapView.setBuiltInZoomControls(false)
        mapView.touchGestureHandler.isRotationEnabled = false

        val position = mapView.model.mapViewPosition
        position.setZoomLevelMin(minZoom)
        position.setZoomLevelMax(maxZoom)
        position.setMapLimit(BoundingBox(south, west, north, east))
        position.setCenter(LatLong(centerLat, centerLng))
        position.setZoom(initialZoom, false)
    }

    private fun loadBasemap() {
        loadJob?.cancel()
        loadJob = scope.launch {
            try {
                tearDownLayers()
                val file = withContext(Dispatchers.IO) {
                    MapsforgeMapAssetInstaller.ensureInstalled(context)
                }
                if (disposed) return@launch

                val store = MapFile(file)
                mapFile = store

                val cache = AndroidUtil.createTileCache(
                    context,
                    "cuba_mapsforge_v${MapsforgeMapAssetInstaller.ASSET_VERSION}",
                    mapView.model.displayModel.tileSize,
                    1.0f,
                    mapView.model.frameBufferModel.overdrawFactor,
                )
                tileCache = cache

                val layer = object : TileRendererLayer(
                    cache,
                    store,
                    mapView.model.mapViewPosition,
                    AndroidGraphicFactory.INSTANCE,
                ) {
                    override fun onTap(tapLatLong: LatLong?, layerXY: Point?, tapXY: Point?): Boolean {
                        if (tapLatLong != null) {
                            emit(
                                "mapTap",
                                mapOf(
                                    "lat" to tapLatLong.latitude,
                                    "lng" to tapLatLong.longitude,
                                ),
                            )
                            return true
                        }
                        return false
                    }
                }
                layer.setXmlRenderTheme(MapsforgeThemes.DEFAULT)
                tileRendererLayer = layer
                mapView.layerManager.layers.add(layer)

                val markers = MapsforgePlaceMarkerLayer(mapView)
                markers.onMarkerTapped = { placeId ->
                    emit("markerTap", mapOf("placeId" to placeId))
                }
                markerLayer = markers

                emit("mapReady", null)
            } catch (error: Exception) {
                emit(
                    "mapError",
                    mapOf(
                        "code" to "mapTileLoadError",
                        "message" to (error.message ?: error.javaClass.simpleName),
                    ),
                )
            }
        }
    }

    private fun tearDownLayers() {
        markerLayer?.dispose()
        markerLayer = null
        tileRendererLayer?.let {
            mapView.layerManager.layers.remove(it)
            it.onDestroy()
        }
        tileRendererLayer = null
        tileCache?.destroy()
        tileCache = null
        mapFile?.close()
        mapFile = null
    }

    private fun emit(method: String, arguments: Any?) {
        if (disposed) return
        mainHandler.post {
            if (!disposed) {
                channel.invokeMethod(method, arguments)
            }
        }
    }

    private fun parseColor(raw: Any?, fallback: Int): Int {
        return when (raw) {
            is Number -> raw.toInt()
            is String -> runCatching { Color.parseColor(raw) }.getOrDefault(fallback)
            else -> fallback
        }
    }

    private fun parsePlaceMarker(raw: Map<String, Any?>): MapsforgePlaceMarkerLayer.PlaceMarker? {
        val id = raw["id"] as? String ?: return null
        val title = raw["title"] as? String ?: ""
        val lat = (raw["lat"] as? Number)?.toDouble() ?: return null
        val lng = (raw["lng"] as? Number)?.toDouble() ?: return null
        return MapsforgePlaceMarkerLayer.PlaceMarker(id, title, lat, lng)
    }
}
