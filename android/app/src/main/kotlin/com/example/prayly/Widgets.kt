package com.example.prayly

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import com.example.prayly.schedule.Schedule
import com.example.prayly.schedule.Slot
import org.json.JSONException
import org.json.JSONObject
import java.util.Calendar
import kotlin.math.max
import kotlin.math.min

private const val AMBER = 0xFFF7B239.toInt()
private const val WHITE = 0xFFFFFFFF.toInt()
private const val SOFT = 0xFFA5B0CC.toInt()

private fun Context.flutterPref(key: String): String? =
    getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).getString("flutter.$key", null)

/**
 * Widgets are still pictures of the schedule the app already calculated.
 * Nothing ticks: one inexact, non-waking alarm redraws at the next prayer.
 */
abstract class PraylyWidget : AppWidgetProvider() {
    internal abstract fun render(frame: Frame): RemoteViews

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        if (ids.isEmpty()) return
        val data = WidgetData(context)
        val open = context.packageManager.getLaunchIntentForPackage(context.packageName)
        for (id in ids) {
            val views = render(Frame(context, data, manager.getAppWidgetOptions(id)))
            if (open != null) {
                views.setOnClickPendingIntent(
                    R.id.widget_root,
                    PendingIntent.getActivity(
                        context, 0, open, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                    ),
                )
            }
            manager.updateAppWidget(id, views)
        }
        scheduleRedraw(context, data)
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) =
        onUpdate(context, manager, intArrayOf(id))

    private fun scheduleRedraw(context: Context, data: WidgetData) {
        val midnight = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_MONTH, 1)
            for (f in listOf(Calendar.HOUR_OF_DAY, Calendar.MINUTE, Calendar.SECOND, Calendar.MILLISECOND)) set(f, 0)
        }.timeInMillis
        val intent = Intent(context, javaClass).setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, idsOf(context, javaClass))
        val pending = PendingIntent.getBroadcast(
            context, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        (context.getSystemService(Context.ALARM_SERVICE) as AlarmManager)
            .setWindow(AlarmManager.RTC, min(data.next?.at ?: midnight, midnight) + 1000, 60_000, pending)
    }

    companion object {
        private fun idsOf(context: Context, type: Class<*>): IntArray =
            AppWidgetManager.getInstance(context).getAppWidgetIds(ComponentName(context, type))

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val all = listOf(
                PrayerTimesWidget(), PrayerTimesRowWidget(), PrayerCountdownWidget(),
                PrayerTrackerWidget(), PrayerTrackerRowWidget(),
            )
            for (w in all) w.onUpdate(context, manager, idsOf(context, w.javaClass))
        }
    }
}

/** A tap on one of the five prayers. Not exported: only our widgets send it. */
class MarkPrayerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        PrayerLog(context).cycle(intent.data?.lastPathSegment ?: return)
        PraylyWidget.refreshAll(context)
    }
}

/** Everything the widgets show, read once per refresh. */
internal class WidgetData(context: Context) {
    val now = System.currentTimeMillis()
    val schedule = Schedule.parse(context.flutterPref("widget_schedule_v2"))
    val next = schedule?.next(now)
    val marks = PrayerLog(context).statuses()
    val lit = PrayerLog.FARD.map { (marks[it] ?: "none") != "none" }
    val stage = try {
        JSONObject(context.flutterPref("widget_tracker_v2") ?: "{}").optInt("stage")
    } catch (_: JSONException) {
        0
    }
    val phase = Phase.of(schedule?.days?.flatten()?.lastOrNull { it.at <= now }?.name)

    val colors = SceneColors.of(phase, context.flutterPref("widget_scene_v1"))

    /** Today by the calendar, even after Isha; these are the ones to mark. */
    val today: List<Slot> = run {
        val c = Calendar.getInstance()
        val day = c.get(Calendar.DAY_OF_YEAR)
        schedule?.days?.firstOrNull { slots ->
            c.timeInMillis = slots.first().at
            c.get(Calendar.DAY_OF_YEAR) == day
        }.orEmpty()
    }

