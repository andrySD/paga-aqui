package com.asddev.paga_aqui.map

import android.content.Context
import java.io.File
import java.io.FileOutputStream

/**
 * Streams the bundled Mapsforge Cuba basemap from APK assets into app files.
 *
 * [MapFile] needs a seekable filesystem path — assets alone are not enough.
 */
object MapsforgeMapAssetInstaller {
    const val ASSET_PATH = "maps/cuba.map"
    const val FILE_NAME = "cuba.map"
    const val ASSET_VERSION = "1"

    fun ensureInstalled(context: Context): File {
        val dir = File(context.filesDir, "maps")
        if (!dir.exists()) {
            dir.mkdirs()
        }

        val versionFile = File(dir, "cuba.map.version")
        val target = File(dir, FILE_NAME)
        val installedVersion =
            if (versionFile.exists()) versionFile.readText().trim() else ""

        if (!target.exists() || installedVersion != ASSET_VERSION) {
            val tmp = File(dir, "$FILE_NAME.tmp")
            if (tmp.exists()) {
                tmp.delete()
            }
            context.assets.open(ASSET_PATH).use { input ->
                FileOutputStream(tmp).use { output ->
                    input.copyTo(output, bufferSize = DEFAULT_BUFFER_SIZE)
                    output.fd.sync()
                }
            }
            if (target.exists()) {
                target.delete()
            }
            if (!tmp.renameTo(target)) {
                tmp.copyTo(target, overwrite = true)
                tmp.delete()
            }
            versionFile.writeText(ASSET_VERSION)
        }

        return target
    }
}
