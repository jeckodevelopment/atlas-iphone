# Stato del prototipo iPhone

## Decisione architetturale

La nuova app vive esclusivamente in \`jeckodevelopment/atlas-iphone\`. Nessun file o workflow è stato modificato nella repository \`opera-atlas\`. Il client si limita a leggere feed pubblici preesistenti. XcodeGen genera il progetto Xcode in locale; non sono richieste chiavi, segreti o servizi cloud.

## Già implementato nel primo scaffold

- App SwiftUI con tre schede principali (In scena, Esplora, Preferiti); Impostazioni è raggiungibile dall’ingranaggio.
- Catalogo v2 scaricato dal manifest pubblico Atlas e da quattro file indirizzati per hash.
- Verifica SHA-256, versione schema, quantità e referential integrity; la cache last-known-good è scritta solo dopo validazione.
- Ricerca per opera, compositore e sede, periodo e città manuale.
- Produzioni con date future valide, esclusione cancellazioni, orari mancanti espliciti.
- Schede sintetiche opera/teatro/compositore/produzione, URL canoniche e collegamenti a fonti HTTPS.
- Preferiti in UserDefaults locali; nessun account o tracking. Placeholder neutri finché non è concluso l'audit dei diritti iOS.
- Direzione visiva aggiornata all’alternativa B: intestazione con logo ufficiale, palette bordeaux/avorio/oro, card più compatte e segnalibro a nastro per i preferiti.
- Calendario dedicato accessibile da In scena; le opzioni locali restano nella pagina Impostazioni.
- Test di base per date, cancellazioni, integrità e hash.

## Da implementare prima di dichiarare «MVP completo»

1. **Programmi composti:** integrare \`public/catalog/programs.json\`; senza questo feed alcuni dittici e trittici mancano nella ricerca e nel calendario iOS.
2. **Produzioni condivise:** integrare \`public/catalog/v2/production-groups.json\` per raggruppare correttamente coproduzioni e tournée.
3. **Entità editoriali e festival:** usare \`public/integrations/v1/entities.json\`, \`public/catalog/v2/festival-index.json\` e directory per completare tutti i dettagli e i link verificati.
4. **Media:** distinguere licenze aperte, immagini riutilizzabili soltanto su opera.plus, editoriali non libere e crediti. Non visualizzare le immagini finché l'uso iOS non è verificato.
5. **Biglietteria:** distinguere link informativi alle fonti dai link effettivi di vendita; mai etichettare «Acquista» una pagina che non è biglietteria.
6. **Risultati offline, nessun risultato, rinnovo cache e accessibilità** su dispositivi effettivi.
7. **Verifica temporale:** festività, cambio ora, eventi fuori stagione, stesso titolo con autori differenti, campi opzionali e cache corrotte.
8. **Privacy e App Store:** informative specifiche, app icon, screenshot, account developer, TestFlight e verifica licenze.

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
