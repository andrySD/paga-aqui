package com.asddev.paga_aqui.map

import android.animation.ValueAnimator
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.text.TextPaint
import android.text.TextUtils
import android.view.animation.LinearInterpolator
import androidx.core.content.ContextCompat
import androidx.core.graphics.PathParser
import androidx.core.graphics.drawable.DrawableCompat
import com.asddev.paga_aqui.R
import org.mapsforge.core.graphics.Bitmap as MfBitmap
import org.mapsforge.core.graphics.Canvas as MfCanvas
import org.mapsforge.core.model.BoundingBox
import org.mapsforge.core.model.LatLong
import org.mapsforge.core.model.Point
import org.mapsforge.core.model.Rotation
import org.mapsforge.core.util.MercatorProjection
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

    private val markersById = linkedMapOf<String, PlaceMarkerOverlay>()
    private val placesById = linkedMapOf<String, PlaceMarker>()
    private var markerStyle = MarkerStyle()
    private var currentBand: Int = bandForZoom(mapView.model.mapViewPosition.zoom)
    private var disposed = false
    private var bounceAnimator: ValueAnimator? = null
    private val bounceSession = MarkerBounceSession()
    /** Place that should keep hopping until Dart deselects or switches. */
    private var loopingPlaceId: String? = null
    private var shadowOval: MfBitmap? = null
    private var shadowOvalRgb: Int? = null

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
        resumeLoopIfNeeded()
        mapView.layerManager.redrawLayers()
    }

    fun removePlace(placeId: String, redraw: Boolean = true) {
        if (loopingPlaceId == placeId || bounceSession.isBouncing(placeId)) {
            stopBounce(redraw = false)
        }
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

    /**
     * Loops a slow in-place hop on [placeId] until [stopBounce] or another id.
     * Empty / unknown ids stop the loop (or no-op if nothing is hopping).
     */
    fun bounce(placeId: String) {
        if (disposed) return
        if (placeId.isEmpty()) {
            stopBounce()
            return
        }
        loopingPlaceId = placeId
        startLoop(placeId)
    }

    fun stopBounce(redraw: Boolean = true) {
        loopingPlaceId = null
        val id = bounceSession.bouncingPlaceId
        cancelBounceAnimator()
        if (id != null) {
            resetBounceVisual(id)
        }
        bounceSession.stop()
        if (redraw && !disposed) {
            mapView.layerManager.redrawLayers()
        }
    }

    private fun startLoop(placeId: String) {
        val target = markersById[placeId] ?: return
        if (bounceSession.isBouncing(placeId) && bounceAnimator != null) {
            bringToFront(target)
            return
        }

        val previous = bounceAnimator
        bounceAnimator = null
        previous?.cancel()
        bounceSession.start(placeId)?.let { previousId ->
            resetBounceVisual(previousId)
        }
        bringToFront(target)

        val animator = ValueAnimator.ofFloat(0f, 1f).apply {
            duration = MarkerBounceMotion.DURATION_MS
            interpolator = LinearInterpolator()
            repeatCount = ValueAnimator.INFINITE
            addUpdateListener { animation ->
                if (disposed || bounceAnimator !== animation) return@addUpdateListener
                val t = animation.animatedValue as Float
                bounceSession.tick(t)
                applyBounceFrame(placeId, bounceSession.liftFraction())
            }
        }
        bounceAnimator = animator
        animator.start()
    }

    private fun resumeLoopIfNeeded() {
        val id = loopingPlaceId ?: return
        if (id !in markersById) {
            stopBounce(redraw = false)
            return
        }
        startLoop(id)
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
            val resume = loopingPlaceId == place.id
            if (resume) {
                cancelBounceAnimator()
                bounceSession.stop()
            }
            layers.remove(it)
            it.onDestroy()
            layers.add(
                PlaceMarkerOverlay(
                    latLong = LatLong(place.lat, place.lng),
                    bitmap = createMarkerBitmap(
                        place.title,
                        styleForBand(currentBand),
                        place.needsAttention,
                    ),
                    placeId = place.id,
                ).also { marker ->
                    markersById[place.id] = marker
                    placesById[place.id] = place
                },
            )
            if (resume) {
                startLoop(place.id)
            }
            if (redraw) {
                mapView.layerManager.redrawLayers()
            }
            return
        }

        val bitmap = createMarkerBitmap(
            place.title,
            styleForBand(currentBand),
            place.needsAttention,
        )
        val placeId = place.id
        val marker = PlaceMarkerOverlay(
            latLong = LatLong(place.lat, place.lng),
            bitmap = bitmap,
            placeId = placeId,
        )
        // Layers.add assigns DisplayModel and enables correct tap layerXY.
        layers.add(marker)
        markersById[place.id] = marker
        placesById[place.id] = place
        if (redraw) {
            mapView.layerManager.redrawLayers()
        }
    }

    /**
     * Moves an existing overlay from [oldId] to [place.id] without destroy/recreate
     * when coordinates match — used to commit a create-draft pin to the server id.
     */
    fun rebindPlaceId(oldId: String, place: PlaceMarker, redraw: Boolean = true) {
        if (disposed) return
        if (oldId == place.id) {
            upsertPlace(place, redraw = redraw)
            return
        }

        val existing = markersById[oldId]
        val previous = placesById[oldId]
        if (existing == null || previous == null) {
            upsertPlace(place, redraw = redraw)
            return
        }

        if (previous.lat != place.lat || previous.lng != place.lng) {
            removePlace(oldId, redraw = false)
            upsertPlace(place, redraw = redraw)
            return
        }

        val wasLooping =
            loopingPlaceId == oldId || bounceSession.isBouncing(oldId)

        if (markersById.containsKey(place.id)) {
            removePlace(place.id, redraw = false)
        }

        markersById.remove(oldId)
        placesById.remove(oldId)
        existing.placeId = place.id
        markersById[place.id] = existing
        placesById[place.id] = place

        if (previous.title != place.title ||
            previous.needsAttention != place.needsAttention
        ) {
            applyBitmap(existing, place.title, needsAttention = place.needsAttention)
        }

        if (wasLooping) {
            loopingPlaceId = place.id
            // Restart so the animator captures the rebound id.
            startLoop(place.id)
        }

        if (redraw) {
            mapView.layerManager.redrawLayers()
        }
    }

    fun clear() {
        loopingPlaceId = null
        cancelBounceAnimator()
        bounceSession.stop()
        val layers = mapView.layerManager.layers
        for ((_, marker) in markersById) {
            layers.remove(marker)
            marker.onDestroy()
        }
        markersById.clear()
        placesById.clear()
        releaseShadowOval()
    }

    /** Unregisters the zoom observer; safe to call more than once. */
    fun dispose() {
        if (disposed) return
        disposed = true
        cancelBounceAnimator()
        bounceSession.stop()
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
        val overlay = marker as? PlaceMarkerOverlay
        if (overlay != null) {
            overlay.applyLift()
        } else {
            marker.setVerticalOffset(-bitmap.height / 2)
        }
    }

    private fun applyBounceFrame(placeId: String, liftFraction: Float) {
        val marker = markersById[placeId] ?: return
        val density = mapView.model.displayModel.scaleFactor
        marker.liftPx = MarkerBounceMotion.liftPx(liftFraction, density)
        marker.shadowLiftFraction = liftFraction
        marker.applyLift()
        mapView.layerManager.redrawLayers()
    }

    private fun resetBounceVisual(placeId: String) {
        val marker = markersById[placeId] ?: return
        marker.liftPx = 0
        marker.shadowLiftFraction = 0f
        marker.applyLift()
    }

    private fun bringToFront(marker: Marker) {
        val layers = mapView.layerManager.layers
        layers.remove(marker)
        layers.add(marker)
    }

    private fun cancelBounceAnimator() {
        val previous = bounceAnimator
        bounceAnimator = null
        previous?.cancel()
    }

    private fun releaseShadowOval() {
        shadowOval?.decrementRefCount()
        shadowOval = null
        shadowOvalRgb = null
    }

    private fun ensureShadowOval(): MfBitmap {
        val rgb = Color.argb(
            255,
            Color.red(markerStyle.shadowColor),
            Color.green(markerStyle.shadowColor),
            Color.blue(markerStyle.shadowColor),
        )
        val existing = shadowOval
        if (existing != null && !existing.isDestroyed && shadowOvalRgb == rgb) {
            return existing
        }
        existing?.decrementRefCount()
        val width = 64
        val height = 24
        val androidBitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        Canvas(androidBitmap).drawOval(
            RectF(1f, 1f, width - 1f, height - 1f),
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = rgb
                style = Paint.Style.FILL
            },
        )
        val bitmap = AndroidBitmap(androidBitmap)
        shadowOval = bitmap
        shadowOvalRgb = rgb
        return bitmap
    }

    /**
     * Pin + label as one Mapsforge marker. Bounce lifts [verticalOffset]; the
     * ground shadow is drawn at the geographic hotspot (not lifted).
     */
    private inner class PlaceMarkerOverlay(
        latLong: LatLong,
        bitmap: MfBitmap,
        var placeId: String,
    ) : Marker(latLong, bitmap, 0, -bitmap.height / 2) {
        var liftPx: Int = 0
        var shadowLiftFraction: Float = 0f

        fun applyLift() {
            val bmp = getBitmap() ?: return
            setVerticalOffset(MarkerBounceMotion.verticalOffset(bmp.height, liftPx))
        }

        override fun draw(
            boundingBox: BoundingBox,
            zoomLevel: Byte,
            canvas: MfCanvas,
            topLeftPoint: Point,
            rotation: Rotation,
        ) {
            drawGroundShadow(zoomLevel, canvas, topLeftPoint)
            super.draw(boundingBox, zoomLevel, canvas, topLeftPoint, rotation)
        }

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

        private fun drawGroundShadow(
            zoomLevel: Byte,
            canvas: MfCanvas,
            topLeftPoint: Point,
        ) {
            if (shadowLiftFraction <= 0f) return
            val latLong = getLatLong() ?: return
            val oval = ensureShadowOval()
            if (oval.isDestroyed) return
            val mapSize = MercatorProjection.getMapSize(zoomLevel, displayModel.tileSize)
            val pixelX = MercatorProjection.longitudeToPixelX(latLong.longitude, mapSize)
            val pixelY = MercatorProjection.latitudeToPixelY(latLong.latitude, mapSize)
            val density = displayModel.scaleFactor
            val pinPx = styleForBand(currentBand).pinSizeDp * density
            val scale = MarkerBounceMotion.shadowScale(shadowLiftFraction)
            val dstW = (pinPx * MarkerBounceMotion.SHADOW_WIDTH_PIN_RATIO * scale)
                .toInt()
                .coerceAtLeast(2)
            val dstH = (pinPx * MarkerBounceMotion.SHADOW_HEIGHT_PIN_RATIO * scale)
                .toInt()
                .coerceAtLeast(1)
            val cx = (pixelX - topLeftPoint.x).toInt()
            val cy = (pixelY - topLeftPoint.y).toInt()
            val opacity = MarkerBounceMotion.shadowOpacity(shadowLiftFraction) *
                (Color.alpha(markerStyle.shadowColor) / 255f)
            canvas.drawBitmap(
                oval,
                0,
                0,
                oval.width,
                oval.height,
                cx - dstW / 2,
                cy - dstH / 2,
                cx + dstW / 2,
                cy + dstH / 2,
                opacity,
            )
        }
    }

    private fun createMarkerBitmap(
        title: String,
        zoomStyle: MarkerZoomStyle,
        needsAttention: Boolean,
    ): MfBitmap {
        val density = mapView.model.displayModel.scaleFactor
        val pinSize = (zoomStyle.pinSizeDp * density).toInt().coerceAtLeast(12)

        val androidBitmap: Bitmap
        // Blank titles (create-draft preview) are pin-only; label appears after save.
        if (shouldDrawLabel(zoomStyle.showLabel, title)) {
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
     * theme label background so the basemap does not show through. High-report
     * places keep the same pin size and receive a red rim that fades inward,
     * matching assets/icons/location_pin_report.svg.
     */
    private fun drawMaterialPin(
        canvas: Canvas,
        width: Int,
        pinTop: Float,
        pinSize: Int,
        needsAttention: Boolean = false,
    ) {
        val raw = ContextCompat.getDrawable(mapView.context, R.drawable.ic_location_on) ?: return
        val left = ((width - pinSize) / 2f).toInt()
        val top = pinTop.toInt()
        val right = left + pinSize
        // Inset 1px from bitmap bottom so the Material tip AA is not clipped.
        val bottom = top + pinSize - 1

        drawTintedLocationPin(canvas, raw, left, top, right, bottom)
        if (needsAttention) {
            drawReportInnerRim(canvas, left, top, right, bottom)
        }
        drawPinHole(canvas, left, top, pinSize)
    }

    private fun drawPinHole(
        canvas: Canvas,
        left: Int,
        top: Int,
        pinSize: Int,
    ) {
        // location_on viewport 24x24: inner hole centered at (12, 9), radius 2.5.
        val cx = left + pinSize * (12f / 24f)
        val cy = top + pinSize * (9f / 24f)
        val holeRadius = pinSize * (2.5f / 24f) * 1.15f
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
    }

    private fun drawTintedLocationPin(
        canvas: Canvas,
        raw: android.graphics.drawable.Drawable,
        left: Int,
        top: Int,
        right: Int,
        bottom: Int,
    ) {
        val drawable = DrawableCompat.wrap(
            raw.constantState?.newDrawable()?.mutate() ?: raw.mutate(),
        )
        DrawableCompat.setTint(drawable, opaqueMarkerColor())
        drawable.setBounds(left, top, right, bottom)
        drawable.draw(canvas)
    }

    /**
     * Red rim on the pin edge, fading inward. Stroke is centered on the
     * silhouette; clip keeps only the inner half so nothing sits behind the pin.
     */
    private fun drawReportInnerRim(
        canvas: Canvas,
        pinLeft: Int,
        pinTop: Int,
        pinRight: Int,
        pinBottom: Int,
    ) {
        val path = materialPinOuterPath(pinLeft, pinTop, pinRight, pinBottom) ?: return
        val attention = opaqueAttentionColor()
        val scale = (pinRight - pinLeft) / 24f
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeJoin = Paint.Join.ROUND
            strokeCap = Paint.Cap.ROUND
        }

        canvas.save()
        canvas.clipPath(path)
        for ((width, alpha) in REPORT_RIM_STROKES) {
            paint.color = Color.argb(
                (255f * alpha).toInt().coerceIn(0, 255),
                Color.red(attention),
                Color.green(attention),
                Color.blue(attention),
            )
            paint.strokeWidth = width * scale
            canvas.drawPath(path, paint)
        }
        canvas.restore()
    }

    private fun materialPinOuterPath(
        left: Int,
        top: Int,
        right: Int,
        bottom: Int,
    ): Path? {
        val path = PathParser.createPathFromPathData(MATERIAL_PIN_OUTER_PATH) ?: return null
        path.transform(
            Matrix().apply {
                setScale((right - left) / 24f, (bottom - top) / 24f)
                postTranslate(left.toFloat(), top.toFloat())
            },
        )
        return path
    }

    private fun opaqueMarkerColor(): Int {
        val color = markerStyle.markerColor
        return Color.argb(255, Color.red(color), Color.green(color), Color.blue(color))
    }

    private fun opaqueAttentionColor(): Int {
        val color = markerStyle.attentionMarkerColor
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

        /** Material [location_on] outer silhouette (24×24), hole omitted. */
        private const val MATERIAL_PIN_OUTER_PATH =
            "M12,2C8.13,2 5,5.13 5,9c0,5.25 7,13 7,13s7,-7.75 7,-13c0,-3.87 -3.13,-7 -7,-7z"

        /**
         * Inner-rim strokes in 24px units (width → opacity). Centered on the
         * path; clip keeps the inward half so the red fades into the blue fill.
         */
        private val REPORT_RIM_STROKES = arrayOf(
            5.0f to 0.12f,
            3.6f to 0.28f,
            2.4f to 0.55f,
            1.4f to 1.00f,
        )

        fun bandForZoom(zoom: Double): Int = when {
            zoom < MID_ZOOM -> BAND_FAR
            zoom < NEAR_ZOOM -> BAND_MID
            else -> BAND_NEAR
        }

        /** Label chip only when the zoom band allows it and [title] is non-blank. */
        fun shouldDrawLabel(showLabelForBand: Boolean, title: String): Boolean =
            showLabelForBand && title.isNotBlank()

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
