package com.tntlikely.beecount

import android.content.Context
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.drawable.BitmapDrawable
import android.os.Build
import android.os.Parcel
import android.view.View
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.RemoteViews
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import java.io.File
import java.util.Locale

@RunWith(AndroidJUnit4::class)
class WidgetArtworkTest {
    @Test fun artworkIsSampledBeforeSendingBothAppearancesToTheLauncher() {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val smallPng = File.createTempFile("artwork-small", ".png", context.cacheDir)
        val largePng = File.createTempFile("artwork-large", ".png", context.cacheDir)
        try {
            val small = Bitmap.createBitmap(64, 32, Bitmap.Config.ARGB_8888)
            try {
                smallPng.outputStream().use { small.compress(Bitmap.CompressFormat.PNG, 100, it) }
            } finally {
                small.recycle()
            }
            val sampled = checkNotNull(readArtworkBitmap(smallPng.path, 128))
            try {
                assertEquals(16, sampled.width)
                assertEquals(8, sampled.height)
            } finally {
                sampled.recycle()
            }

            val unmodified = checkNotNull(readArtworkBitmap(smallPng.path, 4096))
            try {
                assertEquals(64, unmodified.width)
                assertEquals(32, unmodified.height)
            } finally {
                unmodified.recycle()
            }

            val large = Bitmap.createBitmap(1092, 1146, Bitmap.Config.ARGB_8888)
            try {
                largePng.outputStream().use { large.compress(Bitmap.CompressFormat.PNG, 100, it) }
            } finally {
                large.recycle()
            }
            val smooth = checkNotNull(readArtworkBitmap(largePng.path, 1_036_800))
            try {
                assertTrue(
                    "Expected smooth-scaled bitmap within budget, got ${smooth.width}x${smooth.height}",
                    smooth.width.toLong() * smooth.height.toLong() <= 1_036_800L
                )
                assertTrue(
                    "Expected smooth-scaled width > 900, got ${smooth.width}",
                    smooth.width > 900
                )
            } finally {
                smooth.recycle()
            }
        } finally {
            smallPng.delete()
            largePng.delete()
        }
    }

