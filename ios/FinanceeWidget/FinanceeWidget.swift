import SwiftUI
import WidgetKit

/// App Group condiviso con l'app: lì home_widget salva il riepilogo
/// (`lib/features/home_widget/home_widget_writer_io.dart`).
private let appGroup = "group.com.financee.app"
private let summaryKey = "summary"
private let addExpenseURL = URL(string: "financee://spesa/nuova")!

// MARK: - Dati

/// Riepilogo scritto dall'app, con i testi già formattati
/// (`lib/domain/home_widget_summary.dart`).
struct WidgetSummary: Decodable {
  struct Budget: Decodable, Hashable {
    let name: String
    let spent: String
    let limit: String
    let ratio: Double
    let level: String
  }

  struct Upcoming: Decodable, Hashable {
    let name: String
    let when: String
    let amount: String
    let pending: Bool
  }

  /// Etichette nella lingua scelta nell'app (assenti nei riepiloghi scritti
  /// da versioni precedenti).
  struct Labels: Decodable, Hashable {
    let totalBalance: String?
    let expenses: String?
    let income: String?
    let budgets: String?
    let upcoming: String?
    let add: String?

    enum CodingKeys: String, CodingKey {
      case expenses, income, budgets, upcoming, add
      case totalBalance = "total_balance"
    }
  }

  let month: String
  let balance: String
  let balanceNegative: Bool
  let monthExpense: String
  let monthIncome: String
  let budgets: [Budget]
  let upcoming: [Upcoming]
  var labels: Labels? = nil

  enum CodingKeys: String, CodingKey {
    case month, balance, budgets, upcoming, labels
    case balanceNegative = "balance_negative"
    case monthExpense = "month_expense"
    case monthIncome = "month_income"
  }

  static func load() -> WidgetSummary? {
    guard
      let raw = UserDefaults(suiteName: appGroup)?.string(forKey: summaryKey),
      let data = raw.data(using: .utf8)
    else { return nil }
    return try? JSONDecoder().decode(WidgetSummary.self, from: data)
  }

  /// Esempio per la galleria dei widget.
  static let preview = WidgetSummary(
    month: "Dicembre",
    balance: "6.796,13 €",
    balanceNegative: false,
    monthExpense: "1.284,50 €",
    monthIncome: "2.245,43 €",
    budgets: [
      Budget(name: "Ristoranti e bar", spent: "172,00 €", limit: "200,00 €", ratio: 0.86, level: "warning"),
      Budget(name: "Spesa", spent: "244,03 €", limit: "400,00 €", ratio: 0.61, level: "ok"),
    ],
    upcoming: [
      Upcoming(name: "Affitto", when: "5 gen", amount: "650,00 €", pending: false),
      Upcoming(name: "Netflix", when: "12 gen", amount: "13,99 €", pending: false),
      Upcoming(name: "Rata auto", when: "20 gen", amount: "250,00 €", pending: false),
    ]
  )
}

struct SummaryEntry: TimelineEntry {
  let date: Date
  let summary: WidgetSummary?
}

/// Il widget si ridisegna quando l'app scrive nuovi dati
/// (`WidgetCenter.reloadTimelines` via home_widget): nessun aggiornamento
/// periodico.
struct SummaryProvider: TimelineProvider {
  func placeholder(in context: Context) -> SummaryEntry {
    SummaryEntry(date: Date(), summary: .preview)
  }

  func getSnapshot(in context: Context, completion: @escaping (SummaryEntry) -> Void) {
    let summary = WidgetSummary.load()
    completion(SummaryEntry(date: Date(), summary: context.isPreview ? (summary ?? .preview) : summary))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<SummaryEntry>) -> Void) {
    completion(Timeline(entries: [SummaryEntry(date: Date(), summary: WidgetSummary.load())], policy: .never))
  }
}

// MARK: - Testi

/// `true` se il dispositivo è in italiano: vale per i testi che l'app non
/// ha ancora scritto (widget appena aggiunto, galleria dei widget).
private let deviceIsItalian = Locale.preferredLanguages.first?.hasPrefix("it") ?? false

private func text(_ fromApp: String?, it: String, en: String) -> String {
  fromApp ?? (deviceIsItalian ? it : en)
}

// MARK: - Vista

private let accent = Color(red: 0x4F / 255, green: 0x46 / 255, blue: 0xE5 / 255)
private let incomeColor = Color(red: 0x12 / 255, green: 0xB8 / 255, blue: 0x86 / 255)
private let expenseColor = Color(red: 1, green: 0x6B / 255, blue: 0x6B / 255)
private let warningColor = Color(red: 0xF5 / 255, green: 0x9E / 255, blue: 0x0B / 255)

private func levelColor(_ level: String) -> Color {
  switch level {
  case "over": return expenseColor
  case "warning": return warningColor
  default: return accent
  }
}

