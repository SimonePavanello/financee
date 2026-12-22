import AppIntents
import Foundation

// Spese registrate con Siri o con l'app Comandi, senza aprire Financee, e
// spese previste del mese lette da Siri.
// Gli intent scrivono nella coda `voice_queue.json` (cartella Application
// Support dell'app, la stessa di `getApplicationSupportDirectory()` in Dart);
// all'apertura Financee importa la coda nel database. Il formato è descritto
// in lib/domain/pending_expenses.dart.

/// Coda delle spese in attesa, condivisa con il codice Dart.
enum ExpenseQueue {
  static let fileName = "voice_queue.json"

  static func fileURL() throws -> URL {
    let dir = try FileManager.default.url(
      for: .applicationSupportDirectory,
      in: .userDomainMask,
      appropriateFor: nil,
      create: true
    )
    return dir.appendingPathComponent(fileName)
  }

  /// Aggiunge una voce: legge le voci già in coda, scrive il file completo
  /// su un file temporaneo e lo sostituisce in un colpo solo.
  static func append(_ item: [String: Any]) throws {
    let url = try fileURL()
    var items: [Any] = []
    if let data = try? Data(contentsOf: url),
      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let existing = json["items"] as? [Any]
    {
      items = existing
    }
    var entry = item
    entry["id"] = "siri-\(UUID().uuidString)"
    entry["source"] = "siri"
    entry["created_at"] = ISO8601DateFormatter().string(from: Date())
    items.append(entry)

    let data = try JSONSerialization.data(withJSONObject: [
      "version": 1, "items": items,
    ])
    let tmp = url.appendingPathExtension("tmp")
    try data.write(to: tmp, options: .atomic)
    if FileManager.default.fileExists(atPath: url.path) {
      _ = try FileManager.default.replaceItemAt(url, withItemAt: tmp)
    } else {
      try FileManager.default.moveItem(at: tmp, to: url)
    }
  }

  /// Valuta scelta nell'app (salvata da shared_preferences con il prefisso
  /// "flutter."), l'euro se non è ancora stata scelta.
  static var currencyCode: String {
    UserDefaults.standard.string(forKey: "flutter.currency_code") ?? "EUR"
  }

  /// `true` se Siri parla italiano: le risposte composte qui (con importi e
  /// nomi) seguono la lingua del dispositivo, come le frasi di Siri; i testi
  /// fissi sono tradotti in Localizable.xcstrings e AppShortcuts.xcstrings.
  static var italian: Bool {
    Locale.preferredLanguages.first?.hasPrefix("it") ?? true
  }

  /// "12,50 €", "12,50 $"… nella valuta scelta.
  static func money(_ amount: Double) -> String {
    let f = NumberFormatter()
    f.numberStyle = .currency
    f.currencyCode = currencyCode
    f.locale = Locale(identifier: italian ? "it_IT" : "en_GB")
    return f.string(from: NSNumber(value: amount))
      ?? String(format: "%.2f \(currencyCode)", amount)
  }
}

/// "Aggiungi una spesa su Financee": Siri chiede importo e descrizione.
@available(iOS 16.0, *)
struct AddExpenseIntent: AppIntent {
  static var title: LocalizedStringResource = "Aggiungi una spesa"
  static var description = IntentDescription(
    "Registra una spesa in Financee senza aprire l'app."
  )
  static var openAppWhenRun = false

  @Parameter(
    title: "Importo",
    description: "Quanto hai speso, nella valuta scelta in Financee.",
    requestValueDialog: IntentDialog("Quanto hai speso?")
  )
  var amount: Double

  @Parameter(
    title: "Descrizione",
    description: "Per cosa hai speso (es. pizza).",
    requestValueDialog: IntentDialog("Per cosa?")
  )
  var note: String

  static var parameterSummary: some ParameterSummary {
    Summary("Aggiungi una spesa di \(\.$amount) per \(\.$note)")
  }

  func perform() async throws -> some IntentResult & ProvidesDialog {
    guard amount > 0, amount < 1_000_000 else {
      throw $amount.needsValueError(IntentDialog("Dimmi un importo valido."))
    }
    let description = note.trimmingCharacters(in: .whitespacesAndNewlines)
    try ExpenseQueue.append([
      "amount": (amount * 100).rounded() / 100,
      "description": description,
      // Il testo serve a dedurre la categoria all'import.
      "text": description,
    ])
    let money = ExpenseQueue.money(amount)
    return .result(
      dialog: IntentDialog(
        stringLiteral: ExpenseQueue.italian
          ? "Fatto: \(money) per \(description). La trovi in Financee."
          : "Done: \(money) for \(description). You'll find it in Financee."
      )
    )
  }
}

