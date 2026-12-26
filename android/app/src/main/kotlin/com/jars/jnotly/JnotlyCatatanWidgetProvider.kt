package com.jars.jnotly

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class JnotlyCatatanWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.jnotly_catatan_widget).apply {
                val title = widgetData.getString("catatan_widget_title", "Catatan JNOTLY") ?: "Catatan JNOTLY"
                val subtitle = widgetData.getString("catatan_widget_subtitle", "") ?: ""
                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_subtitle, subtitle)

                val items = parseItems(widgetData.getString("catatan_widget_items", "[]") ?: "[]")
                bindRow(this, context, items, 0, R.id.row1, R.id.note1_title, R.id.note1_preview)
                bindRow(this, context, items, 1, R.id.row2, R.id.note2_title, R.id.note2_preview)
                bindRow(this, context, items, 2, R.id.row3, R.id.note3_title, R.id.note3_preview)

                val openList = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("jnotly://widget?section=catatan")
                )
                // Headline/title opens catatan section directly.
                setOnClickPendingIntent(R.id.widget_root, openList)
                setOnClickPendingIntent(R.id.widget_title, openList)
                setOnClickPendingIntent(R.id.widget_subtitle, openList)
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
                    "id" to o.optString("id", ""),
                    "title" to o.optString("title", ""),
                    "preview" to o.optString("preview", "")
                )
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun bindRow(
        views: RemoteViews,
        context: Context,
        items: List<Map<String, String>>,
        index: Int,
        rowId: Int,
        titleId: Int,
        previewId: Int
    ) {
        if (index >= items.size) {
            views.setViewVisibility(rowId, if (index == 0) View.VISIBLE else View.GONE)
            if (index == 0) {
                views.setTextViewText(titleId, "Belum ada catatan")
                views.setTextViewText(previewId, "Tap untuk buka daftar catatan")
                views.setViewVisibility(previewId, View.VISIBLE)
                val openList = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("jnotly://widget?section=catatan")
                )
                views.setOnClickPendingIntent(rowId, openList)
            }
            return
        }
        val item = items[index]
        val id = item["id"].orEmpty()
        views.setViewVisibility(rowId, View.VISIBLE)
        views.setTextViewText(titleId, item["title"])
        val preview = item["preview"].orEmpty()
        if (preview.isBlank()) {
            views.setViewVisibility(previewId, View.GONE)
        } else {
            views.setViewVisibility(previewId, View.VISIBLE)
            views.setTextViewText(previewId, preview)
        }
        val uri = if (id.isNotBlank())
            Uri.parse("jnotly://widget?section=catatan&id=$id")
        else
            Uri.parse("jnotly://widget?section=catatan")
        views.setOnClickPendingIntent(
            rowId,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, uri)
        )
    }
}
