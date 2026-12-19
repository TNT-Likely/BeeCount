package com.tntlikely.beecount

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.util.Log
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

internal object WidgetSizeProfile {
    internal const val HYPEROS_METADATA = "com.tntlikely.beecount.widget.HYPEROS"
    private val worker = Executors.newSingleThreadExecutor()
    private val hyperOs by lazy { detectHyperOs() }
    private var applied: Boolean? = null

    fun refresh(context: Context, onFinished: () -> Unit = {}) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
            onFinished()
            return
        }
        worker.execute {
            try {
                val home = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
                val launcher = context.packageManager.resolveActivity(home, PackageManager.MATCH_DEFAULT_ONLY)
                    ?.activityInfo?.packageName
                val compact = useCompactWidgetProfile(hyperOs, launcher)
                if (applied == compact) return@execute
                if (applyWidgetSizeProfile(context, compact) == 0) return@execute
                applied = compact
                Log.i("WidgetSizeProfile", "Applied ${if (compact) "HyperOS" else "standard"} widget sizes")
            } catch (e: Exception) {
                Log.w("WidgetSizeProfile", "Could not refresh widget sizes", e)
            } finally {
                onFinished()
            }
        }
    }

    private fun detectHyperOs(): Boolean {
        // 厂商属性不是 Android SDK 契约；不可读时保留标准配置，不反射隐藏 API。
        return runCatching {
            val process = ProcessBuilder("/system/bin/getprop", "ro.mi.os.version.name")
                .redirectErrorStream(true).start()
            try {
                process.waitFor(750, TimeUnit.MILLISECONDS) && process.exitValue() == 0 &&
                    process.inputStream.bufferedReader().use { it.readText().trim().startsWith("OS") }
            } finally {
                process.destroy()
            }
        }.getOrDefault(false)
    }
}

internal fun useCompactWidgetProfile(hyperOs: Boolean, launcher: String?): Boolean =
    hyperOs && launcher == "com.miui.home"

/** Returns the number of registered profiles handled; zero allows callers to retry. */
internal fun applyWidgetSizeProfile(context: Context, compact: Boolean): Int {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return 0
    val manager = AppWidgetManager.getInstance(context)
    val providers = manager.getInstalledProvidersForPackage(context.packageName, Process.myUserHandle())
    var count = 0
    for (info in providers) {
        val receiver = context.packageManager.getReceiverInfo(info.provider, PackageManager.GET_META_DATA)
        if (receiver.metaData?.containsKey(WidgetSizeProfile.HYPEROS_METADATA) != true) continue
        manager.updateAppWidgetProviderInfo(info.provider, if (compact) WidgetSizeProfile.HYPEROS_METADATA else null)
        count++
    }
    return count
}

/** Reconcile persisted metadata without waiting for the user to open Flutter. */
class WidgetSizeProfileReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_MY_PACKAGE_REPLACED &&
            intent.action != Intent.ACTION_BOOT_COMPLETED) return
        val pending = goAsync()
        WidgetSizeProfile.refresh(context.applicationContext) { pending.finish() }
    }
}