/// Variante a domanda unica: "Cosa hai speso?" e la risposta libera
/// ("12 euro di pizza ieri") viene interpretata da Financee all'apertura.
@available(iOS 16.0, *)
struct QuickExpenseIntent: AppIntent {
  static var title: LocalizedStringResource = "Detta una spesa"
  static var description = IntentDescription(
    "Detta una spesa in una frase: Financee la interpreta quando la apri."
  )
  static var openAppWhenRun = false

  @Parameter(
    title: "Spesa",
    description: "Per esempio: 12 euro di pizza ieri.",
    requestValueDialog: IntentDialog("Cosa hai speso?")
  )
  var text: String

  func perform() async throws -> some IntentResult & ProvidesDialog {
    let spoken = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !spoken.isEmpty else {
      throw $text.needsValueError(IntentDialog("Cosa hai speso?"))
    }
    try ExpenseQueue.append(["text": spoken])
    return .result(
      dialog: IntentDialog("Fatto. La registro in Financee quando la apri.")
    )
  }
}

/// Riepilogo delle scadenze delle spese ricorrenti, scritto da Financee
/// (`lib/features/recurring/siri_summary.dart`) a ogni modifica e a ogni
/// apertura: copre il mese in corso e i due successivi.
enum RecurringSummary {
  static let fileName = "recurring_summary.json"
  /// Mesi coperti dal file (kSiriSummaryMonths in Dart).
  static let months = 3

  struct Occurrence {
    let date: Date
    let name: String
    let amountCents: Int
    /// recorded, notRecorded, pending, upcoming.
    let status: String

    /// Ancora da pagare: da confermare o futura.
    var isDue: Bool { status == "pending" || status == "upcoming" }
  }

  struct Summary {
    let generatedAt: Date
    let items: [Occurrence]
  }

  static func load() -> Summary? {
    guard
      let dir = try? FileManager.default.url(
        for: .applicationSupportDirectory, in: .userDomainMask,
        appropriateFor: nil, create: false),
      let data = try? Data(contentsOf: dir.appendingPathComponent(fileName)),
      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let raw = json["items"] as? [[String: Any]]
    else { return nil }
    let day = DateFormatter()
    day.calendar = Calendar(identifier: .gregorian)
    day.locale = Locale(identifier: "en_US_POSIX")
    day.dateFormat = "yyyy-MM-dd"
    // generated_at è l'ora locale senza fuso ("2026-12-13T10:20:30.123"):
    // basta il giorno.
    let generated = (json["generated_at"] as? String)
      .flatMap { day.date(from: String($0.prefix(10))) }
    let items = raw.compactMap { item -> Occurrence? in
      guard let date = (item["date"] as? String).flatMap(day.date(from:)),
        let name = item["name"] as? String,
        let cents = item["amount_cents"] as? Int,
        let status = item["status"] as? String
      else { return nil }
      return Occurrence(date: date, name: name, amountCents: cents, status: status)
    }
    return Summary(generatedAt: generated ?? .distantPast, items: items)
  }

