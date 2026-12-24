package com.tntlikely.beecount

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.content.res.Configuration
import android.os.Build
import android.os.Process
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class WidgetGridTest {
    private val smallWidgets = setOf(
        BeeCountGlanceSmallWidgetProvider::class.java.name,
        BeeCountNetWorthWidgetProvider::class.java.name,
        BeeCountQuickAddWidgetProvider::class.java.name,
        BeeCountBudgetWidgetProvider::class.java.name,
        BeeCountBeeTrailWidgetProvider::class.java.name
    )

    private val mediumWidgets = setOf(
        BeeCountWidgetProvider::class.java.name,
        BeeCountNetWorthMediumWidgetProvider::class.java.name,
        BeeCountQuickAddMediumWidgetProvider::class.java.name,
        BeeCountBudgetMediumWidgetProvider::class.java.name,
        BeeCountRecentWidgetProvider::class.java.name,
        BeeCountConsumptionRhythmWidgetProvider::class.java.name
    )

    private val largeWidgets = setOf(
        BeeCountDashboardWidgetProvider::class.java.name,
        BeeCountNetWorthLargeWidgetProvider::class.java.name,
        BeeCountRecentLargeWidgetProvider::class.java.name
    )

    @Test fun registeredProvidersUseDeclarativeMinHeightAndTargetCells() {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val manager = AppWidgetManager.getInstance(context)
        val providers = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.getInstalledProvidersForPackage(context.packageName, Process.myUserHandle())
        } else {
            manager.installedProviders.filter { it.provider.packageName == context.packageName }
        }
        assertEquals(14, providers.size)
        assertEquals(smallWidgets + mediumWidgets + largeWidgets, providers.map { it.provider.className }.toSet())

        val resources = context.resources
        val smallMinHeight = resources.getDimensionPixelSize(R.dimen.widget_small_min_height)
        val mediumMinHeight = resources.getDimensionPixelSize(R.dimen.widget_medium_min_height)
        val largeMinHeight = resources.getDimensionPixelSize(R.dimen.widget_large_min_height)
        val expectedLargeTargetWidth = resources.getInteger(R.integer.widget_large_target_cell_width)
        val expectedLargeTargetHeight = resources.getInteger(R.integer.widget_large_target_cell_height)

        for (info in providers) {
            val name = info.provider.className
            val expectedMinHeight = when (name) {
                in smallWidgets -> smallMinHeight
                in mediumWidgets -> mediumMinHeight
                in largeWidgets -> largeMinHeight
                else -> error("Unexpected widget provider: $name")
            }
            assertEquals(name, expectedMinHeight, info.minHeight)
            if (name in largeWidgets) {
                assertTargetCells(info, expectedLargeTargetWidth, expectedLargeTargetHeight)
            } else {
                assertTargetCells(info, 0, 0)
            }
        }
    }

    @Test fun phoneAndTabletQualifiersResolveExpectedGridMetrics() {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        fun resourcesForSmallestWidth(swDp: Int) = context.createConfigurationContext(
            Configuration(context.resources.configuration).apply {
                smallestScreenWidthDp = swDp
            }
        ).resources

        val phone = resourcesForSmallestWidth(411)
        val phoneDensity = phone.displayMetrics.density
        assertEquals(110f, phone.getDimension(R.dimen.widget_small_min_height) / phoneDensity, 0.01f)
        assertEquals(110f, phone.getDimension(R.dimen.widget_medium_min_height) / phoneDensity, 0.01f)
        assertEquals(250f, phone.getDimension(R.dimen.widget_large_min_height) / phoneDensity, 0.01f)
        assertEquals(225, phone.getInteger(R.integer.widget_large_artwork_breakpoint_dp))
        assertEquals(4, phone.getInteger(R.integer.widget_large_target_cell_width))
        assertEquals(4, phone.getInteger(R.integer.widget_large_target_cell_height))

        val tablet = resourcesForSmallestWidth(600)
        val tabletDensity = tablet.displayMetrics.density
        assertEquals(155f, tablet.getDimension(R.dimen.widget_small_min_height) / tabletDensity, 0.01f)
        assertEquals(169f, tablet.getDimension(R.dimen.widget_medium_min_height) / tabletDensity, 0.01f)
        assertEquals(382f, tablet.getDimension(R.dimen.widget_large_min_height) / tabletDensity, 0.01f)
        assertEquals(275, tablet.getInteger(R.integer.widget_large_artwork_breakpoint_dp))
        assertEquals(0, tablet.getInteger(R.integer.widget_large_target_cell_width))
        assertEquals(0, tablet.getInteger(R.integer.widget_large_target_cell_height))
    }

    @Test fun artworkBreakpointsSeparateMediumAndLargeForPhoneAndTablet() {
        val phoneBreakpoint = 225
        for (height in listOf(169, 205, 215, 224)) {
            assertEquals("widget_netWorth_medium", netWorthArtworkKey(364, height, phoneBreakpoint, true))
            assertEquals("widget_netWorth_medium", netWorthArtworkKey(364, height, phoneBreakpoint, false))
            assertEquals("widget_recent_medium", recentArtworkKey(height, phoneBreakpoint, true))
            assertEquals("widget_recent_medium", recentArtworkKey(height, phoneBreakpoint, false))
        }
        for (height in listOf(225, 234, 250, 274)) {
            assertEquals("widget_netWorth_large", netWorthArtworkKey(364, height, phoneBreakpoint, true))
            assertEquals("widget_netWorth_large", netWorthArtworkKey(364, height, phoneBreakpoint, false))
            assertEquals("widget_recent_large", recentArtworkKey(height, phoneBreakpoint, true))
            assertEquals("widget_recent_large", recentArtworkKey(height, phoneBreakpoint, false))
        }
        assertEquals("widget_netWorth_small", netWorthArtworkKey(155, 250, phoneBreakpoint, false))
        assertEquals("widget_netWorth_large", netWorthArtworkKey(0, 0, phoneBreakpoint, true))
        assertEquals("widget_recent_large", recentArtworkKey(0, phoneBreakpoint, true))
        assertEquals("widget_netWorth_medium", netWorthArtworkKey(0, 0, phoneBreakpoint, false))
        assertEquals("widget_recent_medium", recentArtworkKey(0, phoneBreakpoint, false))

        val tabletBreakpoint = 275
        for (height in listOf(234, 260, 274)) {
            assertEquals("widget_netWorth_medium", netWorthArtworkKey(364, height, tabletBreakpoint, true))
            assertEquals("widget_netWorth_medium", netWorthArtworkKey(364, height, tabletBreakpoint, false))
            assertEquals("widget_recent_medium", recentArtworkKey(height, tabletBreakpoint, true))
            assertEquals("widget_recent_medium", recentArtworkKey(height, tabletBreakpoint, false))
        }
        for (height in listOf(275, 382)) {
            assertEquals("widget_netWorth_large", netWorthArtworkKey(364, height, tabletBreakpoint, true))
            assertEquals("widget_netWorth_large", netWorthArtworkKey(364, height, tabletBreakpoint, false))
            assertEquals("widget_recent_large", recentArtworkKey(height, tabletBreakpoint, true))
            assertEquals("widget_recent_large", recentArtworkKey(height, tabletBreakpoint, false))
        }
        assertEquals("widget_netWorth_large", netWorthArtworkKey(0, 0, tabletBreakpoint, true))
        assertEquals("widget_recent_large", recentArtworkKey(0, tabletBreakpoint, true))
        assertEquals("widget_netWorth_medium", netWorthArtworkKey(0, 0, tabletBreakpoint, false))
        assertEquals("widget_recent_medium", recentArtworkKey(0, tabletBreakpoint, false))
    }

    private fun assertTargetCells(info: AppWidgetProviderInfo, width: Int, height: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            assertEquals(info.provider.className, width, info.targetCellWidth)
            assertEquals(info.provider.className, height, info.targetCellHeight)
        }
    }
}
