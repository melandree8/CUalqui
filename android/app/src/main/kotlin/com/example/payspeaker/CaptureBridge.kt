package com.example.payspeaker

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.Collections

data class CaptureSettings(
    var live: Boolean = true,
    var speechRate: Double = 1.0,
    var phraseId: String = "standard",
    var forceMaxVolume: Boolean = true,
    var enabledWallets: Set<String> = setOf("YP", "PL", "BCP", "IB", "BB"),
)

object CaptureBridge {
    private const val METHODS = "payspeaker/capture"
    private const val EVENTS = "payspeaker/payments"
    private const val INBOX_FILE = "payment_inbox.json"

    var settings = CaptureSettings()
        private set

    private var eventSink: EventChannel.EventSink? = null
    private val recentIds = Collections.synchronizedSet(mutableSetOf<String>())

    fun register(activity: Activity, engine: FlutterEngine) {
        PaymentSpeaker.init(activity)
        loadSettings(activity)

        MethodChannel(engine.dartExecutor.binaryMessenger, METHODS).setMethodCallHandler { call, result ->
            when (call.method) {
                "isNotificationAccessGranted" -> result.success(isNotificationAccessGranted(activity))
                "openNotificationAccessSettings" -> {
                    activity.startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                    result.success(null)
                }
                "isIgnoringBatteryOptimizations" -> result.success(isIgnoringBattery(activity))
                "requestIgnoreBatteryOptimizations" -> {
                    requestIgnoreBattery(activity)
                    result.success(null)
                }
                "syncSettings" -> {
                    val args = call.arguments as? Map<*, *>
                    applySettings(activity, args)
                    result.success(null)
                }
                "drainInbox" -> result.success(drainInbox(activity))
                else -> result.notImplemented()
            }
        }

        EventChannel(engine.dartExecutor.binaryMessenger, EVENTS).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })
    }

    fun emitPayment(context: Context, map: Map<String, Any>) {
        appendInbox(context, map)
        Handler(Looper.getMainLooper()).post {
            try {
                eventSink?.success(map)
            } catch (_: Exception) {
                eventSink = null
            }
        }
    }

    fun remember(id: String): Boolean {
        if (recentIds.contains(id)) return false
        recentIds.add(id)
        if (recentIds.size > 80) {
            val extra = recentIds.size - 60
            val iterator = recentIds.iterator()
            repeat(extra) {
                if (iterator.hasNext()) {
                    iterator.next()
                    iterator.remove()
                }
            }
        }
        return true
    }

    private fun applySettings(context: Context, args: Map<*, *>?) {
        if (args == null) return
        val wallets = (args["enabledWallets"] as? List<*>)?.mapNotNull { it as? String }?.toSet()
        settings = CaptureSettings(
            live = args["live"] as? Boolean ?: true,
            speechRate = (args["speechRate"] as? Number)?.toDouble() ?: 1.0,
            phraseId = args["phraseId"] as? String ?: "standard",
            forceMaxVolume = args["forceMaxVolume"] as? Boolean ?: true,
            enabledWallets = wallets ?: settings.enabledWallets,
        )
        persistSettings(context)
    }

    private fun persistSettings(context: Context) {
        context.getSharedPreferences("payspeaker_runtime", Context.MODE_PRIVATE).edit()
            .putBoolean("live", settings.live)
            .putFloat("speechRate", settings.speechRate.toFloat())
            .putString("phraseId", settings.phraseId)
            .putBoolean("forceMaxVolume", settings.forceMaxVolume)
            .putStringSet("enabledWallets", settings.enabledWallets)
            .apply()
    }

    fun loadSettings(context: Context) {
        val prefs = context.getSharedPreferences("payspeaker_runtime", Context.MODE_PRIVATE)
        settings = CaptureSettings(
            live = prefs.getBoolean("live", true),
            speechRate = prefs.getFloat("speechRate", 1.0f).toDouble(),
            phraseId = prefs.getString("phraseId", "standard") ?: "standard",
            forceMaxVolume = prefs.getBoolean("forceMaxVolume", true),
            enabledWallets = prefs.getStringSet("enabledWallets", setOf("YP", "PL", "BCP", "IB", "BB")) ?: settings.enabledWallets,
        )
    }

    private fun inboxFile(context: Context) = File(context.filesDir, INBOX_FILE)

    private fun appendInbox(context: Context, map: Map<String, Any>) {
        synchronized(this) {
            val file = inboxFile(context)
            val array = if (file.exists()) JSONArray(file.readText()) else JSONArray()
            val obj = JSONObject()
            map.forEach { (key, value) -> obj.put(key, value) }
            array.put(obj)
            file.writeText(array.toString())
        }
    }

    private fun drainInbox(context: Context): List<Map<String, Any>> {
        synchronized(this) {
            val file = inboxFile(context)
            if (!file.exists()) return emptyList()
            val array = JSONArray(file.readText())
            file.delete()
            val items = mutableListOf<Map<String, Any>>()
            for (i in 0 until array.length()) {
                val obj = array.getJSONObject(i)
                val map = mutableMapOf<String, Any>()
                obj.keys().forEach { key ->
                    map[key] = obj.get(key)
                }
                items.add(map)
            }
            return items
        }
    }

    private fun isNotificationAccessGranted(context: Context): Boolean {
        val enabled = Settings.Secure.getString(context.contentResolver, "enabled_notification_listeners") ?: return false
        return enabled.contains(context.packageName)
    }

    private fun isIgnoringBattery(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        return pm.isIgnoringBatteryOptimizations(context.packageName)
    }

    private fun requestIgnoreBattery(activity: Activity) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        if (isIgnoringBattery(activity)) return
        val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
        intent.data = Uri.parse("package:${activity.packageName}")
        activity.startActivity(intent)
    }
}