struct FinanceeWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: SummaryEntry

  var body: some View {
    Group {
      if let s = entry.summary {
        content(s)
      } else {
        VStack(alignment: .leading, spacing: 6) {
          Text("Financee").font(.headline)
          Text(text(nil, it: "Apri l'app per vedere saldo e spese.", en: "Open the app to see your balance and expenses."))
            .font(.caption)
            .foregroundStyle(.secondary)
          Spacer(minLength: 0)
          addButton(nil)
        }
      }
    }
    .widgetBackground()
  }

  @ViewBuilder
  private func content(_ s: WidgetSummary) -> some View {
    switch family {
    case .systemSmall:
      VStack(alignment: .leading, spacing: 4) {
        header(s)
        Spacer(minLength: 0)
        Label(s.monthExpense, systemImage: "arrow.down")
          .font(.caption)
          .foregroundStyle(expenseColor)
          .lineLimit(1)
          .minimumScaleFactor(0.7)
        addButton(s.labels)
      }
    case .systemMedium:
      HStack(alignment: .top, spacing: 14) {
        VStack(alignment: .leading, spacing: 4) {
          header(s)
          monthTotals(s)
          Spacer(minLength: 0)
          addButton(s.labels)
        }
        VStack(alignment: .leading, spacing: 4) {
          if !s.upcoming.isEmpty {
            upcomingList(Array(s.upcoming.prefix(3)), s.labels)
          } else {
            budgetList(s.budgets, s.labels)
          }
          Spacer(minLength: 0)
        }
      }
    default:
      VStack(alignment: .leading, spacing: 6) {
        header(s)
        monthTotals(s)
        if !s.budgets.isEmpty {
          Divider()
          budgetList(s.budgets, s.labels)
        }
        if !s.upcoming.isEmpty {
          Divider()
          upcomingList(s.upcoming, s.labels)
        }
        Spacer(minLength: 0)
        addButton(s.labels)
      }
    }
  }

  private func header(_ s: WidgetSummary) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      HStack {
        Text(text(s.labels?.totalBalance, it: "Saldo totale", en: "Total balance")).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
        Spacer(minLength: 4)
        Text(s.month).font(.caption2).foregroundStyle(.secondary)
      }
      Text(s.balance)
        .font(.title3.weight(.bold))
        .foregroundStyle(s.balanceNegative ? expenseColor : .primary)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
  }

  private func monthTotals(_ s: WidgetSummary) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      Text("\(text(s.labels?.expenses, it: "Uscite", en: "Expenses")) \(s.monthExpense)").foregroundStyle(expenseColor)
      Text("\(text(s.labels?.income, it: "Entrate", en: "Income")) \(s.monthIncome)").foregroundStyle(incomeColor)
    }
    .font(.caption)
    .lineLimit(1)
    .minimumScaleFactor(0.7)
  }

  private func budgetList(_ budgets: [WidgetSummary.Budget], _ labels: WidgetSummary.Labels?) -> some View {
    VStack(alignment: .leading, spacing: 5) {
      Text(text(labels?.budgets, it: "Budget", en: "Budgets")).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
      ForEach(budgets, id: \.self) { b in
        VStack(alignment: .leading, spacing: 2) {
          HStack {
            Text(b.name).lineLimit(1)
            Spacer(minLength: 4)
            Text("\(b.spent) / \(b.limit)").foregroundStyle(levelColor(b.level)).lineLimit(1)
          }
          .font(.caption)
          ProgressView(value: min(b.ratio, 1))
            .tint(levelColor(b.level))
        }
      }
    }
  }

  private func upcomingList(_ items: [WidgetSummary.Upcoming], _ labels: WidgetSummary.Labels?) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(text(labels?.upcoming, it: "Prossime spese", en: "Upcoming expenses")).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
      ForEach(items, id: \.self) { o in
        HStack(spacing: 6) {
          Text(o.when)
            .foregroundStyle(o.pending ? warningColor : .secondary)
            .frame(minWidth: 40, alignment: .leading)
          Text(o.name).lineLimit(1)
          Spacer(minLength: 4)
          Text(o.amount).fontWeight(.semibold).lineLimit(1)
        }
        .font(.caption)
      }
    }
  }

  private func addButton(_ labels: WidgetSummary.Labels?) -> some View {
    Link(destination: addExpenseURL) {
      Label(text(labels?.add, it: "Aggiungi spesa", en: "Add expense"), systemImage: "plus")
        .font(.caption.weight(.bold))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
        .background(accent, in: RoundedRectangle(cornerRadius: 12))
    }
  }
}

private extension View {
  /// Sfondo del widget: da iOS 17 `containerBackground`, prima un padding.
  @ViewBuilder
  func widgetBackground() -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(.fill.tertiary, for: .widget)
    } else {
      padding()
    }
  }
}

// MARK: - Widget

struct FinanceeWidget: Widget {
  /// Deve coincidere con `iOSName` in `home_widget_writer_io.dart`.
  let kind = "FinanceeWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: SummaryProvider()) { entry in
      FinanceeWidgetView(entry: entry)
    }
    .configurationDisplayName("Financee")
    .description(text(nil, it: "Saldo, spese del mese, budget e prossime spese ricorrenti.", en: "Balance, monthly expenses, budgets and upcoming recurring expenses."))
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}

@main
struct FinanceeWidgetBundle: WidgetBundle {
  var body: some Widget {
    FinanceeWidget()
  }
}
