package com.financee.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject

/// Widget della schermata Home: saldo totale, spese ed entrate del mese,
/// budget più vicini al limite e prossime spese ricorrenti, con il pulsante
/// "Aggiungi spesa". I dati li scrive l'app con home_widget
/// (`lib/features/home_widget/`), con i testi già formattati.
class FinanceeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val summary = widgetData.getString("summary", null)?.let {
            try {
                JSONObject(it)
            } catch (e: Exception) {
                null
            }
        }
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, buildViews(context, summary))
        }
    }

    private fun buildViews(context: Context, summary: JSONObject?): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.financee_widget)
        views.setOnClickPendingIntent(R.id.widget_root, openApp(context, null, 0))
        views.setOnClickPendingIntent(
            R.id.widget_add,
            openApp(context, Uri.parse(summary?.optString("add_url") ?: ADD_URL), 1),
        )
        if (summary == null) {
            views.setTextViewText(R.id.widget_balance, context.getString(R.string.widget_open_app))
            return views
        }

        // Etichette nella lingua scelta nell'app; senza, quelle del telefono.
        val labels = summary.optJSONObject("labels")
        fun label(key: String, fallback: Int): String =
            labels?.optString(key)?.takeIf { it.isNotEmpty() } ?: context.getString(fallback)
        views.setTextViewText(R.id.widget_balance_label, label("total_balance", R.string.widget_total_balance))
        views.setTextViewText(R.id.budgets_title, label("budgets", R.string.widget_budgets))
        views.setTextViewText(R.id.upcoming_title, label("upcoming", R.string.widget_upcoming))
        labels?.optString("add")?.takeIf { it.isNotEmpty() }?.let {
            views.setTextViewText(R.id.widget_add, "+  $it")
        }

        views.setTextViewText(R.id.widget_month, summary.optString("month"))
        views.setTextViewText(R.id.widget_balance, summary.optString("balance"))
        views.setTextColor(
            R.id.widget_balance,
            context.getColor(
                if (summary.optBoolean("balance_negative")) R.color.widget_expense
                else R.color.widget_text,
            ),
        )
        views.setTextViewText(
            R.id.widget_expense,
            label("expenses", R.string.widget_expenses) + " " + summary.optString("month_expense"),
        )
        views.setTextViewText(
            R.id.widget_income,
            label("income", R.string.widget_income) + " " + summary.optString("month_income"),
        )

        val budgets = summary.optJSONArray("budgets")
        val budgetRows = listOf(
            BudgetRow(R.id.budget_1, R.id.budget_1_name, R.id.budget_1_value, R.id.budget_1_bar),
            BudgetRow(R.id.budget_2, R.id.budget_2_name, R.id.budget_2_value, R.id.budget_2_bar),
        )
        val budgetCount = budgets?.length() ?: 0
        views.setViewVisibility(R.id.budgets_title, if (budgetCount > 0) View.VISIBLE else View.GONE)
        for ((i, row) in budgetRows.withIndex()) {
            val b = if (i < budgetCount) budgets!!.optJSONObject(i) else null
            if (b == null) {
                views.setViewVisibility(row.container, View.GONE)
                continue
            }
            views.setViewVisibility(row.container, View.VISIBLE)
            views.setTextViewText(row.name, b.optString("name"))
            views.setTextViewText(row.value, b.optString("spent") + " / " + b.optString("limit"))
            val color = when (b.optString("level")) {
                "over" -> R.color.widget_expense
                "warning" -> R.color.widget_warning
                else -> R.color.widget_muted
            }
            views.setTextColor(row.value, context.getColor(color))
            val percent = (b.optDouble("ratio", 0.0) * 100).toInt().coerceIn(0, 100)
            views.setProgressBar(row.bar, 100, percent, false)
        }

        val upcoming = summary.optJSONArray("upcoming")
        val upcomingRows = listOf(
            UpcomingRow(R.id.upcoming_1, R.id.upcoming_1_when, R.id.upcoming_1_name, R.id.upcoming_1_amount),
            UpcomingRow(R.id.upcoming_2, R.id.upcoming_2_when, R.id.upcoming_2_name, R.id.upcoming_2_amount),
            UpcomingRow(R.id.upcoming_3, R.id.upcoming_3_when, R.id.upcoming_3_name, R.id.upcoming_3_amount),
        )
        val upcomingCount = upcoming?.length() ?: 0
        views.setViewVisibility(R.id.upcoming_title, if (upcomingCount > 0) View.VISIBLE else View.GONE)
        for ((i, row) in upcomingRows.withIndex()) {
            val o = if (i < upcomingCount) upcoming!!.optJSONObject(i) else null
            if (o == null) {
                views.setViewVisibility(row.container, View.GONE)
                continue
            }
            views.setViewVisibility(row.container, View.VISIBLE)
            views.setTextViewText(row.whenText, o.optString("when"))
            views.setTextColor(
                row.whenText,
                context.getColor(if (o.optBoolean("pending")) R.color.widget_warning else R.color.widget_muted),
            )
            views.setTextViewText(row.name, o.optString("name"))
            views.setTextViewText(row.amount, o.optString("amount"))
        }
        return views
    }

    /// Apre l'app; con [uri] (es. financee://spesa/nuova) lo passa come
    /// collegamento, che legge app_links.
    private fun openApp(context: Context, uri: Uri?, requestCode: Int): PendingIntent {
        val intent = if (uri == null) {
            Intent(context, MainActivity::class.java).setAction(Intent.ACTION_MAIN)
        } else {
            Intent(Intent.ACTION_VIEW, uri, context, MainActivity::class.java)
        }
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private data class BudgetRow(val container: Int, val name: Int, val value: Int, val bar: Int)

    private data class UpcomingRow(val container: Int, val whenText: Int, val name: Int, val amount: Int)

    companion object {
        private const val ADD_URL = "financee://spesa/nuova"
    }
}
