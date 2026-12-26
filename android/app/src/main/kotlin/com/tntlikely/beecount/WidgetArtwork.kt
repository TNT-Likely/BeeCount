package com.tntlikely.beecount

import android.annotation.SuppressLint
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
import androidx.annotation.RequiresApi
import org.json.JSONException
import org.json.JSONObject
import java.util.Locale
import kotlin.math.floor
import kotlin.math.sqrt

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
                    "en", "it", "ko", "ru" -> return locale.language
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
// or day/night RemoteViews action. Send decoded bitmaps instead, keeping total
// ARGB pixel count below Android's 1.5-screen RemoteViews limit.
internal fun readArtworkBitmap(path: String?, maxPixels: Long): Bitmap? {
    if (path.isNullOrEmpty() || maxPixels <= 0L) return null
    val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeFile(path, options)
    if (options.outWidth <= 0 || options.outHeight <= 0) return null

    options.inJustDecodeBounds = false
    options.inSampleSize = 1
    var width = options.outWidth.toLong()
    var height = options.outHeight.toLong()
    val coarseMaxPixels = if (maxPixels > Long.MAX_VALUE / 4L) Long.MAX_VALUE else maxPixels * 4L
    while (width * height > coarseMaxPixels) {
        options.inSampleSize *= 2
        width = (width + 1) / 2
        height = (height + 1) / 2
    }

    val decoded = try {
        BitmapFactory.decodeFile(path, options)
    } catch (_: OutOfMemoryError) {
        return null
    } ?: return null

    val decodedPixels = decoded.width.toLong() * decoded.height.toLong()
    if (decodedPixels <= maxPixels) return decoded

    val scale = sqrt(maxPixels.toDouble() / decodedPixels.toDouble())
    var targetWidth = maxOf(1, floor(decoded.width * scale).toInt())
    var targetHeight = maxOf(1, floor(decoded.height * scale).toInt())
    if (targetWidth.toLong() * targetHeight.toLong() > maxPixels) {
        if (targetWidth >= targetHeight) {
            targetWidth = maxOf(1, (maxPixels / targetHeight.toLong()).toInt())
        } else {
            targetHeight = maxOf(1, (maxPixels / targetWidth.toLong()).toInt())
        }
    }

    val scaled = try {
        Bitmap.createScaledBitmap(decoded, targetWidth, targetHeight, true)
    } catch (_: OutOfMemoryError) {
        decoded.recycle()
        return null
    }
    if (scaled !== decoded) {
        decoded.recycle()
    }
    return scaled
}

internal fun RemoteViews.setWidgetArtwork(context: Context, data: SharedPreferences, imageKey: String) {
    val artwork = WidgetArtwork.resolve(
        data.getString("$imageKey.appearance.v1", null), data.getString(imageKey, null), context.widgetLocales()
    )
    val metrics = context.resources.displayMetrics
    val screenPixels = metrics.widthPixels.toLong() * metrics.heightPixels
    val sameAppearance = artwork.light == artwork.dark
    val maxPixels = if (sameAppearance) {
        (screenPixels * 6L) / 5L
    } else {
        (screenPixels * 13L) / 20L
    }
    val fallback by lazy { readArtworkBitmap(artwork.fallback, maxPixels) }
    fun bitmap(path: String?) = if (path == artwork.fallback) fallback else readArtworkBitmap(path, maxPixels) ?: fallback
    fun bind(id: Int, image: Bitmap?) {
        if (image != null) setImageViewBitmap(id, image)
        else setImageViewResource(id, R.mipmap.ic_launcher)
    }

    val light = bitmap(artwork.light)
    val dark = if (sameAppearance) light else bitmap(artwork.dark)
    if (light === dark) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            bind(R.id.widget_image, light)
            setViewVisibility(R.id.widget_image, View.VISIBLE)
            setViewVisibility(R.id.widget_image_dark, View.GONE)
        } else {
            // Keep values[-night] XML visibility untouched on API < 31 so a later
            // reapply() back to system theme cannot inherit stale view visibility.
            // RemoteViews.BitmapCache deduplicates identical Bitmap instances.
            bind(R.id.widget_image, light)
            bind(R.id.widget_image_dark, light)
        }
    } else {
        bind(R.id.widget_image, light)
        bind(R.id.widget_image_dark, dark)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            setDualAppearanceVisibility()
        }
    }
}

@RequiresApi(Build.VERSION_CODES.S)
@SuppressLint("WrongConstant")
private fun RemoteViews.setDualAppearanceVisibility() {
    // Android 12+ RemoteViews has no day/night setViewVisibility overload;
    // setColorInt emits NightModeReflectionAction(INT) so launcher reapply()
    // switches visibility across light/dark transitions, while API < 31 uses
    // values[-night] styles on reinflation.
    setColorInt(R.id.widget_image, "setVisibility", View.VISIBLE, View.GONE)
    setColorInt(R.id.widget_image_dark, "setVisibility", View.GONE, View.VISIBLE)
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
