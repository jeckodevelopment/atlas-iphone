# Identità visiva e screenshot — Opera+ Atlas iPhone

## Icona proposta

È stata preparata una **proposta** originale con sfondo bordeaux, proscenio stilizzato e segnaposto geografico color oro/avorio. La proposta è visibile nella conversazione di progetto e va **approvata** prima della distribuzione.

In repository, `scripts/generate_app_icon.swift` crea deterministicamente l'icona PNG 1024×1024 tramite disegno vettoriale AppKit. La CI include l'asset nel catalogo Xcode; non è necessario scaricare immagini da server esterni né aggiungere binari manualmente.

- Sorgente: `scripts/generate_app_icon.swift`
- Catalogo: `Resources/Assets.xcassets/AppIcon.appiconset/Contents.json`
- Output generato: `Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png`
- Prima di App Store Connect: controllare resa sul dock iPhone, leggibilità a 60×60 e licenza/identità del marchio; ottenere approvazione definitiva.

## Logo ufficiale e screenshot reali (non mockup)

L’intestazione usa il wordmark SVG ufficiale `site/atlas-logo.svg` proveniente dalla repository Atlas, incluso localmente in `Resources/Assets.xcassets/AtlasLogo.imageset`. L’app non dipende da un download del logo a runtime.

Il workflow `.github/workflows/simulator-screenshots.yml` usa il vero simulatore iPhone, installa la build compilata e acquisisce **In scena** in modalità chiara e scura, con le eventuali condizioni reali di rete. Gli artifact GitHub sono disponibili per 30 giorni.

La cattura **non** inventa opere né date. Se il catalogo è irraggiungibile o la schermata contiene un errore, il file documenta il problema e non va usato nello store.

Per gli screenshot App Store finali servono anche Esplora, dettaglio, Preferiti, più un controllo manuale del contenuto e delle dimensioni accettate da App Store Connect. Non riutilizzare i mockup come screenshot effettivi dell'app.

## Palette

- Bordeaux: colore di fondo candidato dell’icona.
- Oro/avorio: architettura e segnaposto.
- Nell'app: card neutre, tipografia editoriale e immagini provenienti dai feed Atlas, senza tagli arbitrari.
