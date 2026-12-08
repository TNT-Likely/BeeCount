package com.tntlikely.beecount

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** Home-screen AI quick-expense widget (Camera / Image / Voice / AI Chat). */
class BeeCountAiCaptureWidgetProvider : HomeWidgetProvider() {
    companion object {
        private const val TAG = "BeeCountAiCaptureWidget"
        private const val KEY_VOICE_ENABLED = "ai_widget_voice_enabled"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val voiceEnabled = widgetData.getBoolean(KEY_VOICE_ENABLED, false)
        appWidgetIds.forEach { widgetId ->
            try {
                val views = RemoteViews(context.packageName, R.layout.ai_capture_widget).apply {
                    setOnClickPendingIntent(
                        R.id.ai_widget_chat,
                        deepLinkIntent(context, widgetId * 10 + 1, "beecount://ai-chat")
                    )
                    setOnClickPendingIntent(
                        R.id.ai_widget_camera,
                        deepLinkIntent(context, widgetId * 10 + 2, "beecount://camera")
                    )
                    setOnClickPendingIntent(
                        R.id.ai_widget_image,
                        deepLinkIntent(context, widgetId * 10 + 3, "beecount://image")
                    )
                    setViewVisibility(R.id.ai_widget_voice, if (voiceEnabled) View.VISIBLE else View.GONE)
                    if (voiceEnabled) {
                        setOnClickPendingIntent(
                            R.id.ai_widget_voice,
                            deepLinkIntent(context, widgetId * 10 + 4, "beecount://voice")
                        )
                    }
                }
                appWidgetManager.updateAppWidget(widgetId, views)
            } catch (e: Exception) {
                Log.e(TAG, "Failed to update widget $widgetId", e)
            }
        }
    }

    private fun deepLinkIntent(context: Context, requestCode: Int, url: String): PendingIntent {
        val uri = Uri.parse(url)
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(Intent.ACTION_VIEW, uri).apply {
                setPackage(context.packageName)
            }
        intent.data = uri
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
}
