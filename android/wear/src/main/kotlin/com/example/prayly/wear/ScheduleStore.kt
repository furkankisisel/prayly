package com.example.prayly.wear

import android.content.ComponentName
import android.content.Context
import android.net.Uri
import androidx.wear.tiles.TileService
import androidx.wear.watchface.complications.datasource.ComplicationDataSourceUpdateRequester
import com.example.prayly.schedule.Schedule
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataItem
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.Wearable
import com.google.android.gms.wearable.WearableListenerService

/** The last schedule received from the phone, kept so the watch works offline. */
object ScheduleStore {
    private fun prefs(context: Context) = context.getSharedPreferences("schedule", Context.MODE_PRIVATE)

    fun load(context: Context): Schedule? = Schedule.parse(prefs(context).getString("json", null))

    fun save(context: Context, item: DataItem): Boolean {
        val json = DataMapItem.fromDataItem(item).dataMap.getString("json") ?: return false
        if (json == prefs(context).getString("json", null)) return false
        prefs(context).edit().putString("json", json).apply()
        TileService.getUpdater(context).requestUpdate(PrayerTileService::class.java)
        ComplicationDataSourceUpdateRequester
            .create(context, ComponentName(context, PrayerComplicationService::class.java))
            .requestUpdateAll()
        return true
    }

    /** Covers a schedule that was sent before this app was installed. */
    fun fetch(context: Context, onChange: () -> Unit) {
        val uri = Uri.parse("wear://*/schedule")
        Wearable.getDataClient(context).getDataItems(uri).addOnSuccessListener { items ->
            val changed = items.map { save(context, it) }.any { it }
            items.release()
            if (changed) onChange()
        }
    }
}

class ScheduleListener : WearableListenerService() {
    override fun onDataChanged(events: DataEventBuffer) {
        for (e in events) {
            if (e.type == DataEvent.TYPE_CHANGED && e.dataItem.uri.path == "/schedule") {
                ScheduleStore.save(this, e.dataItem)
            }
        }
    }
}
