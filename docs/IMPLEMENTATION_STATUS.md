# Stato del prototipo iPhone

## Decisione architetturale

La nuova app vive esclusivamente in \`jeckodevelopment/atlas-iphone\`. Nessun file o workflow è stato modificato nella repository \`opera-atlas\`. Il client si limita a leggere feed pubblici preesistenti. XcodeGen genera il progetto Xcode in locale; non sono richieste chiavi, segreti o servizi cloud.

## Stato implementazione

- App SwiftUI con tre schede: In scena, Esplora e Preferiti; Impostazioni è raggiungibile dall’ingranaggio.
- Catalogo principale caricato dai feed pubblici Atlas v2: opere, sedi, produzioni e recite. Il manifest verifica schema, conteggi e SHA-256 prima che i dati entrino nella cache validata.
- Feed pubblici complementari di Atlas già caricati: programmi composti, gruppi di produzioni, festival, entità editoriali, copertine e risoluzioni locali delle immagini.
- Le viste presentano i dati ricevuti dai feed. Non contengono elenchi di opere, teatri, recite, festival o contenuti dimostrativi hardcoded. Le stringhe dell’interfaccia e i valori iniziali dei filtri sono impostazioni UI, non dati del catalogo.
- Ricerca per opera, compositore e sede; filtro per periodo e città; calendario; dettagli; collegamenti alle fonti; preferiti conservati localmente senza account.
- Cache locale last-known-good e messaggi per indisponibilità/offline.
- Direzione visiva alternativa B: logo ufficiale, palette bordeaux/avorio/oro, tre schede e segnalibro a nastro.
- Test di base per date, cancellazioni, integrità e hash; CI della PR #10 ha completato build iOS Simulator, controlli privacy e test.

## Lavoro ancora necessario prima di dichiarare l’MVP completo

1. **Link di biglietteria:** verificare che un’azione di acquisto punti davvero alla vendita e tenere separati i link informativi alle fonti.
2. **Immagini e diritti:** verificare licenze, crediti e condizioni d’uso per la distribuzione iOS. I dati immagine arrivano da Atlas; la presenza di un’immagine nel feed non concede automaticamente diritti di riutilizzo.
3. **Esperienza e accessibilità:** completare revisione su dispositivo, dimensioni testo, VoiceOver, stati vuoti e accessibilità dei controlli.
4. **Robustezza:** completare verifiche su cache corrotta, campi opzionali, cambio ora, date limite e disponibilità dei feed complementari.
5. **Icona e rilascio:** icona definitiva inserita e generata da sorgente vettoriale; preparare privacy e schermate App Store, poi configurare firma e collaudo TestFlight con l’account sviluppatore.

## Confine dei dati

Il contenuto del catalogo proviene dai feed pubblici di `jeckodevelopment/opera-atlas`. Quando Atlas pubblica nuovi dati, l’app li riceve al successivo aggiornamento; non esiste un catalogo parallelo mantenuto dentro l’app. Preferiti e filtri scelti dall’utente restano impostazioni locali.

## Avvio progetto

Requisiti: Mac, Xcode con supporto iOS 17+, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

\`\`\`bash
brew install xcodegen
xcodegen generate
open AtlasIPhone.xcodeproj
\`\`\`

Per costruire senza firma:

\`\`\`bash
xcodebuild -project AtlasIPhone.xcodeproj -scheme AtlasIPhone \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
\`\`\`

Lo scaffold **non è una release**; gli eventi composti/tournée e la verifica completa dei diritti fotografici sono gate bloccanti prima di TestFlight.

## Separazione dati

Attuale: il client legge il catalogo Atlas pubblicato tramite endpoint JSON pubblici. Se un campo indispensabile risulterà assente, aprire **una distinta richiesta** per un export read-only retrocompatibile in \`opera-atlas\`, senza intervenire su ingestione, frontend, canali esistenti o deploy non correlati.
