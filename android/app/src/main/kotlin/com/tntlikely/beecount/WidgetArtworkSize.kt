package com.tntlikely.beecount

import android.appwidget.AppWidgetManager
import android.content.Context
import kotlin.math.roundToInt

private const val STANDARD_LARGE_BREAKPOINT_DP = 275
private const val MEDIUM_ARTWORK_HEIGHT_DP = 169

/** Use the metadata actually installed for this widget, not the desired profile. */
internal fun largeArtworkBreakpointDp(context: Context, manager: AppWidgetManager, widgetId: Int): Int {
    val minHeightPx = manager.getAppWidgetInfo(widgetId)?.minHeight
    val res = context.resources
    val compactLargePx = res.getDimensionPixelSize(R.dimen.widget_compact_large_min_height)
    val compact = minHeightPx == compactLargePx ||
        minHeightPx == res.getDimensionPixelSize(R.dimen.widget_compact_short_min_height)
    val compactLargeDp = (compactLargePx / res.displayMetrics.density).roundToInt()
    return largeArtworkBreakpointDp(compact, compactLargeDp)
}

internal fun largeArtworkBreakpointDp(compact: Boolean, compactLargeDp: Int): Int =
    if (compact) (MEDIUM_ARTWORK_HEIGHT_DP + compactLargeDp) / 2 else STANDARD_LARGE_BREAKPOINT_DP

internal fun netWorthArtworkKey(minWidth: Int, minHeight: Int, largeBreakpointDp: Int, largeByDefault: Boolean): String =
    when {
        minWidth in 1..<260 -> "widget_netWorth_small"
        useLargeArtwork(minHeight, largeBreakpointDp, largeByDefault) -> "widget_netWorth_large"
        else -> "widget_netWorth_medium"
    }

internal fun recentArtworkKey(minHeight: Int, largeBreakpointDp: Int, largeByDefault: Boolean): String =
    if (useLargeArtwork(minHeight, largeBreakpointDp, largeByDefault)) "widget_recent_large"
    else "widget_recent_medium"

private fun useLargeArtwork(minHeight: Int, largeBreakpointDp: Int, largeByDefault: Boolean): Boolean =
    if (minHeight <= 0) largeByDefault else minHeight >= largeBreakpointDp
