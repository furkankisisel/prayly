package com.example.prayly

import android.graphics.Bitmap
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Shader
import org.json.JSONException
import org.json.JSONObject
import java.util.Locale
import java.util.Random
import kotlin.math.PI
import kotlin.math.max
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

/** Sky colours per prayer period; mirrors `SkyPhase` in the Flutter app. */
enum class Phase(
    val top: Long, val mid: Long, val low: Long,
    val wall: Long, val shade: Long, val dome: Long, val dark: Boolean,
) {
    NIGHT(0xFF060A1E, 0xFF111A45, 0xFF2B2F66, 0xFF0C1230, 0xFF070B20, 0xFF19224D, true),
    DAWN(0xFF151A48, 0xFF4F4686, 0xFFE79A86, 0xFF231F4C, 0xFF181538, 0xFF37306B, true),
    MORNING(0xFF7CC0EE, 0xFFA9D9F4, 0xFFFBE6BE, 0xFFF3E6CF, 0xFFD9C4A3, 0xFF5B8FB0, false),
    NOON(0xFF6DB5EC, 0xFF97CFF4, 0xFFD6EEFB, 0xFFF7F1E6, 0xFFD8D0C2, 0xFF4A86AD, false),
    AFTERNOON(0xFF7DB3DC, 0xFFE5C793, 0xFFF8DDA6, 0xFFEBD2A8, 0xFFC6A274, 0xFF6A7F94, false),
    SUNSET(0xFF221A4D, 0xFF8A3D6D, 0xFFF1823F, 0xFF2A1B43, 0xFF1C1230, 0xFF43285C, true);

    val ink: Int get() = if (dark) 0xFFFFFFFF.toInt() else 0xFF0B1A38.toInt()

    companion object {
        fun of(prayer: String?) = when (prayer) {
            "İmsak", "Sabah" -> DAWN
            "Güneş" -> MORNING
            "Öğle" -> NOON
            "İkindi" -> AFTERNOON
            "Akşam" -> SUNSET
            else -> NIGHT
        }
    }
}

/** A phase's colours in the palette chosen in the app, which computes them. */
class SceneColors(val top: Int, val mid: Int, val low: Int, val wall: Int, val shade: Int, val dome: Int) {
    companion object {
        fun of(phase: Phase, saved: String?): SceneColors {
            val c = try {
                val a = JSONObject(saved ?: "{}").getJSONArray(phase.name.lowercase(Locale.ROOT))
                List(6) { a.getLong(it).toInt() }
            } catch (_: JSONException) {
                listOf(phase.top, phase.mid, phase.low, phase.wall, phase.shade, phase.dome).map { it.toInt() }
            }
            return SceneColors(c[0], c[1], c[2], c[3], c[4], c[5])
        }
    }
}

private const val LAMP = 0xFFF7B239.toInt()

private fun mix(a: Int, b: Int, t: Double): Int {
    fun ch(s: Int) = ((a ushr s and 255) + ((b ushr s and 255) - (a ushr s and 255)) * t).roundToInt() shl s
    return ch(24) or ch(16) or ch(8) or ch(0)
}

private fun Int.alpha(a: Double) = (this and 0xFFFFFF) or ((a * 255).roundToInt() shl 24)

/**
 * The mosque scene of the app's home screen, drawn for a widget.
 *
 * It is a still picture: it changes only when a prayer begins or is marked.
 *
 * @param inset pixels at the bottom covered by the prayer strip; the mosque
 *   stands on top of it.
 * @param textEnd right edge of the text; towers and trees keep clear of it.
 * @param mosque centre of the mosque in pixels, or null for an empty sky.
 */
