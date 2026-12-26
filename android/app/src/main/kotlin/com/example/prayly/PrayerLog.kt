package com.example.prayly

import android.content.Context
import org.json.JSONException
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * Today's entry of the log that `PrayerTrackerStorage` keeps in Dart.
 *
 * Widgets mark prayers here directly, so marking works while the app is
 * closed. The app re-reads the log whenever it comes to the front.
 */
class PrayerLog(context: Context) {
    private val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
    private val key = Calendar.getInstance().let {
        "flutter.prayer_tracker_day_v3-${it[Calendar.YEAR]}-${it[Calendar.MONTH] + 1}-${it[Calendar.DAY_OF_MONTH]}"
    }

    /** Null when the stored day is unreadable; it is then left untouched. */
    private fun read(): JSONObject? = try {
        JSONObject(prefs.getString(key, null) ?: "{}")
    } catch (_: JSONException) {
        null
    }

    fun statuses(): Map<String, String> {
        val day = read() ?: return emptyMap()
        return FARD.associateWith { day.optJSONObject(it)?.optString("status") ?: "none" }
    }

    /** Not marked -> on time -> in congregation -> made up -> not marked. */
    fun cycle(prayer: String) {
        if (prayer !in FARD) return
        val day = read() ?: return
        val record = day.optJSONObject(prayer)
        val next = when (record?.optString("status")) {
            "kilindi" -> "cemaat"
            "cemaat" -> "kaza"
            "kaza" -> null
            else -> "kilindi"
        }
        if (next == null) {
            day.remove(prayer)
        } else {
            day.put(
                prayer,
                (record ?: JSONObject().put("location", JSONObject.NULL).put("isNewLocation", false))
                    .put("status", next)
                    .put("recordedAt", SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS", Locale.US).format(Date())),
            )
        }
        prefs.edit().putString(key, day.toString()).commit()
    }

    companion object {
        val FARD = listOf("Sabah", "Öğle", "İkindi", "Akşam", "Yatsı")
    }
}
