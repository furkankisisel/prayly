package com.example.prayly

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.provider.Settings

/** "In prayer" mode. The previous state is persisted so it can always be restored. */
class Ringer(private val context: Context) {
    private val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val notifications = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    private val saved = context.getSharedPreferences("ringer", Context.MODE_PRIVATE)

    val isSilenced get() = saved.contains("mode")

    fun silence() {
        if (!isSilenced) {
            saved.edit().putInt("mode", audio.ringerMode).putInt("filter", notifications.currentInterruptionFilter).apply()
        }
        if (notifications.isNotificationPolicyAccessGranted) {
            // Alarms still sound: a wake-up alarm must not be lost.
            notifications.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALARMS)
        } else {
            // Without Do Not Disturb access, vibrate is the closest allowed mode.
            audio.ringerMode = AudioManager.RINGER_MODE_VIBRATE
            context.startActivity(
                Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }

    fun restore() {
        if (!isSilenced) return
        if (notifications.isNotificationPolicyAccessGranted) {
            val filter = saved.getInt("filter", NotificationManager.INTERRUPTION_FILTER_ALL)
            notifications.setInterruptionFilter(
                if (filter == NotificationManager.INTERRUPTION_FILTER_UNKNOWN) NotificationManager.INTERRUPTION_FILTER_ALL else filter,
            )
        }
        val mode = saved.getInt("mode", AudioManager.RINGER_MODE_NORMAL)
        if (mode != AudioManager.RINGER_MODE_SILENT || notifications.isNotificationPolicyAccessGranted) {
            audio.ringerMode = mode
        }
        saved.edit().clear().apply()
    }
}
