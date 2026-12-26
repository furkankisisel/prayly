package com.example.prayly

import android.content.Context
import com.google.android.gms.tasks.Tasks
import com.google.android.gms.wearable.CapabilityClient
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable

/** Sends the published schedule to the Prayly watch app over the Data Layer. */
object WearSync {
    private const val CAPABILITY = "prayly_watch"

    /**
     * The data item is stored and delivered when a watch is next connected.
     * Identical data is not sent twice unless [force] is set.
     */
    fun push(context: Context, force: Boolean = false) {
        val json = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.widget_schedule_v2", null) ?: return
        val request = PutDataMapRequest.create("/schedule").apply {
            dataMap.putString("json", json)
            if (force) dataMap.putLong("at", System.currentTimeMillis())
        }
        Wearable.getDataClient(context).putDataItem(request.asPutDataRequest().setUrgent())
            .addOnFailureListener { /* No Play services or no watch on this phone. */ }
    }

    fun status(context: Context, done: (Map<String, Boolean>) -> Unit) {
        val nodes = Wearable.getNodeClient(context).connectedNodes
        val apps = Wearable.getCapabilityClient(context).getCapability(CAPABILITY, CapabilityClient.FILTER_REACHABLE)
        Tasks.whenAllComplete(nodes, apps).addOnCompleteListener {
            done(
                mapOf(
                    "paired" to (nodes.isSuccessful && nodes.result.isNotEmpty()),
                    "installed" to (apps.isSuccessful && apps.result.nodes.isNotEmpty()),
                ),
            )
        }
    }
}
