package com.example.manaflow_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class DetoxWidgetProvider: HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.detox_widget)

            val isDetox = widgetData.getBoolean("detox_today", false)
            val tip = widgetData.getString("detox_tip", "Hydrate well and rest.")

            views.setViewVisibility(R.id.detoxActive, if (isDetox) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.detoxInactive, if (isDetox) View.GONE else View.VISIBLE)
            views.setTextViewText(R.id.detoxTip, tip)

            val openIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            views.setOnClickPendingIntent(R.id.widgetRoot, openIntent)

            val refreshIntent = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("manaflow://refresh_detox"))
            views.setOnClickPendingIntent(R.id.btnRefresh, refreshIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
