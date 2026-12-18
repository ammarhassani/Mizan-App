package com.mizanapp.app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    // The phone's maker and its battery settings (PlatformService). No permission behind either.
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mizan/platform")
        .setMethodCallHandler { call, result ->
          when (call.method) {
            "manufacturer" -> result.success(Build.MANUFACTURER.lowercase())
            "openBatterySettings" -> result.success(openBatterySettings())
            else -> result.notImplemented()
          }
        }
  }

  /**
   * The system's battery optimisation list, else Mizan's app info: false when neither opens. Only
   * the list, never REQUEST_IGNORE_BATTERY_OPTIMIZATIONS (a permission, and Play policy).
   */
  private fun openBatterySettings(): Boolean =
      listOf(
              Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
              Intent(
                  Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                  Uri.fromParts("package", packageName, null),
              ),
          )
          .any {
            try {
              startActivity(it)
              true
            } catch (e: ActivityNotFoundException) {
              false
            } catch (e: SecurityException) {
              false
            }
          }
}
