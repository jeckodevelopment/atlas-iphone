# Integrazione funzionale e immagini di Atlas

## Fonte dati unica
La app continua a leggere **solo** il catalogo pubblicato da `jeckodevelopment/opera-atlas`. Nessun nuovo endpoint, workflow, parser o archivio è stato aggiunto alla repository Atlas. I canali canonici sono verificati con manifest v2/SHA-256.

Il client integra i feed pubblici complementari:
- `public/catalog/programs.json`: identità di dittici, trittici e programmi composti, con esclusione delle repliche legacy duplicate;
- `public/catalog/v2/production-groups.json`: coproduzioni e tournée, aggregate mantenendo sedi e date distinte;
- `public/catalog/v2/festival-index.json`: festival, descrizione ed edizioni;
- `public/integrations/v1/entities.json`: compositori, opere, teatri, produzioni, URL canoniche e immagini;
- `public/catalog/work-posters.json`: copertine per opera, collegate tramite ID canonico;
- `https://opera.plus/atlas/media-local-resolutions.json`: immagini **effettivamente servite da Atlas**, quando il registro è raggiungibile, con priorità alle risoluzioni locali. Il registro fotografico è facoltativo e la mancata risposta non blocca il catalogo.

## Immagini «come Atlas»
La app **non introduce una limitazione aggiuntiva** sui tipi di immagine presenti nei feed pubblici di Atlas. Usa le immagini locali o le URL ufficiali associate esattamente agli ID dell'elemento e le mostra in `AsyncImage`, senza ritagliare i contenuti. L’app mostra le immagini senza ripetere credito, licenza e fonte: questi dettagli restano nella scheda corrispondente su Opera+ Atlas, raggiungibile dal collegamento presente nell’app. Un'immagine di un'opera non è attribuita a un programma multi-opera (dittico/trittico) se manca un'immagine autentica del programma; un'immagine non individuabile è sostituita da un segnaposto discreto.

Questa scelta riguarda la **visualizzazione**, non concede nuovi diritti di riutilizzo: fonti marcate `rights_status: reuse_not_established` non vengono incorporate come immagini, e crediti, licenze e limitazioni giuridiche restano pubblicati e consultabili su Opera+ Atlas. Nessuno scraping né copia indiscriminata delle fotografie. I diritti dei media di terzi e l'eventuale distribuzione su App Store richiedono comunque la consueta verifica editoriale.

## Stato della PR
- Implementati: lista In scena per programmi, gruppi e produzioni singole; ricerca e filtri città/periodo, dettagli delle repliche, directory editoriali e festival, immagini dal catalogo, collegamenti alle schede Atlas e preferiti locali.
- Test: deduplicazione dittico, gruppo di produzioni con più sedi, risoluzione locale della copertina, URL immagine sicure.
- Non attivi: login, push, vendita in-app, mappe integrate, notifiche, sincronizzazione cloud.
- Da completare prima dell'App Store: distinguere in modo rigoroso pagine informazione/biglietteria, rifinire il visual design, cache e freschezza dei feed complementari, verifica licenze delle fotografie selezionate, accessibility audit, privacy iOS e TestFlight su dispositivo.

## Separazione
Le modifiche sono esclusivamente nella repository `atlas-iphone`; non cambiano la pipeline, il sito o i contenuti di Atlas.