    @Test fun fixedThemeShowsOnlyPrimaryImageViewInDayAndNight() {
        val instrumentation = InstrumentationRegistry.getInstrumentation()
        val context = instrumentation.targetContext
        val dir = File(context.cacheDir, "artwork-fixed-${System.nanoTime()}").apply { check(mkdir()) }
        val prefs = context.getSharedPreferences(dir.name, Context.MODE_PRIVATE)
        fun png(color: Int): String {
            val file = File(dir, "$color.png")
            val bitmap = Bitmap.createBitmap(2, 2, Bitmap.Config.ARGB_8888)
            try {
                bitmap.eraseColor(color)
                file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }
            } finally {
                bitmap.recycle()
            }
            return file.path
        }
        try {
            val light = png(Color.RED)
            val dark = png(Color.BLUE)
            val manifest = JSONObject().put("locale", "zh").put("theme", "dark")
                .put("images", JSONObject().put("zh.light", light).put("zh.dark", dark))
                .put("fallback", light)
            prefs.edit().putString("test.appearance.v1", manifest.toString()).commit()
            val views = RemoteViews(context.packageName, R.layout.quick_add_widget)
            views.setWidgetArtwork(context, prefs, "test")
            val parcel = Parcel.obtain()
            val received = try {
                views.writeToParcel(parcel, 0)
                parcel.setDataPosition(0)
                RemoteViews.CREATOR.createFromParcel(parcel)
            } finally {
                parcel.recycle()
            }
            instrumentation.runOnMainSync {
                fun config(mode: Int) = Configuration(context.resources.configuration).apply {
                    uiMode = (uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or mode
                    // Keep test resources separate from other contexts in the process.
                    fontScale = 1.024f
                }
                fun checkFixedDarkImage(root: View, night: Boolean) {
                    val primaryImage = checkNotNull(root.findViewById<ImageView>(R.id.widget_image))
                    val darkImage = checkNotNull(root.findViewById<ImageView>(R.id.widget_image_dark))
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        assertEquals(View.VISIBLE, primaryImage.visibility)
                        assertEquals(View.GONE, darkImage.visibility)
                        assertEquals(Color.BLUE, (primaryImage.drawable as BitmapDrawable).bitmap.getPixel(0, 0))
                    } else {
                        assertEquals(if (night) View.GONE else View.VISIBLE, primaryImage.visibility)
                        assertEquals(if (night) View.VISIBLE else View.GONE, darkImage.visibility)
                        val visible = if (night) darkImage else primaryImage
                        assertEquals(Color.BLUE, (visible.drawable as BitmapDrawable).bitmap.getPixel(0, 0))
                    }
                }
                val day = config(Configuration.UI_MODE_NIGHT_NO)
                val night = config(Configuration.UI_MODE_NIGHT_YES)
                val host = context.createConfigurationContext(day)
                val darkHost = context.createConfigurationContext(night)
                val root = received.apply(host, FrameLayout(host))
                checkFixedDarkImage(root, night = false)
                checkFixedDarkImage(received.apply(darkHost, FrameLayout(darkHost)), night = true)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    val resources = root.findViewById<ImageView>(R.id.widget_image).resources
                    @Suppress("DEPRECATION")
                    try {
                        resources.updateConfiguration(night, null)
                        received.reapply(host, root)
                        checkFixedDarkImage(root, night = true)
                        resources.updateConfiguration(day, null)
                        received.reapply(host, root)
                        checkFixedDarkImage(root, night = false)
                    } finally {
                        resources.updateConfiguration(day, null)
                    }
                }
            }
        } finally {
            prefs.edit().clear().commit()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                context.deleteSharedPreferences(dir.name)
            }
            dir.deleteRecursively()
        }
    }

    @Test fun quickAddSelectsArtworkAfterParcelAndWhenTheSameViewIsReapplied() {
        val instrumentation = InstrumentationRegistry.getInstrumentation()
        val context = instrumentation.targetContext
        val dir = File(context.cacheDir, "artwork-${System.nanoTime()}").apply { check(mkdir()) }
        val prefs = context.getSharedPreferences(dir.name, Context.MODE_PRIVATE)
        fun png(color: Int): String {
            val file = File(dir, "$color.png")
            val bitmap = Bitmap.createBitmap(2, 2, Bitmap.Config.ARGB_8888)
            try {
                bitmap.eraseColor(color)
                file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }
            } finally {
                bitmap.recycle()
            }
            return file.path
        }
        try {
            val light = png(Color.RED)
            val dark = png(Color.BLUE)
            val manifest = JSONObject().put("locale", "zh").put("theme", "system")
                .put("images", JSONObject().put("zh.light", light).put("zh.dark", dark))
                .put("fallback", light)
            prefs.edit().putString("test.appearance.v1", manifest.toString()).commit()
            val views = RemoteViews(context.packageName, R.layout.quick_add_widget)
            views.setWidgetArtwork(context, prefs, "test")
            val parcel = Parcel.obtain()
            val received = try {
                views.writeToParcel(parcel, 0)
                parcel.setDataPosition(0)
                RemoteViews.CREATOR.createFromParcel(parcel)
            } finally {
                parcel.recycle()
            }
            instrumentation.runOnMainSync {
                fun config(mode: Int) = Configuration(context.resources.configuration).apply {
                    uiMode = (uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or mode
                    // Keep test resources separate from other contexts in the process.
                    fontScale = 1.023f
                }
                fun checkImage(root: View, night: Boolean) {
                    val lightImage = checkNotNull(root.findViewById<ImageView>(R.id.widget_image))
                    val darkImage = checkNotNull(root.findViewById<ImageView>(R.id.widget_image_dark))
                    assertEquals(if (night) View.GONE else View.VISIBLE, lightImage.visibility)
                    assertEquals(if (night) View.VISIBLE else View.GONE, darkImage.visibility)
                    val image = if (night) darkImage else lightImage
                    assertEquals(if (night) Color.BLUE else Color.RED,
                        (image.drawable as BitmapDrawable).bitmap.getPixel(0, 0))
                }
                val day = config(Configuration.UI_MODE_NIGHT_NO)
                val night = config(Configuration.UI_MODE_NIGHT_YES)
                val host = context.createConfigurationContext(day)
                val darkHost = context.createConfigurationContext(night)
                val root = received.apply(host, FrameLayout(host))
                checkImage(root, night = false)
                checkImage(received.apply(darkHost, FrameLayout(darkHost)), night = true)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    // A retained host View observes a resource configuration change,
                    // but its ID and visibility don't get reapplied by XML inflation.
                    val resources = root.findViewById<ImageView>(R.id.widget_image).resources
                    @Suppress("DEPRECATION")
                    try {
                        resources.updateConfiguration(night, null)
                        received.reapply(host, root)
                        checkImage(root, night = true)
                        resources.updateConfiguration(day, null)
                        received.reapply(host, root)
                        checkImage(root, night = false)
                    } finally {
                        resources.updateConfiguration(day, null)
                    }
                }
            }
        } finally {
            prefs.edit().clear().commit()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                context.deleteSharedPreferences(dir.name)
            }
            dir.deleteRecursively()
        }
    }

    private val images = JSONObject().apply {
        for (locale in listOf("en", "zh", "zh-TW")) {
            for (theme in listOf("light", "dark")) put("$locale.$theme", "/$locale.$theme.png")
        }
    }
    private fun artwork(preferred: String, locale: String = "system", theme: String = "system"): WidgetArtwork {
        val manifest = JSONObject().put("images", images).put("locale", locale).put("theme", theme)
            .put("fallback", "/current.png")
        return WidgetArtwork.resolve(manifest.toString(), "/previous.png",
            preferred.split(',').map { Locale.forLanguageTag(it) })
    }

    @Test fun followsScriptRegionAndOrderedLanguagePreferences() {
        for (tag in listOf("zh-Hant", "zh-HK", "zh-MO", "zh-TW", "zh-Latn-HK")) {
            assertEquals("/zh-TW.dark.png", artwork(tag).dark)
        }
        assertEquals("/zh.light.png", artwork("zh-Hans-TW").light)
        assertEquals("/zh.light.png", artwork("zh-CN,en-GB").light)
        assertEquals("/en.dark.png", artwork("en-GB,zh-Hant-TW").dark)
        assertEquals("/zh-TW.light.png", artwork("zh-TW,zh-CN").light)
        assertEquals("/en.light.png", artwork("").light)
    }

    @Test fun explicitAppPreferencesOverrideTheLauncher() {
        val fixed = artwork("zh-TW", "en", "dark")
        assertEquals("/en.dark.png", fixed.light)
        assertEquals(fixed.light, fixed.dark)
    }

    @Test fun usesLegacyForMissingOrCorruptManifestAndCurrentFallbackForPartialSets() {
        assertEquals("/previous.png", WidgetArtwork.resolve(null, "/previous.png", emptyList()).fallback)
        assertEquals("/previous.png", WidgetArtwork.resolve("{", "/previous.png", emptyList()).fallback)
        assertEquals("/previous.png", WidgetArtwork.resolve("{}", "/previous.png", emptyList()).fallback)
        val partial = JSONObject().put("locale", "system").put("theme", "system")
            .put("images", JSONObject()).put("fallback", "/current.png").toString()
        assertEquals(WidgetArtwork(null, null, "/current.png"),
            WidgetArtwork.resolve(partial, "/previous.png", emptyList()))
    }
}
