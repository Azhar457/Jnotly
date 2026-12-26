package com.jars.jnotly

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class JnotlyWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.jnotly_widget).apply {
                val title = widgetData.getString("widget_title", "Agenda JNOTLY") ?: "Agenda JNOTLY"
                val subtitle = widgetData.getString("widget_subtitle", "") ?: ""
                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_subtitle, subtitle)

                val items = parseItems(widgetData.getString("widget_items", "[]") ?: "[]")
                bindRow(this, items, 0, R.id.row1, R.id.event1_title, R.id.event1_h, R.id.event1_status)
                bindRow(this, items, 1, R.id.row2, R.id.event2_title, R.id.event2_h, R.id.event2_status)
                bindRow(this, items, 2, R.id.row3, R.id.event3_title, R.id.event3_h, R.id.event3_status)

                val pending = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("jnotly://widget?section=agenda")
                )
                setOnClickPendingIntent(R.id.widget_root, pending)
                setOnClickPendingIntent(R.id.widget_title, pending)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun parseItems(raw: String): List<Map<String, String>> {
        return try {
            val arr = JSONArray(raw)
            (0 until arr.length()).map { i ->
                val o = arr.getJSONObject(i)
                mapOf(
                    "title" to o.optString("title", ""),
                    "h" to o.optString("h", ""),
                    "status" to o.optString("status", ""),
                    "color" to o.optString("color", "#6B7280")
                )
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun bindRow(
        views: RemoteViews,
        items: List<Map<String, String>>,
        index: Int,
        rowId: Int,
        titleId: Int,
        hId: Int,
        statusId: Int
    ) {
        if (index >= items.size) {
            views.setViewVisibility(rowId, if (index == 0) View.VISIBLE else View.GONE)
            if (index == 0) {
                views.setTextViewText(titleId, "Belum ada acara mendatang")
                views.setTextViewText(hId, "")
                views.setTextViewText(statusId, "")
                views.setViewVisibility(statusId, View.GONE)
            }
            return
        }
        val item = items[index]
        views.setViewVisibility(rowId, View.VISIBLE)
        views.setTextViewText(titleId, item["title"])
        views.setTextViewText(hId, item["h"])
        val status = item["status"].orEmpty()
        if (status.isBlank()) {
            views.setViewVisibility(statusId, View.GONE)
        } else {
            views.setViewVisibility(statusId, View.VISIBLE)
            views.setTextViewText(statusId, status)
            try {
                views.setInt(statusId, "setBackgroundColor", Color.parseColor(item["color"]))
            } catch (_: Exception) {
                views.setInt(statusId, "setBackgroundColor", Color.parseColor("#6B7280"))
            }
        }
    }
}
