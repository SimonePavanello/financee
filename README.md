<div align="center">

<img src="assets/branding/app_icon.png" width="112" alt="Icona di Financee" />

# Financee

**Le tue finanze personali, chiare e solo tue.**

Entrate, spese, conti, debiti, obiettivi di risparmio e report in un'app
semplice e curata. Funziona offline e i dati restano sul tuo dispositivo.

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Piattaforme](https://img.shields.io/badge/piattaforme-Android%20·%20iOS%20·%20Web-6E3FF3)
![Offline](https://img.shields.io/badge/offline-first-2BB673)
![Lingua](https://img.shields.io/badge/lingua-italiano-009246)

<br />

<img src="docs/screenshots/desktop.png" alt="Dashboard di Financee su desktop" width="900" />

</div>

---

## Perché Financee

- 🔒 **Privata per scelta**: nessun account, nessun server, nessun tracciamento.
  I dati vivono in un database SQLite sul dispositivo (o nel browser) e
  all'apertura gli importi sono nascosti finché non tocchi l'occhio.
- 🇮🇹 **Pensata in italiano**: categorie, date, importi (`1.234,56 €`) ed
  export CSV pronti per Excel, Numbers e Google Sheets.
- 🧾 **Fatta per la vita reale**: buoni pasto usati in parte su una spesa,
  acquisti in 3 rate, finanziamenti, trasferimenti tra conti.
- 📱 **Una sola app, ovunque**: Android, iOS e web, con layout adattivo
  (barra in basso su telefono, barra laterale su tablet e desktop), tema
  chiaro e scuro.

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
personalizzabili con 18 colori e 51 icone; eliminandone una, i movimenti
vengono spostati, mai persi.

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
avanzamento fino a "Estinto" e il grafico del debito nel tempo.

### 🎯 Obiettivi di risparmio
Un traguardo per il saldo di un conto, con scadenza facoltativa. Financee
calcola quanto manca, quanto serve al mese, il ritmo degli ultimi 3 mesi e
ti dice se sei in linea, in ritardo o fermo, con la data stimata di arrivo.

### 📑 Report ed export CSV
Report per mese, anno o intervallo libero, con ripartizione per categoria e
andamento mese per mese. Export CSV in due versioni: **report completo**
(riepilogo, saldi dei conti, categorie, andamento, dettaglio con saldo
progressivo) o **solo movimenti** per tabelle pivot. Separatore `;`,
decimali con la virgola e UTF-8 con BOM, quindi si apre correttamente in
Excel. Esempi in [docs/esempi](docs/esempi).

### 🛟 Backup e ripristino
Backup in un file JSON con tutti i dati; il ripristino mostra prima
un'anteprima e avviene in un'unica transazione, quindi un file rovinato non
cambia nulla. Se non fai un backup da 30 giorni, la dashboard te lo ricorda.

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

- Importi salvati in **centesimi interi**: niente errori di arrotondamento.
- **Migrazioni automatiche** dello schema, coperte da test: i dati delle
  versioni precedenti si aggiornano da soli, e i backup vecchi si
  ripristinano nelle versioni nuove.
- Test di logica, CSV, database e backup: `dart test`.

```
lib/
  core/       tema e formattazione italiana
  data/       database Drift, backup, dati di esempio
  domain/     calcoli: riepiloghi, debiti, obiettivi, buoni pasto
  features/   una cartella per schermata (dashboard, movimenti, conti, report…)
  widgets/    componenti condivisi
```

Comandi, schema del database, icona e note per piattaforma sono nella
[guida per lo sviluppo](docs/sviluppo.md).

## In programma

- [ ] Movimenti ricorrenti
- [ ] Budget mensili per categoria con avvisi
- [ ] Crediti (soldi prestati)
- [ ] Import di estratti conto CSV
- [ ] Sottocategorie
- [ ] Sincronizzazione tra dispositivi
- [ ] Blocco con PIN o biometria
