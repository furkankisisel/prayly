package com.example.prayly.wear

import androidx.wear.protolayout.ActionBuilders
import androidx.wear.protolayout.ColorBuilders.argb
import androidx.wear.protolayout.DimensionBuilders.dp
import androidx.wear.protolayout.DimensionBuilders.expand
import androidx.wear.protolayout.DimensionBuilders.sp
import androidx.wear.protolayout.DimensionBuilders.wrap
import androidx.wear.protolayout.LayoutElementBuilders
import androidx.wear.protolayout.LayoutElementBuilders.Box
import androidx.wear.protolayout.LayoutElementBuilders.Column
import androidx.wear.protolayout.LayoutElementBuilders.FontStyle
import androidx.wear.protolayout.LayoutElementBuilders.Image
import androidx.wear.protolayout.LayoutElementBuilders.LayoutElement
import androidx.wear.protolayout.LayoutElementBuilders.Row
import androidx.wear.protolayout.LayoutElementBuilders.Spacer
import androidx.wear.protolayout.LayoutElementBuilders.Text
import androidx.wear.protolayout.ModifiersBuilders
import androidx.wear.protolayout.ResourceBuilders
import androidx.wear.protolayout.TimelineBuilders
import androidx.wear.protolayout.TypeBuilders.StringLayoutConstraint
import androidx.wear.protolayout.TypeBuilders.StringProp
import androidx.wear.protolayout.expression.DynamicBuilders.DynamicInstant
import androidx.wear.protolayout.expression.DynamicBuilders.DynamicString
import androidx.wear.tiles.RequestBuilders
import androidx.wear.tiles.TileBuilders
import androidx.wear.tiles.TileService
import com.example.prayly.schedule.Slot
import com.google.common.util.concurrent.Futures
import com.google.common.util.concurrent.ListenableFuture
import java.time.Instant

private const val RESOURCES = "1"
private const val AMBER = 0xFFF7B239.toInt()
private const val WHITE = 0xFFFFFFFF.toInt()
private const val MIST = 0xFFA5B0CC.toInt()

/**
 * The swipeable widget. Each upcoming prayer is its own timeline entry and the
 * countdown is computed by the system, so the tile stays right while the app
 * sleeps.
 */
class PrayerTileService : TileService() {
    override fun onTileRequest(request: RequestBuilders.TileRequest): ListenableFuture<TileBuilders.Tile> {
        val now = System.currentTimeMillis()
        val schedule = ScheduleStore.load(this)
        val slots = schedule?.days?.flatten()?.filter { it.at > now }.orEmpty()
        val timeline = TimelineBuilders.Timeline.Builder()
        if (schedule == null || slots.isEmpty()) {
            timeline.addTimelineEntry(entry(message()).build())
        } else {
            for (i in 0 until minOf(8, slots.size)) {
                val from = if (i == 0) 0 else slots[i - 1].at
                timeline.addTimelineEntry(
                    entry(layout(slots[i], slots.drop(i + 1).take(2)))
                        .setValidity(
                            TimelineBuilders.TimeInterval.Builder()
                                .setStartMillis(from).setEndMillis(slots[i].at).build(),
                        ).build(),
                )
            }
        }
        // Ask again well before the eight prepared entries run out.
        val refresh = slots.getOrNull(5)?.let { it.at - now } ?: (6 * 3_600_000L)
        return Futures.immediateFuture(
            TileBuilders.Tile.Builder()
                .setResourcesVersion(RESOURCES)
                .setFreshnessIntervalMillis(refresh)
                .setTileTimeline(timeline.build())
                .build(),
        )
    }

    override fun onTileResourcesRequest(
        request: RequestBuilders.ResourcesRequest,
    ): ListenableFuture<ResourceBuilders.Resources> = Futures.immediateFuture(
        ResourceBuilders.Resources.Builder().setVersion(RESOURCES)
            .addIdToImageMapping(
                "kaaba",
                ResourceBuilders.ImageResource.Builder().setAndroidResourceByResId(
                    ResourceBuilders.AndroidImageResourceByResId.Builder().setResourceId(R.drawable.ic_kaaba).build(),
                ).build(),
            ).build(),
    )

    private fun entry(root: LayoutElement) = TimelineBuilders.TimelineEntry.Builder()
        .setLayout(LayoutElementBuilders.Layout.Builder().setRoot(root).build())

    private fun text(value: String, size: Float, color: Int, bold: Boolean = false, lines: Int = 1) =
        Text.Builder().setText(value).setMaxLines(lines).setFontStyle(style(size, color, bold)).build()

