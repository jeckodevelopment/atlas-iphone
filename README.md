# Opera+ Atlas — iPhone

App nativa iPhone per scoprire **dove e quando vedere l'opera**. Progetto culturale Opera+, gratuito e senza pubblicità. Questa repository è la **sola sede del codice dell'app iOS**.

## Separazione obbligatoria

| Repository | Responsabilità |
| --- | --- |
| [atlas-iphone](https://github.com/jeckodevelopment/atlas-iphone) | SwiftUI, UI e UX iOS, modelli client, cache locale, preferiti, test, build e distribuzione iOS |
| [opera-atlas](https://github.com/jeckodevelopment/opera-atlas) | Catalogo canonico, acquisizione da fonti ufficiali, validazione, immagini autorizzate, sito pubblico, pubblicazione dati |

**Divieti:** non duplicare il catalogo o i connettori nell'app; non intervenire su interfaccia, workflow, staging, importer, deployment o contenuti del sito Atlas per esigenze dell'app. Solo se un dato strettamente necessario non è esposto, si può proporre **una PR separata, additiva e retrocompatibile**, limitata all'export pubblico read-only di Atlas, previa verifica e approvazione. Mai interrompere i consumer esistenti.

## Prodotto

La guida personale alla lirica: prossime rappresentazioni e filtri geografici, ricerca per opere/compositori/teatri/produzioni, schede di dettaglio, collegamenti alle biglietterie ufficiali *solo se verificati* e preferiti locali senza account.

Direzione grafica: **Alternativa B**, editoriale e più immersiva; intestazione bordeaux con logo ufficiale, card compatte, palette avorio e oro e immagini sempre proporzionate. La navigazione principale ha tre schede: In scena, Esplora e Preferiti. I preferiti usano un segnalibro a nastro; Impostazioni è raggiungibile dall’ingranaggio.

### Prima versione (MVP)

- **In scena** — produzioni con prossime recite, ricerca e filtri periodo/città/teatro, dettagli e collegamento ufficiale.
- **Esplora** — opere, compositori, teatri, produzioni e festival, legati dalle identità canoniche.
- **Preferiti** — locali su iPhone (nessun account/sincronizzazione obbligatori), con opere, recite, produzioni, teatri e festival salvati.
- **Impostazioni** — città/periodo predefiniti, privacy e informazioni sull’app, accessibili dall’ingranaggio nelle schermate principali.
- Dettaglio opera → produzione → singole recite; eventi composti, dittici, coproduzioni e tournée conservano la propria identità.

Fuori perimetro MVP: login, vendita in-app, notifiche push, community, backend dedicato, Android.

## Fonte dati

Feed pubblici versionati, già presenti nella repository upstream:

- `https://raw.githubusercontent.com/jeckodevelopment/opera-atlas/main/public/catalog/v2/manifest.json`: metadata e digest SHA-256 per `works`, `venues`, `stagings`, `performances`.
- `public/catalog/programs.json`: programmi compositi.
- `public/catalog/v2/production-groups.json`: gruppi di produzioni.
- `public/catalog/v2/festival-index.json` e `public/catalog/venue-directory.json`.
- `public/integrations/v1/entities.json`: URL canonici, identità editoriali e metadati dei media.
- `public/catalog/work-editorial.json`: sinossi, librettisti e dati sulla prima rappresentazione delle opere.
- `public/catalog/venue-directory.json`: descrizione, storia, indirizzo e riferimenti fotografici delle sedi.
- `site/composer-profiles.json` e `data/composer-local-media.json`: profili biografici, fonti e ritratti autorizzati dei compositori.

Il client deve verificare schema, hash e consistenza prima di sostituire la cache valida; non deve mai inventare date, orari, spettacoli o URL. I feed sono storici e contengono anche eventi passati: filtrare sul giorno locale dell'evento, non sul fuso del telefono. L'app mostra tutte le immagini pubblicate dai feed e dai registri media di Atlas. Crediti, licenze e fonti editoriali restano consultabili nelle schede corrispondenti su Opera+ Atlas, raggiungibili dal link presente nell’app; non vengono aggiunte immagini editoriali hardcoded.

## Organizzazione del lavoro

La progettazione e i criteri di accettazione sono tracciati nelle issue di **questa repository**. Ogni sviluppo avviene su branch e pull request qui, con test e revisione. Qualsiasi necessità di esporre nuovi dati si apre separatamente su Atlas, senza toccarne la funzionalità.

**Stato:** primo scaffold SwiftUI in [PR #2](https://github.com/jeckodevelopment/atlas-iphone/pull/2). È un prototipo tecnico, non un MVP completo né una release: programmi composti, gruppi di produzioni, festival, immagini autorizzate e biglietterie richiedono completamento. Riferimento precedente: [opera-atlas#1081](https://github.com/jeckodevelopment/opera-atlas/issues/1081).

## Avvio in Xcode

Apri il progetto già incluso nella repository:

```bash
open AtlasIPhone.xcodeproj
```

Se sei già nella cartella del repository, puoi usare la finestra attiva di Xcode e premere Run. Se apri Xcode dal Finder, seleziona `AtlasIPhone.xcodeproj` dentro la cartella `atlas-iphone` che hai clonato.

Per costruire sul simulatore senza firma:

```bash
xcodebuild -project AtlasIPhone.xcodeproj -scheme AtlasIPhone -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

La CI GitHub verifica build e XCTest. Il progetto non richiede chiavi Apple per il simulatore.
