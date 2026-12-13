import AppIntents
import Foundation

// Spese registrate con Siri o con l'app Comandi, senza aprire Financee.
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

  /// "12,50 €", "12,50 $"… nella valuta scelta.
  static func money(_ amount: Double) -> String {
    let f = NumberFormatter()
    f.numberStyle = .currency
    f.currencyCode = currencyCode
    f.locale = Locale(identifier: "it_IT")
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
    return .result(
      dialog: IntentDialog(
        "Fatto: \(ExpenseQueue.money(amount)) per \(description). La trovi in Financee."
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
  }
}
