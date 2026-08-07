package com.asddev.paga_aqui.map

import org.junit.Assert.assertEquals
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
}
