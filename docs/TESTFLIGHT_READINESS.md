# Opera+ Atlas iPhone — Checklist per TestFlight

**Stato:** preparazione, nessun invio ad Apple effettuato. Il branch `main` resta l'unico punto di integrazione. Tutte le modifiche sono nella repository `atlas-iphone`; non serve alcuna modifica al sito o ai workflow di `opera-atlas`.

## Prerequisiti che richiedono un account Apple (non presenti in questa repository)

- [ ] Individuare il titolare del programma Apple Developer (Opera+ se idonea oppure account individuale). Il costo/esenzione non è stato risolto da questa PR.
- [ ] Verificare che il team Apple possa registrare il bundle ID `plus.opera.atlasiphone`, **modificandolo prima della prima registrazione** se necessario.
- [ ] Registrare l'app in App Store Connect e configurare le autorizzazioni di firma in Xcode. Non archiviare certificati, chiavi, provisioning profile o credenziali Apple nella repository.
- [ ] App icon finale quadrata per il catalogo asset e grafica screenshot **approvate**.
- [ ] Pubblicare una pagina privacy specifica dell'app e completare dichiarazioni App Privacy in App Store Connect, valutando anche i log di rete dei domini che servono immagini e feed.
- [ ] Scegliere la release beta e incrementare `CURRENT_PROJECT_VERSION` per ogni upload.
- [ ] App Store Connect: informazioni beta, contatto, descrizione dei flussi di verifica e gruppi di tester. Per i tester esterni può essere richiesta beta review.

## Verifiche tecniche già preparate

- [x] Progetto XcodeGen, app iPhone SwiftUI iOS 17+, codice in repository dedicata.
- [x] Catalogo pubblico riutilizzato (senza CMS o connettori duplicati).
- [x] Test automatici unitari per programmi composti, date, URI e integrità.
- [x] `PrivacyInfo.xcprivacy` per UserDefaults con motivo Apple `CA92.1` (preferiti e città dell'app, accessibili soltanto all'app).
- [x] XcodeGen configura esplicitamente il privacy manifest tra le risorse e CI controlla **anche il file nel bundle compilato**.
- [x] Informazioni privacy nella UI; **non ancora informativa legale definitiva**.
- [x] Home adattabile a Dynamic Type e leggibile in Light/Dark Mode.

## Collaudi da concludere prima di TestFlight

- [ ] iPhone reale (dimensioni piccole/grandi), Dynamic Type anche Accessibility 4/5, VoiceOver, Reduce Motion, contrasto elevato.
- [ ] Prova dei collegamenti ufficiali con le date correnti, scadenze eventi, rettifiche e cancellazioni.
- [ ] Avvio con rete lenta, indisponibile, riattivata, immagini terze irraggiungibili; cache coerente e avviso leggibile.
- [ ] Verifica dei diritti d'uso/applicabilità dei crediti alle immagini fornite da Atlas. L'uso degli asset come già pubblicati non trasferisce automaticamente diritti di terzi.
- [ ] Testflight interna su build firmata, poi eventualmente beta esterna.
- [ ] Verifica Apple Review: utilità nativa reale, link privacy pubblico, informazioni venditore, contenuti e dati senza dichiarazioni ingannevoli.

## Prova locale (Mac con Xcode)

```bash
brew install xcodegen
xcodegen generate
open AtlasIPhone.xcodeproj
```

Per una compilazione da simulatore senza firma: `xcodebuild -project AtlasIPhone.xcodeproj -scheme AtlasIPhone -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build`.

Per archiviare sul Mac dopo avere configurato team, firma e icona in Xcode: **Product → Archive**. L'upload va eseguito dall'Organizer con l'account autorizzato; non è stato automatizzato e **non è stato eseguito**.

## Limitazioni dell'MVP

Restano fuori login, mappe integrate, notifiche push, cronologia cloud e biglietteria in-app. Il link «Biglietteria ufficiale» compare solo se il catalogo pubblica un URL esplicito; altrimenti viene mostrato il collegamento al programma ufficiale.
