package com.example.prayly.wear

import android.app.PendingIntent
import android.content.Intent
import android.graphics.drawable.Icon
import androidx.wear.watchface.complications.data.ComplicationData
import androidx.wear.watchface.complications.data.ComplicationType
import androidx.wear.watchface.complications.data.CountDownTimeReference
import androidx.wear.watchface.complications.data.LongTextComplicationData
import androidx.wear.watchface.complications.data.MonochromaticImage
import androidx.wear.watchface.complications.data.NoDataComplicationData
import androidx.wear.watchface.complications.data.PlainComplicationText
import androidx.wear.watchface.complications.data.ShortTextComplicationData
import androidx.wear.watchface.complications.data.TimeDifferenceComplicationText
import androidx.wear.watchface.complications.data.TimeDifferenceStyle
import androidx.wear.watchface.complications.datasource.ComplicationDataTimeline
import androidx.wear.watchface.complications.datasource.ComplicationRequest
import androidx.wear.watchface.complications.datasource.SuspendingTimelineComplicationDataSourceService
import androidx.wear.watchface.complications.datasource.TimeInterval
import androidx.wear.watchface.complications.datasource.TimelineEntry
import com.example.prayly.schedule.Slot
import java.time.Instant

/**
 * Next prayer on the watch face. The coming schedule is handed over as a
 * timeline, so the face switches on time without waking this app.
 */
class PrayerComplicationService : SuspendingTimelineComplicationDataSourceService() {
    override fun getPreviewData(type: ComplicationType): ComplicationData? =
        build(type, Slot("Öğle", "Öğle", System.currentTimeMillis() + 45 * 60_000, "13:05"), preview = true)

    override suspend fun onComplicationRequest(request: ComplicationRequest): ComplicationDataTimeline? {
        val now = System.currentTimeMillis()
        val slots = ScheduleStore.load(this)?.days?.flatten()?.filter { it.at > now }.orEmpty().take(60)
        val entries = slots.mapIndexedNotNull { i, slot ->
            val from = if (i == 0) now else slots[i - 1].at
            if (from >= slot.at) return@mapIndexedNotNull null
            build(request.complicationType, slot)?.let {
                TimelineEntry(TimeInterval(Instant.ofEpochMilli(from), Instant.ofEpochMilli(slot.at)), it)
            }
        }
        return ComplicationDataTimeline(NoDataComplicationData(), entries)
    }

    private fun build(type: ComplicationType, slot: Slot, preview: Boolean = false): ComplicationData? {
        val description = PlainComplicationText.Builder("${slot.label} ${slot.clock}").build()
        val icon = MonochromaticImage.Builder(Icon.createWithResource(this, R.drawable.ic_mosque)).build()
        val tap = if (preview) null else PendingIntent.getActivity(
            this, 0, Intent(this, TimesActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
        )
        return when (type) {
            ComplicationType.SHORT_TEXT ->
                ShortTextComplicationData.Builder(PlainComplicationText.Builder(slot.clock).build(), description)
                    .setTitle(PlainComplicationText.Builder(slot.label).build())
                    .setTapAction(tap)
                    .build()
            ComplicationType.LONG_TEXT ->
                LongTextComplicationData.Builder(description, description)
                    .setTitle(
                        TimeDifferenceComplicationText.Builder(
                            TimeDifferenceStyle.SHORT_DUAL_UNIT,
                            CountDownTimeReference(Instant.ofEpochMilli(slot.at)),
                        ).build(),
                    )
                    .setMonochromaticImage(icon)
                    .setTapAction(tap)
                    .build()
            else -> null
        }
    }
}
