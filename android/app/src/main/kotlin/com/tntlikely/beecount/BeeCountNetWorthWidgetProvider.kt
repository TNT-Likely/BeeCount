package com.tntlikely.beecount

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.util.Log
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * 净资产小组件(小/中/大三档)。
 *
 * 对应 `lib/widget/widget_spec.dart` 的 `netWorthSmall/Medium/Large`,渲染
 * 管线把图片分别写入 `widget_netWorth_small` / `widget_netWorth_medium` /
 * `widget_netWorth_large` 三个 key。
 *
 * Android 没有 iOS WidgetKit 那种按 family 自动分发 TimelineProvider 的机制,
 * 本 provider 类名同时覆盖三档尺寸,`onUpdate` 里按
 * `AppWidgetManager.getAppWidgetOptions` 读到的当前实际尺寸,自行判定该用
 * 哪个图片 key(见 [resolveImageKey])。
 *
 * 尺寸分发:Dart 侧 `WidgetSpec.matchInstalledAll` 会为命中的类名渲染该类型
 * **全部尺寸**的图片,本类 `resolveImageKey` 按
 * `AppWidgetManager.getAppWidgetOptions` 读到的真实尺寸选取对应 key,任意
 * 缩放档位都有现成图可显。
 */
open class BeeCountNetWorthWidgetProvider : HomeWidgetProvider() {
    companion object {
        private const val TAG = "BeeCountNetWorthWidget"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        Log.d(TAG, "onUpdate called for ${appWidgetIds.size} widgets")
        appWidgetIds.forEach { widgetId ->
            try {
                Log.d(TAG, "Updating widget $widgetId")
                val imageKey = resolveImageKey(context, appWidgetManager, widgetId)
                Log.d(TAG, "Widget $widgetId resolved image key: $imageKey")

                val views = RemoteViews(context.packageName, R.layout.net_worth_widget).apply {
                    setWidgetArtwork(context, widgetData, imageKey)

                    // 整块点击 → 资产页。第一版不分区。
                    // TODO: 大号有账户明细列表时,考虑按行分区深链到具体账户。
                    try {
                        val intent = createLaunchIntentWithDeepLink(context, "beecount://open?page=assets")
                        val pending = PendingIntent.getActivity(
                            context, widgetId, intent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        setOnClickPendingIntent(R.id.widget_click, pending)
                        Log.d(TAG, "Set click handler")
                    } catch (e: Exception) {
                        Log.e(TAG, "Failed to set click", e)
                    }
                }

                appWidgetManager.updateAppWidget(widgetId, views)
                Log.d(TAG, "Widget $widgetId updated successfully")
            } catch (e: Exception) {
                Log.e(TAG, "Failed to update widget $widgetId", e)
            }
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context, manager: AppWidgetManager, id: Int, newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, manager, id, newOptions)
        onUpdate(context, manager, intArrayOf(id))
    }

    private fun resolveImageKey(context: Context, manager: AppWidgetManager, widgetId: Int): String {
        val options = manager.getAppWidgetOptions(widgetId)
        val largeBreakpointDp = context.resources.getInteger(R.integer.widget_large_artwork_breakpoint_dp)
        return netWorthArtworkKey(
            minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH),
            minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT),
            largeBreakpointDp = largeBreakpointDp,
            largeByDefault = this is BeeCountNetWorthLargeWidgetProvider
        )
    }

    private fun createLaunchIntentWithDeepLink(context: Context, url: String): Intent {
        // 使用 launch intent 确保能打开 App，同时携带 deep link 数据
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                setPackage(context.packageName)
            }
        intent.data = Uri.parse(url)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return intent
    }
}

internal fun netWorthArtworkKey(
    minWidth: Int,
    minHeight: Int,
    largeBreakpointDp: Int,
    largeByDefault: Boolean
): String = when {
    minWidth in 1 until 260 -> "widget_netWorth_small"
    minHeight <= 0 -> if (largeByDefault) "widget_netWorth_large" else "widget_netWorth_medium"
    minHeight >= largeBreakpointDp -> "widget_netWorth_large"
    else -> "widget_netWorth_medium"
}