class Scene(
    private val width: Int,
    private val height: Int,
    private val phase: Phase,
    private val colors: SceneColors,
    private val inset: Int,
    private val unit: Int,
    private val mosque: Int?,
    private val stage: Int,
    private val lit: List<Boolean>,
    private val celestial: Double,
    private val textEnd: Int,
) {
    private val cols = (width + unit - 1) / unit
    private val ground = (height - inset) / unit - if (inset > 0) 1 else if (mosque == null) 0 else 4
    // A one-row widget is all strip; a horizon behind it would only be noise.
    private val plain = mosque == null && inset == 0
    private val left = (mosque ?: 0) / unit - 48
    private val paint = Paint().apply { isAntiAlias = false }
    private val wall = colors.wall
    private val shade = colors.shade
    private val dome = colors.dome
    private lateinit var canvas: Canvas

    private fun cell(x: Int, y: Int, w: Int, h: Int, color: Int) {
        paint.color = color
        canvas.drawRect(
            (x * unit).toFloat(), (y * unit).toFloat(),
            ((x + w) * unit).toFloat(), ((y + h) * unit).toFloat(), paint,
        )
    }

    /** Measured from the ground up, in the mosque's own 96-column space. */
    private fun up(x: Int, up: Int, w: Int, h: Int, color: Int) = cell(left + x, ground - up - h, w, h, color)

    fun draw(radius: Float): Bitmap {
        val flat = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        canvas = Canvas(flat)
        sky()
        if (phase.dark) stars() else clouds()
        if (!plain) {
            body()
            hills()
        }
        if (mosque != null) for (part in 0..stage) part(part)
        if (!plain) {
            cell(0, ground, cols, height / unit + 1 - ground, shade)
            cell(0, ground, cols, 1, wall)
        }
        if (mosque != null) lights()

        val round = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val brush = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = BitmapShader(flat, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
        }
        Canvas(round).drawRoundRect(0f, 0f, width.toFloat(), height.toFloat(), radius, radius, brush)
        return round
    }

    private fun sky() {
        val bands = if (ground > 30) 13 else 8
        for (i in 0 until bands) {
            val y = i * ground / bands
            val t = i / (bands - 1.0)
            val color = if (t < .6) {
                mix(colors.top, colors.mid, t / .6)
            } else {
                mix(colors.mid, colors.low, (t - .6) / .4)
            }
            cell(0, y, cols, ground - y + 1, color)
            // One dithered row softens each step the way 8-bit skies did.
            if (i > 0) for (x in (if (i % 2 == 0) 0 else 2) until cols step 4) cell(x, y - 1, 2, 1, color)
        }
    }

    private fun stars() {
        val rnd = Random(11)
        val dim = if (phase == Phase.NIGHT) 1.0 else .55
        repeat(cols * ground / 130) {
            val x = rnd.nextInt(cols)
            val y = rnd.nextInt(max(1, ground * 6 / 10))
            cell(x, y, 1, 1, LAMP.alpha((.25 + rnd.nextDouble() * .6) * dim))
        }
    }

    private fun disc(cx: Int, cy: Int, r: Int, color: Int, bite: Int = 0) {
        for (y in -r..r) for (x in -r..r) {
            if (x * x + y * y > r * r + r * .6) continue
            if (bite != 0 && (x - bite) * (x - bite) + (y + 1) * (y + 1) <= r * r) continue
            cell(cx + x, cy + y, 1, 1, color)
        }
    }

    private fun body() {
        // Kept to the right half: the text is on the left.
        val x = (cols * (.6 + .34 * celestial)).roundToInt()
        val y = (ground * (.5 - .3 * sin(PI * celestial))).roundToInt()
        if (phase.dark) {
            disc(x, y, 5, LAMP, bite = 3)
        } else {
            disc(x, y, 7, 0x40FFF1C4)
            disc(x, y, 5, if (phase == Phase.AFTERNOON) 0xFFFFC85A.toInt() else 0xFFFFE08A.toInt())
        }
    }

    private fun clouds() {
        val white = 0xB3FFFFFF.toInt()
        for ((fx, fy) in listOf(.9 to .2, .64 to .1)) {
            val x = (cols * fx).toInt()
            val y = (ground * fy).toInt()
            cell(x + 3, y, 7, 2, white)
            cell(x, y + 2, 15, 2, white)
        }
    }

    private fun hills() {
        val far = mix(shade, colors.low, .55)
        for (x in 0 until cols) {
            val h = (7 + 3 * sin(x * .09 + 1) + 2 * sin(x * .23) + if (x % 5 == 0) 1 else 0).toInt()
            cell(x, ground - h, 1, h, far)
        }
    }

    private fun dome(cx: Int, base: Int, r: Int) {
        val dark = mix(dome, shade, .45)
        for (y in 0 until r) {
            val half = sqrt((r * r - y * y).toDouble()).roundToInt()
            up(cx - half, base + y, half, 1, dome)
            up(cx, base + y, half, 1, dark)
        }
    }

    private fun finial(x: Int, up: Int) {
        val c = if (stage >= 7 || phase.dark) LAMP else shade
        up(x, up, 1, 2, c)
        up(x - 1, up + 2, 1, 2, c)
        up(x, up + 3, 2, 1, c)
    }

    private fun covered(x: Int) = (left + x - 1) * unit < textEnd

    private fun minaret(x: Int, h: Int) {
        if (covered(x)) return
        up(x, 0, 2, h, wall)
        up(x + 2, 0, 1, h, shade)
        val gallery = (h * .62).toInt()
        up(x - 1, gallery, 5, 1, shade)
        up(x - 1, gallery + 1, 5, 1, wall)
        // At this size a cone in the dome's colour would vanish in a dusk sky.
        val cone = if (phase.dark) mix(dome, LAMP, .25) else dome
        up(x, h, 3, 2, cone)
        up(x + 1, h + 2, 1, 4, cone)
        finial(x + 1, h + 6)
    }

    private fun block(x: Int, w: Int, h: Int) {
        val light = (w * .6).roundToInt()
        up(x, 0, w, h, wall)
        up(x + light, 0, w - light, h, shade)
        up(x - 1, h, w + 2, 1, shade)
    }

    private fun cypress(x: Int, h: Int) {
        if (covered(x)) return
        val leaf = mix(0xFF2E6A4B.toInt(), shade, if (phase.dark) .75 else .15)
        up(x, 1, 3, h, leaf)
        up(x - 1, 2, 5, (h * .55).toInt(), leaf)
        up(x + 1, h + 1, 1, 2, leaf)
    }

    private fun part(part: Int) {
        when (part) {
            0 -> {
                block(35, 26, 12)
                if (stage < 1) {
                    dome(48, 13, 6)
                    finial(48, 19)
                }
            }
            1 -> {
                up(38, 13, 20, 3, wall)
                up(50, 13, 8, 3, shade)
                dome(48, 16, 10)
                finial(48, 26)
            }
            2 -> minaret(23, 34)
            3 -> minaret(70, 34)
            4 -> {
                block(28, 7, 9)
                block(61, 7, 9)
                dome(31, 10, 4)
                dome(65, 10, 4)
            }
            5 -> {
                cypress(9, 13)
                cypress(15, 9)
                cypress(79, 10)
                cypress(85, 14)
            }
            6 -> for (i in 0..14) {
                val t = i / 14.0
                up((26 + t * 44).roundToInt(), (35 - sin(PI * t) * 4).roundToInt(), 1, 1, LAMP)
            }
            7 -> {
                minaret(4, 25)
                minaret(90, 25)
            }
        }
    }

    /** Two windows, the door, two windows: the five prayers of the day. */
    private fun lights() {
        val off = if (phase.dark) mix(shade, 0xFF000000.toInt(), .35) else mix(shade, 0xFF3C4A66.toInt(), .7)
        for ((i, x) in listOf(37, 41, 46, 53, 57).withIndex()) {
            val on = lit.getOrElse(i) { false }
            val door = i == 2
            val w = if (door) 4 else 2
            val h = if (door) 7 else 4
            val base = if (door) 0 else 4
            if (on) up(x - 1, base, w + 2, h + 1, LAMP.alpha(if (phase.dark) .22 else .35))
            val color = if (on) (if (phase.dark) LAMP else 0xFFFFC44D.toInt()) else off
            up(x, base, w, h, color)
            if (door) up(x + 1, h, 2, 1, color) else up(x, base + h, w, 1, color.alpha(.6))
        }
    }
}

