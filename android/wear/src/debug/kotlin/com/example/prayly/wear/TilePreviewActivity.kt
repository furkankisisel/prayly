package com.example.prayly.wear

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Intent
import android.content.IntentFilter
import android.os.Bundle
import android.widget.FrameLayout
import androidx.activity.ComponentActivity
import androidx.wear.tiles.manager.TileUiClient

/** adb shell am start -n com.koralabs.prayly/com.example.prayly.wear.TilePreviewActivity */
class TilePreviewActivity : ComponentActivity() {
    private lateinit var client: TileUiClient

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val root = FrameLayout(this).apply { setBackgroundColor(0xFF000000.toInt()) }
        setContentView(root)
        client = TileUiClient(this, ComponentName(this, PrayerTileService::class.java), root)
        client.connect()
    }

    /** The renderer predates the rule that receivers must say who may call them. */
    override fun registerReceiver(receiver: BroadcastReceiver?, filter: IntentFilter?): Intent? =
        registerReceiver(receiver, filter, RECEIVER_NOT_EXPORTED)

    override fun onDestroy() {
        client.close()
        super.onDestroy()
    }
}
