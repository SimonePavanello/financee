# Guida per lo sviluppo

Dettagli tecnici di Financee. Per una panoramica dell'app vedi il
[README](../README.md).

## Comandi

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # dopo modifiche alle tabelle
dart test                                                  # test (logica, CSV, database, backup)
flutter build web --no-tree-shake-icons                    # build web in build/web
flutter run -d chrome                                      # web in sviluppo
flutter run                                                # Android / iOS
dart run tool/generate_sample_report.dart                  # rigenera docs/esempi
```

Dopo un aggiornamento di `drift` va ricompilato il worker web:
`dart compile js -O4 tool/drift_worker.dart -o web/drift_worker.js`; dopo un
aggiornamento di `sqlite3` va scaricato il `sqlite3.wasm` della stessa versione
dalle release di [sqlite3.dart](https://github.com/simolus3/sqlite3.dart/releases).

## Database

Gli importi sono salvati in **centesimi interi** (niente errori di arrotondamento).

Schema del database (versione 13): `accounts` (con il tipo: normale o buoni
pasto), `categories`, `debts` (debiti a importo totale o a rate: rata,
numero di rate e rate già pagate; `amount_cents` è sempre il totale),
`transactions` (entrate/uscite, ciascuna con conto e categoria; una spesa può
avere una parte `voucher_cents` pagata dal conto dei buoni
`voucher_account_id`, essere il pagamento di un debito `debt_id` ed essere
generata da una spesa ricorrente, o inserita a mano e collegata a una sua
scadenza, `recurring_expense_id`; quelle collegate a mano possono avere una
data diversa dalla scadenza: `RecurringExpenseItem` le porta sulla scadenza
più vicina entro `matchWindowDays`),
`transfers` (da conto → a conto), `savings_goals` (obiettivo di un conto:
saldo da raggiungere e scadenza facoltativa), `budgets` (limite mensile di
una categoria di spesa), `recurring_expenses` (importo, categoria, conto,
frequenza, inizio e fine, registrazione automatica o da confermare,
promemoria, ultima scadenza gestita e debito collegato `debt_id`, che le
spese generate restituiscono), `tags` (etichette: nome e colore),
`transaction_tags` (etichette di ogni movimento, eliminate insieme al
movimento o all'etichetta), `attachments` (file allegati ai movimenti: nome,
tipo, dimensione e contenuto in `data`; eliminati insieme al movimento; nel
backup il contenuto è in base64 e la tabella manca se il backup è stato
creato senza allegati), `salary_profiles` (profili contrattuali: datore di
lavoro, CCNL, livello, tipo di contratto, mensilità, percentuale di part-time,
ore settimanali, assunzione e data da cui vale `valid_from`; quello in
vigore è l'ultimo già iniziato; dati fiscali per la stima del netto:
regione, addizionale comunale ed esenzione, contributi INPS, familiari a
carico, premio di risultato detassato), `salary_items` (voci della retribuzione di
un profilo: tipo, importo lordo e frequenza, a mensilità, al mese o
all'anno; le voci fisse formano la RAL, le altre si aggiungono per la RAT;
eliminate insieme al profilo). L'aggiornamento dalle versioni
precedenti è automatico (coperto da test di migrazione): dalla 1 i movimenti
già registrati finiscono in "Conto principale"; dalle successive conti e
movimenti restano com'erano, senza le tabelle nuove.

La stima del netto (`lib/domain/net_salary.dart`) usa le regole fiscali
dell'anno in `kTaxRulesYear`: scaglioni IRPEF, detrazioni, cuneo fiscale,
fascia e massimale INPS, soglie di fringe benefit e premio di risultato e le
aliquote delle addizionali regionali. Cambiano con ogni legge di bilancio:
a inizio anno vanno aggiornate costanti, tabelle e test
(`test/net_salary_test.dart`).

Il database si chiama `financee` (file `financee.sqlite` su Android/iOS,
database `financee` nel browser). Fino all'8/11/2026 l'app si chiamava
Financiee e il database `financiee`: al primo avvio `prepareAppDatabase`
(`lib/data/connection.dart`) ne copia tutti i dati nel nuovo, controlla che
la copia sia identica tabella per tabella e solo allora elimina il vecchio;
se qualcosa va storto continua a usare il vecchio e riprova all'avvio dopo.

## Backup

Il file di backup (`financee-backup-AAAA-MM-GG.json`) è JSON: per ogni
tabella i nomi delle colonne e le righe così come sono nel database (date in
secondi dal 1970), più la versione dello schema da cui è stato creato.
Formato e ripristino sono in `lib/data/backup/backup.dart`; si ripristinano
anche i backup creati quando l'app si chiamava Financiee.

## Sincronizzazione tra dispositivi

Chi invia (`SyncSender` in `lib/features/sync/sync_transport_io.dart`) apre
un server HTTP su una porta libera e offre un backup completo compresso e
cifrato (AES-256-GCM). Il QR (`lib/data/sync/sync_code.dart`) contiene
indirizzi IP locali, porta, un percorso casuale e la chiave: la chiave non
passa mai dalla rete. Chi riceve scarica, decifra, conferma con un `POST` (da
lì il codice non vale più) e ripristina come da un file di backup. Su iOS la
prima connessione fa comparire la richiesta per la rete locale e fallisce
finché non viene accettata: per questo si riprova per 30 secondi.

## Lingue

I testi sono nei file ARB `lib/l10n/app_it.arb` (il modello) e
`lib/l10n/app_en.arb`; `flutter gen-l10n` (anche da solo a ogni build) li
trasforma in `lib/l10n/gen/`. Nel codice si usa il getter globale `l10n`
(`lib/l10n/l10n.dart`), disponibile anche senza `BuildContext`: l'app lo
imposta con `setAppLanguage` prima di costruire le schermate e, quando la
lingua cambia, ricostruisce tutto senza perdere lo stato. Nei test resta
l'italiano.

- Ogni testo nuovo va in **tutti e due** i file ARB (un test controlla che
  abbiano le stesse chiavi e gli stessi segnaposto).
- I segnaposto si dichiarano in `app_it.arb` nell'ordine in cui compaiono
  nel testo italiano: è l'ordine dei parametri del metodo generato.
- Date e numeri seguono la lingua (`it_IT`, `en_GB`); i CSV in inglese usano
  la virgola come separatore e il punto per i decimali.
- I nomi predefiniti di categorie e conti (`lib/data/default_categories.dart`)
  hanno un nome per lingua: `defaultNamesSyncProvider` li traduce quando la
  lingua cambia, se l'utente non li ha rinominati.
- I prompt dell'assistente restano in italiano e chiedono la risposta nella
  lingua dell'app.
- Nativi: widget Android e scorciatoie in `res/values` (inglese) e
  `res/values-it`; su iOS il widget riceve le etichette dall'app, le frasi
  di Siri inglesi sono in `ios/Runner/en.lproj/AppShortcuts.strings`, titoli
  e permessi in `Localizable.xcstrings` e `InfoPlist.xcstrings`.

## Guida al primo avvio

`lib/features/onboarding/`: il benvenuto (`OnboardingScreen`) prende il
posto della Home finché `onboardingDoneProvider` è falso; chi aveva già
scelto la valuta lo salta. Il tour è un percorso trasparente sopra la Home
che evidenzia i widget marcati con le chiavi di `TourTargets`: per aggiungere
un passo si mette la chiave sul widget e un `TourStep` in `homeTourSteps`
(i passi senza widget a schermo vengono saltati). I suggerimenti sono
`SectionHint`: le schede li mostrano da `HomeShell`, le schermate aperte con
push sono avvolte in `SectionHintTrigger`. Lo stato (`onboarding_done`,
`tour_pending`, `dismissed_hints`) sta nelle preferenze del dispositivo e
non entra nel backup.

## Export CSV

In italiano separatore `;` e decimali con la virgola (in inglese `,` e il
punto), date `gg/mm/aaaa`, UTF-8 con BOM
(accenti ed € corretti in Excel), protezione dalle formule nei testi. Nel
formato "solo movimenti" ogni trasferimento diventa due righe (uscita dal
conto di origine, entrata in quello di destinazione), e così una spesa
pagata in parte con i buoni pasto. Sul web il file si scarica; su mobile si
apre il menu di condivisione.

## Icona

Il monogramma F (indaco-viola, con la barra centrale e la moneta verde menta)
è disegnato in `tool/generate_app_icon.dart` e, uguale, nel logo dell'app
(`lib/widgets/app_logo.dart`). Per rigenerare le immagini:

```bash
dart run tool/generate_app_icon.dart     # assets/branding/ e icone web
dart run flutter_launcher_icons          # icone Android e iOS
```

Android usa l'icona adattiva (sfondo sfumato e monogramma in primo piano) e,
da Android 13, quella monocromatica per le icone a tema.

## Struttura

```
lib/
  main.dart, app.dart, providers.dart   avvio, MaterialApp, provider Riverpod
  core/theme/                           colori e tema
  core/utils/                           formattazione di date e importi, periodi, icone/colori categorie
  data/                                 database Drift, categorie predefinite, dati di esempio
  l10n/                                 testi in italiano e inglese (ARB) e codice generato
  data/backup/                          formato del backup, esportazione e ripristino
  domain/                               calcoli: riepiloghi, debiti, obiettivi, buoni pasto, previsione del saldo, RAL e RAT, netto in busta paga
  features/
    dashboard/  transactions/  accounts/  categories/  reports/  settings/  shell/
    backup/  debts/  goals/  meal_vouchers/  forecast/  home_widget/  salary/
    onboarding/ (benvenuto, tour della Home, suggerimenti delle sezioni)
  widgets/                              componenti condivisi (card, grafici, logo, righe movimento)
