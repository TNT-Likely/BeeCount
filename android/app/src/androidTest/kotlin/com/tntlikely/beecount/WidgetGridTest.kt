package com.tntlikely.beecount

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.os.Build
import android.os.Process
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class WidgetGridTest {
    @Test fun registeredProvidersSwitchToCompactAndBackWithoutLeavingTestState() {
        assumeTrue(Build.VERSION.SDK_INT >= Build.VERSION_CODES.P)
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val manager = AppWidgetManager.getInstance(context)
        fun providers() = manager.getInstalledProvidersForPackage(context.packageName, Process.myUserHandle())
        val original = providers().associateBy { it.provider }
        assertEquals(14, original.size)
        val compactShort = context.resources.getDimensionPixelSize(R.dimen.widget_compact_short_min_height)
        val compactLarge = context.resources.getDimensionPixelSize(R.dimen.widget_compact_large_min_height)
        val largeWidgets = setOf(
            BeeCountDashboardWidgetProvider::class.java.name,
            BeeCountNetWorthLargeWidgetProvider::class.java.name,
            BeeCountRecentLargeWidgetProvider::class.java.name
        )
        val smallWidgets = setOf(
            BeeCountGlanceSmallWidgetProvider::class.java.name,
            BeeCountNetWorthWidgetProvider::class.java.name,
            BeeCountQuickAddWidgetProvider::class.java.name,
            BeeCountBudgetWidgetProvider::class.java.name,
            BeeCountBeeTrailWidgetProvider::class.java.name
        )
        try {
            assertEquals(original.size, applyWidgetSizeProfile(context, compact = false))
            val standard = providers().associateBy { it.provider }
            assertEquals(original.keys, standard.keys)
            for (info in standard.values) {
                val name = info.provider.className
                val height = when (name) {
                    BeeCountWidgetProvider::class.java.name -> 110f
                    in largeWidgets -> 382f
                    in smallWidgets -> 155f
                    else -> 169f
                }
                assertEquals(name, height, info.minHeight / context.resources.displayMetrics.density, 1f)
                assertTargetCells(info, 0, 0)
            }

            assertEquals(original.size, applyWidgetSizeProfile(context, compact = true))
            val compact = providers().associateBy { it.provider }
            assertEquals(standard.keys, compact.keys)
            for (info in compact.values) {
                val name = info.provider.className
                val base = standard.getValue(info.provider)
                assertEquals(name, if (name in largeWidgets) compactLarge else compactShort, info.minHeight)
                assertEquals(name, base.minWidth, info.minWidth)
                assertEquals(name, base.initialLayout, info.initialLayout)
                assertTargetCells(info, if (name in smallWidgets) 2 else 4, if (name in largeWidgets) 4 else 2)
            }

            assertEquals(original.size, applyWidgetSizeProfile(context, compact = false))
            for (info in providers()) {
                assertEquals(standard.getValue(info.provider).minHeight, info.minHeight)
                assertTargetCells(info, 0, 0)
            }
        } finally {
            // Provider metadata persists across app restarts. Restore each receiver
            // instead of assuming the device was using the standard profile.
            for ((component, info) in original) {
                val compact = info.minHeight == compactLarge || (info.minHeight == compactShort &&
                    (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && info.targetCellHeight != 0 ||
                        info.provider.className != BeeCountWidgetProvider::class.java.name))
                manager.updateAppWidgetProviderInfo(component, if (compact) WidgetSizeProfile.HYPEROS_METADATA else null)
            }
        }
    }

    @Test fun compactProfileRequiresHyperOsAndXiaomiHome() {
        assertTrue(useCompactWidgetProfile(hyperOs = true, launcher = "com.miui.home"))
        assertFalse(useCompactWidgetProfile(hyperOs = true, launcher = "com.google.android.apps.nexuslauncher"))
        assertFalse(useCompactWidgetProfile(hyperOs = true, launcher = null))
        assertFalse(useCompactWidgetProfile(hyperOs = false, launcher = "com.miui.home"))
    }

    @Test fun compactLargeWidgetsUseLargeArtworkWithoutChangingStandardBreakpoints() {
        val standard = largeArtworkBreakpointDp(compact = false, compactLargeDp = 250)
        val compact = largeArtworkBreakpointDp(compact = true, compactLargeDp = 250)
        for (height in listOf(234, 250, 260, 274)) {
            assertEquals("widget_netWorth_large", netWorthArtworkKey(364, height, compact, true))
            assertEquals("widget_recent_large", recentArtworkKey(height, compact, true))
            assertEquals("widget_netWorth_medium", netWorthArtworkKey(364, height, standard, true))
            assertEquals("widget_recent_medium", recentArtworkKey(height, standard, true))
        }
        assertEquals("widget_netWorth_small", netWorthArtworkKey(155, 250, compact, false))
        assertEquals("widget_netWorth_medium", netWorthArtworkKey(364, 169, compact, false))
        assertEquals("widget_recent_medium", recentArtworkKey(169, compact, false))
        assertEquals("widget_netWorth_large", netWorthArtworkKey(0, 0, compact, true))
        assertEquals("widget_recent_large", recentArtworkKey(0, compact, true))
        assertEquals("widget_netWorth_medium", netWorthArtworkKey(0, 0, compact, false))
        assertEquals("widget_recent_medium", recentArtworkKey(0, compact, false))
        assertEquals("widget_netWorth_large", netWorthArtworkKey(364, 275, standard, true))
        assertEquals("widget_recent_large", recentArtworkKey(275, standard, true))
    }

    private fun assertTargetCells(info: AppWidgetProviderInfo, width: Int, height: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            assertEquals(info.provider.className, width, info.targetCellWidth)
            assertEquals(info.provider.className, height, info.targetCellHeight)
        }
    }
}
