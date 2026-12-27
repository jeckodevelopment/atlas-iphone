# Opera+ Atlas — materiali per la pubblicazione su App Store

## Metadati italiani

- **Nome:** Opera+ Atlas
- **Sottotitolo:** L'opera in scena in Italia
- **Testo promozionale:** vedi `appstore/it-IT/promotional_text.txt`
- **Descrizione:** vedi `appstore/it-IT/description.txt`
- **Parole chiave:** vedi `appstore/it-IT/keywords.txt`
- **Novità versione:** vedi `appstore/it-IT/whats_new.txt` (non richieste per la prima versione App Store)
- **Icona:** `Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (1024×1024, verificata dalla CI)

## Screenshot

Il workflow **iOS simulator screenshots** compila l’app reale e genera schermate dal simulatore con dati e immagini live di Atlas, senza mockup. L’archivio scaricabile `atlas-iphone-simulator-screenshots` contiene:

- In scena
- dettaglio di una produzione e di un’opera selezionate dal catalogo live
- Esplora: compositori, teatri e produzioni

Per generare l’archivio si usa `scripts/capture_simulator_screenshots.sh`; i file sono PNG portrait da iPhone 16 Simulator. Apple richiede almeno uno screenshot per iPhone con Dynamic Island (display medio) e ne accetta fino a dieci per dimensione. La build corrente va quindi verificata contro i requisiti aggiornati di App Store Connect prima del caricamento.

## Elementi da completare prima dell’invio ad Apple

- Pubblicare e verificare una **Privacy Policy definitiva** e un **URL di supporto**. Le pagine in `web/privacy` e `web/support` sono bozze non pubblicate e contengono segnaposto o canali ancora da confermare.
- Inserire i dati effettivi del titolare del trattamento e il contatto privacy/supporto.
- Completare classificazione età, dichiarazioni App Privacy e diritti sui media in App Store Connect.
- Caricare una build firmata e verificare i materiali sul dispositivo e nella pagina App Store Connect.

Il testo App Store descrive le funzioni implementate; non contiene riferimenti a una “versione di prova”.