  /// La risposta di Siri per il mese di [today].
  static func answer(_ summary: Summary?, today: Date = Date()) -> String {
    let calendar = Calendar.current
    let it = ExpenseQueue.italian
    let openApp = it
      ? "Apri Financee una volta, così aggiorno le spese previste, e chiedimelo di nuovo."
      : "Open Financee once so I can update the upcoming expenses, then ask me again."
    guard let summary else {
      return it
        ? "Non ho ancora le tue spese ricorrenti. \(openApp)"
        : "I don't have your recurring expenses yet. \(openApp)"
    }
    // Il file copre solo [months] mesi da quando è stato scritto.
    let start = calendar.dateInterval(of: .month, for: today)!.start
    let generatedMonth = calendar.dateInterval(of: .month, for: summary.generatedAt)?.start
    let monthsOld = generatedMonth.map {
      calendar.dateComponents([.month], from: $0, to: start).month ?? 0
    } ?? Int.max
    if monthsOld >= months || monthsOld < 0 {
      return it
        ? "Le spese previste che ho sono troppo vecchie. \(openApp)"
        : "The upcoming expenses I have are too old. \(openApp)"
    }
    let month = summary.items.filter {
      calendar.isDate($0.date, equalTo: today, toGranularity: .month)
    }
    let due = month.filter(\.isDue).sorted { $0.date < $1.date }
    if due.isEmpty {
      if it {
        return month.isEmpty
          ? "Questo mese non hai spese ricorrenti previste."
          : "Questo mese non ti restano spese previste: sono già tutte registrate."
      }
      return month.isEmpty
        ? "You have no recurring expenses due this month."
        : "You have no expenses left to pay this month: they're all recorded."
    }
    let total = due.reduce(0) { $0 + $1.amountCents }
    let format = DateFormatter()
    format.locale = Locale(identifier: it ? "it_IT" : "en_GB")
    format.dateFormat = "d MMMM"
    let todayStart = calendar.startOfDay(for: today)
    let shown = 5
    let parts = due.prefix(shown).map { o -> String in
      let amount = ExpenseQueue.money(Double(o.amountCents) / 100)
      let days = calendar.dateComponents(
        [.day], from: todayStart, to: calendar.startOfDay(for: o.date)
      ).day ?? 0
      let date = format.string(from: o.date)
      let when = switch days {
      case ..<0: it ? "scaduta il \(date), da registrare" : "overdue since \(date), to record"
      case 0: it ? "oggi" : "today"
      case 1: it ? "domani" : "tomorrow"
      default: it ? "il \(date)" : "on \(date)"
      }
      return "\(o.name), \(amount), \(when)"
    }
    var list = parts.joined(separator: "; ")
    if due.count > shown {
      let others = due.count - shown
      if it {
        list += others == 1 ? "; e un'altra." : "; e altre \(others)."
      } else {
        list += others == 1 ? "; and one more." : "; and \(others) more."
      }
    } else {
      list += "."
    }
    let totalText = ExpenseQueue.money(Double(total) / 100)
    let head = it
      ? (due.count == 1
        ? "Questo mese ti resta una spesa prevista"
        : "Questo mese ti restano \(due.count) spese previste, in tutto \(totalText)")
      : (due.count == 1
        ? "This month you have one expense left to pay"
        : "This month you have \(due.count) expenses left to pay, \(totalText) in total")
    return "\(head): \(list)"
  }
}

/// "Quali sono le spese previste su Financee?": Siri legge le scadenze del
/// mese ancora da pagare, senza aprire l'app.
@available(iOS 16.0, *)
struct UpcomingExpensesIntent: AppIntent {
  static var title: LocalizedStringResource = "Spese previste del mese"
  static var description = IntentDescription(
    "Ti dice le spese ricorrenti di questo mese ancora da pagare."
  )
  static var openAppWhenRun = false
  // Gli importi non si leggono a telefono bloccato.
  static var authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

  func perform() async throws -> some IntentResult & ProvidesDialog {
    .result(dialog: IntentDialog(stringLiteral: RecurringSummary.answer(RecurringSummary.load())))
  }
}

/// Frasi di Siri e azioni nell'app Comandi. Apple richiede il nome
/// dell'app in ogni frase.
@available(iOS 16.0, *)
struct FinanceeShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: AddExpenseIntent(),
      phrases: [
        "Aggiungi una spesa su \(.applicationName)",
        "Registra una spesa su \(.applicationName)",
        "Nuova spesa su \(.applicationName)",
        "Aggiungi una spesa a \(.applicationName)",
      ],
      shortTitle: "Aggiungi spesa",
      systemImageName: "eurosign.circle"
    )
    AppShortcut(
      intent: QuickExpenseIntent(),
      phrases: [
        "Detta una spesa su \(.applicationName)",
        "Segna una spesa su \(.applicationName)",
      ],
      shortTitle: "Detta una spesa",
      systemImageName: "mic.circle"
    )
    AppShortcut(
      intent: UpcomingExpensesIntent(),
      phrases: [
        "Quali sono le spese previste su \(.applicationName)",
        "Spese previste su \(.applicationName)",
        "Cosa devo pagare questo mese su \(.applicationName)",
        "Quali spese ho questo mese su \(.applicationName)",
        "Spese previste del mese su \(.applicationName)",
      ],
      shortTitle: "Spese previste",
      systemImageName: "calendar"
    )
  }
}
