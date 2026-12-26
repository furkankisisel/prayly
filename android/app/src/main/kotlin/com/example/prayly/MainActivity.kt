package com.example.prayly

import android.app.Activity
import android.content.Intent
import android.hardware.GeomagneticField
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var backupResult: MethodChannel.Result? = null
    private var backupText: String? = null

    /** Saving and opening a backup go through the system's own file picker. */
    private fun pickBackup(intent: Intent, code: Int, result: MethodChannel.Result) {
        backupResult?.success(null)
        backupResult = result
        intent.addCategory(Intent.CATEGORY_OPENABLE)
        try {
            startActivityForResult(intent, code)
        } catch (e: Exception) {
            backupResult = null
            throw e
        }
    }

    @Deprecated("FlutterActivity has no activity result launcher")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != SAVE_BACKUP && requestCode != OPEN_BACKUP) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = backupResult ?: return
        backupResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        try {
            if (requestCode == SAVE_BACKUP) {
                contentResolver.openOutputStream(uri, "wt")!!.use {
                    it.write(backupText!!.toByteArray())
                }
                result.success(true)
            } else {
                val text = contentResolver.openInputStream(uri)!!.use { it.readBytes() }
                result.success(String(text))
            }
        } catch (e: Exception) {
            result.error("FAIL", e.message, null)
        }
        backupText = null
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ringer = Ringer(applicationContext)

        fun channel(name: String, handler: (MethodCall, MethodChannel.Result) -> Unit) =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, name).setMethodCallHandler { call, result ->
                try {
                    handler(call, result)
                } catch (e: Exception) {
                    result.error("FAIL", e.message, null)
                }
            }

        channel("home_widgets") { call, result ->
            when (call.method) {
                "refreshPrayerTimes" -> {
                    PraylyWidget.refreshAll(this)
                    WearSync.push(this)
                    result.success(null)
                }
                "refreshPrayerTracker" -> {
                    PraylyWidget.refreshAll(this)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        channel("wear") { call, result ->
            when (call.method) {
                "status" -> WearSync.status(this) { result.success(it) }
                "sync" -> {
                    WearSync.push(this, force = true)
                    WearSync.status(this) { result.success(it) }
                }
                else -> result.notImplemented()
            }
        }

        channel("backup") { call, result ->
            when (call.method) {
                "save" -> {
                    backupText = call.argument("text")
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .setType("application/json")
                        .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                    pickBackup(intent, SAVE_BACKUP, result)
                }
                // Some file apps do not know the JSON type, so every file is offered.
                "open" -> pickBackup(Intent(Intent.ACTION_OPEN_DOCUMENT).setType("*/*"), OPEN_BACKUP, result)
                "restart" -> {
                    val start = packageManager.getLaunchIntentForPackage(packageName)!!
                    startActivity(Intent.makeRestartActivityTask(start.component))
                    Runtime.getRuntime().exit(0)
                }
                else -> result.notImplemented()
            }
        }

        // Degrees between magnetic and true north at a place.
        channel("geomagnetic") { call, result ->
            if (call.method == "declination") {
                val field = GeomagneticField(
                    call.argument<Double>("lat")!!.toFloat(),
                    call.argument<Double>("lon")!!.toFloat(),
                    0f,
                    System.currentTimeMillis(),
                )
                result.success(field.declination.toDouble())
            } else {
                result.notImplemented()
            }
        }

        channel("device_ringer") { call, result ->
            when (call.method) {
                "silence" -> { ringer.silence(); result.success(null) }
                "restore" -> { ringer.restore(); result.success(null) }
                "isSilenced" -> result.success(ringer.isSilenced)
                else -> result.notImplemented()
            }
        }
    }

    private companion object {
        const val SAVE_BACKUP = 7101
        const val OPEN_BACKUP = 7102
    }
}
