package com.asddev.paga_aqui.map

import org.mapsforge.map.rendertheme.StreamRenderTheme
import org.mapsforge.map.rendertheme.XmlRenderTheme
import org.mapsforge.map.rendertheme.internal.MapsforgeThemes
import java.io.ByteArrayInputStream

/**
 * Mapsforge light/dark basemap theming (#37).
 *
 * Two distinct themes, chosen dynamically from Flutter brightness:
 * - Light → stock [MapsforgeThemes.DEFAULT] (classic daytime look).
 * - Dark → Cruiser [MapsforgeThemes.DARK] with land/background patches
 *   (stock DARK leaves Cuba as a white blob via `#F8F8F8` land fills).
 */
object MapsforgeRenderTheme {
    /** Matches app dark surface / [AppColorScheme.dark.mapLoadingBackground]. */
    const val DARK_MAP_BACKGROUND = "#1C1B1F"

    const val DARK_MAP_BACKGROUND_OUTSIDE = "#121212"

    const val DARK_LAND_FILL = "#262626"

    /** Bump when dark XML patches change so disk tile caches invalidate. */
    private const val DARK_THEME_REVISION = "5"

    fun xmlTheme(dark: Boolean): XmlRenderTheme =
        if (dark) patchedCruiserDark() else MapsforgeThemes.DEFAULT

    fun tileCacheId(assetVersion: String, dark: Boolean): String {
        val suffix = if (dark) "dark$DARK_THEME_REVISION" else "light"
        return "cuba_mapsforge_v${assetVersion}_$suffix"
    }

    /**
     * Stock Cruiser dark.xml keeps light map-background and natural=land fills.
     * Patch those; leave designed dark roads/POIs untouched.
     */
    fun patchCruiserForDark(raw: String): String {
        return raw
            .replaceFirst(
                """map-background="#F8F8F8"""",
                """map-background="$DARK_MAP_BACKGROUND"""",
            )
            .replaceFirst(
                """map-background-outside="#222222"""",
                """map-background-outside="$DARK_MAP_BACKGROUND_OUTSIDE"""",
            )
            .replace(
                """fill="#BBF8F8F8" stroke="#F8F8F8"""",
                """fill="$DARK_LAND_FILL" stroke="$DARK_LAND_FILL"""",
            )
    }

    fun patchedCruiserDark(): XmlRenderTheme {
        val raw = MapsforgeThemes.DARK.renderThemeAsStream
            .bufferedReader(Charsets.UTF_8)
            .use { it.readText() }
        val patched = patchCruiserForDark(raw)
        return StreamRenderTheme(
            MapsforgeThemes.DARK.relativePathPrefix,
            ByteArrayInputStream(patched.toByteArray(Charsets.UTF_8)),
        )
    }

    fun parseDarkFlag(raw: Any?): Boolean = when (raw) {
        is Boolean -> raw
        is Number -> raw.toInt() != 0
        is String -> raw.equals("true", ignoreCase = true) || raw == "1"
        else -> false
    }
}
