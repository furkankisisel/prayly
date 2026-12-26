package com.example.prayly.wear

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.foundation.lazy.ScalingLazyColumn
import androidx.wear.compose.foundation.lazy.items
import androidx.wear.compose.foundation.lazy.rememberScalingLazyListState
import androidx.wear.compose.material3.AppScaffold
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.Icon
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import com.example.prayly.schedule.Schedule
import com.example.prayly.schedule.Slot
import kotlinx.coroutines.delay

val Amber = Color(0xFFF7B239)
val Mist = Color(0xFFA5B0CC)
val Aligned = Color(0xFF5FD3A0)
private val NightSky = Brush.verticalGradient(listOf(Color.Black, Color(0xFF141C45)))

fun formatCountdown(millis: Long): String {
    val s = (millis / 1000).coerceAtLeast(0)
    return if (s >= 3600) "%d:%02d:%02d".format(s / 3600, s / 60 % 60, s % 60) else "%02d:%02d".format(s / 60, s % 60)
}

class TimesActivity : ComponentActivity() {
    private var schedule by mutableStateOf<Schedule?>(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { MaterialTheme { AppScaffold { TimesScreen(schedule) } } }
    }

    override fun onResume() {
        super.onResume()
        schedule = ScheduleStore.load(this)
        ScheduleStore.fetch(this) { schedule = ScheduleStore.load(this) }
    }
}

@Composable
private fun TimesScreen(schedule: Schedule?) {
    var now by remember { mutableLongStateOf(System.currentTimeMillis()) }
    LaunchedEffect(Unit) {
        while (true) {
            now = System.currentTimeMillis()
            delay(1000 - now % 1000)
        }
    }
    val upcoming = schedule?.upcoming(now, 7).orEmpty()
    val next = upcoming.firstOrNull()
    if (schedule == null || next == null) {
        OpenPhone()
        return
    }
    val list = rememberScalingLazyListState(initialCenterItemIndex = 0)
    ScreenScaffold(scrollState = list) {
        ScalingLazyColumn(
            state = list,
            modifier = Modifier.fillMaxSize().background(NightSky),
            contentPadding = PaddingValues(start = 14.dp, end = 14.dp, top = 34.dp, bottom = 40.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp),
            autoCentering = null,
        ) {
            item { Countdown(schedule.city, next, next.at - now) }
            item { QiblaButton() }
            items(upcoming) { slot -> TimeRow(slot, if (slot == next) Amber else Color.White) }
        }
    }
}

@Composable
private fun Countdown(city: String, next: Slot, left: Long) {
    Column(
        horizontalAlignment = Alignment.CenterHorizontally,
        modifier = Modifier.padding(bottom = 6.dp),
    ) {
        Text(stringResource(R.string.until, next.label), color = Color.White, fontSize = 15.sp)
        Text(
            formatCountdown(left),
            color = Amber,
            fontSize = 36.sp,
            fontWeight = FontWeight.Bold,
            fontFamily = FontFamily.Monospace,
            maxLines = 1,
        )
        Text(city, color = Mist, fontSize = 13.sp, maxLines = 1)
    }
}

@Composable
private fun TimeRow(slot: Slot, color: Color) {
    Row(
        Modifier.fillMaxWidth().padding(horizontal = 14.dp, vertical = 5.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
    ) {
        Text(slot.label, color = color, fontSize = 16.sp)
        Text(slot.clock, color = color, fontSize = 16.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
private fun QiblaButton() {
    val context = LocalContext.current
    Button(
        onClick = { context.startActivity(Intent(context, QiblaActivity::class.java)) },
        modifier = Modifier.fillMaxWidth(),
        colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF27304B), contentColor = Color.White),
        icon = { Icon(painterResource(R.drawable.ic_kaaba), null, Modifier.size(24.dp), tint = Color.Unspecified) },
    ) { Text(stringResource(R.string.qibla)) }
}

@Composable
fun OpenPhone() {
    Column(
        Modifier.fillMaxSize().background(NightSky).padding(28.dp),
        verticalArrangement = Arrangement.Center,
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Icon(painterResource(R.drawable.ic_mosque), null, Modifier.size(36.dp), tint = Amber)
        Text(
            stringResource(R.string.open_phone),
            modifier = Modifier.padding(top = 10.dp),
            textAlign = TextAlign.Center,
            fontSize = 15.sp,
        )
    }
}
