package com.asddev.paga_aqui

import com.asddev.paga_aqui.map.MapsforgeMapViewFactory
import com.asddev.paga_aqui.map.MapsforgeRuntime
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MapsforgeRuntime.ensureInitialized(application)
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory(
                MapsforgeMapViewFactory.VIEW_TYPE,
                MapsforgeMapViewFactory(flutterEngine.dartExecutor.binaryMessenger),
            )
    }
}