    /** How far the sun, or at night the moon, is along its way. */
    val celestial: Double = run {
        val rise = today.firstOrNull { it.name == "Güneş" }?.at
        val set = today.firstOrNull { it.name == "Akşam" }?.at
        if (rise == null || set == null) return@run .5
        val day = 24 * 3600_000L
        val (from, to) = when {
            now < rise -> set - day to rise
            now < set -> rise to set
            else -> set to rise + day
        }
        ((now - from).toDouble() / (to - from)).coerceIn(0.0, 1.0)
    }
}

/** One placed widget: its size plus the data. Sizes are for an upright phone. */
internal class Frame(val context: Context, private val data: WidgetData, options: Bundle) {
    private val density = context.resources.displayMetrics.density
    val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH).takeIf { it > 0 } ?: 320
    val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT).takeIf { it > 0 } ?: 150

    private fun px(dp: Number) = (dp.toFloat() * density).toInt()

    fun views(layout: Int) = RemoteViews(context.packageName, layout)

    /** Paints the scene behind [views]; [strip] is the covered height in dp. */
    fun scene(views: RemoteViews, strip: Int, mosque: Boolean, digit: Float = 0f) {
        // 16 dp of padding, then 34 columns of digits.
        val textEnd = 18 + 34 * digit
        val free = height - strip
        val wide = width >= 200
        // Beside the text when there is room for both, otherwise below it.
        val shown = mosque && (wide || free >= 110)
        val unit = if (!shown) px(2.4) else max(
            2,
            if (wide) min(px(free - 6) / 45, px(width) / 110) else min(px(free - 62) / 30, px(width) / 58),
        )
        val radius = if (Build.VERSION.SDK_INT >= 31) {
            context.resources.getDimension(android.R.dimen.system_app_widget_background_radius)
        } else {
            px(22).toFloat()
        }
        val centre = if (wide) px(width) - 29 * unit - px(8) else px(width) / 2
        views.setImageViewBitmap(
            R.id.scene,
            Scene(
                width = px(width), height = px(height), phase = data.phase, colors = data.colors, inset = px(strip), unit = unit,
                mosque = centre.takeIf { shown },
                stage = data.stage.coerceIn(0, 7), lit = data.lit, celestial = data.celestial,
                textEnd = if (wide) px(textEnd) else 0,
            ).draw(radius),
        )
    }

    /** The next prayer above its clock time in pixel digits. */
    fun next(views: RemoteViews, unitDp: Float) {
        val next = data.next
        val ink = data.phase.ink
        views.setTextColor(R.id.title, ink)
        views.setTextColor(R.id.city, ink)
        if (next == null) {
            views.setTextViewText(R.id.title, context.getString(R.string.widget_open_app))
            views.setViewVisibility(R.id.clock, View.GONE)
            views.setViewVisibility(R.id.city, View.GONE)
            return
        }
        views.setTextViewText(R.id.title, next.label)
        views.setTextViewText(R.id.city, data.schedule!!.city)
        views.setViewVisibility(R.id.clock, View.VISIBLE)
        views.setImageViewBitmap(R.id.clock, PixelClock.draw(next.clock, max(1, px(unitDp)), ink))
        views.setContentDescription(R.id.clock, next.clock)
    }

    fun times(views: RemoteViews) {
        views.removeAllViews(R.id.cells)
        // After Isha the row moves on to tomorrow.
        for (slot in data.schedule?.day(data.now).orEmpty()) {
            // "Sabah" is the congregation time; six columns fit, seven do not.
            if (slot.name == "Sabah") continue
            val color = when {
                slot.at == data.next?.at -> AMBER
                slot.at < data.now -> SOFT
                else -> WHITE
            }
            val cell = views(R.layout.widget_cell)
            cell.setTextViewText(R.id.cell_label, slot.label)
            cell.setTextViewText(R.id.cell_value, slot.clock)
            cell.setTextColor(R.id.cell_label, color)
            cell.setTextColor(R.id.cell_value, color)
            views.addView(R.id.cells, cell)
        }
    }

    fun marks(views: RemoteViews, captions: Boolean) {
        views.removeAllViews(R.id.cells)
        for (name in PrayerLog.FARD) {
            val slot = data.today.firstOrNull { it.name == name }
            val open = slot != null && slot.at <= data.now
            val (icon, caption) = when (data.marks[name]) {
                "kilindi" -> R.drawable.mark_prayed to context.getString(R.string.widget_prayed)
                "cemaat" -> R.drawable.mark_together to context.getString(R.string.widget_together)
                "kaza" -> R.drawable.mark_late to context.getString(R.string.widget_late)
                else -> (if (open) R.drawable.mark_open else R.drawable.mark_waiting) to slot?.clock.orEmpty()
            }
            val label = slot?.label ?: name
            val cell = views(R.layout.widget_mark)
            cell.setTextViewText(R.id.cell_label, label)
            cell.setTextColor(R.id.cell_label, if (open) WHITE else SOFT)
            cell.setImageViewResource(R.id.cell_mark, icon)
            cell.setTextViewText(R.id.cell_value, caption)
            cell.setViewVisibility(R.id.cell_value, if (captions) View.VISIBLE else View.GONE)
            cell.setContentDescription(R.id.cell, "$label, $caption")
            if (open) cell.setOnClickPendingIntent(R.id.cell, markIntent(name))
            views.addView(R.id.cells, cell)
        }
    }

    private fun markIntent(prayer: String): PendingIntent {
        // The address keeps the five pending intents apart.
        val address = Uri.Builder().scheme("prayly").authority("mark").appendPath(prayer).build()
        return PendingIntent.getBroadcast(
            context, 0, Intent(context, MarkPrayerReceiver::class.java).setData(address),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}

private const val TIMES_STRIP = 60
private const val MARKS_STRIP = 90

/** Scene, next prayer and the whole day. */
class PrayerTimesWidget : PraylyWidget() {
    override fun render(frame: Frame): RemoteViews {
        if (frame.height < TIMES_STRIP + 62) return PrayerTimesRowWidget().render(frame)
        if (frame.width < 220) return PrayerCountdownWidget().render(frame)
        val views = frame.views(R.layout.widget_scene)
        val digit = if (frame.height >= 170 && frame.width >= 300) 4f else 3f
        frame.scene(views, TIMES_STRIP, mosque = true, digit)
        frame.next(views, digit)
        frame.times(views)
        return views
    }
}

class PrayerTimesRowWidget : PraylyWidget() {
    override fun render(frame: Frame): RemoteViews {
        val views = frame.views(R.layout.widget_row)
        frame.scene(views, 0, mosque = false)
        frame.times(views)
        return views
    }
}

/** Only the next prayer. Keeps its old class name: placed widgets refer to it. */
class PrayerCountdownWidget : PraylyWidget() {
    override fun render(frame: Frame): RemoteViews {
        val views = frame.views(R.layout.widget_scene)
        views.setViewVisibility(R.id.cells, View.GONE)
        val digit = if (frame.width >= 140 && frame.height >= 90) 3.6f else 2.6f
        frame.scene(views, 0, mosque = true, digit)
        frame.next(views, digit)
        if (frame.height < 90) views.setViewVisibility(R.id.city, View.GONE)
        return views
    }
}

/** Five prayers that are marked by tapping them; each one lights a window. */
class PrayerTrackerWidget : PraylyWidget() {
    override fun render(frame: Frame): RemoteViews {
        if (frame.height < MARKS_STRIP + 50) return PrayerTrackerRowWidget().render(frame)
        val views = frame.views(R.layout.widget_scene)
        frame.scene(views, MARKS_STRIP, mosque = true, digit = 3f)
        frame.next(views, 3f)
        frame.marks(views, captions = true)
        return views
    }
}

class PrayerTrackerRowWidget : PraylyWidget() {
    override fun render(frame: Frame): RemoteViews {
        val views = frame.views(R.layout.widget_row)
        frame.scene(views, 0, mosque = false)
        frame.marks(views, captions = frame.height >= 94)
        return views
    }
}
