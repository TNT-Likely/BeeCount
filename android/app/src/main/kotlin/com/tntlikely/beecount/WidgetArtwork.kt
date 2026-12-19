package com.tntlikely.beecount

import android.app.LocaleManager
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Build
import android.os.LocaleList
import android.view.View
import android.widget.RemoteViews
import org.json.JSONException
import org.json.JSONObject
import java.util.Locale

/** The image paths in a manifest all belong to the same ledger snapshot. */
internal data class WidgetArtwork(val light: String?, val dark: String?, val fallback: String?) {
    companion object {
        fun resolve(manifest: String?, legacyPath: String?, locales: List<Locale>): WidgetArtwork {
            val legacy = WidgetArtwork(null, null, legacyPath)
            if (manifest == null) return legacy
            val json = try {
                JSONObject(manifest)
            } catch (_: JSONException) {
                return legacy
            }
            val preference = json.opt("locale") as? String ?: return legacy
            val theme = json.opt("theme") as? String ?: return legacy
            val images = json.optJSONObject("images") ?: return legacy
            val fallback = json.opt("fallback") as? String ?: return legacy
            val locale = if (preference == "system") systemLocale(locales) else preference
            fun path(appearance: String): String? {
                val variant = if (theme == "system") appearance else theme
                return images.opt("$locale.$variant") as? String
            }
            return WidgetArtwork(path("light"), path("dark"), fallback)
        }

        private fun systemLocale(locales: List<Locale>): String {
            for (locale in locales) {
                when (locale.language) {
                    "en", "ko", "ru" -> return locale.language
                    "zh" -> {
                        val traditional = locale.script == "Hant" ||
                            (locale.script != "Hans" && locale.country in setOf("TW", "HK", "MO"))
                        return if (traditional) "zh-TW" else "zh"
                    }
                }
            }
            return "en"
        }
    }
}

@Suppress("DEPRECATION")
private fun Context.widgetLocales(): List<Locale> {
    if (Build.VERSION.SDK_INT < 24) return listOf(resources.configuration.locale)
    fun locales(list: LocaleList) = List(list.size()) { list[it] }
    if (Build.VERSION.SDK_INT >= 33) {
        val manager = getSystemService(LocaleManager::class.java)
        if (manager != null) return locales(manager.applicationLocales) + locales(manager.systemLocales)
    }
    // Resources may reorder the list to match an Android strings.xml. The images
    // support every Flutter locale, including languages without native resources.
    return locales(LocaleList.getDefault())
}

// HyperOS 4 cannot deserialize Icon.createWithData in either the single-Icon
// or day/night RemoteViews action. Send decoded bitmaps instead. Android allows
// 1.5 screens of ARGB pixels per widget; reserve half a screen per appearance.
internal fun readArtworkBitmap(path: String?, maxPixels: Long): Bitmap? {
    if (path.isNullOrEmpty() || maxPixels <= 0) return null
    val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeFile(path, options)
    if (options.outWidth <= 0 || options.outHeight <= 0) return null
    options.inJustDecodeBounds = false
    options.inSampleSize = 1
    var width = options.outWidth.toLong()
    var height = options.outHeight.toLong()
    while (width * height > maxPixels) {
        options.inSampleSize *= 2
        width = (width + 1) / 2
        height = (height + 1) / 2
    }
    return BitmapFactory.decodeFile(path, options)
}

internal fun RemoteViews.setWidgetArtwork(context: Context, data: SharedPreferences, imageKey: String) {
    val artwork = WidgetArtwork.resolve(
        data.getString("$imageKey.appearance.v1", null), data.getString(imageKey, null), context.widgetLocales()
    )
    val metrics = context.resources.displayMetrics
    val maxPixels = metrics.widthPixels.toLong() * metrics.heightPixels / 2
    val fallback by lazy { readArtworkBitmap(artwork.fallback, maxPixels) }
    fun bitmap(path: String?) = if (path == artwork.fallback) fallback else readArtworkBitmap(path, maxPixels) ?: fallback
    fun bind(id: Int, image: Bitmap?) {
        if (image != null) setImageViewBitmap(id, image)
        else setImageViewResource(id, R.mipmap.ic_launcher)
    }

    val light = bitmap(artwork.light)
    val dark = if (artwork.light == artwork.dark) light else bitmap(artwork.dark)
    bind(R.id.widget_image, light)
    bind(R.id.widget_image_dark, dark)
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
        // The two IDs are stable. Android's day/night Int action re-evaluates
        // visibility on reapply without sending an Icon payload to the launcher.
        setColorInt(R.id.widget_image, "setVisibility", View.VISIBLE, View.GONE)
        setColorInt(R.id.widget_image_dark, "setVisibility", View.GONE, View.VISIBLE)
    }
    // On older releases the layout's values[-night] styles select the visible view.
}

/** LOCALE_CHANGED is delivered even when BeeCount has no running activity. */
class WidgetLocaleReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_LOCALE_CHANGED) return
        val manager = AppWidgetManager.getInstance(context)
        for (provider in manager.installedProviders) {
            if (provider.provider.packageName != context.packageName) continue
            val ids = manager.getAppWidgetIds(provider.provider)
            if (ids.isEmpty()) continue
            context.sendBroadcast(Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
                component = provider.provider
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            })
        }
    }
}
