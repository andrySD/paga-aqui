package com.asddev.paga_aqui.map

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.mapsforge.map.rendertheme.StreamRenderTheme
import org.mapsforge.map.rendertheme.internal.MapsforgeThemes

/**
 * Lightweight JVM unit tests for Mapsforge bridge contracts.
 * Full MapView instrumentation requires a device/emulator with the .map asset.
 */
class MapsforgeBridgeContractTest {
    @Test
    fun assetInstallerConstantsAreStable() {
        assertEquals("maps/cuba.map", MapsforgeMapAssetInstaller.ASSET_PATH)
        assertEquals("cuba.map", MapsforgeMapAssetInstaller.FILE_NAME)
        assertEquals("1", MapsforgeMapAssetInstaller.ASSET_VERSION)
    }

    @Test
    fun viewTypeMatchesFlutterConstant() {
        assertEquals(
            "com.asddev.paga_aqui/mapsforge_map",
            MapsforgeMapViewFactory.VIEW_TYPE,
        )
    }

    @Test
    fun cameraReadMethodMatchesFlutterContract() {
        assertEquals("getCamera", MapsforgeMapPlatformView.GET_CAMERA_METHOD)
    }

    @Test
    fun bounceMarkerMethodMatchesFlutterContract() {
        assertEquals("bounceMarker", MapsforgeMapPlatformView.BOUNCE_MARKER_METHOD)
    }

    @Test
    fun rebindPlaceIdMethodMatchesFlutterContract() {
        assertEquals("rebindPlaceId", MapsforgeMapPlatformView.REBIND_PLACE_ID_METHOD)
    }

    @Test
    fun placeMarkerPayloadKeepsLatLngOrder() {
        val place = MapsforgePlaceMarkerLayer.PlaceMarker(
            id = "p1",
            title = "Cafe",
            lat = 23.1136,
            lng = -82.3666,
        )
        assertEquals(23.1136, place.lat, 0.0)
        assertEquals(-82.3666, place.lng, 0.0)
        assertTrue(place.lat > place.lng) // sanity: Cuba lat positive, lng negative
    }

    @Test
    fun placeMarkerDefaultsToNoReportAttention() {
        val place = MapsforgePlaceMarkerLayer.PlaceMarker(
            id = "p1",
            title = "Cafe",
            lat = 23.1136,
            lng = -82.3666,
        )
        assertFalse(place.needsAttention)
    }

    @Test
    fun placeMarkerCarriesReportAttentionFlag() {
        val reported = MapsforgePlaceMarkerLayer.PlaceMarker(
            id = "p1",
            title = "Cafe",
            lat = 23.1136,
            lng = -82.3666,
            needsAttention = true,
        )
        assertTrue(reported.needsAttention)
    }

    @Test
    fun bandForZoomUsesDiscreteThresholds() {
        assertEquals(
            MapsforgePlaceMarkerLayer.BAND_FAR,
            MapsforgePlaceMarkerLayer.bandForZoom(5.0),
        )
        assertEquals(
            MapsforgePlaceMarkerLayer.BAND_FAR,
            MapsforgePlaceMarkerLayer.bandForZoom(11.99),
        )
        assertEquals(
            MapsforgePlaceMarkerLayer.BAND_MID,
            MapsforgePlaceMarkerLayer.bandForZoom(12.0),
        )
        assertEquals(
            MapsforgePlaceMarkerLayer.BAND_MID,
            MapsforgePlaceMarkerLayer.bandForZoom(14.49),
        )
        assertEquals(
            MapsforgePlaceMarkerLayer.BAND_NEAR,
            MapsforgePlaceMarkerLayer.bandForZoom(14.5),
        )
        assertEquals(
            MapsforgePlaceMarkerLayer.BAND_NEAR,
            MapsforgePlaceMarkerLayer.bandForZoom(18.0),
        )
    }

    @Test
    fun styleForBandHidesLabelsFarAndScalesPinsMonotonically() {
        val far = MapsforgePlaceMarkerLayer.styleForBand(MapsforgePlaceMarkerLayer.BAND_FAR)
        val mid = MapsforgePlaceMarkerLayer.styleForBand(MapsforgePlaceMarkerLayer.BAND_MID)
        val near = MapsforgePlaceMarkerLayer.styleForBand(MapsforgePlaceMarkerLayer.BAND_NEAR)

        assertFalse(far.showLabel)
        assertTrue(mid.showLabel)
        assertTrue(near.showLabel)

        assertEquals(MapsforgePlaceMarkerLayer.FAR_PIN_DP, far.pinSizeDp, 0.0f)
        assertEquals(MapsforgePlaceMarkerLayer.NEAR_PIN_DP, near.pinSizeDp, 0.0f)
        assertTrue(far.pinSizeDp <= mid.pinSizeDp)
        assertTrue(mid.pinSizeDp <= near.pinSizeDp)
        assertTrue(mid.labelMaxWidthDp <= near.labelMaxWidthDp)
        assertTrue(mid.textSizeDp <= near.textSizeDp)
    }