assets/branding/                        immagini sorgente dell'icona
web/sqlite3.wasm, web/drift_worker.js   database sul web
tool/                                   worker Drift, generatori (CSV di esempio, icona)
test/                                   test di logica, CSV, database e backup
docs/screenshots/                       immagini del README
```

## Piattaforme

### Web

- **Uso quotidiano su Windows**: doppio clic su `avvia.bat`. Apre l'app su
  `http://localhost:8080` (la prima volta la compila, 1-2 minuti).
  `avvia.bat build` la ricompila dopo modifiche al codice. I dati restano nel
  browser per quell'indirizzo; da Edge puoi anche installarla come app
  (menu ⋯ → App → Installa questo sito come app).
- **Sviluppo con hot reload**: `flutter run -d edge --web-port 8081` (o
  `-d chrome`), poi `r` (hot reload), `R` (riavvio), `q` (esci). Usa sempre
  `localhost`, non `127.0.0.1`. Il browser viene aperto con un profilo
  temporaneo, quindi i dati possono ripartire da zero a ogni sessione: usa
  "Dati di esempio".

### iOS

Si compila sul Mac con Xcode. L'identificativo è `com.financee.app`, uguale
ad Android. Per aggiornare l'app su un iPhone senza perdere i dati non usare
`flutter install` (disinstalla prima l'app, cancellando il database): compila
con `flutter build ios --release` e aggiorna in place con
`xcrun devicectl device install app --device <udid> build/ios/iphoneos/Runner.app`
(oppure `flutter run --release`). Prima di reinstallare conviene comunque
esportare un backup dall'app.

Il widget della schermata Home è il target `FinanceeWidgetExtension`
(`ios/FinanceeWidget/`, SwiftUI e WidgetKit, iOS 16+), incluso nell'app.
Legge il riepilogo che l'app scrive con `home_widget` nell'App Group
`group.com.financee.app`: l'app e l'estensione devono avere entrambe questo
App Group (`Runner.entitlements`, `FinanceeWidget.entitlements`), altrimenti
il widget mostra solo «Apri l'app». L'estensione ha un suo identificativo
(`com.financee.app.FinanceeWidget`): con un Apple ID gratuito conta tra gli
App ID registrabili.

Su Android il widget è `FinanceeWidgetProvider` (layout
`res/layout/financee_widget.xml`); legge lo stesso riepilogo dalle
preferenze di `home_widget`. Il riepilogo, con i testi già formattati, è in
`lib/domain/home_widget_summary.dart`.

### Android su Windows

- Smart App Control di Windows, se attivo, blocca gli eseguibili non firmati
  del motore Flutter (`flutter_tester.exe`, `impellerc.exe`,
  `gen_snapshot.exe`, `font-subset.exe`). Per questo i test sono scritti in
  Dart puro e si lanciano con `dart test`, e la build web usa
  `--no-tree-shake-icons`. Le build Android restano bloccate finché Smart
  App Control è attivo: in alternativa si sviluppa in WSL2, in un container
  o su un'altra macchina.
- Per Android serve Android Studio (SDK + emulatore) e poi
  `flutter doctor --android-licenses`.
