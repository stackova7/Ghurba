package com.ghurba.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/// ويدجت غرباء: الصلاة القادمة ووقتها والتاريخ الهجري.
class GhurbaWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.ghurba_widget).apply {
                setTextViewText(
                    R.id.tv_prayer,
                    widgetData.getString("prayerName", "افتح التطبيق")
                )
                setTextViewText(
                    R.id.tv_time,
                    widgetData.getString("prayerTime", "--:--")
                )
                setTextViewText(
                    R.id.tv_hijri,
                    widgetData.getString("hijri", "")
                )
                // لمس الويدجت يفتح التطبيق
                val intent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java
                )
                setOnClickPendingIntent(R.id.widget_root, intent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
