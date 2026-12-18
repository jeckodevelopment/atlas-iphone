# Handoff alla persona titolare dell'account Apple Developer

Il progetto è già in `jeckodevelopment/atlas-iphone`; **non servono credenziali Apple dentro GitHub** per aprirlo e provarlo nel simulatore.

## Dati da confermare in App Store Connect

| Campo | Valore preparato |
| --- | --- |
| Nome app | Opera+ Atlas |
| Versione beta | 0.1.0, build 1 |
| Lingua primaria | Italiano (it-IT) |
| Bundle identifier | `plus.opera.atlasiphone`, candidato da verificare prima della registrazione |
| Piattaforma | iPhone, iOS 17+ |
| Categoria primaria suggerita | Intrattenimento o Istruzione, da confermare |
| Prezzo | Gratuita, nessun acquisto in-app |
| Privacy Policy URL | Da attivare dopo approvazione della pagina `web/privacy/index.html` |
| Support URL | Da scegliere: pagina `web/support/index.html` dopo pubblicazione oppure canale ufficiale |
| Account titolare | Da decidere tra account organizzazione idonea e account personale |

## Procedura sul Mac

1. Installare Xcode e XcodeGen (`brew install xcodegen`).
2. Eseguire `swift scripts/generate_app_icon.swift` e `xcodegen generate`.
3. Aprire `AtlasIPhone.xcodeproj`; provare build e schermate nel simulatore, inclusi media reali.
4. Approvare e pubblicare informativa privacy, supporto e icona. Completare App Privacy e recensione contenuti.
5. Selezionare il Team Apple nella scheda Signing & Capabilities; verificare il bundle ID **prima** della sua prima registrazione.
6. Esportare il team ID nel terminale `APPLE_DEVELOPMENT_TEAM=<TEAM_ID>` e lanciare `bash scripts/archive_for_testflight.sh` (non contiene segreti e prepara solo un archivio firmato).
7. Aprire Window → Organizer in Xcode, validare e caricare l'archivio via App Store Connect. Non avviene nulla automaticamente dal repository.
8. Configurare il test interno, poi eventualmente test esterno e Beta App Review.

**Non inviare username, password, certificati o chiavi API in issue pubbliche.**

## Checklist finale di stato

- [x] Progetto nativo, manifest privacy, modelli e CI.
- [x] Testi di marketing, note TestFlight e pagine web **in bozza**.
- [x] Generatore riproducibile dell'icona **candidata**.
- [x] Workflow per screenshot **tecnici reali** dell'app.
- [ ] Approvazione icona, contenuti e informativa.
- [ ] Attivazione e verifica URL privacy/supporto.
- [ ] Screenshot reali **verificati editorialmente** su tutte le schermate.
- [ ] Account Apple Developer e firma.
- [ ] Upload della build su App Store Connect e invito a tester.
