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

/**
 * Embeds Mapsforge [MapView] as a Flutter PlatformView.
 *
 * Channel: `com.asddev.paga_aqui/mapsforge_map_<viewId>`
 *
 * Flutter → Android: `setPlaces`, `setRouteGeometry`, `clearRouteGeometry`,
 *   `setRouteDestination`, `clearRouteDestination`, `zoomBy`, `moveTo`,
 *   `getCamera`, `reload`, `setMarkerStyle`, `setRenderTheme`,
 *   `setUserLocation`, `setUserHeading`, `clearUserLocation`
 * Android → Flutter: `mapReady`, `mapError`, `mapTap`, `markerTap`
 *
 * `getCamera` returns `{lat, lng, zoom}` using the current Mapsforge camera
 * position after its configured Cuba bounds and zoom limits are applied.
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
    private var routeLayer: MapsforgeRouteLayer? = null
    private var markerLayer: MapsforgePlaceMarkerLayer? = null
    private var userLocationLayer: MapsforgeUserLocationLayer? = null
    private var loadJob: Job? = null
    private var disposed = false
    private var darkTheme: Boolean
    /** Last style from Flutter; re-applied when the marker layer is rebuilt. */
    private var pendingMarkerStyle: MapsforgePlaceMarkerLayer.MarkerStyle? = null
    /** Last user location from Flutter; re-applied after a basemap reload. */
    private var lastUserLocation: MapsforgeUserLocationLayer.UserLocation? = null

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
        darkTheme = MapsforgeRenderTheme.parseDarkFlag(creationParams?.get("dark"))

        configureMapView()
        applyMapViewBackground()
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

            "setRouteGeometry" -> {
                val args = call.arguments as? Map<*, *>
                val color = parseColor(args?.get("color"), Color.parseColor("#1E88E5"))
                @Suppress("UNCHECKED_CAST")
                val rawPoints = args?.get("points") as? List<Map<String, Any?>>
                routeLayer?.setRoute(
                    rawPoints
                        ?.mapNotNull { raw -> parseLatLong(raw) }
                        .orEmpty(),
                    color,
                )
                result.success(null)
            }

            "clearRouteGeometry" -> {
                routeLayer?.clear()
                result.success(null)
            }

            "setRouteDestination" -> {
                @Suppress("UNCHECKED_CAST")
                val raw = call.arguments as? Map<String, Any?>
                val destination = raw?.let { parsePlaceMarker(it) }
                if (destination != null) {
                    markerLayer?.setPlaces(listOf(destination))
                }
                result.success(null)
            }

            "clearRouteDestination" -> {
                markerLayer?.clear()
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

            "moveTo" -> {
                val args = call.arguments as? Map<*, *>
                val lat = (args?.get("lat") as? Number)?.toDouble()
                val lng = (args?.get("lng") as? Number)?.toDouble()
                if (lat == null || lng == null) {
                    result.error("bad_args", "moveTo requires lat and lng", null)
                    return
                }
                val clampedLat = lat.coerceIn(south, north)
                val clampedLng = lng.coerceIn(west, east)
                val position = mapView.model.mapViewPosition
                val target = LatLong(clampedLat, clampedLng)
                val animate = (args?.get("animate") as? Boolean) == true
                // Animated recenter (live-location follow) glides the camera;
                // otherwise snap instantly (place focus, first fix, deep links).
                if (animate) {
                    position.animateTo(target)
                } else {
                    position.setCenter(target)
                }
                val zoom = (args?.get("zoom") as? Number)?.toDouble()
                if (zoom != null) {
                    val next = zoom.coerceIn(minZoom.toDouble(), maxZoom.toDouble())
                    // Match the center: animating a big zoom jump (overview →
                    // street) would look like a slow fly-over on the first fix.
                    position.setZoom(next, animate)
                }
                result.success(null)
            }

            GET_CAMERA_METHOD -> {
                val position = mapView.model.mapViewPosition
                val center = position.getCenter()
                result.success(
                    mapOf(
                        "lat" to center.latitude,
                        "lng" to center.longitude,
                        "zoom" to position.getZoom().toDouble(),
                    ),
                )
            }

            "reload" -> {
                loadBasemap(onComplete = { result.success(null) })
            }

            "setRenderTheme" -> {
                val dark = MapsforgeRenderTheme.parseDarkFlag(call.argument<Any>("dark"))
                if (dark != darkTheme) {
                    darkTheme = dark
                    // Drop Flutter's previous-theme style; seed from brightness defaults.
                    pendingMarkerStyle = defaultMarkerStyle(dark)
                    applyMapViewBackground()
                    // Await full reload so Flutter can style markers after tiles+layer exist.
                    loadBasemap(onComplete = { result.success(null) })
                } else {
                    result.success(null)
                }
            }

            "setMarkerStyle" -> {
                val args = call.arguments as? Map<*, *>
                val style = MapsforgePlaceMarkerLayer.MarkerStyle(
                    markerColor = parseColor(args?.get("markerColor"), Color.parseColor("#1E88E5")),
                    attentionMarkerColor = parseColor(args?.get("attentionMarkerColor"), Color.parseColor("#E53935")),
                    labelBackground = parseColor(args?.get("labelBackground"), Color.parseColor("#FFFFFFFF")),
                    labelForeground = parseColor(args?.get("labelForeground"), Color.parseColor("#1C1B1F")),
                    shadowColor = parseColor(args?.get("shadowColor"), Color.parseColor("#28000000")),
                )
                pendingMarkerStyle = style
                markerLayer?.setStyle(style)
                result.success(null)
            }

            "setUserLocation" -> {
                val args = call.arguments as? Map<*, *>
                val lat = (args?.get("lat") as? Number)?.toDouble()
                val lng = (args?.get("lng") as? Number)?.toDouble()
                if (lat == null || lng == null) {
                    result.error("bad_args", "setUserLocation requires lat and lng", null)
                    return
                }
                val location = MapsforgeUserLocationLayer.UserLocation(
                    lat = lat,
                    lng = lng,
                    color = parseColor(args?.get("color"), Color.parseColor("#1A73E8")),
                    ring = parseColor(args?.get("ring"), Color.parseColor("#FFFFFFFF")),
                    accuracy = (args?.get("accuracy") as? Number)?.toDouble(),
                    heading = (args?.get("heading") as? Number)?.toDouble(),
                )
                lastUserLocation = location
                userLocationLayer?.setLocation(location)
                result.success(null)
            }

            "clearUserLocation" -> {
                lastUserLocation = null
                userLocationLayer?.clear()
                result.success(null)
            }

            "setUserHeading" -> {
                val args = call.arguments as? Map<*, *>
                val heading = (args?.get("heading") as? Number)?.toDouble()
                val current = lastUserLocation
                if (current == null) {
                    result.success(null)
                    return
                }
                val updated = current.copy(heading = heading)
                lastUserLocation = updated
                userLocationLayer?.setHeading(heading)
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

    private fun loadBasemap(onComplete: (() -> Unit)? = null) {
        loadJob?.cancel()
        loadJob = scope.launch {
            val job = coroutineContext[Job]
            try {
                tearDownLayers()
                val file = withContext(Dispatchers.IO) {
                    MapsforgeMapAssetInstaller.ensureInstalled(context)
                }
                if (disposed || loadJob != job) return@launch

                val store = MapFile(file)
                mapFile = store

                attachTileLayer(store)

                routeLayer = MapsforgeRouteLayer(mapView)
                val markers = MapsforgePlaceMarkerLayer(mapView)
                markers.onMarkerTapped = { placeId ->
                    emit("markerTap", mapOf("placeId" to placeId))
                }
                // Seed style before Flutter round-trip so labels never flash wrong theme.
                markers.setStyle(pendingMarkerStyle ?: defaultMarkerStyle(darkTheme))
                markerLayer = markers

                val userLocation = MapsforgeUserLocationLayer(mapView)
                // Re-apply the dot after a reload tore down the previous layer.
                lastUserLocation?.let { userLocation.setLocation(it) }
                userLocationLayer = userLocation

                emit("mapReady", null)
            } catch (error: Exception) {
                if (disposed || loadJob != job) return@launch
                emit(
                    "mapError",
                    mapOf(
                        "code" to "mapTileLoadError",
                        "message" to (error.message ?: error.javaClass.simpleName),
                    ),
                )
            } finally {
                // Only complete the caller if this launch is still the active load.
                if (!disposed && loadJob == job) {
                    onComplete?.invoke()
                }
            }
        }
    }

    /** Mirrors [AppColorScheme] light/dark marker + label colors. */
    private fun defaultMarkerStyle(dark: Boolean): MapsforgePlaceMarkerLayer.MarkerStyle {
        return if (dark) {
            MapsforgePlaceMarkerLayer.MarkerStyle(
                markerColor = Color.parseColor("#90CAF9"),
                attentionMarkerColor = Color.parseColor("#EF5350"),
                labelBackground = Color.parseColor("#121316"),
                labelForeground = Color.parseColor("#E3E5E8"),
                shadowColor = Color.parseColor("#59000000"),
            )
        } else {
            MapsforgePlaceMarkerLayer.MarkerStyle(
                markerColor = Color.parseColor("#1E88E5"),
                attentionMarkerColor = Color.parseColor("#E53935"),
                labelBackground = Color.parseColor("#FFFFFFFF"),
                labelForeground = Color.parseColor("#1C1B1F"),
                shadowColor = Color.parseColor("#28000000"),
            )
        }
    }

    private fun applyMapViewBackground() {
        // Mapsforge DisplayModel defaults to #FFEEEEEE — that flash shows while
        // tiles catch up on zoom. Keep View + DisplayModel in theme sync.
        val color = if (darkTheme) {
            Color.parseColor(MapsforgeRenderTheme.DARK_MAP_BACKGROUND)
        } else {
            Color.parseColor("#F8F8F8")
        }
        mapView.setBackgroundColor(color)
        mapView.model.displayModel.setBackgroundColor(color)
    }

    private fun attachTileLayer(store: MapDataStore) {
        val cache = AndroidUtil.createTileCache(
            context,
            MapsforgeRenderTheme.tileCacheId(
                MapsforgeMapAssetInstaller.ASSET_VERSION,
                darkTheme,
            ),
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
        layer.setXmlRenderTheme(MapsforgeRenderTheme.xmlTheme(darkTheme))
        tileRendererLayer = layer
        // Keep basemap under place markers (markers are individual Layers entries).
        mapView.layerManager.layers.add(0, layer)
    }

    private fun detachTileLayer() {
        tileRendererLayer?.let {
            mapView.layerManager.layers.remove(it)
            it.onDestroy()
        }
        tileRendererLayer = null
        tileCache?.destroy()
        tileCache = null
    }

    private fun tearDownLayers() {
        userLocationLayer?.dispose()
        userLocationLayer = null
        routeLayer?.dispose()
        routeLayer = null
        markerLayer?.dispose()
        markerLayer = null
        detachTileLayer()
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
        val needsAttention = raw["needsAttention"] as? Boolean ?: false
        return MapsforgePlaceMarkerLayer.PlaceMarker(id, title, lat, lng, needsAttention)
    }

    private fun parseLatLong(raw: Map<String, Any?>): LatLong? {
        val lat = (raw["lat"] as? Number)?.toDouble() ?: return null
        val lng = (raw["lng"] as? Number)?.toDouble() ?: return null
        return LatLong(lat, lng)
    }

    companion object {
        const val GET_CAMERA_METHOD = "getCamera"
    }
}