    @Test
    fun blankTitleSkipsLabelEvenWhenZoomBandWouldShowIt() {
        assertFalse(
            MapsforgePlaceMarkerLayer.shouldDrawLabel(showLabelForBand = true, title = ""),
        )
        assertFalse(
            MapsforgePlaceMarkerLayer.shouldDrawLabel(showLabelForBand = true, title = "   "),
        )
        assertTrue(
            MapsforgePlaceMarkerLayer.shouldDrawLabel(showLabelForBand = true, title = "Cafe"),
        )
        assertFalse(
            MapsforgePlaceMarkerLayer.shouldDrawLabel(showLabelForBand = false, title = "Cafe"),
        )
    }

    @Test
    fun renderThemeCacheIdsSeparateLightAndDark() {
        assertEquals(
            "cuba_mapsforge_v1_light",
            MapsforgeRenderTheme.tileCacheId("1", dark = false),
        )
        assertEquals(
            "cuba_mapsforge_v1_dark5",
            MapsforgeRenderTheme.tileCacheId("1", dark = true),
        )
    }

    @Test
    fun renderThemeSelectsDefaultOrPatchedCruiserDark() {
        assertEquals(MapsforgeThemes.DEFAULT, MapsforgeRenderTheme.xmlTheme(dark = false))
        assertTrue(MapsforgeRenderTheme.xmlTheme(dark = true) is StreamRenderTheme)
        assertEquals(
            MapsforgeThemes.DARK.relativePathPrefix,
            MapsforgeRenderTheme.xmlTheme(dark = true).relativePathPrefix,
        )
    }

    @Test
    fun patchCruiserForDarkFixesWhiteLandAndBackground() {
        val sample = """
            <rendertheme map-background="#F8F8F8" map-background-outside="#222222">
            <rule e="way" k="natural" v="land">
                <area fill="#BBF8F8F8" stroke="#F8F8F8" stroke-width="0.1" />
            </rule>
            <line stroke="#EEEEEE" stroke-width="1.2" />
            </rendertheme>
        """.trimIndent()
        val patched = MapsforgeRenderTheme.patchCruiserForDark(sample)
        assertTrue(patched.contains("""map-background="${MapsforgeRenderTheme.DARK_MAP_BACKGROUND}""""))
        assertTrue(
            patched.contains(
                """fill="${MapsforgeRenderTheme.DARK_LAND_FILL}" stroke="${MapsforgeRenderTheme.DARK_LAND_FILL}"""",
            ),
        )
        // Keep Cruiser dark road casings.
        assertTrue(patched.contains("""stroke="#EEEEEE""""))
        assertFalse(patched.contains("""fill="#BBF8F8F8""""))
    }

    @Test
    fun parseDarkFlagAcceptsBoolNumberAndString() {
        assertTrue(MapsforgeRenderTheme.parseDarkFlag(true))
        assertFalse(MapsforgeRenderTheme.parseDarkFlag(false))
        assertTrue(MapsforgeRenderTheme.parseDarkFlag(1))
        assertFalse(MapsforgeRenderTheme.parseDarkFlag(0))
        assertTrue(MapsforgeRenderTheme.parseDarkFlag("true"))
        assertFalse(MapsforgeRenderTheme.parseDarkFlag(null))
    }

    @Test
    fun userLocationPayloadKeepsOptionalHeading() {
        val withHeading = MapsforgeUserLocationLayer.UserLocation(
            lat = 23.1,
            lng = -82.4,
            color = 0xFF1A73E8.toInt(),
            ring = -1,
            accuracy = 12.0,
            heading = 90.0,
        )
        assertEquals(90.0, withHeading.heading!!, 0.0)
        val withoutHeading = MapsforgeUserLocationLayer.UserLocation(
            lat = 23.1,
            lng = -82.4,
            color = 0xFF1A73E8.toInt(),
            ring = -1,
            accuracy = null,
        )
        assertEquals(null, withoutHeading.heading)
    }

    @Test
    fun headingHelpersNormalizeAndMeasureDelta() {
        assertEquals(10.0, MapsforgeUserLocationLayer.normalizeDegrees(370.0), 0.0)
        assertEquals(350.0, MapsforgeUserLocationLayer.normalizeDegrees(-10.0), 0.0)
        assertEquals(20.0, MapsforgeUserLocationLayer.headingDelta(10.0, 350.0), 0.0)
        assertEquals(5.0, MapsforgeUserLocationLayer.headingDelta(0.0, 5.0), 0.0)
    }

    @Test
    fun userLocationArrowConstantsAreLargerThanDot() {
        assertTrue(MapsforgeUserLocationLayer.ARROW_DP > MapsforgeUserLocationLayer.DOT_DP)
        assertTrue(MapsforgeUserLocationLayer.HEADING_BUCKET_DEGREES <= 2)
    }
}
