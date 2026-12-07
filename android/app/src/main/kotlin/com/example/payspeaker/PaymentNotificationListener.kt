package com.example.payspeaker

import android.app.Notification
import android.app.Person
import android.os.Build
import android.os.Bundle
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

class PaymentNotificationListener : NotificationListenerService() {
    override fun onCreate() {
        super.onCreate()
        CaptureBridge.loadSettings(this)
        PaymentSpeaker.init(this)
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null || sbn.isOngoing) return
        val packageName = sbn.packageName ?: return
        if (!PaymentParser.isWatched(packageName)) return

        val (title, body) = collectText(sbn)
        val parsed = PaymentParser.parse(packageName, title, body) ?: return
        if (!CaptureBridge.settings.enabledWallets.contains(parsed.method)) return

        val id = "${sbn.key}-${sbn.postTime}"
        if (!CaptureBridge.remember(id)) return

        val map = mapOf(
            "id" to id,
            "payerName" to parsed.payerName,
            "method" to parsed.method,
            "amount" to parsed.amount,
            "createdAt" to isoTime(if (sbn.postTime > 0) sbn.postTime else System.currentTimeMillis()),
            "announced" to true,
        )
        CaptureBridge.emitPayment(this, map)
        PaymentSpeaker.speak(this, parsed.payerName, parsed.amount)
    }

    private fun collectText(sbn: StatusBarNotification): Pair<String, String> {
        val extras = sbn.notification.extras
        val title = extras.charValue(Notification.EXTRA_TITLE)
        val chunks = linkedSetOf<String>()

        fun add(value: String?) {
            val trimmed = value?.replace('\u00a0', ' ')?.trim().orEmpty()
            if (trimmed.isEmpty()) return
            if (trimmed.contains("android.app.Notification") || trimmed.contains("androidx.core.app")) return
            chunks.add(trimmed)
        }

        add(extras.charValue(Notification.EXTRA_TEXT))
        add(extras.charValue(Notification.EXTRA_BIG_TEXT))
        add(extras.charValue(Notification.EXTRA_SUB_TEXT))
        add(extras.charValue(Notification.EXTRA_INFO_TEXT))
        add(extras.charValue(Notification.EXTRA_SUMMARY_TEXT))
        add(extras.charValue(Notification.EXTRA_TITLE_BIG))
        add(extras.charValue(Notification.EXTRA_CONVERSATION_TITLE))
        add(sbn.notification.tickerText?.toString())

        extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES)?.forEach { add(it?.toString()) }

        try {
            extras.getParcelableArray(Notification.EXTRA_MESSAGES)?.forEach { parcelable ->
                val bundle = parcelable as? Bundle ?: return@forEach
                add(bundle.getCharSequence("text")?.toString())
                add(bundle.getCharSequence("sender")?.toString())
            }
        } catch (_: Exception) {
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                extras.getParcelableArrayList<Person>(Notification.EXTRA_PEOPLE_LIST)?.forEach { person ->
                    add(person?.name?.toString())
                }
            } catch (_: Exception) {
            }
        }

        for (key in extras.keySet()) {
            try {
                when (val value = extras.get(key)) {
                    is CharSequence -> add(value.toString())
                    is Array<*> -> value.forEach { item -> if (item is CharSequence) add(item.toString()) }
                }
            } catch (_: Exception) {
            }
        }

        val body = chunks
            .filter { it.isNotBlank() && !it.equals(title, ignoreCase = true) }
            .joinToString("\n")
        return title to body
    }

    private fun Bundle.charValue(key: String): String {
        return getCharSequence(key)?.toString()?.trim().orEmpty()
    }

    private fun isoTime(millis: Long): String {
        val format = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSSXXX", Locale.US)
        format.timeZone = TimeZone.getDefault()
        return format.format(Date(millis))
    }
}