/** Clock digits on the same grid as the app's `PixelNumber`. */
object PixelClock {
    private val glyphs = mapOf(
        '0' to intArrayOf(30, 51, 51, 51, 51, 51, 51, 51, 30),
        '1' to intArrayOf(12, 28, 12, 12, 12, 12, 12, 12, 30),
        '2' to intArrayOf(30, 51, 3, 3, 14, 28, 48, 48, 63),
        '3' to intArrayOf(30, 51, 3, 3, 14, 3, 3, 51, 30),
        '4' to intArrayOf(6, 14, 30, 54, 54, 63, 6, 6, 6),
        '5' to intArrayOf(63, 48, 48, 62, 3, 3, 3, 51, 30),
        '6' to intArrayOf(30, 51, 48, 62, 51, 51, 51, 51, 30),
        '7' to intArrayOf(63, 3, 3, 6, 6, 12, 12, 12, 12),
        '8' to intArrayOf(30, 51, 51, 30, 51, 51, 51, 51, 30),
        '9' to intArrayOf(30, 51, 51, 51, 31, 3, 3, 51, 30),
        ':' to intArrayOf(0, 0, 3, 3, 0, 3, 3, 0, 0),
    )

    private fun columns(c: Char) = if (c == ':') 2 else 6

    fun draw(value: String, unit: Int, color: Int): Bitmap {
        val chars = value.filter(glyphs::containsKey).ifEmpty { "0" }
        val width = chars.sumOf { columns(it) } + 2 * (chars.length - 1)
        val out = Bitmap.createBitmap(width * unit, 9 * unit, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)
        val paint = Paint().apply {
            this.color = color
            isAntiAlias = false
        }
        var left = 0
        for (c in chars) {
            val w = columns(c)
            glyphs.getValue(c).forEachIndexed { y, row ->
                for (x in 0 until w) if (((row shr (w - 1 - x)) and 1) == 1) {
                    canvas.drawRect(
                        ((left + x) * unit).toFloat(), (y * unit).toFloat(),
                        ((left + x + 1) * unit).toFloat(), ((y + 1) * unit).toFloat(), paint,
                    )
                }
            }
            left += w + 2
        }
        return out
    }
}
