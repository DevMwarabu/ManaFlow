package com.example.manaflow_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class ShoppingListWidgetProvider: HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.shopping_list_widget)

            val items = widgetData.getString("shop_items", "No items. Open app to generate.")
            views.setTextViewText(R.id.shoppingItems, items)

            val openIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            views.setOnClickPendingIntent(R.id.widgetRoot, openIntent)

            val refreshIntent = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("manaflow://refresh_shopping"))
            views.setOnClickPendingIntent(R.id.btnRefresh, refreshIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
