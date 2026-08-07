package com.asddev.paga_aqui.map

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class MapsforgeMapViewFactory(
    private val messenger: BinaryMessenger,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {

    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        @Suppress("UNCHECKED_CAST")
        val params = args as? Map<*, *>
        return MapsforgeMapPlatformView(context, viewId, params, messenger)
    }

    companion object {
        const val VIEW_TYPE = "com.asddev.paga_aqui/mapsforge_map"
    }
}
