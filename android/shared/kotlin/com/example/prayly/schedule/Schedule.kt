package com.example.prayly.schedule

import org.json.JSONObject

/** One prayer moment. [clock] is the wall-clock label at the chosen place. */
data class Slot(val name: String, val label: String, val at: Long, val clock: String)

/**
 * The schedule the Flutter app publishes under `widget_schedule_v2`.
 *
 * Compiled into both the phone app (home-screen widgets) and the watch app
 * (tile, complication, qibla), so there is one reader for the one format.
 */
class Schedule(
    val city: String,
    val lat: Double,
    val lon: Double,
    val qibla: Double,
    val days: List<List<Slot>>,
) {
    fun next(now: Long): Slot? = days.firstNotNullOfOrNull { day -> day.firstOrNull { it.at > now } }

    /** The next [count] moments in order, running into tomorrow. */
    fun upcoming(now: Long, count: Int): List<Slot> =
        days.asSequence().flatten().filter { it.at > now }.take(count).toList()

    /** The day that still has a prayer ahead; after Isha that is tomorrow. */
    fun day(now: Long): List<Slot>? = days.firstOrNull { day -> day.last().at > now }

    companion object {
        fun parse(raw: String?): Schedule? {
            if (raw == null) return null
            return try {
                val json = JSONObject(raw)
                val days = json.getJSONArray("days")
                Schedule(
                    city = json.getString("city"),
                    lat = json.getDouble("lat"),
                    lon = json.getDouble("lon"),
                    qibla = json.getDouble("qibla"),
                    days = List(days.length()) { d ->
                        val times = days.getJSONObject(d).getJSONArray("t")
                        List(times.length()) { i ->
                            val t = times.getJSONObject(i)
                            Slot(t.getString("n"), t.getString("l"), t.getLong("e"), t.getString("c"))
                        }
                    }.filter { it.isNotEmpty() },
                )
            } catch (_: org.json.JSONException) {
                null
            }
        }
    }
}
