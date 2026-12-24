<div align="center">

<img src="assets/branding/app_icon.png" width="112" alt="Icona di Financee" />

# Financee

**Le tue finanze personali, chiare e solo tue.**

Entrate, spese, conti, spese ricorrenti, budget, debiti, obiettivi di
risparmio e report in un'app semplice e curata. Funziona offline e i dati restano sul tuo dispositivo.
Se vuoi, un assistente AI risponde alle tue domande, anche a voce.

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Piattaforme](https://img.shields.io/badge/piattaforme-Android%20·%20iOS%20·%20Web-6E3FF3)
![Offline](https://img.shields.io/badge/offline-first-2BB673)
![Assistente AI](https://img.shields.io/badge/assistente%20AI-facoltativo-10A37F)
![Lingue](https://img.shields.io/badge/lingue-italiano%20·%20inglese-009246)

<br />

<img src="docs/screenshots/desktop.png" alt="Dashboard di Financee su desktop" width="900" />

</div>

---

## Perché Financee

- 🔒 **Privata per scelta**: nessun account, nessun server, nessun tracciamento.
  I dati vivono in un database SQLite sul dispositivo (o nel browser) e
  all'apertura gli importi sono nascosti finché non tocchi l'occhio.
  L'assistente AI è spento finché non lo colleghi tu.
- 🇮🇹 **Pensata in italiano, anche in inglese**: categorie, date, importi
  (`1.234,56 €`) ed export CSV pronti per Excel, Numbers e Google Sheets.
  La lingua segue quella del telefono e si cambia dalle impostazioni; la
  valuta la scegli tu al primo avvio: euro, dollaro, sterlina, franco
  svizzero e altre.
- 🧾 **Fatta per la vita reale**: affitto e abbonamenti che si registrano
  da soli, buoni pasto usati in parte su una spesa, acquisti in 3 rate,
  finanziamenti, trasferimenti tra conti.
- ✨ **Un assistente che conosce i tuoi conti**: «in cosa ho speso di più?»,
  «posso permettermi un telefono da 900 €?», «aggiungi 12 euro di pizza».
  Puoi parlargli invece di scrivere, e da una foto dello scontrino la spesa
  si compila da sola.
- 🎙️ **Anche con Siri**: «aggiungi una spesa su Financee» o «quali sono le
  spese previste su Financee?», senza aprire l'app.
- 📱 **Una sola app, ovunque**: Android, iOS e web, con layout adattivo
  (barra in basso su telefono, barra laterale su tablet e desktop), tema
  chiaro e scuro. Le schede della barra le metti nell'ordine che preferisci:
  tienine premuta una e trascinala.

## Screenshot

<div align="center">
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/dashboard.png" width="230" alt="Dashboard" /><br /><sub><b>Dashboard</b></sub></td>
    <td align="center"><img src="docs/screenshots/movimenti.png" width="230" alt="Movimenti" /><br /><sub><b>Movimenti</b></sub></td>
    <td align="center"><img src="docs/screenshots/conti.png" width="230" alt="Conti" /><br /><sub><b>Conti</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/categorie.png" width="230" alt="Spese per categoria" /><br /><sub><b>Dove vanno i tuoi soldi</b></sub></td>
    <td align="center"><img src="docs/screenshots/report.png" width="230" alt="Report" /><br /><sub><b>Report</b></sub></td>
    <td align="center"><img src="docs/screenshots/dashboard-scuro.png" width="230" alt="Tema scuro" /><br /><sub><b>Tema scuro</b></sub></td>
  </tr>
</table>
</div>

<sub>Gli screenshot usano i dati di esempio inclusi nell'app.</sub>

## Funzioni

### 📊 Dashboard mensile
Saldo del mese, entrate e uscite, tasso di risparmio, confronto delle spese
con il mese precedente, media giornaliera, spesa più alta e categoria top.
Ciambella interattiva per categoria, barre degli ultimi 6 mesi, ultimi
movimenti, debiti aperti e obiettivi di risparmio a colpo d'occhio.

### 💸 Movimenti e categorie
Inserimento rapido di entrate, spese e trasferimenti. Lista raggruppata per
giorno con totali, ricerca, filtri per tipo e per conto, swipe per
modificare o eliminare (con "Annulla"). 19 categorie predefinite,
personalizzabili con 18 colori e 51 icone, da **Impostazioni → Organizza →
Budget e categorie**; eliminandone una, i movimenti vengono spostati, mai
persi.

**Etichette** per raggruppare movimenti di categorie diverse, come
"Vacanza Sardegna" o "Lavori casa": un movimento può averne più d'una, le
crei al volo dal modulo del movimento e le gestisci da **Impostazioni →
Organizza → Etichette**. In Movimenti filtri per etichetta, nei Report vedi
il totale di ognuna con le categorie principali, e l'export CSV le riporta
in una colonna.

**Allegati**: a un movimento puoi allegare foto (dalla fotocamera o dalla
galleria) e PDF, come lo scontrino o la ricevuta. Le foto vengono ridotte
per pesare poco, si aprono a schermo intero e si condividono; i PDF si
aprono con un'altra app (sul web si scaricano). Nella lista una graffetta
indica i movimenti con allegati, che vengono eliminati insieme al movimento.

### 🔁 Spese ricorrenti
Affitto, bollette, abbonamenti e rate con frequenza settimanale, mensile,
ogni 2, 3 o 6 mesi o annuale, e data di fine facoltativa. Per ognuna scegli
se alla scadenza **si registra da sola** o se **chiede conferma**
(Registra, Altro importo, Salta). Un **promemoria** facoltativo arriva il
giorno stesso, 1, 3 o 7 giorni prima. In Home vedi quelle da confermare e
le prossime uscite; nella scheda **Ricorrenti** della barra il
**calendario** mostra mese per mese le scadenze di ogni giorno, registrate,
saltate o future, e accanto c'è l'elenco.

Una spesa ricorrente può essere la **rata di un debito**: collegala nel
modulo e ogni scadenza registrata riduce il debito. L'ultima rata è solo
quanto resta, e quando il debito è saldato le scadenze **si fermano da
sole**. Scollegandola o eliminandola, i pagamenti già registrati restano sul
debito.

Se una spesa fissa la inserisci **a mano** (o con la voce), il modulo la
**collega da solo** alla scadenza vicina della stessa categoria e con un
importo simile, o con la descrizione nella nota: la scadenza risulta pagata,
non è più da confermare e non si registra di nuovo. Puoi scollegarla con un
tocco. Quando un pagamento è **molto diverso dal solito** (oltre il 20%
rispetto alla mediana degli ultimi pagamenti, es. una bolletta più alta) lo
vedi già nel modulo, in Home e nell'elenco, tra gli **importi insoliti**.

In Home e in cima all'elenco, **Questo mese** mette le spese fisse a
confronto con le entrate: entrate previste (quelle ricevute o la media degli
ultimi 3 mesi), spese fisse pagate e ancora da pagare, quanto resta di
**spendibile** e, tolte le altre spese, quanto **resta da spendere**.

### 🚦 Budget per categoria
Un limite di spesa mensile per categoria, con una barra verde, arancio e
rossa, quanto resta e, dal quinto giorno del mese, la proiezione di fine
mese («a questo ritmo spenderai 420 € su 350 €»). Le spese ricorrenti
della categoria ancora da pagare nel mese contano come **già impegnate**
(«80 € di spese fisse ancora da pagare · liberi 66 €») e nella proiezione
si aggiungono così come sono, senza moltiplicarle. Avviso a una soglia a
scelta (50, 70, 80 o 90%) e al 100%: in Home, con un banner e, se vuoi,
con una notifica. I budget si impostano da **Impostazioni → Organizza →
Budget e categorie**; quanti sono oltre la soglia lo vedi sul pulsante
delle impostazioni.

### 🏦 Conti e trasferimenti
Più conti con icona, colore e saldo iniziale (anche negativo, come una carta
di credito) e patrimonio totale. I trasferimenti aggiornano i saldi senza
falsare entrate e uscite. Eliminando un conto lo si unisce a un altro.

### 🎟️ Buoni pasto
Un conto dedicato su cui caricare i buoni ricevuti. In una spesa scegli
quanti buoni usare e l'app divide l'importo: 180 € con 17 buoni da 8 € sono
136 € in buoni e 44 € dal conto. Report e dashboard mostrano quanto delle
spese è coperto dai buoni.

### 📉 Debiti
- **Importo totale**, per Klarna, PayPal in 3 rate o soldi da restituire.
- **A rate**, per prestiti e finanziamenti: rata, numero di rate e rate già
  pagate (es. 60 rate da 250 € di cui 12 pagate: restano 12.000 € in 48 rate).

Ogni pagamento si collega a una spesa; l'app mostra il residuo, la barra di
avanzamento fino a "Estinto" e il grafico del debito nel tempo. Con una
spesa ricorrente collegata, il dettaglio del debito mostra anche quando sarà
saldato.

### 🎯 Obiettivi di risparmio
Un traguardo per il saldo di un conto, con scadenza facoltativa. Financee
calcola quanto manca, quanto serve al mese, il ritmo degli ultimi 3 mesi e
ti dice se sei in linea, in ritardo o fermo, con la data stimata di arrivo.

### 💼 Stipendio: RAL e RAT
Nelle **Impostazioni → Lavoro** inserisci il contratto (datore di lavoro,
CCNL, livello, tipo, mensilità, part-time, assunzione) e le voci della busta
paga. Financee calcola la **RAL** (paga base, contingenza, superminimo,
scatti e altre voci fisse, per le mensilità) e la **RAT**, che aggiunge
bonus, premio di risultato, buoni pasto (anche dai buoni ricevuti negli
ultimi 12 mesi), welfare, fringe benefit, auto aziendale, fondo pensione,
assicurazioni e straordinari medi. Mostra il lordo mensile, la RAL a tempo
pieno per i part-time, l'anzianità e un grafico della composizione della
RAT. Ogni aumento o cambio di lavoro è un nuovo profilo, che parte da quello
attuale: lo **storico** mostra RAL e RAT nel tempo e le variazioni.

Con i **dati fiscali** del profilo (regione, addizionale comunale, familiari
a carico) Financee stima il **netto in busta paga** con le regole fiscali
2026: contributi INPS, IRPEF con le detrazioni per lavoro dipendente e per i
familiari, taglio del cuneo fiscale, trattamento integrativo, addizionali
regionali (con le aliquote di ogni regione) e comunale, imposta sostitutiva
sul premio di risultato e soglia dei fringe benefit. Vedi il netto per
mensilità e all'anno e dove va il resto del lordo; gli stipendi registrati
nella categoria «Stipendio» negli ultimi 12 mesi si confrontano con la stima.
È una stima a regime: non considera altri redditi né oneri detraibili.

### 🔮 Previsione del saldo
Quanto avrai a fine mese e tra 3, 6 e 12 mesi, in totale e per conto. Le
spese ricorrenti e i movimenti con data futura cadono nel loro giorno (le
rate collegate a un debito si fermano quando è saldato); entrate, spese
variabili per categoria e trasferimenti tra conti seguono la media degli
ultimi 3 mesi interi, e nel mese in corso conta solo la parte che manca. Il
grafico unisce il saldo reale degli ultimi 6 mesi e la previsione, e un
avviso segnala se un conto rischia di andare sotto zero.

### 📑 Report ed export CSV
Report per mese, anno o intervallo libero, con ripartizione per categoria e
andamento mese per mese. Export CSV in due versioni: **report completo**
(riepilogo, saldi dei conti, categorie, andamento, dettaglio con saldo
progressivo) o **solo movimenti** per tabelle pivot. Separatore `;`,
decimali con la virgola e UTF-8 con BOM, quindi si apre correttamente in
Excel. Esempi in [docs/esempi](docs/esempi).

### ✨ Assistente AI (facoltativo)
Collega OpenAI dalle **Impostazioni** in due modi:
- **Continua con ChatGPT**: usi il tuo abbonamento ChatGPT (ad esempio Go
  o Plus) con il login di OpenAI, senza chiavi da copiare. Su Android e iOS.
- **Chiave API** di OpenAI, a consumo. Funziona anche sul web.

Poi puoi:
- **Fare domande sulle tue finanze**: dove spendi di più, quale mese è
  andato peggio, confronti con la media, abbonamenti e spese ricorrenti,
  come vanno gli obiettivi.
- **Chiedere consigli per risparmiare**: l'assistente guarda le tue spese
  per categoria e gli abbonamenti e propone azioni concrete, ognuna con il
  risparmio stimato al mese.
- **Chiedere «posso permettermelo?»**: per una spesa una tantum, a rate o
  mensile (abbonamento, affitto). L'app calcola il saldo prima e dopo, il
  margine medio degli ultimi 6 mesi, quanti mesi di spese restano di
  riserva, ricorrenti, obiettivi e rate, e la previsione del saldo dei
  prossimi mesi dopo la spesa. L'assistente dà un verdetto chiaro (*Sì*,
  *Sì, ma con cautela*, *Meglio di no*) e, se serve, come rendere la spesa
  possibile.
- **Chiedere del futuro**: «quanto avrò a giugno?», «arrivo a fine mese?»,
  «andrò in rosso?». Risponde con la previsione del saldo.
- **Chiedere dello stipendio**: «quanto prendo netto?», «con 35.000 € di
  RAL quanto prenderei?». Risponde con la stima del netto del tuo profilo
  contrattuale, anche per una RAL diversa.
- **Registrare movimenti parlando**: «aggiungi una spesa di 12 euro per la
  pizza». Sceglie la categoria e scrive la descrizione; se hai più conti ti
  chiede da quale. Il movimento compare con il pulsante **Annulla**.
- **Parlare invece di scrivere**: tieni premuto il **+**, scorri verso
  l'alto fino al ✨ e lascia. Si apre una scheda flottante già in ascolto
  e la risposta compare lì, senza cambiare schermata. Se l'assistente ti fa
  una domanda («da quale conto?»), il microfono si riapre da solo.
- **Scansionare uno scontrino**: nel nuovo movimento, *Scansiona scontrino*
  legge la foto e compila importo, data, categoria e descrizione; la foto
  resta allegata al movimento.
- **Rispondere sulle etichette**: «quanto ho speso per la vacanza in
  Sardegna?», «in cosa ho speso di più al weekend a Roma?».
- **Vedere i movimenti di cui parla**: dopo «quanto ho speso in ristoranti
  a novembre?» il pulsante **Vedi movimenti** apre la lista già filtrata.
- **Gestire i budget**: «come sto messo coi budget?», «metti 300 al mese
  per la spesa».

I calcoli li fa l'app, sul dispositivo: il modello riceve somme già fatte e
non sbaglia le addizioni. A ogni domanda a OpenAI arrivano solo saldi dei
conti, totali degli ultimi 12 mesi, obiettivi e debiti; i singoli movimenti
partono solo quando l'assistente li cerca, e solo quelli trovati. Le
richieste sono inviate con `store: false`, la chat resta in memoria finché
l'app è aperta e chiave o login stanno nel portachiavi sicuro del telefono,
fuori dai backup. La voce è trascritta dal riconoscimento vocale del
telefono: a OpenAI arriva solo il testo.

### 📱 Widget
Un widget per la schermata Home su **iOS** (piccolo, medio e grande) e
**Android**: saldo totale, uscite ed entrate del mese, i budget più vicini al
limite e le prossime spese ricorrenti (prima quelle da confermare), con il
pulsante **Aggiungi spesa** che apre il modulo. Si aggiorna da solo quando
cambiano i dati nell'app e, se è attivo «Nascondi saldi all'avvio», mostra
gli importi coperti da ••••.

### 🎙️ Siri e scorciatoie
- **Siri** (iOS 16+), senza aprire l'app:
  - «Aggiungi una spesa su Financee»: Siri chiede quanto e per cosa;
  - «Detta una spesa su Financee»: una frase libera come «12 euro di
    pizza ieri», interpretata quando apri l'app;
  - «Quali sono le spese previste su Financee?»: le spese ricorrenti del
    mese ancora da pagare, con il totale. Con il telefono bloccato Siri
    chiede prima di sbloccarlo.

  Le stesse azioni sono anche nell'app Comandi.
- **Android**: scorciatoie dall'icona (*Aggiungi spesa*, *Assistente*) e il
  riquadro **Spesa a voce** nelle Impostazioni rapide.
- **Collegamenti** `financee://spesa/nuova?importo=12,50&descrizione=Pizza`
  per aprire il modulo già compilato, utili nelle automazioni.

Le spese dettate arrivano in Financee all'apertura, con un riepilogo da
rivedere.

### 🌍 Lingua
Italiano o inglese: all'inizio Financee usa la lingua del telefono
(l'italiano se è italiano, altrimenti l'inglese) e nelle **Impostazioni →
Lingua** puoi sceglierla. Cambiano testi, date, numeri (`1.234,56 €` /
`€1,234.56`), il formato dei CSV e la lingua delle risposte
dell'assistente. Le categorie e i conti predefiniti si traducono (anche
dopo, cambiando lingua), quelli creati o rinominati da te restano come li
hai scritti. Tradotti anche i widget, le notifiche, le scorciatoie e le
frasi di Siri; le spese dette a voce si capiscono in tutte e due le lingue.

### 🧭 Primo avvio e guida
Al primo avvio qualche pagina spiega cosa fa l'app e come sono organizzati i
dati, poi si scelgono lingua e valuta, si dà un nome al primo conto con il
suo saldo (o si ripristina un backup). Segue un breve tour sulla Home che
evidenzia saldo, pulsante +, conti, sezioni, budget e assistente; si può
saltare e rivedere da **Impostazioni → Guida**. La prima volta che apri
movimenti, conti, report, ricorrenti, budget, stipendio, previsione ed
etichette compare un suggerimento su cosa trovi lì.

### 🔒 Privacy e valuta
All'apertura saldi e patrimonio sono coperti da •••• finché non tocchi
l'occhio (si può spegnere nelle Impostazioni). La valuta si sceglie al
primo avvio e si cambia quando vuoi; gli importi già salvati non vengono
convertiti.

### 🛟 Backup e ripristino
Backup in un file JSON con tutti i dati; il ripristino mostra prima
un'anteprima e avviene in un'unica transazione, quindi un file rovinato non
cambia nulla. Se non fai un backup da 30 giorni, la dashboard te lo ricorda.
Gli allegati sono compresi nel backup; per un file più leggero puoi
escluderli dalle impostazioni.

### 🔄 Sincronizza dispositivi
Da Impostazioni un dispositivo mostra un codice QR e l'altro lo scansiona:
dopo un'anteprima e una conferma, chi scansiona diventa una copia del primo
(allegati e valuta compresi). I dati passano direttamente da un dispositivo
all'altro sulla stessa rete Wi-Fi, cifrati e senza server; il codice vale
una volta sola, per 5 minuti. È una copia, non un'unione: i dati inseriti
solo sul dispositivo che scansiona vengono sostituiti, dopo averne salvata
una copia. Disponibile su iOS e Android, non sul web.

## Provala

Serve [Flutter](https://docs.flutter.dev/get-started/install) (canale
stable, 3.47 o successivo).

```bash
git clone https://github.com/SimonePavanello/financee.git
cd financee
flutter pub get
```

```bash
flutter run -d chrome    # nel browser
```

```bash
flutter run              # su Android o iOS (emulatore o dispositivo)
```

Al primo avvio tocca **Dati di esempio** nella dashboard per esplorare
l'app con sei mesi di movimenti.

## Sotto il cofano

| Ambito | Scelta |
|---|---|
| UI | Flutter · Material 3 · Plus Jakarta Sans inclusa negli asset |
| Stato | Riverpod 3 |
| Database | Drift (SQLite): file nativo su mobile, SQLite WebAssembly + IndexedDB/OPFS sul web |
| Grafici | fl_chart |
| Export | share_plus su mobile, download diretto sul web |
| Assistente AI | OpenAI: Responses API in streaming con il piano ChatGPT (login OAuth con PKCE su `127.0.0.1`), Chat Completions con la chiave API; function calling |
| Voce e foto | speech_to_text (riconoscimento vocale di sistema), image_picker |
| Segreti | flutter_secure_storage (Keychain / Keystore) |

- Importi salvati in **centesimi interi**: niente errori di arrotondamento.
- **Migrazioni automatiche** dello schema, coperte da test: i dati delle
  versioni precedenti si aggiornano da soli, e i backup vecchi si
  ripristinano nelle versioni nuove.
- Test di logica, CSV, database, backup e assistente (con OpenAI simulato):
  `flutter test`.

```
lib/
  core/       tema e formattazione di date e importi
  l10n/       testi in italiano e inglese (file ARB)
  data/       database Drift, backup, dati di esempio
  domain/     calcoli: riepiloghi, debiti, obiettivi, buoni pasto,
              contesto e strumenti dell'assistente
  features/   una cartella per schermata (dashboard, movimenti, conti, report…)
  widgets/    componenti condivisi
```

Comandi, schema del database, icona e note per piattaforma sono nella
[guida per lo sviluppo](docs/sviluppo.md).

## In programma

- [ ] Spese ricorrenti: collegamento automatico dei movimenti inseriti a
  mano, quanto resta da spendere, avvisi sugli importi fuori dal solito
- [ ] Crediti (soldi prestati)
- [ ] Import di estratti conto CSV
- [ ] Sottocategorie
- [ ] Sincronizzazione tra dispositivi
- [ ] Blocco con PIN o biometria