    private fun style(size: Float, color: Int, bold: Boolean) = FontStyle.Builder()
        .setSize(sp(size)).setColor(argb(color))
        .setWeight(if (bold) LayoutElementBuilders.FONT_WEIGHT_BOLD else LayoutElementBuilders.FONT_WEIGHT_NORMAL)
        .build()

    private fun gap(height: Float) = Spacer.Builder().setHeight(dp(height)).build()

    private fun open(activity: Class<*>) = ModifiersBuilders.Clickable.Builder()
        .setId(activity.simpleName)
        .setOnClick(
            ActionBuilders.LaunchAction.Builder().setAndroidActivity(
                ActionBuilders.AndroidActivity.Builder()
                    .setPackageName(packageName).setClassName(activity.name).build(),
            ).build(),
        ).build()

    /** "2 sa 14 dk kaldı", ticking on its own. */
    private fun countdown(slot: Slot): LayoutElement {
        val left = DynamicInstant.platformTimeWithSecondsPrecision()
            .durationUntil(DynamicInstant.withSecondsPrecision(Instant.ofEpochMilli(slot.at)))
        val hours = getString(R.string.hours)
        val minutes = getString(R.string.minutes)
        val suffix = getString(R.string.left)
        val mins = left.minutesPart.format().concat(DynamicString.constant(" $minutes $suffix"))
        val value = DynamicString.onCondition(left.toIntHours().gt(0))
            .use(left.toIntHours().format().concat(DynamicString.constant(" $hours ")).concat(mins))
            .elseUse(mins)
        return Text.Builder()
            .setText(StringProp.Builder(slot.clock).setDynamicValue(value).build())
            .setLayoutConstraintsForDynamicText(StringLayoutConstraint.Builder("00 $hours 00 $minutes $suffix").build())
            .setFontStyle(style(15f, WHITE, false))
            .build()
    }

    private fun layout(next: Slot, after: List<Slot>): LayoutElement {
        // Sized for the smallest round screens (192 dp): about 150 dp high, with
        // the widest line in the middle.
        val following = Row.Builder().setVerticalAlignment(LayoutElementBuilders.VERTICAL_ALIGN_CENTER)
        after.forEachIndexed { i, s ->
            if (i > 0) following.addContent(Spacer.Builder().setWidth(dp(10f)).build())
            following.addContent(text("${s.label} ${s.clock}", 12f, MIST))
        }
        return root(
            Column.Builder().setHorizontalAlignment(LayoutElementBuilders.HORIZONTAL_ALIGN_CENTER)
                .addContent(text(next.label, 18f, WHITE, bold = true))
                .addContent(text(next.clock, 46f, AMBER, bold = true))
                .addContent(countdown(next))
                .addContent(gap(6f))
                .addContent(following.build())
                .addContent(qiblaButton())
                .build(),
        )
    }

    /** 48 dp touch target around a 32 dp button. */
    private fun qiblaButton(): LayoutElement = Box.Builder().setWidth(dp(48f)).setHeight(dp(44f))
        .setModifiers(
            ModifiersBuilders.Modifiers.Builder()
                .setClickable(open(QiblaActivity::class.java))
                .setSemantics(
                    ModifiersBuilders.Semantics.Builder().setContentDescription(getString(R.string.qibla)).build(),
                ).build(),
        )
        .addContent(
            Box.Builder().setWidth(dp(32f)).setHeight(dp(32f))
                .setModifiers(
                    ModifiersBuilders.Modifiers.Builder().setBackground(
                        ModifiersBuilders.Background.Builder().setColor(argb(0xFF27304B.toInt()))
                            .setCorner(ModifiersBuilders.Corner.Builder().setRadius(dp(16f)).build()).build(),
                    ).build(),
                )
                .addContent(Image.Builder().setResourceId("kaaba").setWidth(dp(18f)).setHeight(dp(18f)).build())
                .build(),
        ).build()

    private fun message() = root(
        Box.Builder().setWidth(dp(150f)).setHeight(wrap())
            .addContent(text(getString(R.string.open_phone), 15f, WHITE, lines = 4)).build(),
    )

    private fun root(content: LayoutElement): LayoutElement = Box.Builder().setWidth(expand()).setHeight(expand())
        .setModifiers(ModifiersBuilders.Modifiers.Builder().setClickable(open(TimesActivity::class.java)).build())
        .addContent(content).build()
}
