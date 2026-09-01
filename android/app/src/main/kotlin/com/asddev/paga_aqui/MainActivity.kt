package com.asddev.paga_aqui

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import com.asddev.paga_aqui.map.MapsforgeMapViewFactory
import com.asddev.paga_aqui.map.MapsforgeRuntime
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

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
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.asddev.paga_aqui/android_app_launcher",
        ).setMethodCallHandler { call, result ->
            val intent = when (call.method) {
                "launchPackage" -> {
                    val packageName = call.arguments as? String
                    if (packageName.isNullOrEmpty()) {
                        null
                    } else {
                        packageManager.getLaunchIntentForPackage(packageName)
                    }
                }
                "launchUriInPackage" -> {
                    val packageName = call.argument<String>("packageName")
                    val uri = call.argument<String>("uri")
                    if (packageName.isNullOrEmpty() || uri.isNullOrEmpty()) {
                        null
                    } else {
                        Intent(Intent.ACTION_VIEW, Uri.parse(uri)).apply {
                            setPackage(packageName)
                        }
                    }
                }
                else -> {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
            }
            if (intent == null) {
                result.success(false)
                return@setMethodCallHandler
            }
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            try {
                startActivity(intent)
                result.success(true)
            } catch (_: ActivityNotFoundException) {
                result.success(false)
            }
        }
    }
}
