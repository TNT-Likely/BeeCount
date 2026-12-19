package com.tntlikely.beecount

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Build
import es.antonborri.home_widget.HomeWidgetProvider

abstract class BeeCountBaseWidgetProvider : HomeWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return
        val updatesWidget = intent.action == AppWidgetManager.ACTION_APPWIDGET_UPDATE &&
            intent.getIntArrayExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS)?.isNotEmpty() == true
        if (updatesWidget || intent.action == AppWidgetManager.ACTION_APPWIDGET_OPTIONS_CHANGED) {
            val pending = goAsync()
            WidgetSizeProfile.refresh(context.applicationContext) { pending.finish() }
        }
    }
}
