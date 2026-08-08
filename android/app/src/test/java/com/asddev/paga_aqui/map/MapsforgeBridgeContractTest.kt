package com.asddev.paga_aqui.map

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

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
}
