package com.example.prayly.wear

import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import android.view.Surface
import android.view.WindowManager
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.Text
import com.example.prayly.schedule.Schedule
import kotlin.math.abs
import kotlin.math.roundToInt

private const val TOLERANCE = 5f

/** Signed shortest turn from [heading] to [target], in (-180, 180]. */
fun turnTo(target: Float, heading: Float): Float {
    val d = ((target - heading) % 360 + 360) % 360
    return if (d > 180) d - 360 else d
}

/** What the sensors say: heading from true north, and whether to trust it. */
data class Reading(val heading: Float, val flat: Boolean, val reliable: Boolean)

class QiblaActivity : ComponentActivity(), SensorEventListener {
    private lateinit var sensors: SensorManager
    private var schedule by mutableStateOf<Schedule?>(null)
    private var reading by mutableStateOf<Reading?>(null)
    private var hasSensor by mutableStateOf(true)
    private var declination = 0f
    private var reliable = true
    private var smoothed: Float? = null
    private var wasAligned = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        sensors = getSystemService(SensorManager::class.java)
        setContent { MaterialTheme { QiblaScreen(schedule, reading, hasSensor) } }
    }

    override fun onResume() {
        super.onResume()
        show(ScheduleStore.load(this))
        ScheduleStore.fetch(this) { show(ScheduleStore.load(this)) }
        val sensor = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            ?: sensors.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR)
        hasSensor = sensor != null && sensors.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)
        // Its accuracy is the one that tells when a figure-of-eight is needed.
        sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)?.let {
            sensors.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL)
        }
    }

    override fun onPause() {
        sensors.unregisterListener(this)
        smoothed = null
        super.onPause()
    }

    private fun show(s: Schedule?) {
        schedule = s ?: return
        // The compass finds magnetic north; the qibla is measured from true north.
        declination = GeomagneticField(s.lat.toFloat(), s.lon.toFloat(), 0f, System.currentTimeMillis()).declination
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {
        if (sensor.type == Sensor.TYPE_MAGNETIC_FIELD) {
            reliable = accuracy >= SensorManager.SENSOR_STATUS_ACCURACY_MEDIUM
        }
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (event.sensor.type == Sensor.TYPE_MAGNETIC_FIELD) return
        val raw = FloatArray(9)
        SensorManager.getRotationMatrixFromVector(raw, event.values)
        // A watch worn on the right wrist may have its screen turned around.
        val (x, y) = when (display?.rotation) {
            Surface.ROTATION_90 -> SensorManager.AXIS_Y to SensorManager.AXIS_MINUS_X
            Surface.ROTATION_180 -> SensorManager.AXIS_MINUS_X to SensorManager.AXIS_MINUS_Y
            Surface.ROTATION_270 -> SensorManager.AXIS_MINUS_Y to SensorManager.AXIS_X
            else -> SensorManager.AXIS_X to SensorManager.AXIS_Y
        }
        val matrix = FloatArray(9)
        SensorManager.remapCoordinateSystem(raw, x, y, matrix)
        val angles = SensorManager.getOrientation(matrix, FloatArray(3))
        val heading = Math.toDegrees(angles[0].toDouble()).toFloat() + declination

        val last = smoothed
        val value = if (last == null) heading else last + turnTo(heading, last) * .25f
        smoothed = value
        // matrix[8] is the cosine of the tilt away from horizontal.
        reading = Reading(((value % 360) + 360) % 360, flat = matrix[8] > .7f, reliable = reliable)

        val qibla = schedule?.qibla?.toFloat() ?: return
        val aligned = abs(turnTo(qibla, value)) <= TOLERANCE
        if (aligned && !wasAligned) {
            getSystemService(Vibrator::class.java)
                ?.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_HEAVY_CLICK))
        }
        wasAligned = aligned
    }
}

@Composable
private fun QiblaScreen(schedule: Schedule?, reading: Reading?, hasSensor: Boolean) {
    if (schedule == null) {
        OpenPhone()
        return
    }
    val qibla = schedule.qibla.toFloat()
    val turn = reading?.let { turnTo(qibla, it.heading) }
    val aligned = turn != null && abs(turn) <= TOLERANCE
    val measurer = rememberTextMeasurer()
    val north = stringResource(R.string.north)

    Box(Modifier.fillMaxSize().background(Color.Black), contentAlignment = Alignment.Center) {
        Canvas(Modifier.fillMaxSize()) { dial(reading?.heading ?: 0f, qibla, aligned, north, measurer) }
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            modifier = Modifier.padding(horizontal = 56.dp),
        ) {
            if (!hasSensor) {
                Text(
                    stringResource(R.string.no_compass, qibla.roundToInt()),
                    textAlign = TextAlign.Center,
                    fontSize = 14.sp,
                )
                return@Column
            }
            Text(
                when {
                    turn == null -> "…"
                    aligned -> stringResource(R.string.facing)
                    turn > 0 -> stringResource(R.string.turn_right, turn.roundToInt())
                    else -> stringResource(R.string.turn_left, -turn.roundToInt())
                },
                color = if (aligned) Aligned else Color.White,
                fontSize = if (aligned) 17.sp else 19.sp,
                fontWeight = FontWeight.Bold,
                textAlign = TextAlign.Center,
            )
            val hint = when {
                reading == null -> null
                !reading.flat -> R.string.hold_flat
                !reading.reliable -> R.string.calibrate
                else -> null
            }
            if (hint != null) {
                Text(stringResource(hint), color = Amber, fontSize = 12.sp, textAlign = TextAlign.Center)
            }
        }
    }
}

private fun DrawScope.dial(heading: Float, qibla: Float, aligned: Boolean, north: String, measurer: TextMeasurer) {
    val r = size.minDimension / 2
    val c = center
    val u = r / 40 // one "pixel" of the dial
    val accent = if (aligned) Aligned else Amber

    // The fixed mark at 12 o'clock is where the watch points.
    drawRect(if (aligned) Aligned else Color.White, Offset(c.x - u, c.y - r), Size(2 * u, 4 * u))

    rotate(-heading, c) {
        for (i in 0 until 36) rotate(i * 10f, c) {
            val major = i % 9 == 0
            drawRect(
                if (major) Color.White else Color(0xFF55607C),
                Offset(c.x - u / 2, c.y - r + 5 * u),
                Size(u, if (major) 3 * u else 1.6f * u),
            )
        }
        val n = measurer.measure(north, TextStyle(color = Color(0xFFFF7A6B), fontSize = 15.sp, fontWeight = FontWeight.Bold))
        drawText(n, topLeft = Offset(c.x - n.size.width / 2, c.y - r + 8 * u))

        rotate(qibla, c) {
            // A short ray and the Kaaba at the rim.
            drawRect(accent, Offset(c.x - u, c.y - r + 17 * u), Size(2 * u, 5 * u))
            val s = 11 * u
            val top = Offset(c.x - s / 2, c.y - r + 5.5f * u)
            drawRect(accent, top, Size(s, s))
            drawRect(Color(0xFF15171F), top + Offset(u, u), Size(s - 2 * u, s - 2 * u))
            drawRect(accent, top + Offset(u, 3 * u), Size(s - 2 * u, u))
            drawRect(accent, top + Offset(6.5f * u, 6 * u), Size(1.6f * u, 4 * u))
        }
    }
}
